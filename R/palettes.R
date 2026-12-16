#' Named Smoky colours
#'
#' The thirteen base colours of the package, as a named character vector of
#' hex codes. Each hue was sampled from photographs taken in the Great Smoky
#' Mountains; lightness and chroma were then tuned in OKLCH for separation.
#'
#' | name | hex | source in the photographs |
#' |---|---|---|
#' | `rust` | `#D57B3E` | iron-stained rock face |
#' | `slate` | `#345481` | wet blue-grey slate |
#' | `ochre` | `#F9B140` | yellow-orange crust on the rock |
#' | `moss` | `#656819` | haircap moss |
#' | `sky` | `#90B0EA` | sky between the clouds |
#' | `rhododendron` | `#B95D82` | rhododendron blossom |
#' | `spruce` | `#204637` | spruce and fir in shade |
#' | `haze` | `#5C97B2` | distant hazy ridgelines |
#' | `ember` | `#772000` | dark red-brown seams in the rock |
#' | `clay` | `#D3AF9A` | pale pink-tan rock |
#' | `plum` | `#4C1D4E` | purple-black shadows and new leaves |
#' | `lichen` | `#DBD3C8` | crustose lichen |
#' | `char` | `#2E2723` | black moss cushions |
#'
#' @format A named character vector of length 13.
#' @examples
#' smoky_colors["rust"]
#' plot(1:10, col = smoky_colors["slate"], pch = 19)
#' @export
smoky_colors <- c(
  rust         = "#D57B3E",
  slate        = "#345481",
  ochre        = "#F9B140",
  moss         = "#656819",
  sky          = "#90B0EA",
  rhododendron = "#B95D82",
  spruce       = "#204637",
  haze         = "#5C97B2",
  ember        = "#772000",
  clay         = "#D3AF9A",
  plum         = "#4C1D4E",
  lichen       = "#DBD3C8",
  char         = "#2E2723"
)

#' @rdname smoky_colors
#' @export
smoky_colours <- smoky_colors

#' All Smoky palettes
#'
#' A named list of the palettes in the package.
#'
#' **Qualitative** (unordered groups). The three sizes are nested: `smoky5`
#' is the first five colours of `smoky7`, which is the first seven of
#' `smoky13`, so a group keeps its colour when a figure gains more groups.
#'
#' * `smoky5` – five colours; every pair stays clearly distinct under
#'   simulated deuteranopia, protanopia and tritanopia.
#' * `smoky7` – seven colours; every pair stays distinct under simulated
#'   colour vision deficiency.
#' * `smoky13` – thirteen colours for many groups. Thirteen colours cannot
#'   all be told apart by colour alone under colour vision deficiency, so
#'   combine it with shapes, line types, facets or direct labels.
#'
#' **Sequential** (ordered or continuous values), light to dark with evenly
#' spaced lightness: `haze` (blue), `ember` (orange-brown), `moss` (green).
#'
#' **Diverging** (values around a midpoint): `ridge`, slate blue through a
#' near-white neutral to rust, with the two arms matched in lightness.
#'
#' @format A named list of character vectors of hex codes.
#' @seealso [smoky_pal()] to draw colours from a palette, [show_smoky()] to
#'   display them.
#' @examples
#' names(smoky_palettes)
#' smoky_palettes$smoky5
#' @export
smoky_palettes <- list(
  smoky5  = unname(smoky_colors[1:5]),
  smoky7  = unname(smoky_colors[1:7]),
  smoky13 = unname(smoky_colors),
  haze  = c("#ECF2FC", "#C6D6F2", "#A1BAE5", "#7F9FD3", "#6184BC",
            "#486A9F", "#325180", "#1F3A60", "#0F2440"),
  ember = c("#FAF1DC", "#EED09B", "#E2AC5E", "#D38921", "#BD6700",
            "#A24900", "#822F00", "#601A00", "#3E0900"),
  moss  = c("#F5F3DC", "#D8D7AB", "#B8BD7F", "#95A45A", "#718B42",
            "#4C7334", "#2B592C", "#0E4024", "#00271A"),
  ridge = c("#132E53", "#30507F", "#5175AD", "#7C9CD1", "#B0C5E9", "#F3EFEA",
            "#E4BD84", "#D18932", "#B35800", "#863100", "#5A0B00")
)

qualitative_names <- c("smoky5", "smoky7", "smoky13")

palette_kind <- function(name) {
  if (name %in% qualitative_names) "qualitative"
  else if (name == "ridge") "diverging"
  else "sequential"
}

#' Draw colours from a Smoky palette
#'
#' @param name Name of a palette: one of `names(smoky_palettes)`.
#' @param n Number of colours wanted. Defaults to the full palette.
#' @param type `"discrete"` takes the first `n` colours as they are;
#'   `"continuous"` interpolates `n` colours along the palette. The default
#'   is `"discrete"` for qualitative palettes and `"continuous"` for
#'   sequential and diverging ones.
#' @param direction `1` for the stored order, `-1` to reverse it.
#'
#' @return A character vector of hex codes with class `"smoky_palette"`.
#'   It can be passed anywhere R accepts colours; `plot()` draws swatches.
#' @examples
#' smoky_pal("smoky5")
#' smoky_pal("smoky13", 9)
#' smoky_pal("haze", 5)
#' image(volcano, col = smoky_pal("ember", 100, direction = -1))
#'
#' barplot(c(3, 5, 2, 6, 4), col = smoky_pal("smoky5"), border = NA)
#' @export
smoky_pal <- function(name = "smoky7", n = NULL,
                      type = c("auto", "discrete", "continuous"),
                      direction = 1) {
  type <- match.arg(type)
  if (!is.character(name) || length(name) != 1L ||
      !name %in% names(smoky_palettes)) {
    stop("Unknown palette. Choose one of: ",
         paste(names(smoky_palettes), collapse = ", "), call. = FALSE)
  }
  if (!direction %in% c(1, -1)) {
    stop("`direction` must be 1 or -1.", call. = FALSE)
  }
  pal <- smoky_palettes[[name]]
  kind <- palette_kind(name)
  if (type == "auto") {
    type <- if (kind == "qualitative") "discrete" else "continuous"
  }
  if (is.null(n)) n <- length(pal)
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 1) {
    stop("`n` must be a single positive number.", call. = FALSE)
  }
  n <- as.integer(n)

  if (type == "discrete") {
    if (n > length(pal)) {
      hint <- if (kind == "qualitative" && n <= length(smoky_colors)) {
        " Use \"smoky13\" for up to 13 groups."
      } else if (kind == "qualitative") {
        " More than 13 groups cannot be told apart by colour; use facets or labels."
      } else {
        " Use type = \"continuous\" to interpolate."
      }
      stop("Palette \"", name, "\" has ", length(pal), " colours but ", n,
           " were requested.", hint, call. = FALSE)
    }
    out <- pal[seq_len(n)]
  } else {
    out <- if (n == length(pal)) pal else
      grDevices::colorRampPalette(pal, space = "Lab")(n)
  }
  if (direction == -1) out <- rev(out)
  structure(out, class = "smoky_palette", name = name)
}

#' @export
print.smoky_palette <- function(x, ...) {
  cat("<smoky palette \"", attr(x, "name"), "\", ", length(x), " colours>\n",
      sep = "")
  print(as.character(x), quote = FALSE)
  invisible(x)
}

#' @export
plot.smoky_palette <- function(x, labels = length(x) <= 16, ...) {
  n <- length(x)
  cols <- as.character(x)
  op <- graphics::par(mar = c(0.5, 0.5, 2, 0.5))
  on.exit(graphics::par(op))
  graphics::plot(NA, xlim = c(0, n), ylim = c(0, 1), axes = FALSE,
                 xlab = "", ylab = "", xaxs = "i", yaxs = "i")
  gap <- if (n <= 16) 0.03 else 0
  graphics::rect(seq_len(n) - 1 + gap, 0, seq_len(n) - gap, 1,
                 col = cols, border = NA)
  graphics::title(main = attr(x, "name"), font.main = 1, adj = 0)
  if (labels) {
    nm <- names(smoky_colors)[match(cols, smoky_colors)]
    lab <- ifelse(is.na(nm), cols, paste0(nm, "\n", cols))
    graphics::text(seq_len(n) - 0.5, 0.5, lab, col = label_ink(cols),
                   cex = min(1, 7 / n + 0.3))
  }
  invisible(x)
}

# Black or white text, whichever reads better on each fill.
label_ink <- function(cols) {
  rgb <- grDevices::col2rgb(cols) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  lum <- colSums(lin * c(0.2126, 0.7152, 0.0722))
  ifelse(lum > 0.25, "#1A1A1A", "#FFFFFF")
}

#' Display Smoky palettes
#'
#' Draws swatches of one palette, or of every palette in the package.
#'
#' @param name Palette name, or `NULL` (the default) to show all palettes.
#' @return Called for its side effect; returns `NULL` invisibly.
#' @examples
#' show_smoky()
#' show_smoky("smoky7")
#' @export
show_smoky <- function(name = NULL) {
  if (!is.null(name)) {
    plot(smoky_pal(name))
    return(invisible(NULL))
  }
  nms <- names(smoky_palettes)
  op <- graphics::par(mfrow = c(length(nms), 1), mar = c(0.3, 5, 0.3, 0.5))
  on.exit(graphics::par(op))
  for (nm in nms) {
    qual <- palette_kind(nm) == "qualitative"
    cols <- if (qual) smoky_palettes[[nm]] else as.character(smoky_pal(nm, 256))
    n <- length(cols)
    gap <- if (qual) 0.03 else 0
    graphics::plot(NA, xlim = c(0, n), ylim = c(0, 1), axes = FALSE,
                   xlab = "", ylab = "", xaxs = "i", yaxs = "i")
    graphics::rect(seq_len(n) - 1 + gap, 0, seq_len(n) - gap, 1,
                   col = cols, border = NA)
    graphics::mtext(nm, side = 2, las = 1, line = 0.5, cex = 0.8)
  }
  invisible(NULL)
}
