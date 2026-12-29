# Proposal

## Why

Blood launched on 2026-12-22 and has no central registry: `blood pkg add` installs from Blood's own repo, from Git URLs (`github:owner/repo@tag`, with `--path` for subfolders), or from local paths. Discovering third-party packages means searching GitHub by hand, and the community has no gathering place yet. A quick code search found 390+ repos that hold `package.blood` files. Blood Bank gives the community one place to find and share packages, and it's worth shipping while interest is high.

## What Changes

- New public repo `blood-bank`: an unofficial, community-run **directory** (never a registry). It hosts no code; every listing points at a Git repo.
- A scanner, written in Blood, discovers packages on GitHub (code search for `package.blood`, repo topics, manual seeds, dependency edges) and keeps their metadata fresh.
- A static site generator, written in Blood, builds package pages from the README, versions, license and dependencies, plus browse and search pages. It deploys to GitHub Pages.
- Authors claim listings by pull request. An automated check verifies they own the repo before the claim is accepted.
- Moderation happens in the open, through a blocklist and hidden flags in Git.
- All code is developed test-first with `blood test`.

## Capabilities

### New Capabilities
- `package-discovery`: finding candidate Blood packages on GitHub and accepting only genuine Blood packages
- `package-metadata`: keeping each listed package's facts (versions, license, README, deps, dependents, freshness) current and stored in the repo
- `listing-claims`: letting authors claim and edit their listings, and anyone add missing repos, by pull request with an ownership check
- `directory-site`: the published static site with package pages, browse, search and the non-affiliation notice

### Modified Capabilities
<!-- none: greenfield project -->

## Impact

- New repo with Blood code (`scanner/`, `site/`, `claims/` checker), data (`data/`), and GitHub Actions workflows.
- Depends on the Blood toolchain (pinned) and Blood packages `http`, `http.tls`, `md`, `yaml`, `html`, `regex`.
- Uses the GitHub REST and GraphQL APIs under rate limits (code search is about 10 req/min and capped at 1,000 results per query), with a repo-scoped token in Actions.
- Hosted on GitHub Pages; optional custom domain later.
- Out of scope: generated API docs, hosting code, sign-in accounts, non-GitHub hosts.
