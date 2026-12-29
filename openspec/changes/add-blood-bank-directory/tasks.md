# Tasks

Every implementation task is preceded by a task that writes failing `blood test` tests for it. Test names match spec scenario names.

## 1. Workspace and toolchain

- [ ] 1.1 Pin the Blood toolchain (0.0.25) in the repo and document `blood test` / `blood lint` in README.md
- [ ] 1.2 Create `workspace.blood` with members `core` (lib, `caps: []`), `github` (lib), `scan`, `build`, `check-claim` (apps); a trivial passing test in each
- [ ] 1.3 Add `test.yml` workflow: install the pinned toolchain, run `blood test` and `blood lint` on PRs and on main

## 2. package.blood parser (core)

- [ ] 2.1 Write failing tests: "Valid package", "Unrelated file with the same name", "App package" (an `entry` field means app), deps with `.Blood`, `.Path`, `.Git { url, tag|branch|rev, path }` sources
- [ ] 2.2 Implement a tolerant parser for the `Package { ... }` literal → `PackageManifest`
- [ ] 2.3 Write property tests: the parser never panics on arbitrary bytes; a printed manifest re-parses to the same value
- [ ] 2.4 Make the property tests pass (fix whatever they find)

## 3. Listing model, identity and merge (core)

- [ ] 3.1 Write failing tests: "Monorepo with nested packages", "Same package found by two sources", path-slug round trip
- [ ] 3.2 Implement `ListingId` (host, owner, repo, path), slugging, and merge/de-dup of candidates
- [ ] 3.3 Write failing tests: "Blocklisted owner", "Unclaimed fork", "Archived repo", `anomalyco/blood` excluded
- [ ] 3.4 Implement exclusion rules
- [ ] 3.5 Write failing tests: "Package found through a dependency", "Two packages depend on one library"
- [ ] 3.6 Implement dependency-edge candidates and dependents computation

## 4. Metadata, scoring and storage (core)

- [ ] 4.1 Write failing tests: "Library with tags" (newest-first version order), "Complete package", "Bare package" (with `Clock.Fixed`)
- [ ] 4.2 Implement version ordering and the quality score
- [ ] 4.3 Write failing tests: "Nothing changed upstream" (byte-identical JSON), property test encode→decode→encode is stable
- [ ] 4.4 Implement deterministic JSON encoding for listings and `state.json`
- [ ] 4.5 Write failing tests: "Repo deleted" (two consecutive 404s), "Transient error" (5xx keeps listing)
- [ ] 4.6 Implement the two-strike removal state machine

## 5. GitHub adapter (github)

- [ ] 5.1 Define the `GitHub` interface; write failing tests for the fixture implementation that replays recorded JSON
- [ ] 5.2 Implement the fixture client
- [ ] 5.3 Write failing tests for parsing recorded code-search, repo-search, GraphQL repo-facts and org-membership responses (including rate-limit and 404 bodies)
- [ ] 5.4 Implement response decoding with `std.json`
- [ ] 5.5 Implement the live client on `http` + `http.tls` (token from env, `Retry-After`, throttle ~9 req/min) with a `--record` mode to capture fixtures; record and scrub an initial fixture set

## 6. Discovery and scan app (scan)

- [ ] 6.1 Write failing tests: "Partition hits the cap" (bisection of `size:` ranges against fixtures; warning when minimum width is reached)
- [ ] 6.2 Implement partitioned code search planning
- [ ] 6.3 Write failing end-to-end test with fixture GitHub + MemFs: a scan produces the expected `data/packages/**` tree
- [ ] 6.4 Implement the scan pipeline (sources → parse → merge → exclude → facts → dependents → score → write)
- [ ] 6.5 Write failing test: "Rate limit mid-scan" (nothing written, non-zero exit naming the cause)
- [ ] 6.6 Implement all-or-nothing writes
- [ ] 6.7 Add `scan.yml` (daily full scan, 6-hourly refresh, manual dispatch; commit only on diff; dispatch deploy)

## 7. Claims and seeds (core + check-claim)

- [ ] 7.1 Write failing tests: "Claimed description", "Hidden by owner" (claim overrides applied to listings)
- [ ] 7.2 Implement the claim TOML schema and override merge
- [ ] 7.3 Write failing tests: "Bad tag", unknown repo, bad URL, more than 8 tags, each error reports its line
- [ ] 7.4 Implement claim validation
- [ ] 7.5 Write failing tests with fixture GitHub: "Owner claims own repo", "Stranger edits a claim", "Org member", "Seed a real package", "Seed a non-package"
- [ ] 7.6 Implement the `check-claim` app (changed files in → verdict and step summary out)
- [ ] 7.7 Add `check-claim.yml` (on `pull_request`, read-only, no secrets, base-branch code, PR data only); verify "Malicious PR" by opening a test PR from a fork

## 8. Site rendering (core + build)

- [ ] 8.1 Write failing tests: "Tagged root package", "Nested untagged package" (install command)
- [ ] 8.2 Implement the install command builder
- [ ] 8.3 Write failing tests: "Script in README", "Relative image", relative links, `javascript:` URLs stripped; property test sanitised output never contains `<script` or `on*=`
- [ ] 8.4 Implement Markdown → HTML via `md`, plus the sanitiser and link rewriting
- [ ] 8.5 Write failing tests: "Visit a package" (all fields rendered), "Footer on every page", "Claim link"
- [ ] 8.6 Implement page templates: package, home, tag browse, about/contribute, with CSP meta and footer
- [ ] 8.7 Write failing tests: "Browse a tag" (libraries by default, ordered by score), home sections
- [ ] 8.8 Implement home and browse page data selection
- [ ] 8.9 Write failing test: "Broken internal link"
- [ ] 8.10 Implement the build app with an internal link checker over `dist/`

## 9. Search

- [ ] 9.1 Write failing tests: search index contains name, location, description, tags, capped README excerpt and score; deterministic output
- [ ] 9.2 Implement `search-index.json` generation
- [ ] 9.3 Write `site/static/search.js` (client-side matching and ranking by match then score) with a small fixture check for "Search by name"

## 10. Deploy and launch

- [ ] 10.1 Add `deploy.yml` (build → GitHub Pages on push to main and on dispatch)
- [ ] 10.2 Run the first live scan manually; review the resulting data PR by sampling 20 listings for wrong-Blood or broken entries
- [ ] 10.3 Write CONTRIBUTING.md (claiming, seeding, reporting) and issue/PR templates
- [ ] 10.4 Open a heads-up issue on `anomalyco/blood` describing Blood Bank before announcing it
