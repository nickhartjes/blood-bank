# Design

## Context

See proposal.md (Why). Greenfield repo. Facts that shape the design, checked on 2026-12-29 against Blood 0.0.25 and reviewed independently by two agents (Fable, Neon):

- **Install forms.** `blood pkg add <name>` (first-party) and `blood pkg add github:owner/repo@<tag|40-hex sha> [--path DIR]`. The Git dependency source is `.Git { url, tag|branch|rev, path? }`.
- **`package.blood` is a Blood literal**: `Package { name, version?, toolchain?, caps?, test_caps?, entry?, ffi?, src?, deps, test_deps?, grants?, … }`, with `//` and `///` comments and optional commas. `entry` is only the default program and does not mark an app.
- **Scale.** Code search reports about 22,000 `package.blood` files (about 1,600 at a repo's root), capped at 1,000 results per query and about 10 requests a minute. Size-bucket counts are approximate, and `-repo:` qualifiers didn't change the total. Many repos vendor copies of first-party packages (`pkg/http` appears in 27).
- **Blood's libraries.** `http.Client.Host` does HTTPS itself (TLS 1.3 only, unaudited, IPv4 only, no gzip). `http` also has `Client.Stub`, `execute_with_retry` (honours `Retry-After`) and `.json<T>()`. `md` escapes raw HTML by default and only allows relative, `http(s)` and `mailto` targets, and exposes an event stream. `md`, `html` and `toml` declare `caps: []`. `std.sys.Clock.Fixed` always returns 0. `caps: []` on a package doesn't stop its functions from declaring `needs { std.sys.* }`; it limits what can be granted.
- **blood-bdd v0.5.1.** Gherkin `.feature` files plus `/// @step` functions become a generated `scenarios_tests.blood`. Each scenario runs under an in-process driver (layers and fakes) and a binary driver (the built program), and `only` can choose one. The generator lives in its own package; the program needs `bdd` only in `test_deps`. It's experimental, has one maintainer, and is tested on 0.0.24 and 0.0.25 on Linux.
- **GitHub Actions.** The default `GITHUB_TOKEN` is repo-scoped (about 1,000 requests an hour), and some cross-repo search and org endpoints refuse it. Fork pull requests get no secrets, and first-time contributors need "approve and run". Scheduled workflows are disabled after 60 days without repo activity. Dispatching one workflow from another needs `actions: write`.

## Goals / Non-Goals

**Goals:** behaviour specified once (OpenSpec scenario), tested once (the same scenario in Gherkin); pure core logic; a scanner that never destroys data on failure and stays within API budgets; mechanically checkable output (links, sanitising); safe handling of pull requests from strangers.

**Non-Goals:** incremental page rebuilds; running the Blood compiler on indexed packages; any server-side runtime; rendering inline HTML in READMEs.

## Decisions

### D1. A Blood workspace with explicit caps on every member
`workspace.blood` with `toolchain: "0.0.25"` and these members:
- `core` (lib, `caps: []`): the manifest parser, listing model and identity, eligibility and exclusion rules, version ordering, dependents, score, install command, claim schema and validation, README link rewriting, HTML templates, and the search index. No function takes host services. Time comes in as a `now` value.
- `github` (lib): a `GitHub` service (code search, repo search, batched repo facts via GraphQL, file contents, org membership) with a `Live` layer on `http.Client.Host` and a `Recorded` layer that replays scrubbed JSON fixtures.
- `scan`, `build`, `check-claim` (apps): thin programs over `core` and `github`, each with its `caps` declared and nothing more.
- `scan.gen`, `build.gen`, `check-claim.gen` (apps): blood-bdd generators. They keep `bdd` out of the apps' runtime deps.

*Why Blood:* the user asked for it, and dogfooding produces a public example and upstream bug reports. *Alternative kept in reserve:* if `http` can't talk to GitHub reliably (spike S1), the workflow fetches with `gh api` into a fixture folder and `scan` replays it through the `Recorded` layer. The rest of the design is unchanged.

### D2. Spec-to-test traceability with blood-bdd
- Every OpenSpec scenario has an ID (`DISC-01`, `META-04`, `CLAIM-03`, `SITE-08`, …). The same scenario is written in Gherkin, tagged `@ID-DISC-01`, under the member that owns it (`scan/features/`, `build/features/`, `check-claim/features/`). A failing test names the feature line, and the ID points to the requirement.
- **In-process driver:** steps call `core` directly and provide `github.Recorded`, `std.sys.MemFs` and a fixed `now`. This is the fast loop and covers almost every scenario.
- **Binary driver:** runs the built `scan`/`build`/`check-claim` against a fixture directory. It covers exit codes, arguments and what is left on disk (DISC-19, CLAIM-03, SITE-17/18).
- **Plain `blood test` blocks** in `core/*_tests.blood` for unit details, and `pkg/verify` properties: the parser never traps on arbitrary bytes, a printed manifest re-parses equal, encoding is stable, rendered READMEs never produce disallowed elements or attributes (checked by tokenising the output with a small tokenizer in the test, not by substring search), and score stays in 0..100.
- CI fails if a generated `scenarios_tests.blood` is out of date. Spec coverage is checked by `tools/spec_coverage`, an app, because `core` has `caps: []` and can't read files. Its ID parsing and comparison live in `core` with unit tests. `mise run spec:coverage` (part of `ci`) reports missing IDs and fails on any tag that names no spec scenario. `spec:coverage:strict` also fails on missing IDs, and becomes the CI gate before launch.
- Workflow per task: write the Gherkin scenario, then generate, watch it fail, write the steps, make it pass, refactor.

### D3. Which packages get listed, and the API budget
- **Eligible** (DISC-07..09, 14, 20): root packages; nested packages that are tagged, seeded, claimed or depended on; never test fixtures, experiment, benchmark or demo folders, or vendored first-party copies unless claimed. This brings ~22k files down to roughly the 1,600 roots plus a smaller set of nested packages, which fits the budget.
- **First-party:** `anomalyco/blood`'s `pkg/*` read from the release tag matching the pinned toolchain. Listed as their own group.
- **Fetching:** code search is used only to find (owner, repo, path) triples. Manifests, READMEs and repo facts are fetched in GraphQL batches (at most 25 repos and 60 folders per query, using `object(expression:)` for file contents), not per-file REST calls. GitHub gave up (502, or a cut-off answer) on 50-repo batches, so a batch that fails that way is split in half and asked again.
- **Only what changed** (DISC-21, 22; added 2026-12-30): each round first asks for every candidate repo's details without folders (100 repos a query). A folder the index holds at the repo's current commit is rebuilt from its record (the record keeps every manifest fact, and the README) with the fresh details; only new folders and repos with a new commit get the full facts and README queries. The first full scan took 75 minutes, about 33 of them waiting between code searches; this cuts most of the rest on a quiet day.
- **Topics** (DISC-23..25; added 2026-12-30): comparing the index with nine community awesome lists found 2,003 linked repos we lacked; 1,467 had a `package.blood` at the root or one folder down. Code search had not indexed them (`henrydennis/petal`, 117 stars, returns 0), and only 2 repos carry `blood-package`, while 1,629 carry `blood-lang`. Discovery now searches `blood-package`, `blood-lang`, `blood-language`, `bloodlang` and `blood`, splitting a topic over 1,000 by `created:` date halves, with repo search spaced 2.1 s apart (30 a minute). Plain `blood` also tags games and medical repos; they have no `package.blood`, so they cost a fetch and are never listed. A topic hit's root query also lists its subfolders' entries, so packages one folder down become candidates. Nested packages in a repo with no root package are listed even untagged: there, the folders are the repo's packages. To know that, every repo with a nested candidate has its root read too.
- **Splitting the search:** by `size:` ranges, bisecting by results actually fetched (counts are approximate). If a single-byte range still returns 1,000 results (identical `blood new` manifests), split further with content qualifiers (`deps` / `-deps`). If that still isn't enough, report it under DISC-18. `anomalyco/blood` is filtered out of search results on our side.
- **Budget:** a fine-grained, read-only, public-repos token in the `SCAN_TOKEN` secret, used only for code search in the daily discovery run (S2: the Actions token can't search code). Refreshes and topic search use `GITHUB_TOKEN`. Neither token is ever given to pull-request workflows. Throttle code search to about 9 a minute and honour `Retry-After` via `execute_with_retry`. Full discovery runs daily; a refresh of known repos (GraphQL only) runs every 6 hours. GitHub sometimes drops scheduled runs, so a scheduled refresh that finds no discovery commit on `index` in the last 24 hours runs as a discovery. A request that fails before GitHub answers (DNS, connect) is sent again after a minute, twice.

### D4. Two branches: human data on `main`, scanned data on `index`
- `main`: code, `data/claims/<owner>/<repo>.toml`, `data/seeds.toml`, `data/blocklist.toml`. Every change is a reviewed pull request.
- `index` (an orphan branch, written only by `scan`): `packages/<owner>/<repo>/<path-slug>.json` and `state.json` (miss counters only, no timestamps). Volatile facts (stars, latest SHA) live here, so churn doesn't clutter `main` history. Deterministic JSON (fixed field order, pretty-printed) keeps diffs readable and META-11 testable.
- `build` reads `main`'s data plus `index` and writes `dist/`.

### D5. Writing data safely
`scan` builds the complete new index in memory and writes it only after a run finishes without errors (DISC-19). Removal needs two consecutive confirmed 404s (META-12), tracked by repo ID so renames don't count as removals (DISC-06). The workflow commits to `index` only when the content changed, under `concurrency: scan`.

### D6. Static site, search and feed
- HTML is built with string templates in `core` using `html` escaping, with no template engine. A configurable `base_url` is applied to every link and asset (SITE-17).
- A link checker in `build` walks `dist/` and fails on any unresolved internal reference (SITE-18).
- `search-index.json` holds name, location, description, tags, a README excerpt of up to 300 characters, and score. A small hand-written `static/search.js` does client-side matching. It is tested by a small Node script run in CI against a fixture index, since JS can't be tested in Blood.
- An Atom feed of first-listed packages (SITE-12) uses a `first_seen` date stored in the index.
- Minimal hand-written CSS with no framework.
- A strict CSP via `<meta>`: scripts only from our own origin, no inline script, no `base-uri`, and `form-action 'none'`.

### D7. README handling
Shown only when the repo has a detected license (SITE-10); otherwise the page links to it. Rendering uses `md` with its defaults (raw HTML escaped, safe link schemes only). Relative links and images are rewritten in `md`'s output. (Changed during implementation: `md` has no link hook, and re-rendering its event stream would mean a second HTML renderer. Because `md` escapes all raw HTML, every `<` in its output starts a tag it wrote, so rewriting the quoted `href`/`src` values inside those tags is reliable. A property test tokenises the output and checks that only allowed elements, attributes and URL schemes appear. The `html` package has no tokenizer, so the test carries a small one.) Accepted cost: READMEs that use `<p align="center"><img …>` show that markup as text. An allowlist HTML parser is future work, not part of this change. READMEs larger than 128 KB are truncated with a link to GitHub.

### D8. Checking claims safely
- `check-claim.yml` runs on `pull_request_target`, with `permissions: contents: read`, no secrets, and code checked out from the **base** branch. (Changed from `pull_request` during implementation: on `pull_request` GitHub takes the workflow file from the pull request's merge commit, so a fork could rewrite its own check, breaking CLAIM-15. `pull_request_target` always runs the base branch's workflow. It is safe here only because the job never checks out or runs anything from the pull request. It fetches the PR's commits and reads data files with `git show`.)
- First it fails if any changed path is outside `data/claims/**` and `data/seeds.toml`, or is a symlink, non-regular file or contains `..` (CLAIM-03/04). The changed-file list comes from `git diff --name-status --no-renames` between base and head, and files are read with `git show` (no checkout, so symlinks are never followed).
- Ownership (CLAIM-05..09) uses unauthenticated public API calls: repo owner type and login, and public org membership. Any failure or rate limit means "needs maintainer review", never a pass. Unauthenticated calls share a 60-per-hour limit per runner IP, so "needs maintainer review" from a rate limit will happen sometimes; that is the safe failure.
- Results go to the job summary. Maintainers merge; nothing auto-merges.

### D9. Tools in mise; CI, toolchain and keeping it alive
- **Everything goes through mise.** `mise.toml` pins `github:anomalyco/blood`, `conda:clang` (native builds need it, per S1), `npm:@fission-ai/openspec`, `node` (only for the search.js test) and `gh`, and sets `BLOOD_TOOLCHAIN_AUTO=1`. Every command is a mise task: `gen`, `gen:check`, `bins`, `test` (generate, build the binaries, run both drivers with `*_BIN` set), `lint`, `spec:validate`, `ci`, and later `scan` and `site`. A contributor needs only `mise install` and `mise run ci`. Workflows install via `jdx/mise-action` and call the same tasks, so CI and local runs never drift.
- Workflows:
  - `test.yml` (pull requests and main): `mise run ci`, with the mise and Blood caches.
  - `check-claim.yml` (pull requests touching `data/`).
  - `scan.yml` (schedule and manual, `concurrency: scan`, `contents: write`, `actions: write`): scan, then commit to `index`, then dispatch the deploy.
  - `deploy.yml` (push to main, dispatch): build, then deploy to Pages.
- To keep schedules from being disabled after 60 days without activity, `scan.yml` warns in its summary when the repo has had no human commits for 45 days.
- blood-bdd and the toolchain are pinned. Upgrades go through one pull request that runs the full suite.

## Risks / Trade-offs

- [Blood `http`/TLS can't reach GitHub reliably] → spike S1 first; fall back to `gh api` fetching plus the `Recorded` replay (D1).
- [blood-bdd is experimental with one maintainer] → pin v0.5.1; behaviour lives in OpenSpec scenarios, so we can fall back to plain `blood test` blocks with the same IDs; contribute fixes upstream.
- [Blood std or packages break between releases] → pin the toolchain, upgrade on purpose, file upstream issues.
- [Eligibility rule hides real packages] → seeds, claims and dependents surface them; the scan summary reports counts dropped per rule.
- [Token budget is exceeded as Blood grows] → GraphQL batching, daily rather than hourly discovery, and per-rule counts in the summary to spot growth early.
- [Spam claims or seeds] → automated checks, maintainer merge, blocklist. No code is hosted.
- [Inline-HTML READMEs look broken] → accepted for now (D7).
- [Seen as official, or unwelcome] → heads-up issue anomalyco/blood#11805, posted 2026-12-29. The build doesn't wait for a reply (the user expects it to be slow), but launch announcements link to it and any request in reply takes priority. The non-affiliation notice is on every page.

## Spike findings (2026-12-29)

**S1: Blood `http` against GitHub. Passed.**
- **Calls made:** `http.Client.Host` made authenticated REST (`/repos/...`), code search and GraphQL calls to `api.github.com` over TLS 1.3, all returning 200.
- **Batched lookups:** one aliased GraphQL query returned two repos' `databaseId` and `licenseInfo.spdxId`, plus a file's `text` and `byteSize` via `object(expression: "HEAD:<path>")`, which confirms D3's batching.
- **JSON decoding:** `std.json.decode` with `@derive(std.Json)` ignores unknown fields, and maps `null` or missing fields to `None` for `Option<T>` fields.
- **API details:**
  - `with_header` fails with `http.InvalidHeader`, so it needs `?`.
  - Request bodies use `with_text_body` / `with_json_body`.
  - `Option` has no `unwrap`; use `.get()?` or `??`.
- **Package setup:** using `http` needs the `Dep` caps `[.Clock, .Fs, .Net, .Process, .Random, .Scheduler]` and three `Grant`s (`http→schedule: Clock`, `http→tls: Fs`, `http→tls.io: Fs, Net`), as printed by `blood pkg add http`.
- **Builds need a C compiler.** Native builds need `clang` on `PATH`; locally `mise exec … conda:clang@23.1.7`. CI must install Clang 16+.
- **Unrelated finding:** code search with a `size:0..60` range reported 1,288 files, so tiny (`blood new`-sized) manifests alone exceed the 1,000 cap. D3's content-qualifier fallback is needed in practice.

**S3: blood-bdd v0.5.1 in a workspace. Passed.**
- **Layout:** workspace (`toolchain: "0.0.25"`), member `scan` with `bdd` only in `test_deps`, and generator member `scangen` with `bdd` in `deps`. `blood run scangen.main` generates `scan/scenarios_tests.blood`, and `-- --check` exits 0 when it's current.
- **Both drivers ran.** A scenario tagged `@ID-DISC-05` ran under the in-process driver and the binary driver (`SCAN_BIN` set to a built `scan.main`), and both passed.
- **Failures point at the feature line.** With the code broken on purpose, both failed, naming `scan/features/identity.feature:7` and the got/want values.
- **Sharing state between steps:** blood-bdd has no built-in shared state. A small per-scenario service backed by `std.sync.Shared<std.sync.Mutex<…>>`, provided in each driver block, works; use that pattern for every feature.
- **API details:**
  - Process arguments go through `std.sys.arg(mut cmd, a)`.
  - `Process.run_status` returns `Output { status, stdout, stderr }`.
  - Lowercasing is `std.text.lower`.

**S2: GitHub tokens in Actions. Done; it changes D3 and D8 slightly.**
- **Code search refuses the Actions token.** With the default `GITHUB_TOKEN`, code search returned HTTP 429 on every attempt, including after waiting, even while `x-ratelimit-remaining: 10` showed the quota untouched. The search API throttles installation tokens separately, so **discovery must use `SCAN_TOKEN`** (a user token) as D3 already planned. Anonymous code search returns 401.
- **Everything else works with the default token:** repo search (topics), cross-repo REST, cross-repo GraphQL with file contents, and `orgs/{org}/public_members`. Its `core` limit showed 5,000 an hour, not the 1,000 the reviews expected. The 6-hourly refresh (GraphQL only) can therefore run on `GITHUB_TOKEN`; only daily discovery needs `SCAN_TOKEN`.
- **Unauthenticated calls cover the ownership check:** repo REST and public org members work without auth (60 core requests an hour per runner IP). That's enough for checking one pull request at a time, with the fallback to maintainer review (CLAIM-09).

## Migration Plan

Greenfield. Launch: run the first scan by hand and review a sample of 20 listings; deploy to Pages; announce. Rollback: reset `index` to its previous commit, or redeploy the previous Pages build.

## Open Questions

- The custom domain (`bloodpkgs.dev` and `bloodbank-pkg.dev` looked free) only changes `base_url`.
- ~~Whether `topic:blood-lang` is worth adding as a discovery source.~~ Yes (2026-12-30, see D3 "Topics").
