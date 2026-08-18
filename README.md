# best-cybersecurity-companies.com

Independent ranking of cybersecurity companies operating in Dubai and the wider
UAE. Static HTML and CSS, no JavaScript, deployable to GitHub Pages from the
repository root.

## Build

```bash
bash build.sh
node verify.mjs
```

`build.sh` assembles nine pages from `components/` + `content/`, writes
`robots.txt` and `sitemap.xml`, and refuses to finish if any of these are true:

- CRLF line endings or a UTF-8 BOM in a source file
- a JSON-LD block that is not valid JSON, or a page with no JSON-LD at all
- an absolute asset path left un-rewritten
- a `U+FFFD` replacement character anywhere (broken encoding)
- not exactly one `<body data-nav=>` or not exactly one `<h1>` on a page
- an `h4`/`h5`/`h6` element, or an emoji
- a `nofollow` / `sponsored` / `ugc` link
- a sitemap slug with no built file, or a built file missing from the manifest

`verify.mjs` then runs twelve editorial and structural checks and exits non-zero
on any failure. It reports numbers rather than judgements:

| # | Check |
|---|---|
| 1 | Profile length parity across the ten companies |
| 2 | All ten profiles have byte-identical markup and identical element counts |
| 3 | External domains are whitelisted; every company linked exactly once; 2–7 authority domains |
| 4 | No `nofollow` / `sponsored` / `ugc` |
| 5 | Every affiliated-company link is the standard profile link and nothing else |
| 6 | No superlative appears that is absent from `source/` |
| 7 | Mention parity, and the affiliated company is neither the first verdict nor rank 1 |
| 8 | Visible FAQ matches the `FAQPage` schema character for character |
| 9 | Title ≤ 60 chars, description 150–160 chars, both unique across all pages |
| 10 | No page has three or more consecutive paragraphs |
| 11 | One `h1`, no level skips, `h1`–`h3` only |
| 12 | Content integrity: every authored block in `source/` reaches the built page |

## Local preview

```bash
node serve.mjs
```

Serves the repository root on port 3211 — the same thing GitHub Pages does, so
relative paths behave identically locally and after deploy.

## Editing

Edit `content/`, `components/`, `css/`, `images/`, `source/`. Never edit a built
`index.html`; it is overwritten on the next build.

`source/*.md` holds the authored text of record. The rule is that content is
never shortened to fit a layout — if a block does not fit a component, the
component changes. Check 12 turns that rule into a build failure.

See `CLAUDE.md` for the full set of project rules.

## Deploy

Push to the default branch with GitHub Pages serving the repository root.
`.nojekyll` is present so Jekyll does not process the output.
