# Spec Delta

## Purpose

Finds Blood packages on GitHub without anyone having to register them, and keeps out anything that is not a genuine Blood package.

## ADDED Requirements

### Requirement: Discover packages from multiple sources
The scanner SHALL collect candidate packages from GitHub code search for `package.blood` files, from repos with the `blood-package` topic, from the manual seed list, and from Git dependencies declared in already-indexed packages, and SHALL merge them without duplicates.

#### Scenario: Same package found by two sources
- **WHEN** a repo is returned by code search and is also listed in the seed list
- **THEN** it appears exactly once among the candidates

#### Scenario: Package found through a dependency
- **WHEN** an indexed package declares `Dep { source: .Git { url: "https://github.com/a/b" } }` and `a/b` has not been seen
- **THEN** `a/b` becomes a candidate on the next scan

### Requirement: Listing identity is repo plus path
Each package SHALL be identified by its host, owner, repo and the folder containing its `package.blood`, so one repo can yield several listings and no short name can be squatted.

#### Scenario: Monorepo with nested packages
- **WHEN** a repo contains `package.blood`, `engine/package.blood` and `pkgs/aes/package.blood`
- **THEN** three listings exist, identified as `owner/repo`, `owner/repo/engine` and `owner/repo/pkgs/aes`

### Requirement: Search beyond the per-query result cap
Discovery SHALL split code searches so that no single query exceeds the search API's result cap, and SHALL report when any partition still hits the cap.

#### Scenario: Partition hits the cap
- **WHEN** a partitioned query returns the maximum result count
- **THEN** the scan splits that partition further, or logs a warning naming the partition if it can't

### Requirement: Accept only genuine Blood packages
A candidate SHALL be accepted only if its `package.blood` parses as a Blood `Package { ... }` literal with a valid `name`.

#### Scenario: Unrelated file with the same name
- **WHEN** a candidate's `package.blood` doesn't parse as a Blood `Package` literal
- **THEN** it is rejected and is not listed

#### Scenario: Valid package
- **WHEN** a candidate's `package.blood` is `Package { name: "csv_plus" version: "0.1.0" }`
- **THEN** it is accepted with name `csv_plus`

### Requirement: Exclusions
Discovery SHALL exclude the `anomalyco/blood` repo itself, anything matching the blocklist, and forks that have not been claimed. It SHALL flag archived repos rather than drop them.

#### Scenario: Blocklisted owner
- **WHEN** a candidate's owner is on the blocklist
- **THEN** none of that owner's packages are listed

#### Scenario: Unclaimed fork
- **WHEN** a candidate repo is a fork and has no claim file
- **THEN** it is not listed

#### Scenario: Archived repo
- **WHEN** a candidate repo is archived
- **THEN** it is listed and marked archived

### Requirement: Resilience to API failure
A failing or rate-limited discovery run SHALL never remove existing listings.

#### Scenario: Rate limit mid-scan
- **WHEN** the GitHub API returns a rate-limit error partway through a scan
- **THEN** the scan stops, keeps all existing listings unchanged, and exits with a non-zero status naming the cause
