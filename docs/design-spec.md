# Design spec: Signal

Locked on 2026-10-08 after comparing two directions in an interactive lab
([docs/design/signal-lab.html](design/signal-lab.html); open it in a browser, the lab loads its
preview fonts from Google Fonts, the real site will not). Roadmap step 1.2 builds from this file.

**Direction:** dark, cinematic, precise. Big tight headline, one accent per theme, hairline
structure, the site's real build facts along the top, terminal-style code blocks.
Inspired by 2advanced.com and wodniack.dev for mood, built with danluu.com-level weight.

## Colour tokens

Each theme has its own accent (a normal design-system pattern: one semantic token, two values).

| Token | Light | Dark | Used for |
|---|---|---|---|
| `--bg` | `#f5f6f8` | `#0d1014` | page |
| `--surface` | `#ffffff` | `#141820` | inline code |
| `--ink` | `#121418` | `#e7eaef` | text, headline |
| `--muted` | `#454c58` | `#8d95a3` | secondary text, labels, dates |
| `--line` | `#d2d6dc` | `#232a34` | hairlines |
| `--accent` | `#6a3fd6` violet | `#ffe14d` yellow | eyebrow labels, link underline, mark slash |
| `--ok` | `#1f7a4d` | `#5fd39a` | "nominal" status dot, "live" |
| `--term-bg` | `#11141a` | `#07090c` | code blocks (dark in both themes) |
| `--term-ink` / `--term-dim` | `#d9dee6` / `#7d8696` | `#d9dee6` / `#7d8696` | code text / code chrome |
| syntax | keyword `#8fb8ff`, string `#a8d8a0`, prompt = dark accent | same | code |

**Contrast (WCAG AA needs 4.5:1 for text), measured with the WCAG formula:**

| Pair | Light | Dark |
|---|---|---|
| ink on bg | 17.1:1 | 15.8:1 |
| muted on bg | 8.0:1 | 6.3:1 |
| accent on bg | 5.9:1 | 14.6:1 |
| ok on bg | 4.9:1 | 10.2:1 |
| term-ink on term-bg | 13.6:1 | 14.8:1 |
| term-dim on term-bg | 5.0:1 | 5.4:1 (the lab's `#6f7888` was 4.5:1, raised) |

Lesson from the lab: dark gold `#806500` passed contrast (5.1:1) in light mode but looked muddy.
Yellow is a dark-background colour; light mode gets its own accent instead.

## Typography

| Role | Face | Weights | Where |
|---|---|---|---|
| Headline + body | **Geist** (variable) | 400–800 | everything readable |
| Labels | **Geist Mono** (variable) | 400–800 | build strip, eyebrow, section labels, menu, dates, `VH/dev` mark |
| Code | **JetBrains Mono** | 400 | code blocks and inline code only |

- Headline: weight 800, tracking `-0.05em`, line-height `.95`, size `clamp(2.6rem, 13cqi, 5.4rem)`.
- Labels: 11 px, uppercase, tracking `.12em`.
- Menu (Writing / Projects / About): **MONO CAPS**, Geist Mono 11.5 px, weight 500, tracking `.1em`.
- Prose measure: about 62–68ch.

**Font cost, measured** (woff2 subsets, first visit only, cached afterwards):

| Page | Geist | Geist Mono | JetBrains Mono | Total |
|---|---|---|---|---|
| English (latin) | 28.7 KB | 22.6 KB | 20.7 KB, code pages only | 51.3 KB, 72.0 KB with code |
| Polish (latin + latin-ext) | 44.8 KB | 36.9 KB | 27.8 KB, code pages only | 81.7 KB, 109.5 KB with code |

Self-hosted (no CDN), split by `unicode-range` so English pages never download Polish glyphs,
`font-display: swap`. Fonts are new to this project: needs ADR 0009 before step 1.2 adds them.

## Layout

- **Build strip** (top): `BUILD <sha> · ORIGIN MAD · HUGO <version> · PROTO h3` and a green dot
  with "checks passed" (CI builds) or "local build". Only facts true at build time (decided
  2026-10-09); a real `PAGE <size>` can return with the compressed-size checks in step 2.7.
- **Icon** (2026-12-25): V and H as one letter, the V's right arm is the H's left stem. Coral
  `#f0562e` on transparent, the same in both themes: contrast 3.5:1 on a white tab, 4.1:1 on a dark one.
  `static/favicon.svg`, and `favicon.png` (made from it) for search engines.
- **Page titles:** `<page> | VH/dev`; home: `VH/dev: cursors, tools and notes`.
- **Nav:** `VH/dev` mark left (slash in the accent), menu right, theme switch at the end.
- **Home** (changed 2026-12-25): one featured project (picture, title, sentence, button), then
  "Things I made" (title, one-line description, status) and Writing (date column + title), which
  is hidden until a post is published. No name headline or intro: the site covers many subjects,
  its content introduces it, and About introduces Vadym. The `<h1>` is there for screen readers.
- **Topics:** tags only. Topic links join the home page when a subject has about three posts.
- **Cursors page:** per theme a picture, a sentence, a download button (GitHub Releases), the
  source, and the artist with the licence.
- **Post:** eyebrow link back to Writing, headline, mono meta line (date · updated · tested on;
  each item only when it applies, tags in the post footer),
  prose, code blocks with a title bar (file name left, line range or language right).
- Footer: links, then copyright left and `Built with Hugo · served by Caddy` right ("0 KB
  JavaScript" became untrue once the theme script existed).

## Interaction

| Element | Behaviour |
|---|---|
| Links | **Sweep**: a 1.5 px accent underline grows from the left, 0.25 s |
| List rows | **Spotlight**: hovering or tabbing to a row dims the others to 32% (`:has()`, only on devices that hover; keyboard via `:focus-visible`). Readout flip: **off** |
| Page load | **Boot**: build-strip values type in one after another, then the status dot lights (about 1 s, once) |
| Theme switch | **Eclipse + label**: pill with the eclipse icon and the current setting (AUTO / LIGHT / DARK), clicks cycle AUTO → LIGHT → DARK. Circular reveal from the switch via View Transitions, only when the colours actually change; instant where unsupported |

- All motion is off under `prefers-reduced-motion: reduce`.
- Theme switch is a real `<button>` whose name says the current setting ("Theme: Auto"); not
  `aria-pressed`, which only fits two states. Visible focus ring, at least 24×24 px; hidden when
  JavaScript is off (the page then follows the OS).
- Default (AUTO) follows the OS (`prefers-color-scheme`); LIGHT/DARK are remembered in
  localStorage and applied by an inline script in `<head>` before the first paint (no flash).

## Budgets

- CSS under 14 KB, inlined. The lab's Signal CSS with every option measured 12.5 KB unminified;
  the final CSS keeps only the chosen options.
- 0 KB JavaScript on load except the inline theme script (allowed by CLAUDE.md); the switch
  handler and circular reveal are a few hundred bytes more, also inline.

## Dropped (easy to bring back)

- Reading time (decided 2026-10-09, step 1.1): evidence for it is marketing anecdotes, people
  scan rather than read, and code blocks inflate it; none of the exemplar sites show it. The
  slot shows "updated" (from git) and "tested on" instead.
- Workbench direction (light, editorial, hand-drawn).
- Readout flip on rows; amber title/text on selected rows (only applied to the "Select" row style,
  which was replaced by Spotlight).
- Highlighter light mode (yellow as a marker behind black text): the runner-up for light mode.
