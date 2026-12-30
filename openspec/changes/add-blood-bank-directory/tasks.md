# Tasks

Test-first throughout. For behaviour tasks, "scenario" means writing the Gherkin scenario tagged with its spec ID, regenerating, and watching it fail before writing the code. Unit and property tests are plain `blood test` blocks.

## 0. Before building

- [x] 0.1 Open a heads-up issue on `anomalyco/blood` describing Blood Bank (unofficial directory, scans public repos, opt-out by issue); note any response in design.md (posted as #11805; the build proceeds without waiting)
- [x] 0.2 Spike S1: a throwaway Blood program that fetches one GitHub REST and one GraphQL response with `http.Client.Host` and decodes it with `std.json` (unknown and null fields included); record findings in design.md
- [x] 0.3 Spike S2: a throwaway Actions run checking what `GITHUB_TOKEN` and a fine-grained read-only token can do with code search, GraphQL across repos, and public org membership; record findings in design.md
- [x] 0.4 Spike S3: a blood-bdd v0.5.1 hello-world (in-process + binary drivers) inside a workspace member, with the generator as its own package; record findings in design.md

## 1. Workspace and CI

- [x] 1.0 Add `mise.toml` pinning blood, clang, openspec, node and gh, with tasks gen, gen:check, bins, test, lint, spec:validate and ci
- [x] 1.1 Create `workspace.blood` (toolchain 0.0.25) with members `core`, `github`, `scan`, `build`, `check-claim` and the three `*.gen` generators, each with explicit `caps`; one trivial passing test per member
- [x] 1.2 Add `test.yml`: `jdx/mise-action`, mise and Blood caches, `mise run ci`
- [x] 1.3 Write a failing test: every scenario ID in `openspec/**/spec.md` has a matching `@ID-…` Gherkin scenario
- [x] 1.4 Implement the spec-ID coverage check (it lists the missing IDs; it starts failing and goes green as later tasks land)

## 2. Manifest parser (core)

- [x] 2.1 Unit tests: DISC-10, DISC-11, DISC-12, META-01, META-02; fields `src`, `test_deps`, `grants`, `test_caps`, `batches`; optional commas; `//` and `///` comments; Blood's package-name rule
- [x] 2.2 Implement the tolerant `Package { … }` parser
- [x] 2.3 Property tests: never traps on arbitrary bytes; printed manifest re-parses equal
- [x] 2.4 Fix whatever the properties find

## 3. Listing identity and eligibility (core, via scan features)

- [x] 3.1 Scenarios DISC-04, DISC-05 (in-process)
- [x] 3.2 Implement `ListingId` (lower-cased owner/repo, path, repo ID) and path slugs
- [x] 3.3 Scenarios DISC-01, DISC-02, DISC-03
- [x] 3.4 Implement candidate merging from all sources
- [x] 3.5 Scenarios DISC-07, DISC-08, DISC-09
- [x] 3.6 Implement the eligibility rule
- [x] 3.7 Scenarios DISC-13, DISC-14, DISC-15, DISC-16, DISC-17
- [x] 3.8 Implement first-party grouping, vendored-copy and exclusion rules

## 4. Facts, versions, dependents, score (core)

- [x] 4.1 Scenarios META-04, META-05
- [x] 4.2 Implement semver version ordering with package-prefixed tags
- [x] 4.3 Scenarios META-06, META-07
- [x] 4.4 Implement dependents across Git, Blood-repo and workspace-path sources
- [x] 4.5 Scenarios META-08, META-09, META-10 (with an explicit `now`)
- [x] 4.6 Implement the score; property test that it stays in 0..100
- [x] 4.7 Scenario META-03
- [x] 4.8 Implement nearest-README resolution

## 5. Index storage (core)

- [x] 5.1 Scenario META-11; property test encode → decode → encode is byte-stable
- [x] 5.2 Implement deterministic JSON for listings and `state.json`
- [x] 5.3 Scenarios META-12, META-13, DISC-06
- [x] 5.4 Implement two-strike removal keyed by repo ID

## 6. GitHub adapter (github)

- [x] 6.1 Unit tests: the `Recorded` layer replays fixtures by request key and fails clearly on a missing fixture
- [x] 6.2 Implement the `GitHub` service and the `Recorded` layer
- [x] 6.3 Unit tests: decode recorded code-search, repo-search, GraphQL batch, org-membership, rate-limit and 404 responses
- [x] 6.4 Implement response decoding
- [x] 6.5 Unit tests against `http.Client.Stub`: auth header, throttling, `Retry-After` handling, retry budget exhausted
- [x] 6.6 Implement the `Live` layer on `http.Client.Host` using `execute_with_retry`
- [x] 6.7 Add a `--record` mode; record and scrub the initial fixture set (needs `SCAN_TOKEN` locally)

## 7. Scan app (scan)

- [x] 7.1 Scenario DISC-18 (search splitting by size, then content qualifiers; incomplete-query report)
- [x] 7.2 Implement search planning
- [x] 7.3 Unit tests: GraphQL batch planning (≤25 repos and ≤60 folders, file expressions per path)
- [x] 7.4 Implement batch planning
- [x] 7.5 Binary-driver scenario: a full scan over fixtures produces the expected index tree
- [x] 7.6 Implement the scan pipeline wiring
- [x] 7.7 Scenario DISC-19 (binary driver: nothing written, non-zero exit naming the cause)
- [x] 7.8 Implement all-or-nothing writes and the scan summary (counts per rule)
- [x] 7.9 Add `scan.yml` (daily discovery, 6-hourly refresh, manual; `concurrency: scan`; commit to `index` on change; dispatch deploy; inactivity warning)

## 8. Claims (core + check-claim)

- [x] 8.1 Scenarios CLAIM-01, CLAIM-02
- [x] 8.2 Implement the claim TOML schema and override merge
- [x] 8.3 Scenarios CLAIM-10, CLAIM-11 (plus unknown repo/path, more than 8 tags, a description over 200 characters)
- [x] 8.4 Implement claim validation with file and line errors
- [x] 8.5 Scenarios CLAIM-03, CLAIM-04 (binary driver, fixture git repo)
- [x] 8.6 Implement the changed-files gate (`git diff --name-status --no-renames`, `git show`)
- [x] 8.7 Scenarios CLAIM-05, CLAIM-06, CLAIM-07, CLAIM-08, CLAIM-09
- [x] 8.8 Implement the ownership check (unauthenticated; any failure means maintainer review)
- [x] 8.9 Scenarios CLAIM-12, CLAIM-13
- [x] 8.10 Implement seed validation
- [ ] 8.11 Add `check-claim.yml` (read-only, no secrets, base-branch code); verify CLAIM-15 with a real pull request from a fork (workflow added; the fork test needs a second GitHub account)
- [x] 8.12 Add issue forms for opt-out (CLAIM-14), reporting a listing, and adding a package

## 9. Rendering (core)

- [x] 9.1 Scenarios SITE-03, SITE-04, SITE-05, SITE-06
- [x] 9.2 Implement the install command
- [x] 9.3 Scenarios SITE-07, SITE-08, SITE-09, SITE-10
- [x] 9.4 Implement README rendering: `md` defaults plus event-stream link rewriting, the license gate and the 128 KB cap
- [x] 9.5 Property test: rendered README output, tokenised with `html`, contains only allowed elements and attributes
- [x] 9.6 Scenarios SITE-01, SITE-02
- [x] 9.7 Implement the package page template
- [x] 9.8 Scenarios SITE-14, SITE-15, SITE-16
- [x] 9.9 Implement the shared layout (footer, CSP meta) and edit/claim links
- [x] 9.10 Scenario SITE-11 and home-page sections
- [x] 9.11 Implement home and tag pages
- [x] 9.12 Scenario SITE-12
- [x] 9.13 Implement the Atom feed (`first_seen`)
- [x] 9.14 Write the CSS (no framework; readable on mobile; light and dark)

## 10. Build app and search (build)

- [x] 10.1 Scenarios SITE-17, SITE-18 (binary driver)
- [x] 10.2 Implement the build app with `base_url` and the link checker
- [x] 10.3 Unit tests: the search index has the required fields, 300-character excerpts, deterministic output
- [x] 10.4 Implement `search-index.json`
- [x] 10.5 Write a Node test of `static/search.js` against a fixture index covering SITE-13
- [x] 10.6 Implement `static/search.js`

## 11. Deploy and launch

- [x] 11.1 Add `deploy.yml` (build → Pages on push to main and on dispatch). Pushes deploy only once the repo variable `PAGES_ENABLED` is "true", after Pages is set to "GitHub Actions" in Settings
- [x] 11.2 Create `SCAN_TOKEN` (fine-grained, read-only, public repos) and run the first scan by hand
- [x] 11.3 Review a sample of 20 listings for the wrong Blood, vendored copies or broken pages; fix the rules if needed (reviewed from the live smoke scan: no wrong-language or vendored copies; experiment/benchmark/demo folders were 43 of 135 community listings, now excluded unless claimed (DISC-20); nested packages now say their description is the repo's)
- [x] 11.4 Switch CI from `spec:coverage` to `spec:coverage:strict` and get it green
- [x] 11.5 Write README.md and CONTRIBUTING.md (claiming, seeding, opting out, reporting) and pull-request templates
- [ ] 11.6 Check #11805 for replies and act on them; announce, linking back to it
- [x] 11.7 Refetch only repos with a new commit (DISC-21, 22): details-only query first, rebuild unchanged listings from the index
- [x] 11.8 Search the topics authors use, past the 1,000 cap, and list packages one folder down (DISC-23, 24, 25)
