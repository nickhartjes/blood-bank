# Proposal

## Why

Blood launched on 2026-12-22 and has no central registry. `blood pkg add` installs Blood's own packages by name, or anything else by Git URL (`github:owner/repo@<tag|sha>`, with `--path` for subfolders). Finding third-party packages means searching GitHub by hand, and the community has no gathering place.

Interest is already large: GitHub code search reports about 22,000 `package.blood` files, about 1,600 of them at a repo's root, within a week of launch. Blood Bank gives the community one place to find and share packages, and it's worth shipping while interest is high.

## What Changes

- New public repo `blood-bank`: an unofficial, community-run **directory**, never a registry. It hosts no code; every listing points at a Git repo.
- A scanner, written in Blood, discovers packages on GitHub, decides which to list (root packages, plus nested ones that are tagged, seeded, claimed or depended on), drops vendored copies and test fixtures, and keeps their facts fresh.
- Blood's own first-party packages are listed as their own group, so newcomers searching for `http` or `toml` find them.
- A static site generator, written in Blood, builds package pages (with the install command, capabilities, toolchain and README), browse and tag pages, an Atom feed of new packages, and offline search. It deploys to GitHub Pages.
- Authors claim listings by pull request, checked for ownership; anyone can add a missed repo; owners can opt out by issue. Moderation happens in the open through Git.
- Development is test-driven: each spec scenario becomes a Gherkin scenario run through `blood test` by blood-bdd, both in-process and against the built programs.

## Capabilities

### New Capabilities
- `package-discovery`: finding Blood packages on GitHub, deciding which are listed, and keeping out non-Blood files, vendored copies and fixtures
- `package-metadata`: each listing's manifest and repo facts, versions, dependents, score and deterministic storage
- `listing-claims`: claiming, editing, adding and opting out of listings, with safe automated checks
- `directory-site`: the published static site with package pages, install commands, browse, feed, search and the non-affiliation notice

### Modified Capabilities
<!-- none: greenfield project -->

## Impact

- New repo with a Blood workspace (`core`, `github`, `scan`, `build`, `check-claim`, plus feature-file generators), human-edited data on `main`, scanned data on a separate `index` branch, and GitHub Actions workflows.
- Depends on the Blood toolchain 0.0.25 (pinned), Blood packages `http`, `md`, `toml` and `html`, `std.json`, and blood-bdd v0.5.1 (pinned, experimental, single maintainer).
- Uses GitHub REST and GraphQL APIs. Scanning needs a fine-grained read-only token stored as a repo secret, because the default Actions token is repo-scoped and limited to about 1,000 requests an hour.
- Hosted on GitHub Pages under `/blood-bank/` until a custom domain is chosen.
- Requires a heads-up to the Blood maintainers before the build starts.
- Out of scope: generated API docs, hosting code, sign-in accounts, non-GitHub hosts.
