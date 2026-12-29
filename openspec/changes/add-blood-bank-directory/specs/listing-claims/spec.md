# Spec Delta

## Purpose

Lets package authors take ownership of their listings, and lets anyone add packages the scan missed, through pull requests that are checked automatically and safely.

## ADDED Requirements

### Requirement: Claim file overrides
A claim file for a repo SHALL be able to set, per listing path, a description (at most 200 characters), tags (at most 8, lowercase kebab-case), a category from the site's list, an `http(s)` homepage URL, and a hidden flag. These SHALL take precedence over scanned values.

#### Scenario: CLAIM-01 Claimed description
- **WHEN** a claim sets `description = "Fast CSV parsing"` for `alice/csv_plus`
- **THEN** the package page shows "Fast CSV parsing" instead of the GitHub repo description

#### Scenario: CLAIM-02 Hidden by owner
- **WHEN** a claim sets `hidden = true` for a listing
- **THEN** that listing does not appear on the site

#### Scenario: CLAIM-16 Claimed category
- **WHEN** a claim sets `category = "games"` for `alice/csv_plus`
- **THEN** the site lists `alice/csv_plus` under Games

#### Scenario: CLAIM-17 Unknown category
- **WHEN** a claim sets `category = "toys"`
- **THEN** the claim is invalid, and the error lists the allowed categories

### Requirement: Pull requests touch data only
The claim check SHALL fail any pull request that changes files outside `data/claims/**` and `data/seeds.toml`, or that adds a symlink, a non-regular file, or a path containing `..`.

#### Scenario: CLAIM-03 Claim with a code change
- **WHEN** a pull request edits `data/claims/alice/csv_plus.toml` and also `core/score.blood`
- **THEN** the check fails, naming `core/score.blood`

#### Scenario: CLAIM-04 Symlinked claim
- **WHEN** a pull request adds `data/claims/alice/x.toml` as a symlink
- **THEN** the check fails

### Requirement: Ownership check
A pull request that adds, edits, renames or deletes a claim file SHALL pass the ownership check only if its author owns the repo (personal repos) or is a public member of the owning organisation. Otherwise, or if the check can't be completed, it SHALL be marked for maintainer review.

#### Scenario: CLAIM-05 Owner claims own repo
- **WHEN** user `alice` opens a pull request changing the claim for `alice/csv_plus`
- **THEN** the check passes

#### Scenario: CLAIM-06 Stranger edits a claim
- **WHEN** user `mallory` opens a pull request changing the claim for `alice/csv_plus`
- **THEN** the check fails, explaining that a maintainer must review

#### Scenario: CLAIM-07 Org member
- **WHEN** user `bob`, a public member of org `acme`, opens a pull request changing the claim for `acme/http_extra`
- **THEN** the check passes

#### Scenario: CLAIM-08 Stranger deletes a claim
- **WHEN** user `mallory` opens a pull request deleting `data/claims/alice/csv_plus.toml`
- **THEN** the check fails, explaining that a maintainer must review

#### Scenario: CLAIM-09 Ownership lookup unavailable
- **WHEN** the GitHub API is rate-limited during the ownership check
- **THEN** the check reports "needs maintainer review" rather than passing

### Requirement: Claim validation
The check SHALL reject claim files that are not valid TOML matching the claim schema, that name a repo or path with no genuine package, or whose values break the field rules. It SHALL report each error with its file and line.

#### Scenario: CLAIM-10 Bad tag
- **WHEN** a claim contains the tag `Web Stuff!`
- **THEN** the check fails, naming the tag, its line, and the rule it breaks

#### Scenario: CLAIM-11 Non-http homepage
- **WHEN** a claim sets `homepage = "javascript:alert(1)"`
- **THEN** the check fails

### Requirement: Adding a missing package
Anyone SHALL be able to add a repo to the seed list by pull request. The check SHALL accept it only if the repo contains at least one genuine `package.blood`.

#### Scenario: CLAIM-12 Seed a real package
- **WHEN** a pull request adds `carol/blood_yaml` to the seed list and that repo has a valid `package.blood`
- **THEN** the check passes, and the package is listed after the next scan

#### Scenario: CLAIM-13 Seed a non-package
- **WHEN** a pull request adds a repo with no valid `package.blood`
- **THEN** the check fails, saying no Blood package was found

### Requirement: Opt-out by issue
A repo owner SHALL be able to ask for removal through an issue form, without needing a pull request. A maintainer acts on it by adding the repo to the blocklist.

#### Scenario: CLAIM-14 Owner opts out
- **WHEN** a maintainer adds `alice/csv_plus` to the blocklist in response to an opt-out issue
- **THEN** after the next build the listing is gone

### Requirement: Claim checks never run pull request code
The claim check SHALL run the base branch's checker with read-only permissions and no secrets, reading only the pull request's data files.

#### Scenario: CLAIM-15 Malicious pull request from a fork
- **WHEN** a pull request from a fork modifies the workflow or scanner code
- **THEN** no code from the pull request runs, and the check fails per CLAIM-03
