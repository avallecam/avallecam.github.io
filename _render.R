# Build the English (/) and Spanish (/es/) site into _site/ with babelquarto.
#
#   Rscript _render.R                          # links use site-url from _quarto.yml
#   Rscript _render.R http://127.0.0.1:4321    # local preview: language links stay local
#
# Then preview with: Rscript -e 'servr::httw("_site", port = 4321)'
#
# A plain `quarto render` only builds the English site.

args <- commandArgs(trailingOnly = TRUE)
site_url <- if (length(args) > 0) args[[1]] else NULL

babelquarto::render_website(site_url = site_url, preview = FALSE)
