source("glacier.R", local = environment())

apa_num <- function(x, digits = 2) sub("^(-?)0\\.", "\\1.", sprintf("%.*f", digits, x))
apa_p <- function(p) ifelse(p < .001, "< .001", paste("=", apa_num(p, 3)))

frequency_lines <- function(grid) {
  list(
    enter_by(grid, "log_freq", \(shown, step) list(
      enter(ggplot2::geom_line(ggplot2::aes(y = fit, colour = factor(log_freq)), shown, linewidth = 1.5), "draw", step,
            duration = 0.9),
      enter(ggplot2::geom_text(ggplot2::aes(y = fit, colour = factor(log_freq), label = paste("log10 frequency", log_freq)),
                               shown[shown$length == max(shown$length), ], hjust = 0, nudge_x = 0.3, size = 5),
            step = step, delay = 0.6)
    )),
    ggplot2::scale_colour_manual(values = c(kingfisher, hornbill, orchid), guide = "none")
  )
}

summary_part <- function(model, part, ...) {
  lines <- capture.output(print(summary(model), ...))
  fixed <- grep("^Fixed effects", lines)
  cat(if (part == 1) lines[seq_len(fixed - 1)] else lines[fixed:length(lines)], sep = "\n")
}
