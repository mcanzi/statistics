read_tutorial <- function(path) {
  lines <- readLines(path, encoding = "UTF-8")
  header <- seq_len(which(lines == "---")[2])
  body <- lines[-header]
  chunk <- fence <- logical(length(body))
  sol <- integer(length(body))
  in_chunk <- in_sol <- FALSE
  for (i in seq_along(body)) {
    ticks <- grepl("^```", body[i])
    chunk[i] <- in_chunk || ticks
    opens <- !in_chunk && grepl("^:::+ *\\{?\\.?solution", body[i])
    closes <- !in_chunk && in_sol && grepl("^:::+ *$", body[i])
    fence[i] <- opens || closes
    if (opens) in_sol <- TRUE
    if (in_sol) sol[i] <- max(sol) + opens
    if (closes) in_sol <- FALSE
    if (ticks) in_chunk <- !in_chunk
  }
  list(yaml = lines[header], body = data.frame(line = body, chunk = chunk, sol = sol, fence = fence))
}

squeeze <- function(x) {
  blank <- x == ""
  x[!(blank & c(FALSE, head(blank, -1)))]
}

sheet_lines <- function(body, guided = FALSE) {
  heading <- !body$chunk & grepl("^#+ ", body$line)
  body$line[heading] <- gsub("`", "", sub(" *\\{[^}]*\\} *$", "", body$line[heading]))
  if (guided) return(squeeze(body$line[!body$fence]))
  answer <- \(lines) if (any(grepl("^```\\{r", lines))) c("```{r}", "", "```")
  blocks <- split(body, cumsum(body$sol == 0 | c(TRUE, diff(body$sol) != 0)))
  squeeze(unlist(lapply(blocks, \(block) if (block$sol[1] > 0) answer(block$line) else block$line)))
}

write_sheet <- function(path, dir, guided = FALSE, tutorial = read_tutorial(path)) {
  writeLines(c(tutorial$yaml, sheet_lines(tutorial$body, guided)), file.path(dir, basename(path)), useBytes = TRUE)
}

remove_old_sheets <- function(dir, sheets) {
  old <- setdiff(list.files(dir, pattern = "^[0-9]{2}_.*\\.(Rmd|qmd)$"), basename(sheets))
  if (length(old) > 0) message("Removed old sheets from ", dir, ": ", paste(old, collapse = ", "))
  unlink(file.path(dir, old))
}

quarto_bin <- function() {
  rstudio <- c("/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto",
               "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe",
               "/usr/lib/rstudio/resources/app/bin/quarto/bin/quarto")
  candidates <- c(Sys.getenv("QUARTO_PATH"), Sys.which("quarto"), rstudio)
  found <- candidates[nzchar(candidates) & file.exists(candidates)]
  if (length(found) == 0) stop("Quarto not found: install it from https://quarto.org, or set QUARTO_PATH.", call. = FALSE)
  found[1]
}

render_quarto <- function(path) {
  out <- withr::with_dir(dirname(path), suppressWarnings(
    system2(quarto_bin(), c("render", shQuote(basename(path))), stdout = TRUE, stderr = TRUE)
  ))
  status <- attr(out, "status")
  if (!is.null(status) && status != 0) {
    stop(basename(path), " does not render:\n", paste(tail(out, 15), collapse = "\n"), call. = FALSE)
  }
}
