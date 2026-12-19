slide_repo <- "statistics"
slide_palette <- list(
  mist = "#e5e6e7",
  moss = "#6e7275",
  muted = "#9c9fa1",
  vine = "#313335",
  pandan = "#029e72",
  kingfisher = "#8673d9",
  hornbill = "#da76bb",
  orchid = "#db703b",
  floor_col = "#101111",
  dim_col = "#1d1e1f",
  qr_dark = "#101111",
  qr_light = "#e5e6e7"
)
slide_variables <- c(mist = "mist", moss = "moss", muted = "muted", vine = "vine", pandan = "series-1", kingfisher = "series-2", hornbill = "series-3", orchid = "series-4", floor_col = "floor", dim_col = "raised", qr_dark = "floor", qr_light = "mist")
if (!l10n_info()[["UTF-8"]]) invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))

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
  plot_font <- "Fira Sans Slides"
  if (!plot_font %in% systemfonts::registry_fonts()$family) {
    systemfonts::register_font(
      plot_font,
      plain = "fonts/FiraSans-Regular.ttf",
      bold = "fonts/FiraSans-Bold.ttf",
      italic = "fonts/FiraSans-Italic.ttf",
      bolditalic = "fonts/FiraSans-BoldItalic.ttf"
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

svg_line_height <- 1.1
svg_text <- function(x, y, label, class) {
  lines <- strsplit(as.character(label), "\n", fixed = TRUE)
  inner <- mapply(\(x, lines) {
    if (length(lines) < 2) return(htmltools::htmlEscape(paste(lines, collapse = "")))
    dy <- c(-(length(lines) - 1) * svg_line_height / 2, rep(svg_line_height, length(lines) - 1))
    paste(sprintf('<tspan x="%.1f" dy="%.2fem">%s</tspan>', x, dy, htmltools::htmlEscape(lines)), collapse = "")
  }, x, lines)
  sprintf('<text class="%s" x="%.1f" y="%.1f">%s</text>', class, x, y, inner)
}
svg_rect <- function(x, y, width, height, class) {
  sprintf('<rect class="%s" x="%.1f" y="%.1f" width="%.1f" height="%.1f"/>', class, x, y, width, height)
}
svg_line <- function(x1, x2, y1, y2, class) {
  sprintf('<line class="%s" x1="%.1f" x2="%.1f" y1="%.1f" y2="%.1f"/>', class, x1, x2, y1, y2)
}
svg_circle <- function(x, y, r, class, style = "") {
  sprintf('<circle class="%s" cx="%.1f" cy="%.1f" r="%.1f" style="%s"/>', class, x, y, r, style)
}
svg_figure <- function(alt, height, body, width = 1000) {
  id <- knitr::opts_current$get("label")
  svg <- paste0(sprintf('<svg viewBox="0 0 %g %g" role="img" aria-labelledby="%s-title">', width, height, id),
                sprintf('<title id="%s-title">%s</title>', id, htmltools::htmlEscape(alt)),
                paste(body, collapse = ""), "</svg>")
  cat("```{=html}", svg, "```", "", sep = "\n")
}
svg_chart <- function(class, alt, height, body, after = character(), width = 1000) {
  cat(sprintf("::: {.svg-chart .%s}\n", class))
  svg_figure(alt, height, body, width)
  cat(after, ":::", sep = "\n")
}

enter <- function(layer, how = c("fade", "pop", "grow", "draw", "move"), step = 1, delay = NULL, duration = NULL,
                  from = NULL, transient = FALSE) {
  how <- match.arg(how)
  if (how == "grow" && !inherits(layer$geom, "GeomBar")) stop("Only bars can grow. Use \"pop\", \"fade\" or \"draw\".")
  if (how == "move" && !inherits(layer$geom, "GeomPoint")) stop("Only points can move.")
  if ((how == "move") != (length(from) > 0)) stop("`from` gives the old position of points that \"move\", such as `aes(x = before)`.")
  if (!all(names(from) %in% c("x", "y"))) stop("`from` takes only `x` and `y`.")
  if (length(step) != 1 || !step %in% 1:12) stop("`step` must be a whole number from 1 to 12.")
  mapping <- layer$mapping
  if (how == "move") {
    names(from) <- paste0(names(from), "end")
    mapping <- utils::modifyList(if (is.null(mapping)) ggplot2::aes() else mapping, from)
  }
  ggplot2::ggproto(NULL, layer, mapping = mapping, draw_geom = function(self, data, layout) {
    if (!length(delay) %in% c(0, 1, nrow(data))) {
      stop(sprintf("`delay` needs one value or %d, one for each row of the layer.", nrow(data)))
    }
    draw <- \(rows) ggplot2::ggproto_parent(layer, self)$draw_geom(rows, layout)
    grobs <- draw(data)
    before <- data
    for (name in names(from)) before[[sub("end", "", name)]] <- data[[name]]
    origins <- if (how == "move") draw(before)
    lapply(seq_along(grobs), \(i) {
      shown <- which(data$PANEL == i)
      entry <- list(how = how, step = step, duration = duration, transient = transient, arrow = !is.null(layer$geom_params$arrow),
                    delay = if (length(delay) > 1) delay[shown] else delay,
                    origin = if (how == "grow") bar_origin(data[shown, ], inherits(layout$coord, "CoordFlip")))
      marker <- \(label) grid::textGrob(paste0("@@", label), 0, 0)
      start <- marker(jsonlite::toJSON(entry, auto_unbox = TRUE, null = "null"))
      if (is.null(origins)) return(grid::grobTree(start, grobs[[i]], marker("end")))
      grid::grobTree(start, grobs[[i]], marker("from"), origins[[i]], marker("end"), marker("end"))
    })
  })
}
enter_by <- function(data, column, layers, first = 2) {
  groups <- unique(data[[column]])
  lapply(seq_along(groups), \(i) layers(data[data[[column]] == groups[i], ], first + i - 1))
}
bar_origin <- function(bars, flipped) {
  below <- ifelse(bars$flipped_aes, bars$xmin, bars$ymin) < 0
  sideways <- xor(bars$flipped_aes, flipped)
  ifelse(sideways, ifelse(below, "right center", "left center"), ifelse(below, "center top", "center bottom"))
}
mark_corner <- function(marks) {
  points <- strsplit(xml2::xml_attr(marks, "points"), "[ ,]+")
  corner <- \(axis, i) as.numeric(dplyr::coalesce(xml2::xml_attr(marks, paste0("c", axis)), xml2::xml_attr(marks, axis),
                                                  vapply(points, `[`, character(1), i)))
  cbind(x = corner("x", 1), y = corner("y", 2))
}
mark_delays <- function(shape, delay) {
  unsplit(lapply(split(shape, shape), \(marks) {
    n <- length(marks)
    if (is.null(delay)) return((seq_len(n) - 1) * min(0.13, 1.6 / n))
    if (n %% length(delay) > 0) stop("`delay` needs one value for each mark that is drawn.")
    rep(delay, each = n / length(delay))
  }), shape)
}
share_styles <- function(lines) {
  pattern <- "^(<(?:line|polyline|polygon|circle|rect|path) [^>]*?) style='([^']*)'( ?/>)$"
  style <- ifelse(grepl(pattern, lines, perl = TRUE), sub(pattern, "\\2", lines, perl = TRUE), NA)
  runs <- rle(ifelse(is.na(style), paste("line", seq_along(lines)), style))
  last <- cumsum(runs$lengths)
  first <- last - runs$lengths + 1
  long <- runs$lengths > 2
  inside <- rep(long, runs$lengths)
  lines[inside] <- sub(pattern, "\\1\\3", lines[inside], perl = TRUE)
  lines[first[long]] <- paste0("<g style='", runs$values[long], "'>", lines[first[long]])
  lines[last[long]] <- paste0(lines[last[long]], "</g>")
  lines
}
add_style <- function(nodes, style) {
  before <- dplyr::coalesce(xml2::xml_attr(nodes, "style"), "")
  xml2::xml_attr(nodes[nzchar(style)], "style") <- paste0(before, style)[nzchar(style)]
}
animate_marks <- function(group, entry, steps) {
  layer <- xml2::xml_find_all(group, "./g")
  xml2::xml_attr(group, "data-enter") <- NULL
  until <- if (entry$transient) steps[steps > entry$step][1]
  if (anyNA(until)) stop("A transient layer needs a later step that replaces it.")
  xml2::xml_attr(group, "class") <- paste(c("step", sprintf("step-%d", entry$step), if (entry$step > 1) "fragment custom",
                                            sprintf("until-%d", until)), collapse = " ")
  if (entry$step > 1) xml2::xml_attr(group, "data-fragment-index") <- entry$step - 1
  before <- xml2::xml_find_all(layer, "./g[@data-from]")
  origins <- mark_corner(xml2::xml_find_all(before, ".//*[not(self::g)]"))
  xml2::xml_remove(before)
  marks <- xml2::xml_find_all(layer, ".//*[not(self::g or ancestor-or-self::defs)]")
  if (length(marks) == 0) return()
  shape <- xml2::xml_name(marks)
  heads <- entry$arrow & seq_along(marks) %% 2 == 0
  motion <- switch(entry$how,
    pop = ifelse(shape == "text", "fade", "pop"),
    grow = ifelse(grepl("center$", entry$origin), "grow-x", "grow-y"),
    draw = ifelse(shape %in% c("line", "polyline") & !heads, "draw", "fade"),
    rep(entry$how, length(marks))
  )
  if ("draw" %in% motion && length(xml2::xml_find_all(layer, ".//*[contains(@style, 'stroke-dasharray')]"))) {
    stop("A dashed line cannot be drawn. Use \"fade\".")
  }
  offset <- if (entry$how == "move") round(origins - mark_corner(marks), 1)
  values <- list(
    delay = sprintf("%.2fs", mark_delays(shape, entry$delay)),
    duration = if (!is.null(entry$duration)) sprintf("%.2fs", entry$duration),
    origin = entry$origin,
    dx = if (!is.null(offset)) sprintf("%.1fpx", offset[, "x"]),
    dy = if (!is.null(offset)) sprintf("%.1fpx", offset[, "y"]),
    lag = if (any(heads)) ifelse(heads, sprintf("%.2fs", c(entry$duration, 0.6)[1]), NA)
  )
  values <- Filter(length, values)
  same <- vapply(values, \(value) length(unique(value)) == 1, logical(1))
  written <- Map(\(name, value) ifelse(is.na(value), "", sprintf("--%s:%s;", name, value)), names(values), values)
  add_style(layer, paste(vapply(written[same], `[`, character(1), 1), collapse = ""))
  if (!all(same)) add_style(marks, do.call(paste0, unname(written[!same])))
  moves_together <- all(same) && length(unique(motion)) == 1 && motion[1] %in% c("fade", "move")
  if (moves_together) xml2::xml_attr(layer, "class") <- motion[1]
  else xml2::xml_attr(marks, "class") <- motion
  xml2::xml_attr(marks[motion == "draw"], "pathLength") <- "1"
}
animate_plot <- function(plot, alt) {
  opts <- knitr::opts_current$get()
  drawing <- svglite::svgstring(opts$fig.width, opts$fig.height, bg = "transparent", fix_text_size = FALSE)
  tryCatch(print(plot), finally = grDevices::dev.off())
  svg <- paste(share_styles(strsplit(paste(drawing(), collapse = "\n"), "\n", fixed = TRUE)[[1]]), collapse = "\n")
  colours <- unlist(slide_palette)
  for (name in names(colours)) {
    svg <- gsub(colours[[name]], sprintf("var(--%s)", slide_variables[[name]]), svg, ignore.case = TRUE)
  }
  svg <- gsub(" font-family: [^;]+;", "", svg)
  svg <- gsub("(id='|url\\(#)cp", sprintf("\\1%s-cp", opts$label), svg)
  svg <- gsub("<text[^>]*>@@end</text>", "</g></g>", svg)
  svg <- gsub("<text[^>]*>@@from</text>", "<g data-from=''><g>", svg)
  svg <- gsub("<text[^>]*>@@([^<]*)</text>", "<g data-enter='\\1'><g>", svg)
  body <- xml2::xml_children(xml2::xml_ns_strip(xml2::read_xml(svg)))
  groups <- xml2::xml_find_all(body, ".//g[@data-enter]")
  entries <- lapply(xml2::xml_attr(groups, "data-enter"), jsonlite::fromJSON)
  steps <- sort(unique(vapply(entries, \(entry) entry$step, numeric(1))))
  for (i in seq_along(groups)) animate_marks(groups[[i]], entries[[i]], steps)
  content <- xml2::xml_find_all(body, "./*[not(self::defs[style])]")
  svg_chart("plot-chart", alt, 72 * opts$fig.height, as.character(content, options = ""), width = 72 * opts$fig.width)
}
shrinkage_plot <- function(estimates, average) {
  ggplot2::ggplot(dplyr::arrange(estimates, group), ggplot2::aes(y = group)) +
    ggplot2::geom_vline(xintercept = average, colour = mist, linetype = "dashed") +
    enter(ggplot2::geom_segment(ggplot2::aes(x = own, xend = model, yend = group), colour = moss,
                                arrow = grid::arrow(length = grid::unit(0.15, "cm"))), "draw", 2, duration = 0.9) +
    enter(ggplot2::geom_point(ggplot2::aes(x = model), colour = kingfisher, size = 2.5), "move", 2, duration = 0.9,
          from = ggplot2::aes(x = own)) +
    ggplot2::geom_point(ggplot2::aes(x = own), colour = orchid, size = 2.5) +
    ggplot2::labs(y = NULL) +
    ggplot2::theme(axis.text.y = ggplot2::element_text(size = 9))
}

no_notes <- tibble::tibble(x = numeric(), y = numeric(), label = character())
node_table <- function(...) tibble::tribble(~id, ~x, ~y, ~label, ~colour, ...)
link_table <- function(...) tibble::tribble(~from, ~to, ~label, ...)
zone_boxes <- function(zones, split) {
  tibble::tibble(xmin = c(0.05, split + 0.5), xmax = c(split, 9.95), ymin = 0.05, ymax = 4.35,
                 label_y = 4.02, label = names(zones), palette = names(slide_palette)[match(zones, slide_palette)])
}

svg_box_size <- function(label, size, pad_x, pad_y) {
  lines <- strsplit(label, "\n", fixed = TRUE)
  list(width = vapply(lines, \(l) max(systemfonts::string_width(l, family = plot_font, size = size)), numeric(1)) +
         2 * pad_x,
       height = lengths(lines) * size * svg_line_height + 2 * pad_y)
}
svg_ports <- function(nodes, links, gap) {
  pairs <- dplyr::distinct(links, from, to)
  a <- nodes[match(pairs$from, nodes$id), ]
  b <- nodes[match(pairs$to, nodes$id), ]
  dx <- b$cx - a$cx
  dy <- b$cy - a$cy
  across <- abs(dx) - (a$width + b$width) / 2 > abs(dy) - (a$height + b$height) / 2
  ends <- tibble::tibble(pair = rep(seq_len(nrow(pairs)), 2), node = c(pairs$from, pairs$to),
                         other = c(pairs$to, pairs$from), nx = c(1, -1) %x% (across * sign(dx)),
                         ny = c(1, -1) %x% ((!across) * sign(dy)))
  facing <- nodes[match(ends$other, nodes$id), ]
  ends$along <- ifelse(ends$nx != 0, facing$cy, facing$cx)
  ends <- ends |>
    dplyr::group_by(node, nx, ny) |>
    dplyr::mutate(slot = match(other, unique(other[order(along)])), slots = dplyr::n_distinct(other)) |>
    dplyr::ungroup()
  n <- nodes[match(ends$node, nodes$id), ]
  shift <- (ends$slot / (ends$slots + 1) - 0.5) * ifelse(ends$nx != 0, n$height, n$width)
  ends <- dplyr::mutate(ends, x = n$cx + nx * (n$width / 2 + gap) + (nx == 0) * shift,
                        y = n$cy + ny * (n$height / 2 + gap) + (ny == 0) * shift)
  key <- match(paste(links$from, links$to), paste(pairs$from, pairs$to))
  list(start = ends[key, ], end = ends[key + nrow(pairs), ])
}
svg_diagram <- function(zones, nodes, links, notes = no_notes, split = 6.45, captions = character(),
                        transient = FALSE, bend = 0) {
  sx <- \(x) x * 100
  sy <- \(y) (4.4 - y) * 100
  boxes <- zone_boxes(zones, split)
  if (!"step" %in% names(nodes)) nodes$step <- 1
  if (!"step" %in% names(links)) links$step <- 1
  if (!"bend" %in% names(links)) links$bend <- bend
  nodes <- dplyr::mutate(nodes, cx = sx(x), cy = sy(y), palette = names(slide_palette)[match(colour, slide_palette)],
                         as.data.frame(svg_box_size(label, 24, 18, 14)))
  source_node <- nodes[match(links$from, nodes$id), ]
  ports <- svg_ports(nodes, links, 8)
  start <- ports$start
  end <- ports$end
  reach <- 0.4 * abs((end$x - start$x) * start$nx + (end$y - start$y) * start$ny)
  lift_x <- links$bend * (end$y - start$y)
  lift_y <- -links$bend * (end$x - start$x)
  c1_x <- start$x + start$nx * reach + lift_x
  c1_y <- start$y + start$ny * reach + lift_y
  c2_x <- end$x + end$nx * reach + lift_x
  c2_y <- end$y + end$ny * reach + lift_y
  span <- sqrt((end$x - c2_x)^2 + (end$y - c2_y)^2)
  ux <- (end$x - c2_x) / span
  uy <- (end$y - c2_y) / span
  chip <- svg_box_size(links$label, 21, 11, 6)
  links <- dplyr::mutate(links, palette = source_node$palette, target = match(to, nodes$id),
                         path = sprintf("M%.1f %.1f C%.1f %.1f %.1f %.1f %.1f %.1f", start$x, start$y, c1_x, c1_y,
                                        c2_x, c2_y, end$x - 9 * ux, end$y - 9 * uy),
                         head = sprintf("%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f", end$x, end$y,
                                        end$x - 17 * ux - 8 * uy, end$y - 17 * uy + 8 * ux,
                                        end$x - 11 * ux, end$y - 11 * uy,
                                        end$x - 17 * ux + 8 * uy, end$y - 17 * uy - 8 * ux),
                         apex_x = (start$x + end$x + 3 * (c1_x + c2_x)) / 8,
                         apex_y = (start$y + end$y + 3 * (c1_y + c2_y)) / 8,
                         chip_width = chip$width, chip_height = chip$height)
  node_svg <- \(n) sprintf('<g class="node pop %s"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="10"/>%s</g>',
                            n$palette, n$cx - n$width / 2, n$cy - n$height / 2, n$width, n$height,
                            svg_text(n$cx, n$cy, n$label, "node-label"))
  link_svg <- \(l, delay) {
    target <- nodes[l$target, ]
    paste0(
      sprintf('<g class="link %s delay-%d">', l$palette, delay),
      sprintf('<path class="wire draw" pathLength="1" d="%s"/>', l$path),
      sprintf('<circle class="pulse" r="7" style="offset-path: path(\'%s\')"/>', l$path),
      sprintf('<polygon class="arrowhead fade" points="%s"/>', l$head),
      sprintf('<rect class="ping" x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="10"/>',
              target$cx - target$width / 2, target$cy - target$height / 2, target$width, target$height),
      if (nzchar(l$label)) paste0(
        sprintf('<g class="chip fade"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="8"/>',
                l$apex_x - l$chip_width / 2, l$apex_y - l$chip_height / 2, l$chip_width, l$chip_height),
        svg_text(l$apex_x, l$apex_y, l$label, "chip-label"), "</g>"),
      "</g>")
  }
  yielding <- \(svg) paste0('<g class="transient">', paste(svg, collapse = ""), "</g>")
  steps <- vapply(sort(unique(c(nodes$step, links$step))), \(s) {
    shown <- dplyr::filter(nodes, step == s)
    drawn <- dplyr::filter(links, step == s)
    delay <- 3 * (seq_len(nrow(drawn)) - (nrow(shown) == 0))
    wires <- vapply(seq_len(nrow(drawn)), \(i) link_svg(drawn[i, ], delay[i]), character(1))
    paste0(
      sprintf('<g class="step%s">', if (s > 1) " fragment custom" else ""),
      if (transient) yielding(wires) else paste(wires, collapse = ""),
      if (length(captions) > 0) yielding(svg_text(sx(boxes$xmin[1]), 480, captions[s], "diagram-caption fade")),
      paste(vapply(seq_len(nrow(shown)), \(i) node_svg(shown[i, ]), character(1)), collapse = ""),
      "</g>"
    )
  }, character(1))
  c(sprintf('<rect class="zone %s" x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="16"/>', boxes$palette,
            sx(boxes$xmin), sy(boxes$ymax),
            sx(boxes$xmax - boxes$xmin), sy(boxes$ymin) - sy(boxes$ymax)),
    svg_text(sx(boxes$xmin + 0.2), sy(boxes$label_y), boxes$label, paste("zone-label", boxes$palette)),
    svg_text(sx(notes$x), sy(notes$y), notes$label, "note diagram-note"),
    steps)
}

qr_for <- function(url) {
  file <- tempfile(fileext = ".svg")
  qrcode::generate_svg(qrcode::qr_code(url), filename = file, foreground = qr_dark, background = qr_light, show = FALSE)
  xfun::base64_uri(file)
}

lecture_file <- sub("\\..*$", ".html", basename(knitr::current_input()))
lecture_number <- if (grepl("^[0-9]{2}_", lecture_file)) as.integer(substr(lecture_file, 1, 2)) else 0L
lecture_count <- if (lecture_number > 0) length(list.files(pattern = "^[0-9]{2}_.*\\.qmd$")) else 0L
lecture_label <- if (lecture_number > 0) sprintf('"Lecture %d of %d"', lecture_number, lecture_count) else "none"
slides_url <- paste0("https://mcanzi.de/", slide_repo, "/", lecture_file)
qr_uri <- qr_for(slides_url)

if (identical(knitr::pandoc_to(), "revealjs")) {
  knitr::knit_hooks$set(document = function(x) {
    deck <- knitr::knit_global()
    style <- sprintf(paste0('<style>:root { --qr: url("%s"); --qr-label: "mcanzi.de/\\200B %s"; --lecture: %s; ',
                            '--lecture-number: %d; --lecture-count: %d; }</style>'),
                     deck$qr_uri, slide_repo, deck$lecture_label, deck$lecture_number, deck$lecture_count)
    c(x, "", "```{=html}", style, "```", "")
  })
}
