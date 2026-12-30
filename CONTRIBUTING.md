# Contributing to Blood Bank

Blood Bank lists public GitHub repos that contain a Blood package (a `package.blood`). Most
packages are found without anyone asking. This page covers the cases where you want to step in.

## Adding a package

The daily scan finds packages through GitHub code search, the repo topics `blood-lang`,
`blood-language`, `bloodlang`, `blood` and `blood-package`, and the Git dependencies of packages
already listed. For a repo found by topic it also looks one folder down for a `package.blood`. Code search misses some repos, especially new
ones, so if yours isn't listed after a day or two:

1. **Easiest:** add the topic `blood-lang` to your repo, and keep `package.blood` at the root or
   one folder down.
2. Or open a pull request that adds your repo to [`data/seeds.toml`](data/seeds.toml):

   ```toml
   [[seed]]
   repo = "owner/repo"
   path = "pkgs/thing"   # optional: the folder holding package.blood, if not the root
   ```

   The check confirms a Blood package is at that place.
3. Or [open an "Add a package" issue](https://github.com/nickhartjes/blood-bank/issues/new?template=add-package.yml).

What gets listed:

- A package at the root of a repo is always listed.
- A package in a sub-folder is listed if the repo has a version tag, or it's in the seed list, or
  it's claimed, or another listed package depends on it. This keeps test fixtures and examples
  out.
- Forks, copies of first-party packages and folders like `tests/` or `examples/` are skipped
  unless claimed.
- Private repos are never seen.

## Claiming a listing

A claim lets a repo's owner set what the listing shows. It's a TOML file at
`data/claims/<owner>/<repo>.toml` (lowercase), added by pull request. The quickest way is the
"Claim this listing" link on the package's page, which opens GitHub's editor with the file filled
in.

```toml
[[package]]
# path = "pkgs/thing"          # omit for the package at the repo's root
description = "Fast CSV parsing for Blood"
tags = ["csv", "parsing"]
category = "data"
homepage = "https://example.com/csv"
# hidden = true                # take this listing off the site
```

One `[[package]]` table per package in the repo. The rules, checked on the pull request:

- `description`: up to 200 characters, not empty.
- `tags`: up to 8, lowercase words joined by `-` (`http`, `data-formats`), 32 characters at most,
  no duplicates. They replace the repo's topics on the site.
- `category`: one of `ai`, `web`, `cli`, `data`, `databases`, `graphics`, `games`, `crypto`,
  `audio`, `systems`, `devtools`, `apps` or `other`. Without one, the site picks a category from
  the repo's topics, name and description, and may get it wrong. For a repo with several packages,
  the first package (by path) with a category sets it for the repo.
- `homepage`: an `http` or `https` URL, up to 300 characters.
- `path`: a folder in the repo with a `package.blood`.
- The pull request's author must own the repo: be the user who owns it, or a **public** member of
  the organization that does. (Make your membership public under the organization's People tab,
  or a maintainer will review the claim by hand.)
- The pull request may change only `data/claims/**` and `data/seeds.toml`.

A claimed listing gets 10 points of quality score. To change a claim later, use "Edit this
listing" on the package page.

## Opting out

To remove your repos from Blood Bank, [open an opt-out issue](https://github.com/nickhartjes/blood-bank/issues/new?template=opt-out.yml).
A maintainer adds the repo (or your whole account) to [`data/blocklist.toml`](data/blocklist.toml),
and it is gone after the next build. If you own the repo, you can also claim it with
`hidden = true`.

## Reporting a problem

Wrong information, a broken page or a listing that shouldn't be here:
[report it](https://github.com/nickhartjes/blood-bank/issues/new?template=report-listing.yml).
Each package page has a "Report this listing" link that fills in which listing you mean.

## Working on the code

See the README's Development section. Work goes test-first: every requirement in `openspec/`
has scenarios with IDs, each tagged on a Gherkin scenario under the program that owns it. Write or
change the scenario, watch `mise run test` fail, then change the code. `mise run ci` must pass.
