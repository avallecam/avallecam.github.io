---
name: translate-es
description: Translate new or edited English pages of this website into Spanish and keep every *.es.qmd in sync with its English page. Use when the user adds or edits an English .qmd page or blog post and wants the Spanish version, or asks to translate, sync or check the Spanish site.
argument-hint: "[page or post folder; empty = everything pending]"
---

# Translate English pages into Spanish

The user writes only in English. Each `page.qmd` has its translation beside it in `page.es.qmd`. A page without one does not exist on the Spanish site.

Never edit the English files. If you notice a mistake in one, tell the user.

## 1. Find what is pending

From the project root:

```sh
Rscript --vanilla .claude/skills/translate-es/scripts/check.R [path ...]
```

Pass the user's argument as the path if they gave one. The script only reads. It prints:

| Result | Meaning | Do |
|---|---|---|
| `MISSING` | No Spanish file | Create it (step 2) |
| `OUTDATED` | English changed since the Spanish file was last updated | Update it (step 3) |
| `MISMATCH` | Dates, links, images, categories or structure differ | Fix the Spanish file, unless `OUTDATED` already covers it |
| `ORPHAN` | Spanish file whose English page is gone | Ask before deleting it |

If everything is in sync, say so and stop. The script compares structure, not meaning, so if the user points at a wording problem, look at the page anyway.

## 2. New page

1. Read the English file.
2. Read one or two recent English/Spanish pairs of the same type (workshop, lecture, talk, interview) and match their format and phrasing.
3. Write the `.es.qmd` file beside the English one, following the rules below.

## 3. Edited page

1. Run the `git diff <commit> -- <page>` command the script printed, and read the current Spanish file.
2. Change only the Spanish passages that correspond to the English diff. Do not retranslate the rest: the user may have corrected it by hand.
3. If the English change has no effect on the Spanish (a typo, for example), leave the Spanish alone and tell the user. The script will keep reporting the page until the Spanish file is next committed with a change.

## Rules

**Copy exactly**

- `date`, `image`, and every YAML key and option
- URLs, email addresses, image paths and attributes such as `{ width=60% }`. Exception: the CV link, which is `cv-andree_vallecampos.pdf` in English and `cv-andree_vallecampos-es.pdf` in Spanish. Links like this are listed in `urls` in `scripts/check.R`
- Internal link targets: keep `bio.qmd`, never `bio.es.qmd`. The build renames the files.
- Emojis, `{package}` names, code, shortcodes such as `{{< ai orcid >}}`, `:::` blocks and button classes
- Order and number of headings, paragraphs and list items
- R code, except column names shown to the reader (`Title` becomes `Título`)

**Translate**

- `title`, headings, prose, link text, link labels, table headers and cells, button labels
- Bold and italics: keep them, on the phrase with the same meaning
- Categories, in the front matter and in `#category=` links:

| English | Spanish |
|---|---|
| Workshop | Taller |
| Lecture | Clase |
| Talk | Charla |
| Interview | Entrevista |

For a new category, ask the user for the Spanish name, then add it here and to `categories` in `scripts/check.R`.

**Title prefixes.** `[ES]` in an English title means the event was in Spanish: drop it, and drop "in Spanish" from the text. If the event was in English, start the Spanish title with `[EN]` and say "en inglés" in the text where it reads naturally. If the language of the event is unclear, ask.

**Voice.** First person, plain and direct, in Latin American Spanish as used in Peru. Sentence case in titles. Translate the meaning, not word by word, and add no claims that are not in the English.

**Names.** Keep official names of courses, institutions and projects in English unless they have an official Spanish name (CDC Perú, Universidad de Chile, Escuela de Salud Pública). Do not invent one.

**Fixed wording**

| English | Spanish |
|---|---|
| I delivered a workshop / lecture | Dicté un taller / una clase |
| I delivered a talk / webinar / seminar | Di una charla / un webinar / un seminario |
| I presented a poster | Presenté un póster |
| I was the lead instructor of | Fui el instructor principal de |
| Materials are available below: | Los materiales están disponibles abajo: |
| Links to materials: | Enlaces a los materiales: |
| slides, video, recording | diapositivas, video, grabación |
| repo, tutorial, course page | repo, tutorial, página del curso |
| LinkedIn post | publicación en LinkedIn |
| outbreak analytics (the field) | analítica de brotes |
| analyse outbreak data | analizar datos de brotes |
| applied modelling | modelamiento aplicado |
| outbreak response | respuesta a brotes |
| superspreading | superpropagación |
| case fatality risk | riesgo de letalidad |
| delay distributions | distribuciones de retrasos |
| forecasts | pronósticos |
| microarray | microarreglo |
| how-to guides | guías prácticas |
| short course | curso corto |
| training | capacitación |
| dashboard | tablero |
| live coding | programación en vivo |
| BSc | Bachiller |
| MSc | Maestría |
| thesis project | proyecto de tesis |

For a term not listed, search the existing `*.es.qmd` files before choosing. When the user corrects a term, add it to this table.

## Text outside the pages

- Menu labels: if the menu in `_quarto-en.yml` changed, make the same change in `_quarto-es.yml`.
- Site description: if `description` in `_quarto.yml` changed, update `description-es`.

## Pages that run R code

If you changed `publications.es.qmd`, refresh its saved results. This queries Google Scholar:

```sh
quarto render publications.es.qmd --profile es
```

The updated `_freeze/publications.es/` must be committed with the page.

## 4. Check and hand over

1. Run the check script again and fix what it still reports for the pages you handled.
2. Reread each translation against the English for omissions and changed meaning.
3. Tell the user which Spanish files you created or changed, and list any term or name you were unsure about.
4. Leave the changes uncommitted for review. Commit or push only if the user asks. English and Spanish changes belong in the same commit.

To see the result, the user runs `Rscript _render.R http://127.0.0.1:4321` and then `Rscript -e 'servr::httw("_site", port = 4321)'`.

## Limit of the check

A page counts as synced from the last commit that touched its Spanish file. If the user edits English, and then commits an unrelated fix to the Spanish file before running this skill, that English edit is no longer reported. Sync first, then fix the Spanish by hand.
