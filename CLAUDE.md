# CLAUDE.md — best-cybersecurity-companies.com

Independent ranking satellite: "best cybersecurity companies", geo UAE/Dubai,
English-language audience (CISO, CTO, procurement).

## What this site is

A buyer's-guide / ranking page in the shape of an independent publication, not
an agency page with a contact form. Ten providers compared against seven fixed
criteria. Paranoid Security is one of the ten, affiliated with the site
operator, disclosed as such, ranked third under a niche category — never as
"Best Overall".

**The site must not read as an advertisement for Paranoid Security.** That is a
correctness requirement, not a matter of tone, so it is checked mechanically by
`verify.mjs`. Do not work around those checks.

## Commands

```bash
bash build.sh      # assemble all 9 pages, robots.txt, sitemap.xml
node verify.mjs    # 12 mechanical checks; non-zero exit on any failure
node serve.mjs     # dev server on http://localhost:3211
```

Run both, in that order, after every content or template change.

## File architecture

```
index.html                      <- built output, never edit directly
{slug}/index.html               <- built output, never edit directly
components/header.html          <- shared nav
components/footer.html          <- shared footer
content/{slug}.html             <- the <main> body of each page (edit here)
source/{slug}.md                <- authored text of record, input to check 12
css/global.css                  <- tokens, reset, typography, header, footer
css/ranking.css                 <- page components
design-reference/               <- Stitch export: DESIGN.md, code.html, screen.png
images/logo.svg
favicon.ico | favicon.svg | apple-touch-icon.png
build.sh | verify.mjs | serve.mjs
```

**Edit only** `content/`, `components/`, `css/`, `images/`, `source/`.
Built `index.html` files are overwritten on every build.

## Hard rules

1. **No JavaScript.** Zero script tags ship except JSON-LD. The mobile menu is a
   CSS checkbox toggle; the FAQ is `<details>/<summary>`. Nothing that must be
   indexed may depend on JS.
2. **Content is verbatim.** `source/*.md` is the text of record. Never shorten,
   paraphrase, or drop a paragraph, list item, table row, or FAQ answer to make
   a layout work — change the component instead. Check 12 enforces this.
   The only strings tuned for length are `<title>` and `<meta description>`,
   which live in `build.sh` and are not part of the page body.
3. **All 10 profiles carry identical markup.** Same elements, same attributes,
   exactly 5 facts, 4 strengths, 1 limitations block, 1 identically-labelled
   company link. Only text and `href` differ. No extra badge, highlight, or CTA
   on any single company. Checks 2 and 5.
4. **Headings h1–h3 only**, one h1 per page, no level skips.
5. **Never 3+ consecutive paragraphs.** Repackage into a list, callout, or card
   — repackage, do not cut. Check 10.
6. **Every external link is dofollow.** No `nofollow`, `sponsored`, or `ugc`.
7. **No third-party company logos.** Profiles use monogram tiles: no trademark
   exposure, no external requests, one consistent visual rhythm.
8. **No emoji anywhere.** Icons are inline SVG.
9. **Paths are authored absolute** (`/how-we-rank/`) and rewritten to relative
   by `build.sh`. Content files therefore do not open directly in a browser.

## How the build works

`build_page` emits the `<head>`, then `header.html`, then `<main id="main">`,
then the content fragment, then `footer.html`. `<main>` is emitted by the build
so the landmark and skip-link target cannot be forgotten or duplicated.

The active nav item is not substituted at build time: every nav link has a
static `data-nav`, `build.sh` puts the page's slug on `<body data-nav="...">`,
and CSS matches them. Page depth never matters.

`PAGES` at the bottom of `build.sh` is the single source of truth for the
sitemap, checked for parity in both directions — a slug without a built file
fails, and a built file without a slug fails.

The sed expression order in `set_base` is load-bearing; the comments there
explain why. Do not reorder.

## JSON-LD

`WebSite` + `Organization` on every page. `Article` on editorial pages,
`WebPage` on utility pages, `BreadcrumbList` on every subpage. The homepage
additionally carries `ItemList` (10 providers) and `FAQPage`.

**The FAQPage text must match the visible FAQ character for character** once
tags and entities are resolved. Check 8 diffs them and reports the offset of
the first divergence. Edit both sides together or not at all.

## Design system

Tokens come from `design-reference/DESIGN.md` (Stitch "Cyber Rank Protocol"):
navy surface `#051424`, container tiers up to `#273647`, action blue `#0055ff`,
accent teal `#00e3fd`, Inter + JetBrains Mono, radii 4/8/12px, 8px rhythm.

The signature component is `.ledger`: Key Strengths and Potential Limitations
get identical width and identical type treatment, differing only in the colour
of the leading rule. Most vendor pages set strengths large and limitations
small; equal weight is the visual claim that this publication weighs both
sides. Do not shrink the limitations column.

Note the Stitch prototype in `code.html` shows Paranoid Security ranked first
with a gradient CTA while CPX gets a pale ghost button. That is exactly the
pattern rule 3 forbids — take the visual language from it, not the hierarchy.

## Teal discipline

Teal is an accent: eyebrow labels, links, active state, one leading rule. It is
never a fill. Flooding a block with it destroys its signal value.
