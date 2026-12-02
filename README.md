# avallecam.github.io

Personal website of Andree Valle-Campos, built with [Quarto](https://quarto.org) and [babelquarto](https://docs.ropensci.org/babelquarto/), published at <https://avallecam.github.io> (English) and <https://avallecam.github.io/es/> (Spanish).

## How it works (short version)

1. Write or edit the English `.qmd` files. Each page has a Spanish file next to it (`bio.qmd`, `bio.es.qmd`).
2. In Claude Code, run `/translate-es` to create or update the Spanish files, review them, then commit both languages and push to `master`.
3. A GitHub Action (`.github/workflows/publish.yml`) renders both languages with babelquarto and pushes the HTML to the `gh-pages` branch.
4. GitHub Pages serves the `gh-pages` branch. The live site updates a few minutes later.

You never commit the rendered HTML yourself. `_site/` is gitignored.

## Repository structure

| Path | What it is |
|---|---|
| `_quarto.yml` | Site config shared by both languages: theme, footer, freeze, babelquarto settings |
| `_quarto-en.yml`, `_quarto-es.yml` | Per-language profiles: the left navbar menu (and Spanish footer) |
| `.claude/skills/translate-es/` | The `/translate-es` skill: translation rules, glossary and sync check |
| `_render.R` | Builds both languages into `_site/` (used locally and in CI) |
| `index.qmd` | Home page |
| `bio.qmd`, `publications.qmd`, `resources.qmd`, `about.qmd` | Top-level pages (Vitae menu + About) |
| `blog/index.qmd` | Blog listing page |
| `blog/posts/<year>-<type>-<slug>/index.qmd` | One folder per post (workshops, lectures, talks) |
| `*.es.qmd` | Spanish version of the page next to it |
| `figure/` | Images used across the site |
| `styles.css` | Custom CSS |
| `_extensions/` | Quarto extensions (e.g. academicons for the ORCID icon) |
| `_freeze/` | Cached results of R code chunks, one folder per language (`publications/`, `publications.es/`). **Commit this.** |
| `renv.lock`, `renv/`, `.Rprofile` | R package versions, managed with `renv` |

## Local setup (first time on a machine)

Requirements: R, [Quarto CLI](https://quarto.org/docs/get-started/), and RStudio (optional).

```r
# Open avallecam.github.io.Rproj. renv activates automatically via .Rprofile.
renv::restore()   # installs the package versions listed in renv.lock, including babelquarto
```

## Everyday editing

```bash
quarto preview                                   # quick live preview, English only
Rscript _render.R http://127.0.0.1:4321          # full build of both languages into _site/
Rscript -e 'servr::httw("_site", port = 4321)'   # preview the full build, language switcher included
```

Run `_render.R` from a terminal, not from an interactive R console: babelquarto copies the whole project to a temporary folder for each language, and the build takes a few minutes. Without the URL argument, the language links point at the live site.

### Translating with `/translate-es`

Write in English only, then open the project in Claude Code and run:

```
/translate-es                          # everything new or changed
/translate-es blog/posts/<post-folder> # one post
```

It creates missing Spanish files, updates only the passages whose English changed, and leaves everything uncommitted for you to review. The wording rules and glossary are in `.claude/skills/translate-es/SKILL.md`; edit them there when you prefer another term.

To only check whether the two languages are in sync, without Claude:

```bash
Rscript --vanilla .claude/skills/translate-es/scripts/check.R
```

Sync English changes before correcting a Spanish file by hand: a commit that touches the Spanish file marks that page as up to date.

### Two languages: the rules

- **Every page needs both files.** babelquarto builds the Spanish site only from `*.es.qmd` files. A page without a Spanish file doesn't exist under `/es/` (there is no fallback to English), and links to it from Spanish pages break.
- **Menus are not in `_quarto.yml`.** Quarto joins lists from profiles instead of replacing them, so the left navbar menu lives in `_quarto-en.yml` and `_quarto-es.yml`. Edit both when you change it. Shared items (the right-hand icons) stay in `_quarto.yml`.
- **Spanish categories are different:** Taller, Clase, Charla, Entrevista. Links in Spanish pages use them, e.g. `blog/index.qmd#category=Taller`.

### Adding a blog post (workshop, lecture or talk)

Create `blog/posts/<year>-<type>-<short-slug>/index.qmd`:

```yaml
---
title: "Title of the post"
date: "2024-05-01"
categories: [Workshop]    # Workshop | Lecture | Talk | Interview
image: ../../../figure/<image-file>.png
---
```

Then run `/translate-es` to create `index.es.qmd` beside it, with the same `date` and `image` and the Spanish title, text and category.

Title prefixes: in English, `[ES]` marks an event held in Spanish; in Spanish, `[EN]` marks an event held in English.

### Pages that run R code (`publications.qmd`, `publications.es.qmd`)

The site uses `execute: freeze: auto`. R code is re-run only when its source file changes, and the results are stored in `_freeze/`. CI uses the frozen results, so:

> After editing a page with R code, render it locally (`quarto render publications.qmd` or `quarto render publications.es.qmd --profile es`) and **commit the updated `_freeze/` folder** along with the `.qmd`.

babelquarto reads the Spanish results from `_freeze/publications.es/`.

### Adding or updating R packages

```r
install.packages("pkg")
renv::snapshot()          # then commit renv.lock
```

CI installs packages from `renv.lock`. renv only records packages that the project's code uses (`snapshot.type: implicit`). babelquarto is recorded because `_render.R` calls it, and it is pinned to a GitHub commit because r-universe only serves its latest version.

## Deploying

Push to `master`. The **Quarto Publish** workflow does the rest. You can also trigger it manually: GitHub → **Actions** → *Quarto Publish* → **Run workflow**.

The workflow runs `Rscript _render.R` and publishes `_site/` to `gh-pages` with `peaceiris/actions-gh-pages`. It doesn't use `quarto-actions/publish`, which would only build the English site.

### One-time setup (already done, kept here for reference)

1. GitHub → **Settings → Pages** → Source: *Deploy from a branch*, Branch: `gh-pages`, folder `/ (root)`.
2. GitHub → **Settings → Actions → General** → Workflow permissions: *Read and write*.

## Troubleshooting

- **Site didn't update:** check the **Actions** tab for a failed run and open its log.
- **CI fails on an R package:** the package is probably missing from `renv.lock`. Run `renv::snapshot()` locally and push.
- **CI fails executing R code:** `_freeze/` probably wasn't committed. Render locally and commit it.
- **A Spanish page is missing or a Spanish link is broken:** the page has no `.es.qmd` file. Add it.
- **The menu shows duplicated items:** a `navbar: left:` list was added to `_quarto.yml`. Keep it only in `_quarto-en.yml` and `_quarto-es.yml`.
- **Old site still showing:** confirm that Pages points at `gh-pages`, then hard-refresh the browser.
