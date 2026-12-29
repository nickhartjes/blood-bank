# Spec Delta

## Purpose

Keeps the facts shown for each listed package current, and stores them as deterministic data that the site is built from.

## ADDED Requirements

### Requirement: Collect manifest facts
For each listing the system SHALL record from `package.blood` its name, version, `toolchain`, `caps`, whether it declares `ffi`, its default `entry` if any, and its `deps` and `test_deps`, each with its source.

#### Scenario: META-01 Capabilities recorded
- **WHEN** `package.blood` declares `caps: [.Fs, .Net]` and `toolchain: "0.0.25"`
- **THEN** the listing records caps `Fs, Net` and toolchain `0.0.25`

#### Scenario: META-02 Dependency without a source
- **WHEN** a dep is `Dep { name: "regex" }` with no `source`
- **THEN** it is recorded as an unresolved name, not as an error

### Requirement: Collect repo facts
For each listing the system SHALL record the repo's description, topics, default branch, latest commit SHA and time, tags, detected SPDX license, stars and archived state, and the README nearest to the package's folder.

#### Scenario: META-03 Nested package README
- **WHEN** `owner/repo/pkgs/aes` has `pkgs/aes/README.md`
- **THEN** that README is used; without one, no README is shown and the page links to the folder

### Requirement: Version ordering
Versions SHALL be the repo's tags that parse as semantic versions, optionally with a `v` prefix, ordered newest first by semantic version. For a nested package, tags prefixed with its name and a hyphen (`aes-v0.1.0`) SHALL take precedence when present.

#### Scenario: META-04 Semver ordering
- **WHEN** a repo has tags `v0.10.0`, `v0.9.0` and `nightly`
- **THEN** the versions are `v0.10.0, v0.9.0`, and `nightly` is ignored

#### Scenario: META-05 Package-prefixed tags
- **WHEN** nested package `aes` lives in a repo with tags `aes-v0.2.0`, `core-v1.0.0` and `v3.0.0`
- **THEN** its versions are `aes-v0.2.0`

### Requirement: Compute dependents
The system SHALL compute, for each listing, the listings that depend on it through a Git source, a Blood-repo source, or a workspace path within the same repo.

#### Scenario: META-06 Two packages depend on one library
- **WHEN** listings X and Y each declare a Git dependency on listing L
- **THEN** L shows 2 dependents: X and Y

#### Scenario: META-07 Dependents of a first-party package
- **WHEN** listing X declares `Dep { name: "http", source: .Blood }`
- **THEN** first-party `http` counts X as a dependent

### Requirement: Quality score
Each listing SHALL get a score from 0 to 100: README present 25, license detected 25, at least one version 20, a commit within 180 days of the scan time 20, claimed 10.

#### Scenario: META-08 Complete package
- **WHEN** a listing meets all five signals
- **THEN** its score is 100

#### Scenario: META-09 Bare package
- **WHEN** a listing meets none of the signals
- **THEN** its score is 0

#### Scenario: META-10 Stale commit
- **WHEN** the scan time is 2027-07-01 and the latest commit was 2026-12-01
- **THEN** the recent-commit points are not awarded

### Requirement: Stored as deterministic data
Scanned data SHALL be written in a stable order, so that identical upstream state produces byte-identical output. It SHALL be stored apart from the human-edited data on the main branch.

#### Scenario: META-11 Nothing changed upstream
- **WHEN** two scans see identical upstream state
- **THEN** their outputs are byte-identical

### Requirement: Removal of vanished packages
A listing SHALL be removed only after its repo or `package.blood` is confirmed missing (HTTP 404) on two consecutive scans. A successful fetch resets the count.

#### Scenario: META-12 Repo deleted
- **WHEN** a repo returns 404 on two consecutive scans
- **THEN** its listings are removed

#### Scenario: META-13 Transient error
- **WHEN** a repo returns a 5xx error on one scan
- **THEN** its listing is kept unchanged and its miss count is unchanged
