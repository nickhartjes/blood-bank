# Spec Delta

## Purpose

Keeps the facts shown for each listed package current, and stores them in the repo as reviewable data.

## ADDED Requirements

### Requirement: Collect package facts
For each listing the system SHALL record its name, version, kind (library or app) and dependencies from `package.blood`, plus the repo's description, topics, default branch, latest commit time, tags, detected license, stars, archived state and README.

#### Scenario: Library with tags
- **WHEN** a repo has tags `v0.1.0` and `v0.2.0`, and its `package.blood` has no `entry`
- **THEN** the listing records versions `v0.2.0, v0.1.0` (newest first) and kind `library`

#### Scenario: App package
- **WHEN** `package.blood` declares an `entry`
- **THEN** the listing records kind `app`

### Requirement: Compute dependents
The system SHALL compute, for each listing, the set of indexed listings that depend on it through a Git source or a Blood-repo source.

#### Scenario: Two packages depend on one library
- **WHEN** listings X and Y each declare a Git dependency on library L
- **THEN** L shows 2 dependents: X and Y

### Requirement: Quality score
Each listing SHALL get a quality score from public signals: README present, license detected, at least one tag, a commit within 180 days, and a claim on file.

#### Scenario: Complete package
- **WHEN** a listing meets all five signals
- **THEN** its score is the maximum

#### Scenario: Bare package
- **WHEN** a listing has no README, no license, no tags, no recent commit and no claim
- **THEN** its score is zero

### Requirement: Stored as deterministic data
Listing data SHALL be stored as one file per listing in the repo, written in a stable order so that an unchanged package produces an unchanged file.

#### Scenario: Nothing changed upstream
- **WHEN** a refresh runs and no repo has changed
- **THEN** no data file changes and no commit is made

### Requirement: Removal of vanished packages
A listing SHALL be removed only after its repo or `package.blood` has been confirmed missing (HTTP 404) on two consecutive refreshes.

#### Scenario: Repo deleted
- **WHEN** a repo returns 404 on two consecutive refreshes
- **THEN** its listings are removed

#### Scenario: Transient error
- **WHEN** a repo returns a 5xx error on one refresh
- **THEN** its listing is kept unchanged
