# Colour-separation report for the qualitative palettes.
# Not part of the installed package. Needs: farver, colorspace.
#
# Distances are Euclidean distances in OKLab x 100, taken over ALL pairs of
# colours in a palette, for normal vision and for simulated deuteranopia,
# protanopia and tritanopia (Machado et al. 2009, severity 1).
# Rule of thumb used here: >= 10 comfortable, 8-10 adequate, < 8 needs a
# second cue (shape, line type, label).

devtools::load_all(quiet = TRUE)
library(farver)
library(colorspace)

oklab <- function(hex) convert_colour(t(col2rgb(hex)), "rgb", "oklab")
min_de <- function(hex) {
  d <- as.matrix(dist(oklab(hex))) * 100
  d[upper.tri(d)] |> min()
}
worst_pair <- function(hex, nm) {
  d <- as.matrix(dist(oklab(hex))) * 100
  d[!upper.tri(d)] <- NA
  i <- which(d == min(d, na.rm = TRUE), arr.ind = TRUE)[1, ]
  paste(nm[i], collapse = " / ")
}

for (p in c("smoky5", "smoky7", "smoky13")) {
  hex <- smoky_palettes[[p]]
  nm <- names(smoky_colors)[seq_along(hex)]
  views <- list(normal = hex, deutan = deutan(hex), protan = protan(hex),
                tritan = tritan(hex))
  cat("\n", p, "\n", sep = "")
  for (v in names(views)) {
    cat(sprintf("  %-7s min dE = %4.1f   closest: %s\n", v,
                min_de(views[[v]]), worst_pair(views[[v]], nm)))
  }
}

cat("\nOKLCH coordinates and contrast against white\n")
lch <- convert_colour(t(col2rgb(smoky_colors)), "rgb", "oklch")
print(data.frame(
  hex = smoky_colors,
  L = round(lch[, 1], 2), C = round(lch[, 2], 3), h = round(lch[, 3]),
  contrast_white = round(contrast_ratio(smoky_colors, "white"), 1)
))
