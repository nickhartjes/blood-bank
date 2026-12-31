# Spec Delta

## Purpose

Finds Blood packages on GitHub without anyone having to register them, lists the ones worth listing, and keeps out anything that is not a genuine, original Blood package.

## ADDED Requirements

### Requirement: Discover packages from multiple sources
The scanner SHALL collect candidates from GitHub code search for `package.blood` files, from repos with the `blood-package`, `blood-lang`, `blood-language`, `bloodlang` or `blood` topics, from the seed list, from repos named in claim files, and from Git dependencies declared in indexed packages, and SHALL merge them without duplicates.

#### Scenario: DISC-01 Same package found by two sources
- **WHEN** a repo is returned by code search and is also listed in the seed list
- **THEN** it appears exactly once among the candidates

#### Scenario: DISC-02 Package found through a dependency
- **WHEN** an indexed package declares `Dep { source: .Git { url: "https://github.com/a/b" } }` and `a/b` has not been seen
- **THEN** `a/b` becomes a candidate on the next scan

#### Scenario: DISC-03 Claimed fork is discovered
- **WHEN** a claim file names a fork, which code search never returns
- **THEN** the fork becomes a candidate

### Requirement: Listing identity
Each listing SHALL be identified by host, lower-cased owner and repo, and the folder containing its `package.blood`, and SHALL also record the repo's stable GitHub ID so a renamed or transferred repo keeps its listing and claim.

#### Scenario: DISC-04 Monorepo with nested packages
- **WHEN** a listed repo contains `package.blood` and `pkgs/aes/package.blood`, both eligible
- **THEN** two listings exist: `owner/repo` and `owner/repo/pkgs/aes`

#### Scenario: DISC-05 Case-insensitive identity
- **WHEN** code search returns `Alice/CSV_Plus` and a seed names `alice/csv_plus`
- **THEN** they are the same listing

#### Scenario: DISC-06 Renamed repo
- **WHEN** a listed repo with GitHub ID 42 is renamed from `alice/csv` to `alice/csv_plus`
- **THEN** the listing moves to `alice/csv_plus`, keeps its claim, and is not removed

### Requirement: Which packages are listed
A genuine package SHALL be listed if it is at its repo's root, or if it is nested and has a tag on its repo, a seed entry, a claim, a dependent, a repo with no root package, or a listing already. Nested packages under a test folder (`test`, `tests`, `fixtures`, `testdata`, `examples`), or inside a scratch folder such as `experiments`, `bench`, `demo`, `results` or `exercises` (the package's own folder may have one of these names), SHALL be listed only when claimed.

#### Scenario: DISC-07 Untagged nested package
- **WHEN** a repo with no tags has `engine/package.blood` that nothing depends on, and the repo is not seeded or claimed
- **THEN** `engine` is not listed

#### Scenario: DISC-08 Nested package someone depends on
- **WHEN** listed package X depends on `.Git { url: "https://github.com/a/b", path: "pkgs/aes" }`
- **THEN** `a/b/pkgs/aes` is listed

#### Scenario: DISC-09 Test fixture
- **WHEN** a repo contains `tests/fixtures/demo/package.blood`
- **THEN** it is not listed unless claimed

#### Scenario: DISC-20 Experiments folder
- **WHEN** a tagged repo contains `experiments/arena/package.blood` and `pkgs/bench/package.blood`
- **THEN** `experiments/arena` is not listed unless claimed, and `pkgs/bench` is listed

### Requirement: Accept only genuine Blood packages
A candidate SHALL be accepted only if its `package.blood` is at most 64 KB and parses as a Blood `Package { ... }` literal whose `name` follows Blood's package-name rule.

#### Scenario: DISC-10 Unrelated file with the same name
- **WHEN** a candidate's `package.blood` does not parse as a Blood `Package` literal
- **THEN** it is rejected and not listed

#### Scenario: DISC-11 Valid package
- **WHEN** a candidate's `package.blood` is `Package { name: "csv_plus" version: "0.1.0" }`
- **THEN** it is accepted with name `csv_plus`

#### Scenario: DISC-12 Oversized manifest
- **WHEN** a candidate's `package.blood` is larger than 64 KB
- **THEN** it is rejected

### Requirement: First-party packages
Blood's own packages in `anomalyco/blood` SHALL be listed in a separate first-party group, marked as first-party, with the `blood pkg add <name>` install form, and SHALL resolve dependencies that use a Blood-repo source.

#### Scenario: DISC-13 First-party package listed
- **WHEN** `anomalyco/blood` contains `pkg/http/package.blood` named `http`
- **THEN** a first-party listing `http` exists, and searching for "http" finds it

### Requirement: Vendored copies excluded
A package outside `anomalyco/blood` whose name and folder path match a first-party package SHALL NOT be listed unless claimed.

#### Scenario: DISC-14 Vendored first-party package
- **WHEN** a non-fork repo contains `pkg/md/package.blood` named `md`
- **THEN** it is not listed

### Requirement: Exclusions
Discovery SHALL exclude the Blood Bank repo itself, anything on the blocklist, and unclaimed forks. Archived repos SHALL be listed and marked archived.

#### Scenario: DISC-15 Blocklisted owner
- **WHEN** a candidate's owner is on the blocklist
- **THEN** none of that owner's packages are listed

#### Scenario: DISC-16 Unclaimed fork
- **WHEN** a candidate repo is a fork with no claim file
- **THEN** it is not listed

#### Scenario: DISC-17 Archived repo
- **WHEN** a candidate repo is archived
- **THEN** it is listed and marked archived

#### Scenario: DISC-26 Nested package that is already listed
- **WHEN** a refresh, which runs no code search, can't see the examples that depend on a listed nested package
- **THEN** the package stays listed while its `package.blood` exists

### Requirement: Topic search beyond the result cap
Repo search returns at most 1,000 repos per query, so a topic with more SHALL be searched again by creation date, splitting the date range in halves until each part fits. A single day that still doesn't fit SHALL be reported as possibly incomplete.

#### Scenario: DISC-23 Topic with more repos than one search returns
- **WHEN** `topic:blood-lang` reports 1,500 repos
- **THEN** the scan searches it again in date halves and keeps every repo from each half

### Requirement: Packages one folder down
For a repo found by topic, the scan SHALL also read which folders directly under its root hold a `package.blood`, and SHALL fetch those folders as candidates. For every repo with a nested candidate, the scan SHALL read the repo root to learn whether it holds a package.

#### Scenario: DISC-24 Package one folder down in a repo found by its topic
- **WHEN** `dana/tools` is found only by its topic, has no root package, and keeps a package in `net/`
- **THEN** `dana/tools/net` is listed

#### Scenario: DISC-25 Untagged package in a repo with no root package
- **WHEN** a nested, untagged package's repo has no `package.blood` at its root
- **THEN** it is listed, unless its folder is a test fixture or experiment

### Requirement: Complete discovery reporting
Each scan SHALL report how many candidate files it fetched, and SHALL warn whenever any query may have returned incomplete results.

#### Scenario: DISC-18 Incomplete query
- **WHEN** a search query returns the maximum number of results and can't be narrowed further
- **THEN** the scan summary lists that query as possibly incomplete

### Requirement: Resilience to API failure
A failing or rate-limited scan SHALL never remove or alter existing listings. On a rate limit the scan SHALL wait as long as GitHub's `Retry-After` says (a minute when absent) and retry, up to 3 times per request and at most 15 minutes per wait, before it fails. A request that fails before GitHub answers SHALL be sent again after a minute, up to 2 times.

#### Scenario: DISC-19 Rate limit mid-scan
- **WHEN** the GitHub API returns a rate-limit error partway through a scan and the retry budget is spent
- **THEN** the scan writes nothing and exits non-zero, naming the cause

### Requirement: Refetch only what changed
A scan SHALL first fetch each candidate repo's details without its folders. A listing whose repo's latest commit matches the index SHALL be rebuilt from the index (manifest facts, README, checked versions) plus the fresh repo details, without fetching its folder or README again. New folders, and every folder of a repo with a new commit, SHALL be fetched in full; a new newest version SHALL be checked again.

#### Scenario: DISC-21 Unchanged repo
- **WHEN** the index holds `alice/csv` at the commit GitHub reports as latest
- **THEN** the scan refreshes its stars, keeps its README from the index, and asks GitHub for nothing else about it

#### Scenario: DISC-22 Repo with a new commit
- **WHEN** the index holds `alice/csv` at an older commit
- **THEN** the scan fetches its folder and README again
