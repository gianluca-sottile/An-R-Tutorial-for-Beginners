# _common.R -------------------------------------------------------------------
# Shared set-up sourced at the top of every lesson:
#   source(here::here("_common.R"))
# It only sets *options*; every lesson still loads the packages it uses
# explicitly, so that students can copy a lesson's code and run it on its own.

options(
  digits = 4,
  pillar.sigfig = 4,
  dplyr.summarise.inform = FALSE,
  width = 80
)

# A consistent, readable look for all ggplot2 figures in the course
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::theme_set(
    ggplot2::theme_minimal(base_size = 13) +
      ggplot2::theme(
        plot.title.position = "plot",
        plot.title = ggplot2::element_text(face = "bold"),
        panel.grid.minor = ggplot2::element_blank(),
        legend.position = "bottom"
      )
  )
  # Colour-blind friendly palette (Okabe–Ito) as default for discrete scales.
  # Same colours as the original, but yellow comes last: thin yellow lines and
  # small yellow points are almost invisible on a white background.
  okabe_ito <- c("#E69F00", "#56B4E9", "#009E73", "#D55E00",
                 "#0072B2", "#CC79A7", "#999999", "#F0E442")
  options(
    ggplot2.discrete.colour = okabe_ito,
    ggplot2.discrete.fill   = okabe_ito
  )
}

# Path helper for the course data folder
data_path <- function(...) here::here("data", ...)

# Deep-learning lessons ---------------------------------------------------------
# TRUE when keras3 is installed AND a working Python backend with Keras is
# available. (keras3 has no is_keras_available(); that function belonged to the
# old 'keras' package.) Never errors: returns FALSE if anything is missing.
keras_ready <- function() {
  if (!requireNamespace("keras3", quietly = TRUE) ||
      !requireNamespace("reticulate", quietly = TRUE)) return(FALSE)
  isTRUE(tryCatch(reticulate::py_module_available("keras"),
                  error = function(e) FALSE))
}
