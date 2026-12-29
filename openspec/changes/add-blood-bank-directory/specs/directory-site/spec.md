# Spec Delta

## Purpose

The public Blood Bank website, where people browse and search Blood packages and copy the command to install one.

## ADDED Requirements

### Requirement: Package page
Each visible listing SHALL have a page showing its name, location (`owner/repo` and path), description, tags, versions, license, toolchain, capabilities, FFI use, last commit, stars, quality score with hints for missing signals, dependencies (linked when listed), dependents, and its README.

#### Scenario: SITE-01 Visit a package
- **WHEN** a visitor opens the page for `alice/csv_plus`
- **THEN** they see all of these fields, with any claim overrides applied

#### Scenario: SITE-02 Score hints
- **WHEN** a listing has no license
- **THEN** its page says that adding a license would raise its score

### Requirement: Install command
Each page SHALL show a copyable command: `blood pkg add <name>` for first-party packages; otherwise `blood pkg add github:owner/repo@<ref>`, plus `--path <folder>` for a nested package. `<ref>` is the newest version containing the package's folder, or the latest commit's full 40-character SHA.

#### Scenario: SITE-03 Tagged root package
- **WHEN** `alice/csv_plus` has newest version `v0.2.0` and its package is at the root
- **THEN** the command is `blood pkg add github:alice/csv_plus@v0.2.0`

#### Scenario: SITE-04 Nested untagged package
- **WHEN** `mizchi/blood_libs/pkgs/aes` has no versions and its latest commit SHA is `<40-hex>`
- **THEN** the command is `blood pkg add github:mizchi/blood_libs@<40-hex> --path pkgs/aes`

#### Scenario: SITE-05 Package added after the newest tag
- **WHEN** the newest tag `v1.0.0` predates the folder `pkgs/aes`
- **THEN** the command uses the latest commit's full SHA

#### Scenario: SITE-06 First-party package
- **WHEN** a visitor opens first-party `http`
- **THEN** the command is `blood pkg add http`

### Requirement: README display
A README SHALL be shown only for repos with a detected license; otherwise the page links to the README on GitHub. Rendered READMEs SHALL show raw HTML as text, never as markup, SHALL allow only `http`, `https`, `mailto` and relative link targets, and SHALL rewrite relative links and images to absolute GitHub URLs.

#### Scenario: SITE-07 Script in README
- **WHEN** a README contains `<script>alert(1)</script>`
- **THEN** the page contains no script element, and the text shows escaped

#### Scenario: SITE-08 Hostile markup and links
- **WHEN** a README contains `<svg onload=x>`, `<base href=//evil>`, `<meta http-equiv=refresh>`, `<form>`, or a link to `&#106;avascript:x`
- **THEN** none of them appears as an element or a live link in the page

#### Scenario: SITE-09 Relative image
- **WHEN** a README for `alice/csv_plus` at the root contains `![logo](docs/logo.png)`
- **THEN** the image source is `https://raw.githubusercontent.com/alice/csv_plus/<branch>/docs/logo.png`

#### Scenario: SITE-10 Unlicensed repo
- **WHEN** a listing's repo has no detected license
- **THEN** the page shows no README content, only a link to it on GitHub

### Requirement: Home and browse pages
The site SHALL have a home page (search, first-party packages, newly listed, recently updated, most starred, most depended on, how to get listed), a page per tag used by listings from at least two repos, and an Atom feed of newly listed repos. Lists SHALL be ordered by quality score unless stated otherwise.

#### Scenario: SITE-11 Browse a tag
- **WHEN** a visitor opens the `http` tag page
- **THEN** they see listings tagged `http`, ordered by quality score

#### Scenario: SITE-12 New packages feed
- **WHEN** a scan lists a repo's first package
- **THEN** the next build's Atom feed includes the repo

### Requirement: Repos in lists
Lists, tag pages, the feed and search SHALL show each community repo once, however many packages it has; a repo with one package is shown as that package. A repo with several SHALL have a page listing them all: its root package's page when it has one. Each of its packages SHALL link back to that page. First-party packages SHALL be listed one by one.

#### Scenario: SITE-21 Repo with several packages
- **WHEN** `mizchi/blood_libs` has the packages `pkgs/aes` and `pkgs/sha`, tagged `crypto` like `alice/crypto_box`
- **THEN** the `crypto` tag page and the feed show `mizchi/blood_libs` once, and the home page counts 3 packages in 2 repos

#### Scenario: SITE-22 Repo page
- **WHEN** a visitor opens the page for `mizchi/blood_libs`, which has no root package
- **THEN** it links to the pages of `pkgs/aes` and `pkgs/sha`, and each of those says it is one of 2 packages in `mizchi/blood_libs`

#### Scenario: SITE-23 Root package with others
- **WHEN** `alice/tools` has a root package and the package `pkgs/extra`
- **THEN** the root package's page lists `pkgs/extra`

#### Scenario: SITE-24 Search finds a package in a repo
- **WHEN** a visitor searches for `sha`, the name of a package in `mizchi/blood_libs`
- **THEN** `mizchi/blood_libs` appears among the results

#### Scenario: SITE-25 First-party packages one by one
- **WHEN** first-party `http` and `json` are listed
- **THEN** the home page links to each of their pages

### Requirement: Categories
Each list entry SHALL be in one category from a fixed list (AI & agents, Web & networking, CLI & terminal, Data & formats, Databases, Graphics & UI, Games, Crypto & security, Audio, Systems, Dev tools, Apps) or Other, chosen by keywords in its topics, name and description, a topic match counting three times a word match. The home page SHALL link to a page per category listing its entries by quality score.

#### Scenario: SITE-26 Category from a topic
- **WHEN** `bob/fetch` has the topic `http`
- **THEN** the Web & networking page lists it, and its page links to that category

#### Scenario: SITE-27 Topics outweigh the description
- **WHEN** `carol/jq` has the topic `json` and the description "A CLI for JSON"
- **THEN** it is in Data & formats, not CLI & terminal

#### Scenario: SITE-28 Nothing matches
- **WHEN** no keyword matches `dave/thing`
- **THEN** it is in Other

### Requirement: Apps and libraries
Every list entry and page SHALL say whether it is an app or a library: a package whose manifest names an `entry` is an app, any other is a library, and a repo with several packages is an app when any of them is.

#### Scenario: SITE-29 App
- **WHEN** `alice/tool` has `entry: "tool.main"` in its manifest
- **THEN** its list row and its page call it an app

#### Scenario: SITE-30 Library
- **WHEN** `bob/csv` has no `entry`
- **THEN** its list row and its page call it a library

#### Scenario: SITE-31 Repo with an app
- **WHEN** `carol/suite` has the library `pkgs/core` and the app `pkgs/cli`
- **THEN** its list row calls the repo an app, and each package page names its own kind

### Requirement: Ties in lists
When two entries in a list are equal on its order (score, first seen, or dependents), the one with more GitHub stars SHALL come first, then the lower key. Search does the same after match strength and score.

#### Scenario: SITE-32 Equal scores
- **WHEN** `bob/alpha` and `bob/zeta` are in the same category with the same score, and `bob/zeta` has more stars
- **THEN** the category page lists `bob/zeta` first

#### Scenario: SITE-33 Same first-seen day
- **WHEN** `bob/alpha` and `bob/zeta` were first seen on the same day and `bob/zeta` has more stars
- **THEN** the home page's newly listed list shows `bob/zeta` first

### Requirement: Choosing the order
Category and tag pages SHALL let a visitor reorder the list by score, stars, last commit or name, without loading anything more. Without JavaScript the list keeps its built order (score, then stars). The choice SHALL be kept in the URL as `?sort=score|stars|updated|name`, so a shared link opens in the same order.

#### Scenario: SITE-34 Order by stars
- **WHEN** a visitor on the `web` category page chooses stars
- **THEN** the entry with the most stars comes first, ties by score, then by key, and the URL ends in `?sort=stars`

#### Scenario: SITE-35 Rows carry their sort keys
- **WHEN** the site is built
- **THEN** each row on a category or tag page carries its score, stars, last commit time and name, and the page has the order switch, hidden until the script shows it

### Requirement: Stars in lists
Every list row and search result SHALL show the repo's GitHub stars ("1 star", "40 stars"), and nothing when it has none. First-party packages SHALL show no stars and sort as having none: their stars belong to the Blood repo, not to the package.

#### Scenario: SITE-36 Stars in a row
- **WHEN** `bob/zeta` has 40 stars and `bob/alpha` has none
- **THEN** the row for `bob/zeta` shows "40 stars" and the row for `bob/alpha` shows no stars

### Requirement: llms.txt
The site SHALL publish `llms.txt` at its root (llmstxt.org format) saying what Blood Bank is, that it is unofficial, how to install a package, and where the JSON files are, with a link to each category's JSON. Every page's footer SHALL link to it.

#### Scenario: SITE-37 llms.txt
- **WHEN** the site is built with a `web` category
- **THEN** `llms.txt` says Blood Bank is unofficial, shows `blood pkg add`, and links to `c/web/index.json` by absolute URL

### Requirement: Package JSON
Beside every package page the site SHALL publish `index.json` with what the page says except the README: the install command, kind, description, category, tags, versions, license, capabilities, last commit, stars, score, dependencies, dependents and absolute URLs. The page SHALL link to it with `<link rel="alternate" type="application/json">`.

#### Scenario: SITE-38 Package JSON
- **WHEN** `alice/csv_plus` has newest version `v0.2.0`
- **THEN** `p/alice/csv_plus/index.json` gives the install command `blood pkg add github:alice/csv_plus@v0.2.0` and the page links to that file

### Requirement: List JSON
Beside every category page and repo page the site SHALL publish `index.json` listing its entries in the page's order, each with its kind, description, stars, score and the absolute URL of its JSON. The page SHALL link to it the same way.

#### Scenario: SITE-39 Category JSON
- **WHEN** `bob/fetch` is in the `web` category
- **THEN** `c/web/index.json` lists `bob/fetch` with the absolute URL of its JSON

### Requirement: Category in lists
Every list row outside a category page, and every search result, SHALL link to the entry's category. Rows on a category page SHALL NOT repeat it.

#### Scenario: SITE-40 Category in a home list
- **WHEN** `bob/fetch` is in the `web` category
- **THEN** its row in the home page's lists links to the `web` category by name, and its row on the `web` page does not

### Requirement: Most starred
The home page SHALL list the community repos with the most GitHub stars, most first, leaving out repos with none and first-party packages.

#### Scenario: SITE-41 Most starred
- **WHEN** `bob/zeta` has 40 stars, `carol/mid` has 7 and `bob/alpha` has none
- **THEN** the home page's most starred list is `bob/zeta`, then `carol/mid`, without `bob/alpha`

### Requirement: Page view counts
When the build is given a GoatCounter code, every page SHALL load a self-hosted copy of GoatCounter's script that sends only the page path (never the query string, so search terms stay on the site), the CSP SHALL allow only that code's endpoint, and the footer SHALL say page views are counted and link to the GoatCounter stats. Without a code nothing SHALL be counted. A code that is not lowercase letters, digits and hyphens SHALL be refused.

#### Scenario: SITE-42 Counted with a GoatCounter code
- **WHEN** the site is built with GoatCounter code `bloodbank`
- **THEN** pages load the script with endpoint `https://bloodbank.goatcounter.com/count`, the CSP allows that host, and the footer says page views are counted and links to `https://bloodbank.goatcounter.com`

#### Scenario: SITE-43 Not counted without a code
- **WHEN** the site is built without a code
- **THEN** no page mentions GoatCounter

#### Scenario: SITE-44 A code that isn't a GoatCounter name
- **WHEN** the code is `x.evil.com 'unsafe-inline'`
- **THEN** the build fails and says what `--goatcounter` accepts

### Requirement: Tags
Tags that only say a package is Blood (`blood-package`, `blood`, `blood-lang`, `bloodlang`, `blood-language`) SHALL NOT be shown. First-party packages SHALL NOT show the Blood repo's topics as their tags. A tag without a page SHALL be shown unlinked.

#### Scenario: SITE-19 Tag used by one repo
- **WHEN** only the packages of `mizchi/blood_libs` are tagged `crypto`
- **THEN** there is no `crypto` tag page, and their pages show `crypto` unlinked

#### Scenario: SITE-20 Tags that only say Blood
- **WHEN** listings are tagged `blood-package` or `blood-lang`, and first-party `http` has the Blood repo's topic `compiler`
- **THEN** none of these tags appears on any page

### Requirement: Search
The site SHALL offer search across names, descriptions, tags and README text that works without a server, ranking results by match quality and then by quality score.

#### Scenario: SITE-13 Search by name
- **WHEN** a visitor searches for `csv`
- **THEN** `alice/csv_plus` appears among the results

### Requirement: Non-affiliation and contribution notice
Every page SHALL say that Blood Bank is a community project, not affiliated with Anomaly, and link to how to claim a listing, add a package, opt out, and report a problem.

#### Scenario: SITE-14 Footer on every page
- **WHEN** any page is rendered
- **THEN** its footer contains the non-affiliation statement and those links

### Requirement: Edit links
Each package page SHALL link to GitHub's file editor in the Blood Bank repo: creating a pre-filled claim file if none exists, or editing it if one does. It SHALL also link to a pre-filled issue for reporting the listing.

#### Scenario: SITE-15 Claim an unclaimed listing
- **WHEN** a visitor clicks "Claim this listing" on unclaimed `alice/csv_plus`
- **THEN** GitHub opens a new file `data/claims/alice/csv_plus.toml` pre-filled with a claim template

#### Scenario: SITE-16 Edit a claimed listing
- **WHEN** a visitor clicks "Edit this listing" on claimed `alice/csv_plus`
- **THEN** GitHub opens the existing claim file for editing

### Requirement: Valid static output
The build SHALL produce a static site that works under a configurable base path, and SHALL fail if any internal link or asset reference does not resolve.

#### Scenario: SITE-17 Served under a sub-path
- **WHEN** the site is built with base path `/blood-bank/`
- **THEN** every internal link and asset starts with `/blood-bank/` and resolves

#### Scenario: SITE-18 Broken internal link
- **WHEN** a generated page links to a page that was not generated
- **THEN** the build fails, naming the page and the link
