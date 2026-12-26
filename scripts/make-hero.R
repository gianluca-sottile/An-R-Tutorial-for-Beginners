# make-hero.R -----------------------------------------------------------------
# Draws images/hero-penguins.svg, the figure on the home page: real data
# (penguins, R >= 4.5), a fitted line and its 95% prediction band.
# Run from the project root:  Rscript scripts/make-hero.R
# The SVG is written by hand so that it stays small and readable, and so that
# its mid-tone colours work on both the light and the dark theme.

d <- na.omit(penguins[, c("species", "flipper_len", "body_mass")])
m <- lm(body_mass ~ flipper_len, data = d)

w <- 420; h <- 300; left <- 14; right <- 406; top <- 14; bottom <- 262
sx <- \(x) round(left + (x - 170) / (233 - 170) * (right - left), 1)
sy <- \(y) round(bottom - (y - 2150) / (6500 - 2150) * (bottom - top), 1)

grid <- data.frame(flipper_len = seq(171, 232, length.out = 30))
band <- predict(m, grid, interval = "prediction")
gx <- sx(grid$flipper_len)
polygon <- paste(c(paste(gx, sy(band[, "upr"]), sep = ","),
                   rev(paste(gx, sy(band[, "lwr"]), sep = ","))),
                 collapse = " ")

cols <- c(Adelie = "#E8733C", Chinstrap = "#8B5CF6", Gentoo = "#12A594")
points <- unlist(lapply(names(cols), \(s) {
  k <- d[d$species == s, ]
  c(sprintf('<g fill="%s" fill-opacity=".62">', cols[[s]]),
    unique(sprintf('<circle cx="%s" cy="%s" r="3.4"/>',
                   sx(k$flipper_len), sy(k$body_mass))),
    "</g>")
}))

svg <- c(
  sprintf(paste0('<svg xmlns="http://www.w3.org/2000/svg" ',
                 'viewBox="0 0 %d %d" width="%d" height="%d">'), w, h, w, h),
  sprintf('<polygon points="%s" fill="#4C86DB" fill-opacity=".14"/>', polygon),
  points,
  sprintf(paste0('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#3B7BDB" ',
                 'stroke-width="3" stroke-linecap="round"/>'),
          gx[1], sy(band[1, "fit"]), gx[30], sy(band[30, "fit"])),
  sprintf(paste0('<path d="M%d %d H%d" stroke="#8A94A6" stroke-opacity=".6" ',
                 'stroke-width="1.5"/>'), left, bottom, right),
  sprintf(paste0('<text x="%d" y="%d" fill="#7B8699" font-size="14" ',
                 'font-family="ui-monospace, Menlo, Consolas, monospace">',
                 'lm(body_mass ~ flipper_len)</text>'), left, h - 12),
  "</svg>"
)
writeLines(svg, "images/hero-penguins.svg")
