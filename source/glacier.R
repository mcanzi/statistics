slide_palette <- list(
  pandan = "#96bcd4",
  mist = "#dde5e9",
  moss = "#657786",
  muted = "#8d9ba5",
  vine = "#2a343c",
  hornbill = "#d2b370",
  kingfisher = "#e18b75",
  orchid = "#91b6a9",
  floor_col = "#0e1216",
  dim_col = "#1b2228",
  qr_dark = "#0e1216",
  qr_light = "#dde5e9"
)
list2env(slide_palette, envir = environment())

knitr::opts_chunk$set(
  comment = "",
  collapse = FALSE,
  class.output = "r-output",
  class.message = "r-output r-message",
  class.warning = "r-output r-message",
  class.error = "r-output r-error",
  dev.args = list(bg = "transparent")
)

plot_font <- ""
if (requireNamespace("ragg", quietly = TRUE) && requireNamespace("systemfonts", quietly = TRUE)) {
  plot_font <- "Atkinson Hyperlegible Next Slides"
  if (!plot_font %in% systemfonts::registry_fonts()$family) {
    systemfonts::register_font(
      plot_font,
      plain = "fonts/AtkinsonHyperlegibleNext-Regular.ttf",
      bold = "fonts/AtkinsonHyperlegibleNext-Bold.ttf",
      italic = "fonts/AtkinsonHyperlegibleNext-Italic.ttf",
      bolditalic = "fonts/AtkinsonHyperlegibleNext-BoldItalic.ttf"
    )
  }
  knitr::opts_chunk$set(dev = "ragg_png")
}

ggplot2::theme_set(
  ggplot2::theme_minimal(base_size = 18, base_family = plot_font) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      panel.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      panel.grid = ggplot2::element_line(colour = vine),
      panel.grid.minor = ggplot2::element_blank(),
      text = ggplot2::element_text(colour = mist),
      axis.text = ggplot2::element_text(colour = muted),
      strip.text = ggplot2::element_text(colour = mist, hjust = 0),
      legend.position = "bottom"
    )
)
if (nzchar(plot_font)) {
  ggplot2::update_geom_defaults("text", list(family = plot_font))
  ggplot2::update_geom_defaults("label", list(family = plot_font))
}
options(
  ggplot2.discrete.colour = c(kingfisher, pandan, hornbill),
  ggplot2.discrete.fill = c(kingfisher, pandan, hornbill)
)

frames <- function(plots, alt = "") {
  opts <- knitr::opts_current$get()
  device <- if (requireNamespace("ragg", quietly = TRUE)) ragg::agg_png else "png"
  files <- vapply(seq_along(plots), \(i) {
    file <- knitr::fig_path(".png", number = i)
    dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
    ggplot2::ggsave(file, plots[[i]], width = opts$fig.width, height = opts$fig.height,
                    dpi = opts$dpi, device = device, bg = "transparent")
    file
  }, character(1))
  n <- length(files)
  classes <- c(".fragment .fade-out", rep(".fragment .fade-in-then-out", max(n - 2, 0)), ".fragment")
  index <- c(1, seq_len(n - 1))
  alt <- rep_len(alt, n)
  images <- sprintf('![](%s){%s fragment-index=%d fig-alt="%s"}', files, classes, index, alt)
  cat("::: {.r-stack}", images, ":::", sep = "\n\n")
}
