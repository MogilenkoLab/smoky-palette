need_ggplot2 <- function() {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("The 'ggplot2' package is needed for Smoky scales. ",
         "Install it with install.packages(\"ggplot2\").", call. = FALSE)
  }
}

#' Smoky colour scales for ggplot2
#'
#' `scale_*_smoky_d()` are for discrete variables and `scale_*_smoky_c()` for
#' continuous ones.
#'
#' The discrete scales default to the qualitative colours. Because `smoky5`,
#' `smoky7` and `smoky13` are nested, the default simply takes as many colours
#' as there are groups (up to 13), and a group keeps its colour if groups are
#' added later. Pass a sequential palette (`"haze"`, `"ember"`, `"moss"`) for
#' ordered factors.
#'
#' @param palette Palette name; see [smoky_palettes]. Discrete scales default
#'   to `"smoky13"`, continuous scales to `"haze"`.
#' @param direction `1` for the stored order, `-1` to reverse it.
#' @param ... Passed on to [ggplot2::discrete_scale()] or
#'   [ggplot2::scale_colour_gradientn()], for example `name`, `labels`,
#'   `limits` or `na.value`.
#' @param aesthetics Aesthetics the scale applies to.
#'
#' @return A ggplot2 scale.
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#'
#' ggplot(iris, aes(Sepal.Length, Petal.Length, colour = Species)) +
#'   geom_point() +
#'   scale_colour_smoky_d()
#'
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_smoky_c("ember")
#'
#' # Diverging: centre the scale on the midpoint with symmetric limits
#' ggplot(mtcars, aes(wt, mpg, colour = scale(qsec)[, 1])) +
#'   geom_point(size = 3) +
#'   scale_colour_smoky_c("ridge", limits = c(-3, 3), name = "qsec (z)")
#' @name scale_smoky
NULL

smoky_discrete_pal <- function(palette, direction) {
  smoky_pal(palette, 1)  # validate the name early
  function(n) {
    if (n == 0) return(character())
    as.character(smoky_pal(palette, n, direction = direction))
  }
}

#' @rdname scale_smoky
#' @export
scale_colour_smoky_d <- function(palette = "smoky13", direction = 1, ...,
                                 aesthetics = "colour") {
  need_ggplot2()
  ggplot2::discrete_scale(aesthetics,
                          palette = smoky_discrete_pal(palette, direction),
                          ...)
}

#' @rdname scale_smoky
#' @export
scale_fill_smoky_d <- function(palette = "smoky13", direction = 1, ...,
                               aesthetics = "fill") {
  scale_colour_smoky_d(palette, direction, ..., aesthetics = aesthetics)
}

#' @rdname scale_smoky
#' @export
scale_colour_smoky_c <- function(palette = "haze", direction = 1, ...,
                                 aesthetics = "colour") {
  need_ggplot2()
  cols <- as.character(smoky_pal(palette, 256, type = "continuous",
                                 direction = direction))
  ggplot2::scale_colour_gradientn(colours = cols, ...,
                                  aesthetics = aesthetics)
}

#' @rdname scale_smoky
#' @export
scale_fill_smoky_c <- function(palette = "haze", direction = 1, ...,
                               aesthetics = "fill") {
  scale_colour_smoky_c(palette, direction, ..., aesthetics = aesthetics)
}

#' @rdname scale_smoky
#' @export
scale_color_smoky_d <- scale_colour_smoky_d

#' @rdname scale_smoky
#' @export
scale_color_smoky_c <- scale_colour_smoky_c
