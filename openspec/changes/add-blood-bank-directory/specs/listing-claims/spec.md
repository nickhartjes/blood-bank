# Spec Delta

## Purpose

Lets package authors take ownership of their listings, and lets anyone add packages the scan missed, through pull requests that are checked automatically.

## ADDED Requirements

### Requirement: Claim file overrides
A claim file for a repo SHALL be able to set, per listing, a description, tags (at most 8, lowercase kebab-case), a homepage URL, and a hidden flag, and these SHALL take precedence over scanned values.

#### Scenario: Claimed description
- **WHEN** a claim sets `description: "Fast CSV parsing"` for `owner/repo`
- **THEN** the package page shows "Fast CSV parsing" instead of the GitHub repo description

#### Scenario: Hidden by owner
- **WHEN** a claim sets `hidden: true` for a listing
- **THEN** that listing doesn't appear on the site

### Requirement: Ownership check
A pull request that changes a claim file SHALL pass the automated check only if its author is the repo's owner (personal repos) or a public member of the owning organisation. Otherwise it SHALL be marked as needing review by a maintainer.

#### Scenario: Owner claims own repo
- **WHEN** user `alice` opens a PR changing the claim for `alice/csv_plus`
- **THEN** the check passes

#### Scenario: Stranger edits a claim
- **WHEN** user `mallory` opens a PR changing the claim for `alice/csv_plus`
- **THEN** the check fails with a message explaining that a maintainer must review

#### Scenario: Org member
- **WHEN** user `bob`, a public member of org `acme`, opens a PR changing the claim for `acme/http_extra`
- **THEN** the check passes

### Requirement: Claim validation
The check SHALL reject claim files that don't match the schema, reference a repo that isn't listed or seeded, or contain tags or URLs that fail validation, and SHALL report each error with its line.

#### Scenario: Bad tag
- **WHEN** a claim contains the tag `Web Stuff!`
- **THEN** the check fails, naming the tag and the rule it breaks

### Requirement: Adding a missing package
Anyone SHALL be able to add a repo to the seed list by pull request. The check SHALL accept the addition only if the repo contains at least one genuine `package.blood`.

#### Scenario: Seed a real package
- **WHEN** a PR adds `carol/blood_yaml` to the seed list and that repo contains a valid `package.blood`
- **THEN** the check passes, and the package is listed after the next scan

#### Scenario: Seed a non-package
- **WHEN** a PR adds a repo with no valid `package.blood`
- **THEN** the check fails, saying no Blood package was found

### Requirement: Claim checks are safe for forks
The claim check SHALL run without write permissions or secrets on code from a pull request, and SHALL never execute code from the pull request.

#### Scenario: Malicious PR
- **WHEN** a PR from a fork modifies the workflow or the scanner code along with a claim
- **THEN** the check runs the base branch's checker against the PR's data files only
