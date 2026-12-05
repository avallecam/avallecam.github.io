# Report English pages whose Spanish version is missing, outdated or inconsistent.
#
#   Rscript --vanilla .claude/skills/translate-es/scripts/check.R [path ...]
#
# Paths (files or folders) limit the check. Read-only, base R only.
# Exit status: 0 = everything in sync, 1 = something to do, 2 = error.

categories <- c(
  Workshop = "Taller", Lecture = "Clase", Talk = "Charla", Interview = "Entrevista"
)

# Links that point to a different file in each language (English = Spanish)
urls <- c(
  "https://github.com/avallecam/resume/raw/main/cv-andree_vallecampos.pdf" =
    "https://github.com/avallecam/resume/raw/main/cv-andree_vallecampos-es.pdf"
)

git <- function(...) {
  out <- suppressWarnings(system2("git", shQuote(c("-c", "core.quotepath=off", ...)),
                                  stdout = TRUE, stderr = FALSE))
  status <- attr(out, "status")
  if (!is.null(status) && status != 0) {
    message("git failed: ", paste(c(...), collapse = " "))
    quit(status = 2)
  }
  as.character(out)
}

args <- commandArgs(trailingOnly = TRUE)
root <- git("rev-parse", "--show-toplevel")
scope <- if (length(args)) normalizePath(args, mustWork = FALSE) else character()
setwd(root)
root <- normalizePath(root)

qmds <- unique(git("ls-files", "-co", "--exclude-standard", "--", "*.qmd"))
qmds <- qmds[file.exists(qmds) & !grepl("(^|/)[_.]", qmds)]
if (length(scope)) {
  full <- file.path(root, qmds)
  # accept either file of a pair, or a folder
  scope <- sub("\\.es\\.qmd$", ".qmd", sub("/+$", "", scope))
  key <- sub("\\.es\\.qmd$", ".qmd", full)
  qmds <- qmds[vapply(key, function(k) any(k == scope | startsWith(k, paste0(scope, "/"))), NA)]
  if (!length(qmds)) {
    message("No .qmd pages match: ", paste(args, collapse = ", "))
    quit(status = 2)
  }
}
is_es <- grepl("\\.es\\.qmd$", qmds)
english <- qmds[!is_es]
spanish <- qmds[is_es]

found <- 0
report <- function(kind, file, detail) {
  found <<- found + 1
  cat(sprintf("%-9s %s\n          %s\n", kind, file, detail))
}

matches <- function(pattern, text) {
  as.character(unlist(regmatches(text, gregexpr(pattern, text, perl = TRUE))))
}

# The parts of a page that must be the same in both languages
parts <- function(file, english) {
  lines <- readLines(file, encoding = "UTF-8", warn = FALSE)
  fence <- grepl("^\\s*```", lines)
  in_code <- fence | cumsum(fence) %% 2 == 1
  prose <- lines[!in_code]
  field <- function(key) {
    sub("\\s+#.*$", "", sub(paste0("^", key, ":\\s*"), "", grep(paste0("^", key, ":"), lines, value = TRUE)[1]))
  }
  cats <- trimws(strsplit(gsub("[][\"']", "", field("categories")), ",")[[1]])
  anchors <- matches("(?<=#category=)[^)\\s]+", prose)
  links <- sub("[).,;>]+$", "", matches("https?://[^\\s)>\"]+", prose))
  if (english) {
    translate <- function(x, dict) {
      known <- x %in% names(dict)
      x[known] <- dict[x[known]]
      x
    }
    cats <- translate(cats, categories)
    anchors <- translate(anchors, categories)
    links <- translate(links, urls)
  }
  list(
    date = field("date"),
    image = field("image"),
    categories = sort(unname(cats)),
    "category links" = sort(unname(anchors)),
    URLs = sort(unname(links)),
    "page links" = sort(matches("(?<=\\]\\()[^)#\\s]+\\.qmd", prose)),
    "figures and attributes" = matches("!\\[[^]]*\\]\\([^)]*\\)(\\{[^}]*\\})?", prose),
    "heading levels" = matches("^#+(?= )", prose),
    "list items" = length(grep("^\\s*- ", prose)),
    "code chunks" = length(grep("^\\s*```\\{", lines)),
    "div classes" = grep("^:::", prose, value = TRUE)
  )
}

show <- function(x) if (length(x)) paste(x, collapse = ", ") else "(none)"

for (en in english) {
  es <- sub("\\.qmd$", ".es.qmd", en)
  if (!file.exists(es)) {
    report("MISSING", en, paste("create", es))
    next
  }

  base <- git("log", "-1", "--format=%h", "--", es)
  es_dirty <- length(git("status", "--porcelain", "--", es)) > 0
  en_newer <- file.mtime(en) > file.mtime(es)
  if (length(base)) {
    changed <- length(git("diff", "--name-only", base, "--", en)) > 0
    # A Spanish file being edited counts as synced unless English was saved later
    if (changed && (!es_dirty || en_newer)) {
      report("OUTDATED", en, sprintf("see: git diff %s -- %s", base, en))
    }
  } else if (en_newer && length(git("status", "--porcelain", "--", en)) > 0) {
    report("OUTDATED", en, "English saved after the new Spanish file; compare them in full")
  }

  a <- parts(en, TRUE)
  b <- parts(es, FALSE)
  for (p in names(a)) {
    if (identical(a[[p]], b[[p]])) next
    only_en <- setdiff(a[[p]], b[[p]])
    only_es <- setdiff(b[[p]], a[[p]])
    detail <- if (length(only_en) || length(only_es)) {
      sprintf("English: %s | Spanish: %s", show(only_en), show(only_es))
    } else {
      "same values, different count or order"
    }
    report("MISMATCH", es, paste0(p, " - ", detail))
  }
}

for (es in spanish) {
  en <- sub("\\.es\\.qmd$", ".qmd", es)
  if (!file.exists(en)) report("ORPHAN", es, paste("no English page", en))
}

if (!length(scope)) {
  hrefs <- function(f) grep("href:", trimws(readLines(f, warn = FALSE)), value = TRUE)
  if (!identical(hrefs("_quarto-en.yml"), hrefs("_quarto-es.yml"))) {
    report("MISMATCH", "_quarto-es.yml", "menu links differ from _quarto-en.yml")
  }
}

if (found == 0) cat(sprintf("In sync: %d English pages checked.\n", length(english)))
quit(status = as.integer(found > 0))
