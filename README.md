# Akshay's Lab (`akshaylabs.github.io`)

Personal technical blog and digital garden built with [Hugo](https://gohugo.io/) and the [hugo-brewm](https://github.com/foxihd/hugo-brewm) theme.

## Structure

- `config/_default/` — `hugo.toml`, `languages.toml`, and `menus.en.toml`
- `layouts/` — Custom overrides (`meta.html` with raster PNG social cards & fixed favicons, `index.feed.xml`, `timestamp.html`, `404.html`)
- `content/post/` — Self-contained Hugo Page Bundles (`index.md` + `cover.*` + inline images)
- `content/author/`, `categories/`, `series/`, `stage/` — Taxonomy & author term pages
- `static/og/` — Generated `1200×630` PNG social cards paired with SVG-covered posts
- `static/downloads/` — Organized per-post downloadable archives, scripts, and PDFs
- `static/demos/` — Standalone interactive HTML/SVG demos
- `static/vendor/` — Self-hosted player assets (`DPlayer`, `hls.js`)
- `static/svg/flowlines/` — Self-hosted flowline cover SVGs
- `assets/css/custom.css` — Theme visual overrides, dark/light Chroma tokens, table/accordion/embed styling, and responsive rules
- `.github/workflows/hugo.yml` — Automated GitHub Pages build with Hugo Extended + Pagefind search indexing

## Local Development

Using the sandboxed portable tools in `..\.tools\` or `..\preview.ps1`:

```powershell
# Live-reload dev server
..\preview.ps1

# Full production build + Pagefind search index
..\preview.ps1 -WithSearch
```
