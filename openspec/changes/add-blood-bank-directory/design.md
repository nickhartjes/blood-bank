# Design

## Context

See proposal.md (Why). Greenfield repo. Facts that shape the design, checked on 2026-12-29 against Blood 0.0.25:

- `blood pkg add github:owner/repo@<tag|sha> [--path DIR]` is the install form. There is no registry, and `.Git { url, tag|branch|rev, path? }` is the Git dependency source.
- `package.blood` is a Blood literal, not JSON or TOML: `Package { name, version, entry?, ffi?, deps: [Dep { name, caps?, allow_ffi?, source? }] }`.
- Blood ships `std.json` (derive-based encode and decode), `http` + `http.tls` (clients), `md` (GFM to HTML), `html` (escaping, early), `toml` (keeps comments), `yaml` (early) and `regex`. Tests use `test "..." { }` blocks in `*_tests.blood`, `provide { std.sys.MemFs }`, `std.sys.Clock.Fixed` and `pkg/verify` property tests.
- GitHub code search: about 10 requests/min, 1,000 results per query. One unpartitioned query gave 1,000 files across 390 repos, so the real count is higher.
- Blood is pre-alpha and its std changes between releases.

## Goals / Non-Goals

**Goals:** pure, testable core logic with every side effect behind thin adapters; reproducible builds pinned to one toolchain; a scanner that never destroys data on failure; site output that can be checked mechanically (links, sanitising).

**Non-Goals:** incremental per-page rebuilds (full rebuilds are fine at this scale); running the Blood compiler on indexed packages; any server-side runtime.

## Decisions

### D1. Written in Blood, as one workspace with several members
`workspace.blood` with members:
- `core`: a library with no host capabilities (`caps: []`). It holds the `package.blood` parser, listing model, merge and de-dup, exclusions, dependents, scoring, install command, claim validation, README link rewriting and sanitising, and the HTML templates. Nearly all tests live here.
- `github`: a library. It defines a `GitHub` interface (code search, repo search, repo facts via GraphQL, file contents, org membership) with two implementations: a live one on `http` + `http.tls`, and a fixture one that replays recorded JSON from a folder.
- `scan`: an app. It runs discovery and refresh and writes `data/packages/**`.
- `build`: an app. It reads `data/` and writes `dist/`.
- `check-claim`: an app. Given a list of changed files, it validates claims and seeds and checks ownership.

*Why:* dogfooding Blood is part of the community goal. It produces a real, public example of Blood code, and it surfaces bugs to report upstream. Keeping `core` at `caps: []` means the compiler enforces purity, so the TDD loop is fast and needs no network.
*Alternative:* TypeScript/Bun is far more mature. Rejected as the main language because the user asked for Blood. Kept as a fallback for the browser search script only (D6).

### D2. Test-driven, with three test layers
1. **Unit tests** in `core/*_tests.blood`, written before each function. Each spec scenario maps to at least one named test, using the scenario name as the test name.
2. **Property tests** (`pkg/verify`) for the parser (it never panics on arbitrary bytes, and a pretty-printed `Package` re-parses to the same value), the sanitiser (output never contains `<script` or `on*=`), and determinism (encode → decode → encode gives the same bytes).
3. **Adapter tests** that run `scan` and `build` end to end against the fixture `GitHub` and `provide { std.sys.MemFs }`, with `Clock.Fixed`. Fixtures are real API responses recorded once by a `--record` flag on the live client, then scrubbed.
Live API calls are never made in `blood test`. CI runs `blood test` and `blood lint` on every PR.

### D3. Data layout and formats
- `data/packages/<owner>/<repo>/<path-slug>.json`: one file per listing (root is `_root.json`). JSON via `std.json` with fixed field order and pretty-printing, so diffs stay readable and the output is deterministic.
- `data/claims/<owner>/<repo>.toml`: written by people. TOML, because `toml` is stable and keeps comments, while `yaml` is marked early.
- `data/seeds.toml`, `data/blocklist.toml`.
- `data/state.json`: miss counters for the two-strike removal, and the last scan time.

### D4. Getting past the code search cap
Partition `filename:package.blood -repo:anomalyco/blood` by `size:` byte ranges, starting from coarse buckets and bisecting any bucket that returns ≥ 1,000 results, down to a minimum width; then log a warning. Add `topic:blood-package` repo search and seeds. Throttle to about 9 req/min, with a retry budget that honours `Retry-After`. The full scan runs daily. The refresh of known repos uses GraphQL batches (about 50 repos per query) every 6 hours.

### D5. Writing data safely
The scanner builds the complete new data set in memory, then writes it only if the run finished without errors. A failed run writes nothing and exits non-zero. A removal needs two consecutive confirmed 404s, tracked in `data/state.json`. The workflow commits only when `git diff` is non-empty.

### D6. Static site and search
`build` renders HTML with `core` templates (plain string building with `html` escaping; no template engine), writes `dist/`, then runs an internal link checker that fails the build on a dangling link. Search: `build` writes a compact `search-index.json` (name, location, description, tags, README excerpt, score), and a small hand-written JavaScript file in `site/static/search.js` does client-side matching and ranking. *Alternatives:* Pagefind (adds a non-Blood build tool, which is overkill at this size), or Blood compiled to WebAssembly for search (an appealing follow-up once the WebAssembly target is proven).

### D7. README safety
Markdown → HTML via `md`, then a `core` sanitiser that only lets through allowed tags and attributes, drops raw HTML blocks, `<script>`, `<style>`, `<iframe>` and `on*` attributes, and allows only `http(s)` and `mailto` links. Relative links and images are rewritten to `github.com/<o>/<r>/blob/<branch>/…` and `raw.githubusercontent.com/<o>/<r>/<branch>/…`. Pages also send a strict CSP via a `<meta>` tag (no inline script, scripts only from our own origin).

### D8. Checking claims safely
`check-claim.yml` runs on `pull_request` (not `pull_request_target`) with read-only permissions and no secrets. It checks out the **base** branch for code, copies only `data/claims/**` and `data/seeds.toml` from the PR head, and runs the base build of `check-claim`. Ownership uses public API data only: repo owner type and login, and public org membership. A failure posts a summary as a step summary, not a comment (no write permission needed).

### D9. Toolchain pinning and CI
Pin the toolchain version in the repo (e.g. via `blood toolchain` or a `.tool-versions`/mise entry). Workflows: `test.yml` (PR: test + lint), `check-claim.yml` (PR touching `data/`), `scan.yml` (schedule + manual: scan → commit → dispatch build), `deploy.yml` (push to main or dispatch: build → Pages). Scans use the default `GITHUB_TOKEN`; search API limits per token apply.

## Risks / Trade-offs

- [Blood is pre-alpha; std or package APIs break] → pin the toolchain, upgrade on purpose with `blood update` and the full test suite, and record upstream bugs as issues.
- [`html`/`yaml`/`http` packages are early and may lack features] → only `toml`, `json`, `md`, `http` are on the critical path. The sanitiser is our own code with property tests.
- [Code search misses packages or changes behaviour] → topic search, seeds and dependency edges cover gaps. A partition at the cap logs a warning, and a scan summary is published in the workflow log.
- [`entry` might not reliably mean "app"] → kind is shown and filterable but doesn't exclude anything. Revisit after sampling.
- [Spam claims or seeds] → automated checks and maintainer review. The blocklist removes listings. No code is hosted.
- [Search index grows large] → cap README excerpts. At thousands of listings, move to sharded indexes or Pagefind.
- [Being seen as official or unwelcome by Anomaly] → a non-affiliation notice on every page, and a heads-up issue on `anomalyco/blood` before launch.

## Migration Plan

Greenfield. Launch: run the first scan manually, review the data PR, deploy to Pages, then announce. Rollback: revert the data commit, or redeploy the previous Pages build.

## Open Questions

- The custom domain (`bloodpkgs.dev` and `bloodbank-pkg.dev` looked free) can be added later without changing anything.
- Whether to add `topic:blood-lang` as a source, after sampling it for relevance (it changes only the discovery source list).
