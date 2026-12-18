if (!l10n_info()[["UTF-8"]]) invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))

source("glacier.R", local = environment())

lecture_file <- sub("\\..*$", ".html", basename(knitr::current_input()))
lecture_count <- length(list.files(pattern = "^[0-9]{2}_.*\\.qmd$"))
lecture_label <- sprintf('"Lecture %d of %d"', as.integer(substr(lecture_file, 1, 2)), lecture_count)
slides_url <- paste0("https://mcanzi.de/statistics/", lecture_file)

qr_for <- function(url) {
  if (!requireNamespace("qrcode", quietly = TRUE)) return("")
  qr_file <- tempfile(fileext = ".svg")
  qrcode::generate_svg(qrcode::qr_code(url), filename = qr_file,
                       foreground = qr_dark, background = qr_light, show = FALSE)
  xfun::base64_uri(qr_file)
}
qr_uri <- qr_for(slides_url)
qr_css <- if (nzchar(qr_uri)) sprintf('url("%s")', qr_uri) else "none"

apa_num <- function(x, digits = 2) sub("^(-?)0\\.", "\\1.", sprintf("%.*f", digits, x))
apa_p <- function(p) ifelse(p < .001, "< .001", paste("=", apa_num(p, 3)))
