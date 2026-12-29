# Blood Bank: notes for agents

This is a Blood workspace (`workspace.blood`). Every tool and command goes through mise:

- `mise install`: the pinned Blood toolchain, clang, openspec, node and gh
- `mise run ci`: everything CI runs (`gen:check`, `test`, `test:js`, `spec:validate`, `spec:coverage:strict`, then `lint`)
- `mise run site -- --index DIR --data data --out DIR --site-url URL`: build the site
- `mise run test`: generate blood-bdd scenarios, build the app binaries, run `blood test` (both drivers)

Run `blood guide` for syntax, `blood guide std` for stdlib signatures, and `blood guide list` for topics (via `mise exec -- blood …`).

Planning lives in `openspec/`. Work goes test-first: every spec scenario has an ID (`DISC-01`, …) that tags a Gherkin scenario (`@ID-DISC-01`) under the app that owns it. Write the scenario, run `mise run test` and watch it fail, then implement.
