test_that("discrete scales map groups to palette colours in order", {
  skip_if_not_installed("ggplot2")
  library(ggplot2)
  p <- ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) +
    geom_point() + scale_colour_smoky_d()
  cols <- unique(ggplot_build(p)$data[[1]]$colour)
  expect_equal(cols, smoky_palettes$smoky13[1:3])

  p <- ggplot(mpg, aes(class, fill = class)) + geom_bar() +
    scale_fill_smoky_d("smoky7")
  expect_equal(unique(ggplot_build(p)$data[[1]]$fill), smoky_palettes$smoky7)
})

test_that("discrete scales fail clearly with too many groups", {
  skip_if_not_installed("ggplot2")
  library(ggplot2)
  p <- ggplot(mpg, aes(class, fill = class)) + geom_bar() +
    scale_fill_smoky_d("smoky5")
  expect_error(ggplot_build(p), "smoky13")
  expect_error(scale_fill_smoky_d("nope"), "Unknown palette")
})

test_that("continuous scales build and span the palette", {
  skip_if_not_installed("ggplot2")
  library(ggplot2)
  p <- ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
    geom_raster() + scale_fill_smoky_c("ember")
  fill <- ggplot_build(p)$data[[1]]$fill
  d <- faithfuld$density
  # gradient interpolation may round a channel by one step
  near <- function(a, b) max(abs(grDevices::col2rgb(a) - grDevices::col2rgb(b)))
  expect_lte(near(fill[which.min(d)], smoky_palettes$ember[1]), 2)
  expect_lte(near(fill[which.max(d)], smoky_palettes$ember[9]), 2)
  expect_s3_class(scale_color_smoky_c("ridge", direction = -1), "Scale")
})
