# Spec Delta

## Purpose

The public Blood Bank website, where people browse and search Blood packages and copy the command to install one.

## ADDED Requirements

### Requirement: Package page
Each visible listing SHALL have a page showing its name, location (`owner/repo` and path), kind, description, tags, versions, license, last commit, stars, quality score, dependencies (linked when indexed), dependents and rendered README.

#### Scenario: Visit a package
- **WHEN** a visitor opens the page for `alice/csv_plus`
- **THEN** they see all of these fields, with any claim overrides applied

### Requirement: Install command
Each package page SHALL show a copyable `blood pkg add` command pinned to the newest tag, or to the latest commit SHA if there are no tags, and SHALL include `--path` for packages that aren't at the repo root.

#### Scenario: Tagged root package
- **WHEN** `alice/csv_plus` has newest tag `v0.2.0` at the root
- **THEN** the command is `blood pkg add github:alice/csv_plus@v0.2.0`

#### Scenario: Nested untagged package
- **WHEN** `mizchi/blood_libs/pkgs/aes` has no tags and its latest commit is `<sha>`
- **THEN** the command is `blood pkg add github:mizchi/blood_libs@<sha> --path pkgs/aes`

### Requirement: Safe README rendering
The README SHALL be rendered from Markdown with raw HTML, scripts and event handlers removed, and relative links and images rewritten to absolute GitHub URLs for the listing's default branch.

#### Scenario: Script in README
- **WHEN** a README contains `<script>alert(1)</script>`
- **THEN** the rendered page contains no script element

#### Scenario: Relative image
- **WHEN** a README for `alice/csv_plus` contains `![logo](docs/logo.png)`
- **THEN** the image source points to `https://raw.githubusercontent.com/alice/csv_plus/<branch>/docs/logo.png`

### Requirement: Browse and home pages
The site SHALL have a home page (new packages, recently updated, most depended on, how to get listed) and browse pages by tag, showing libraries by default with a filter to include apps.

#### Scenario: Browse a tag
- **WHEN** a visitor opens the `http` tag page
- **THEN** they see libraries tagged `http`, ordered by quality score

### Requirement: Search
The site SHALL offer search across names, descriptions, tags and README text that works without a server, ranking results by match and then by quality score.

#### Scenario: Search by name
- **WHEN** a visitor searches for `csv`
- **THEN** `alice/csv_plus` appears among the results

### Requirement: Non-affiliation and contribution notice
Every page SHALL state that Blood Bank is a community project, not affiliated with Anomaly, and link to how to claim a listing, add a package, and report a problem.

#### Scenario: Footer on every page
- **WHEN** any page is rendered
- **THEN** its footer contains the non-affiliation statement and the contribution links

### Requirement: Edit links
Each package page SHALL link to a pre-filled pull request that creates or edits that repo's claim file, and to a pre-filled issue for reporting the listing.

#### Scenario: Claim link
- **WHEN** a visitor clicks "Claim / edit this listing" on `alice/csv_plus`
- **THEN** GitHub opens the editor for `data/claims/alice/csv_plus.toml` in the Blood Bank repo

### Requirement: Valid static output
The build SHALL produce a static site in which every internal link resolves, and SHALL fail if any does not.

#### Scenario: Broken internal link
- **WHEN** a generated page links to a package page that wasn't generated
- **THEN** the build fails, naming the page and the link
