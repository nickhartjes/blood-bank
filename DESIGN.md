---
name: Blood Bank
description: Unofficial community directory of Blood packages. Dark, all-monospace, rail and content, one blood-red highlighter.
colors:
  ground: "#0c0c0b"
  raised: "#151513"
  sunk: "#090908"
  ink: "#ebe8e1"
  ink-2: "#aaa69c"
  ink-3: "#85817a"
  rule: "#26251f"
  rule-strong: "#3a3830"
  accent: "#d7263d"
  accent-ink: "#ff6b66"
  on-accent: "#ffffff"
  accent-wash: "rgba(215, 38, 61, 0.16)"
  ground-light: "#f3f2ee"
  raised-light: "#fbfaf7"
  sunk-light: "#e9e7e1"
  ink-light: "#161512"
  ink-2-light: "#4e4b44"
  ink-3-light: "#6b675e"
  rule-light: "#dcd9d1"
  rule-strong-light: "#c4c0b5"
  accent-light: "#c8102e"
  accent-ink-light: "#a8102a"
  accent-wash-light: "rgba(200, 16, 46, 0.12)"
typography:
  display:
    fontFamily: "Martian Mono, ui-monospace, SF Mono, Menlo, Consolas, monospace"
    fontSize: "clamp(2rem, 4.2vw, 3.4rem)"
    fontWeight: 720
    lineHeight: 1.05
    letterSpacing: "-0.01em"
    fontVariation: "'wdth' 75"
  wordmark:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "1.6rem"
    fontWeight: 760
    lineHeight: 1
    letterSpacing: "-0.01em"
    fontVariation: "'wdth' 75"
  headline:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "1.05rem"
    fontWeight: 640
    lineHeight: 1.25
    letterSpacing: "0.06em"
    fontVariation: "'wdth' 75"
  title:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "0.95rem"
    fontWeight: 640
    lineHeight: 1.25
    letterSpacing: "0.06em"
    fontVariation: "'wdth' 75"
  body:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "14px"
    fontWeight: 380
    lineHeight: 1.7
    fontFeature: "'tnum'"
  body-small:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "0.86rem"
    fontWeight: 380
    lineHeight: 1.7
  label:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "0.72rem"
    fontWeight: 380
    letterSpacing: "0.05em"
rounded:
  none: "0px"
spacing:
  s1: "8px"
  s2: "16px"
  s3: "32px"
  s4: "56px"
  gutter: "clamp(16px, 4vw, 48px)"
  rail: "clamp(200px, 22vw, 260px)"
  page: "1200px"
components:
  search-field:
    backgroundColor: "{colors.sunk}"
    textColor: "{colors.ink}"
    rounded: "{rounded.none}"
    padding: "18px 20px"
  search-field-focus:
    backgroundColor: "{colors.raised}"
  copy-button:
    backgroundColor: "transparent"
    textColor: "{colors.accent-ink}"
    rounded: "{rounded.none}"
    padding: "0 22px"
  copy-button-hover:
    backgroundColor: "{colors.accent-wash}"
  copy-button-done:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.on-accent}"
  highlighter:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.on-accent}"
    rounded: "{rounded.none}"
    padding: "0.02em 0.28em"
  badge:
    textColor: "{colors.accent-ink}"
    typography: "{typography.label}"
    rounded: "{rounded.none}"
    padding: "0 0.5em"
  kind-tag:
    textColor: "{colors.ink-2}"
    typography: "{typography.label}"
    rounded: "{rounded.none}"
    padding: "0 0.45em"
  tag-chip:
    textColor: "{colors.ink-2}"
    rounded: "{rounded.none}"
    padding: "0.05em 0.6em"
  nav-link:
    textColor: "{colors.ink-2}"
  nav-link-active:
    textColor: "{colors.accent-ink}"
---

# Design System: Blood Bank

## Overview

**Creative North Star: "The Red Pencil Ledger"**

A working directory, not a storefront. Blood Bank is a sibling of blood-lang.org (user pin): the same dark, all-monospace, rail-and-content grammar, with its own identity so it can never be mistaken for an official Anomaly page. Operate mode, developers first: every page leads with the thing a developer came for (the search field on home, the install command on a package page). There is no hero, no marketing band, no cards around the search bar.

Depth comes from hairline rules and three ink steps on a warm near-black ground. A single blood-red highlighter is the only saturation and marks only what matters. Light mode is the same system on a pale stone ground, switched by `prefers-color-scheme`; every token has a light twin (`-light` keys), so never hardcode a hex in a rule.

Hard constraints from the build: Martian Mono is self-hosted (SIL OFL, `static/fonts/`), no third-party requests except the optional GoatCounter beacon (see PRODUCT.md); strict CSP means no inline `style=` attributes and no inline scripts, so every visual change goes in `static/style.css` and behaviour in `static/search.js` / `static/site.js`.

**Key Characteristics:**
- Rail and content: a narrow left rail (label + counts) beside a full-width work column, every band divided by a 1px rule.
- All monospace, one family, width axis for hierarchy (75% stretch for headings, 100% for prose).
- Dense ruled rows instead of cards; zero radius everywhere.
- One red, used as a highlighter, never as an error colour.
- Wordmark is plain text: "blood" in ink, "bank" in red text, no box.

## Colors

Warm near-black and bone ink, one blood red.

### Primary
- **Blood Red Fill** (`accent`): flat fill behind the highlighter (`mark`), the score, the copy button's done/active state, text selection, focus ring, caret, red hover underlines. Light mode uses `accent-light`. Always white ink (`on-accent`) on it.
- **Blood Red Ink** (`accent-ink`): red as text: "bank" in the wordmark, links, the active nav item, the first-party badge, the copy button label. Light: `accent-ink-light`.
- **Red Wash** (`accent-wash`): hover background of the copy button only.

### Neutral
- **Warm Near-Black** (`ground`): page background. **Raised** (`raised`): inline `code`, focused search field. **Sunk** (`sunk`): search field, install row, `pre` blocks.
- **Bone Ink** (`ink`): primary text, row titles, headings. **Ink 2** (`ink-2`): descriptions, nav, secondary values. **Ink 3** (`ink-3`): metadata, rail notes, fact labels, placeholders, footer. Dark `ink-3` is #85817a, lifted to keep metadata legible on the ground; do not darken it.
- **Rule** (`rule`): every hairline divider. **Rule Strong** (`rule-strong`): outlines of fields, tags, the install row, the unofficial mark.

### Named Rules
**The One Red Rule.** Red marks only: "bank" in the wordmark, search matches, the score, the first-party badge, the active nav item, and links (plus the interaction affordances: focus ring, selection, caret, copy button, red hover underline). Nothing else gets red, and no second accent is ever added.

**The Red Is Not An Error Rule.** Red never signals errors, warnings or failure. Error and empty states ("Nothing matches...", "Search could not load its index") use `ink-2` / `ink-3` text, never red.

**The White On Red Rule.** Text on a red fill is always `on-accent` (#ffffff), in both modes.

## Typography

**Display Font:** Martian Mono (fallback `ui-monospace, "SF Mono", Menlo, Consolas, monospace`)
**Body Font:** Martian Mono
**Label/Mono Font:** Martian Mono

**Character:** One variable monospace (weight 100-800, width 75-112.5%) does every job. Hierarchy comes from the width axis and weight, not from a second family. Tabular numerals globally.

### Hierarchy
- **Display** (720, `clamp(2rem, 4.2vw, 3.4rem)`, 1.05, 75% width): the package or repo name at the top of its page. One per page.
- **Wordmark** (760, 1.6rem, 75% width): "blood" + red "bank", top bar only.
- **Headline** (640, 1.05rem, uppercase, 0.06em, 75% width): rail labels of each band ("Find a package", "Categories").
- **Title** (640, 0.95rem, uppercase, 0.06em, 75% width): section heads in the package side column and body ("Dependencies", "Used by").
- **Body** (380, 14px, 1.7): prose and data. Descriptions cap at 68-78ch, README at 80ch. Search input is body at 1.15rem; install command at 1rem.
- **Body small** (0.86rem): metadata, rail notes, nav, footer (0.8rem).
- **Label** (0.72rem, uppercase, 0.05em): kind tags and badges. The copy button uses 0.78rem uppercase, 0.06em.

### Named Rules
**The Mono Pin Rule.** Everything is monospace. This knowingly overrides the craft-floor "mono as costume" rule because the user pinned blood-lang.org's family; do not "fix" it by introducing a sans or serif.

**The Width Not Family Rule.** For a stronger heading, use `font-stretch: 75%` plus weight 640-760. Never add a display face.

## Layout

- Page frame: content max `--page` (1200px) plus `--gutter` (`clamp(16px, 4vw, 48px)`) on each side; top bar, main and footer share it.
- **Band** (the rail grid): `grid-template-columns: var(--rail) minmax(0, 1fr)` with rail `clamp(200px, 22vw, 260px)`, column gap `clamp(28px, 4vw, 60px)`, padding `s4` top / `s3` bottom, 1px `rule` below (none on the last band). Every home section and the category/tag pages are bands.
- **Package page:** head (name, location, description, category, tags), then the full-width install row, then two columns: sticky side (`minmax(260px, 340px)`: score, facts table, hints, dependencies, used by, actions) and the README body.
- Spacing scale: `s1` 8, `s2` 16, `s3` 32, `s4` 56. Rows use 12-13px vertical padding.
- One breakpoint at 760px: bands and package columns collapse to one column, side stops being sticky, nav goes full width under the wordmark, the copy button drops below the install command.
- Motion: only 160ms `cubic-bezier(0.16, 1, 0.3, 1)` border/background transitions on the search field; all transitions off under `prefers-reduced-motion`.

## Elevation & Depth

Flat. No shadows anywhere. Depth is tonal: `sunk` for inputs and code, `raised` for focused fields and inline code, and 1px rules to separate everything else.

**The Hairline Rule.** Structure is drawn with 1px `rule` lines (2px only for the search field's bottom edge and hover underlines). Never add a `box-shadow`.

## Shapes

Square. Zero radius on every surface (the only radius in the build is a 1px softening on the focus outline). Borders are 1px; dashed borders mean "not a link" (unlinked tags).

## Components

### Highlighter (signature)
The `mark` element: flat `accent` fill, white ink, tight padding (`0.02em 0.28em`, `0 0.12em` inside listing rows), `box-decoration-break: clone`. Used for search matches (built from text nodes in `search.js`, never HTML) and the score (1.6rem, 700, 75% width).

### Listings rows
Dense ruled rows (`ul.listings`): 1px rule above the list and below each row. A row is a wrapping baseline-aligned line: bold ink name link, `ink-3` location/path, kind tag, optional first-party badge, optional package count (`ink-2`), then the description on its own line clamped to two lines. Hover adds a 2px red underline. Search results reuse the same row markup.

### Search field
Full-width, square, `sunk` background, 1px `rule-strong` border with a 2px bottom edge. Hover lifts the border to `ink-3`; focus drops the outline, turns the bottom edge red and the background `raised`. Placeholder in `ink-3`.

### Install row + copy button
One bordered strip on `sunk`: the command in `pre` (selectable as a whole, works without JS), and a copy button separated by a 1px rule. The button is hidden until `site.js` confirms clipboard support; label in red uppercase; hover gives the red wash, active/done fills red with white ink for 1.6s ("copied" or "select and copy"), then resets.

### Tags, kind tags, badges
- **Tag chip:** 1px `rule-strong` border, `ink-2`, 0.8rem; hover turns the border red and text `ink`. Unlinked tags are dashed and `ink-3`.
- **Kind tag:** label type, `ink-2`, `rule-strong` border.
- **Badge:** label type, red text with a red `currentColor` border. Red only for first-party. The `archived` badge adds `.muted` (`ink-2`), because red must not mark a degraded state.
- **Unofficial mark:** 0.75rem `ink-3` text in a `rule-strong` outline beside the wordmark. Required on every page.

### Navigation
Top bar: wordmark, unofficial mark, nav pushed right. Nav links are `ink-2`, 0.86rem, no underline; hover turns them `ink` with a 2px red underline; the current item (`aria-current`) is red text.

### Categories grid
Auto-fill grid (`minmax(min(100%, 230px), 1fr)`) of ruled cells: name left (500 weight, ink), count right in `ink-3`.

### Facts table
Two columns, label column 8.5em in `ink-3` regular weight, values in ink, 1px rule under each row.

## Do's and Don'ts

### Do:
- **Do** take every colour from the custom properties in `:root`; add a light-mode value for any new token.
- **Do** lead each page with the developer's task: search on home, install command on package pages.
- **Do** build new sections as bands (rail label + work column) and new lists as ruled listings rows.
- **Do** keep the wordmark as plain text: "blood" in ink and "bank" in `accent-ink`.
- **Do** keep "unofficial community directory" visible in the top bar of every page.
- **Do** put all styling in `static/style.css` and behaviour in the static JS files (CSP).

### Don't:
- **Don't** put the wordmark, or "bank", in a filled or outlined box: a red box read as the Fake Taxi logo.
- **Don't** use red for errors, warnings, archived/deprecated states or anything else beyond the One Red Rule list.
- **Don't** add a hero, cards around the search, shadows or rounded corners.
- **Don't** add a second typeface or load any font, script or style from a third party.
- **Don't** use inline `style=` attributes or inline `<script>`.
- **Don't** borrow Blood's or Anomaly's logos, the official amber, or anything that reads as official.
