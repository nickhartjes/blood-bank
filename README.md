# Blood Bank

A community directory of packages for [Blood](https://github.com/anomalyco/blood).

Blood Bank is unofficial. It is not affiliated with Anomaly or the Blood project, and it is a
directory, not a registry: it hosts no code. Every listing points at a public GitHub repo, and the
install command on each page is plain `blood pkg add`.

## How it works

- **Scan.** A GitHub Actions job finds repos with a `package.blood` (code search, the
  `blood-lang` and related topics, the seed list and Git dependencies of listed packages), reads each
  manifest, README and tags through the GitHub API, and writes one JSON file per listing to the
  `index` branch. Discovery runs daily; listings are refreshed every six hours.
- **Claims.** Owners can set a listing's description, tags and homepage, or hide it, with a small
  TOML file under `data/claims/`. A check confirms the pull request's author owns the repo.
- **Site.** A static site on GitHub Pages is built from `index` and `data/`: a page per package,
  a page per tag, an Atom feed of new packages, and search that runs in the browser.

The quality score (0–100) counts a README (25), a license (25), a version tag (20), a commit in
the last 180 days (20) and a claim (10). It ranks lists; it is not a review of the code.

## Get listed, change a listing, opt out

See [CONTRIBUTING.md](CONTRIBUTING.md):
[adding a package](CONTRIBUTING.md#adding-a-package),
[claiming a listing](CONTRIBUTING.md#claiming-a-listing),
[opting out](CONTRIBUTING.md#opting-out).

## For AI agents and scripts

Everything on the site is also static JSON, rebuilt with it. Start at
[`llms.txt`](https://nickhartjes.github.io/blood-bank/llms.txt), which links the rest:

- `p/<owner>/<repo>/[<path>/]index.json`: one package, with its `install` command.
- `c/<category>/index.json`: a category's entries, best score first.
- `search-index.json`: every entry in one file, to filter locally.

There is no API server and no MCP server; an agent that can fetch a URL can use these.

## Page view counts

The live site counts page views with [GoatCounter](https://www.goatcounter.com): no cookies,
and only the page's path is sent (never search terms or other query strings). The script is a
self-hosted copy in `static/vendor/goatcounter.js` with that change. Counting is on only when
the repository variable `GOATCOUNTER_CODE` is set; builds without it, forks included, count
nothing.

## Development

Everything runs through [mise](https://mise.jdx.dev): `mise install`, then

| Task | What it does |
| --- | --- |
| `mise run ci` | everything CI runs: generated-test check, tests, JS tests, spec checks, lint |
| `mise run test` | generate the blood-bdd scenarios, build the binaries, run every test |
| `mise run scan -- --index DIR --data data` | scan GitHub (`GITHUB_TOKEN`; `SCAN_TOKEN` and `--discover` for code search) |
| `mise run site -- --index DIR --data data --out DIR --site-url URL` | build the site |

The code is Blood: `core` (manifests, rules, claims, rendering), `github` (API client and search
planning), `scan`, `build` and `check_claim` (the programs). Planning lives in `openspec/`; every
spec scenario has a Gherkin scenario (blood-bdd) tagged with its ID.
