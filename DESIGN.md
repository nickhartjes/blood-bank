---
name: Blood Bank
description: Unofficial community directory of Blood packages. Warm paper by day, near-black by night, one crimson; display grotesk, readable sans, mono for data; soft cards and stat tiles.
colors:
  bg: "#0a0a0c"
  surface: "#121216"
  surface-2: "#1a1a20"
  ink: "#f2f0ee"
  ink-2: "#b9b5bf"
  muted: "#9c98a3"
  line: "rgba(255, 255, 255, 0.1)"
  line-strong: "rgba(255, 255, 255, 0.2)"
  crimson: "#ff4458"
  crimson-soft: "rgba(255, 68, 88, 0.13)"
  crimson-line: "rgba(255, 68, 88, 0.34)"
  on-crimson: "#120608"
  bg-light: "#faf8f6"
  surface-light: "#ffffff"
  surface-2-light: "#f3efec"
  ink-light: "#161518"
  ink-2-light: "#4a464e"
  muted-light: "#5c5860"
  line-light: "rgba(22, 21, 24, 0.11)"
  line-strong-light: "rgba(22, 21, 24, 0.22)"
  crimson-light: "#bf1a2d"
  crimson-soft-light: "rgba(191, 26, 45, 0.08)"
  crimson-line-light: "rgba(191, 26, 45, 0.32)"
  on-crimson-light: "#ffffff"
typography:
  display:
    fontFamily: "Space Grotesk, system-ui, sans-serif"
    fontSize: "clamp(2.4rem, 5.4vw, 4.1rem)"
    fontWeight: 700
    lineHeight: 1.02
    letterSpacing: "-0.04em"
  headline:
    fontFamily: "Space Grotesk, system-ui, sans-serif"
    fontSize: "clamp(1.6rem, 2.6vw, 2.1rem)"
    fontWeight: 700
    lineHeight: 1.12
    letterSpacing: "-0.025em"
  title:
    fontFamily: "Space Grotesk, system-ui, sans-serif"
    fontSize: "1.02rem"
    fontWeight: 600
    letterSpacing: "-0.015em"
  wordmark:
    fontFamily: "Space Grotesk, system-ui, sans-serif"
    fontSize: "1.2rem"
    fontWeight: 700
    letterSpacing: "-0.035em"
  body:
    fontFamily: "Instrument Sans, system-ui, sans-serif"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.6
    fontFeature: "'tnum'"
  lead:
    fontFamily: "Instrument Sans, system-ui, sans-serif"
    fontSize: "1.08rem"
    lineHeight: 1.6
  label:
    fontFamily: "Instrument Sans, system-ui, sans-serif"
    fontSize: "0.72rem"
    fontWeight: 600
    letterSpacing: "0.08em"
  data:
    fontFamily: "JetBrains Mono, ui-monospace, monospace"
    fontSize: "0.74rem"
    fontWeight: 400
rounded:
  sm: "8px"
  md: "12px"
  lg: "18px"
  chip: "6px"
  pill: "999px"
spacing:
  gutter: "clamp(16px, 4vw, 40px)"
  page: "1240px"
  section: "64px"
  card-pad: "18px"
components:
  stat-tile:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.md}"
    padding: "20px"
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: "18px"
  list-panel:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: "0 20px"
  search-field:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "16px 18px"
  copy-button:
    backgroundColor: "{colors.crimson-soft}"
    textColor: "{colors.crimson}"
    rounded: "{rounded.sm}"
  copy-button-hover:
    backgroundColor: "{colors.crimson}"
    textColor: "{colors.on-crimson}"
  chip:
    backgroundColor: "{colors.surface-2}"
    textColor: "{colors.ink-2}"
    typography: "{typography.data}"
    rounded: "{rounded.chip}"
  badge:
    backgroundColor: "{colors.crimson-soft}"
    textColor: "{colors.crimson}"
    rounded: "{rounded.chip}"
  star-pill:
    backgroundColor: "{colors.crimson-soft}"
    textColor: "{colors.crimson}"
    rounded: "{rounded.pill}"
  status-pill:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-2}"
    rounded: "{rounded.pill}"
---

# Design System: Blood Bank

## Overview

Blood Bank is a package directory first: finding and judging a package beats decoration. The
look (chosen 2026-12-30, after the awesome-blood community page) is warm and editorial rather
than terminal: a big grotesk headline, soft white or near-black surfaces, rounded cards and stat
tiles, and one crimson that marks what matters (stars, the score, the current choice, links).
It is its own site: the wordmark is text only, no drop or Blood/Anomaly logo, and "unofficial
community directory" sits next to it on every page.

Light and dark follow the system; the header switch stores a choice in `localStorage`
(`theme.js` applies it before paint, `site.js` draws the switch). Every color is a
`light-dark()` pair, so one token set serves both.

## Colors

### Primary
- **Crimson** (`#bf1a2d` light, `#ff4458` dark): links, stars, scores, bars, the pressed sort
  button, the hero's emphasis, focus rings, selection, caret, scrollbar thumb tint.
- **Crimson soft / line**: the wash and border of badges, star pills, the copy button and hints.

### Neutral
- **bg / surface / surface-2**: page, cards and panels, chips and inline code.
- **ink / ink-2 / muted**: headings and names, body copy, metadata.
- **line / line-strong**: hairlines inside panels, and borders of controls and pills.

### Named Rules
- One accent. No second hue; categories are told apart by bar length, not color.
- Never show a number in crimson unless it is a star count or a score.

## Typography

- **Space Grotesk** (display, headings, names, stat values, wordmark), **Instrument Sans**
  (reading text, labels), **JetBrains Mono** (code, install commands, locations, chips, dates and
  counts). All self-hosted latin subsets under the SIL OFL (`static/fonts/OFL.txt`).
- Mono is for data: paths, commands, counts and tags. Prose is never mono.

### Hierarchy
- Hero h1: display. Section h2: headline. List names and card titles: title. Stat values: display
  face at 1.8 to 2.3rem. Stat labels: uppercase label.

## Layout

- Page max 1240px plus gutters. Sticky, blurred header.
- Home: hero (copy, search, results) beside a 2×2 grid of stat tiles; categories as a bar chart
  panel in two columns; "Most starred" as a card grid; the other lists as two-column pairs of
  panels.
- Package page: name, location, description, tags; the install command; a sticky facts card
  beside the README.
- Under 980px everything stacks; under 480px the header keeps only the wordmark, the unofficial
  label and the theme switch (the footer carries the other links).

## Elevation & Depth

One soft shadow (`0 1px 2px` plus a long low blur) on panels, cards, tiles, the search field and
the install row. Cards lift 2px with a deeper shadow on hover. No hard offset shadows.

## Shapes

Rounded: 6px chips, 8px buttons, 12px fields and tiles, 18px panels and cards, pills for status,
stars, sort buttons and the header's "add a package".

## Components

- **Bars** (`svg.meter`): category sizes and card scores. Drawn as SVG because its `width`
  attribute passes the CSP, where an inline style would not.
- **Cards**: location and star pill, title (the whole card is the link), three-line description,
  chips (kind, category, package count), and a footer with the score bar and last update.
- **List rows**: name, mono location, chips, crimson star count, two-line description.
- **Install row**: `$` prompt in crimson, the command in mono, a soft crimson COPY button.
- **Search**: large rounded field with a `/` key hint (the shortcut focuses it; Escape clears).

## Do's and Don'ts

### Do:
- Say who runs the site: the unofficial label in the header, the status pill in the hero, the
  footer on every page.
- Keep every count real and from the index.

### Don't:
- Don't use Blood's or Anomaly's logo, a blood drop, or anything that reads as official.
- Don't add eyebrow labels over headings, gradient text, or decorative glass.
- Don't load fonts or scripts from other hosts (the CSP forbids it).
