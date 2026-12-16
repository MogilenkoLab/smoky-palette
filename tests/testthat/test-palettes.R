is_hex <- function(x) all(grepl("^#[0-9A-F]{6}$", x))

test_that("all palettes are valid, unique hex colours", {
  for (nm in names(smoky_palettes)) {
    pal <- smoky_palettes[[nm]]
    expect_true(is_hex(pal), info = nm)
    expect_equal(anyDuplicated(pal), 0L, info = nm)
  }
  expect_length(smoky_palettes$smoky5, 5)
  expect_length(smoky_palettes$smoky7, 7)
  expect_length(smoky_palettes$smoky13, 13)
})

test_that("qualitative palettes are nested", {
  expect_equal(smoky_palettes$smoky5, smoky_palettes$smoky7[1:5])
  expect_equal(smoky_palettes$smoky7, smoky_palettes$smoky13[1:7])
  expect_equal(smoky_palettes$smoky13, unname(smoky_colors))
  expect_identical(smoky_colours, smoky_colors)
})

test_that("smoky_pal returns the requested number of colours", {
  expect_equal(as.character(smoky_pal("smoky5")), smoky_palettes$smoky5)
  expect_length(smoky_pal("smoky13", 9), 9)
  expect_length(smoky_pal("haze", 3), 3)
  expect_length(smoky_pal("ridge", 101), 101)
  expect_true(is_hex(smoky_pal("ember", 50)))
  expect_equal(as.character(smoky_pal("smoky7", direction = -1)),
               rev(smoky_palettes$smoky7))
  expect_s3_class(smoky_pal("moss"), "smoky_palette")
})

test_that("smoky_pal rejects bad input", {
  expect_error(smoky_pal("nope"), "Unknown palette")
  expect_error(smoky_pal("smoky5", 6), "smoky13")
  expect_error(smoky_pal("smoky13", 14), "13 groups")
  expect_error(smoky_pal("haze", 0), "positive")
  expect_error(smoky_pal("haze", direction = 2), "direction")
})

test_that("sequential palettes run light to dark and ridge is symmetric", {
  lum <- function(x) {
    rgb <- grDevices::col2rgb(x) / 255
    lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
    colSums(lin * c(0.2126, 0.7152, 0.0722))
  }
  for (nm in c("haze", "ember", "moss")) {
    expect_true(all(diff(lum(smoky_pal(nm, 64))) < 0), info = nm)
  }
  r <- lum(smoky_pal("ridge", 101))
  expect_equal(which.max(r), 51L)
  expect_true(all(diff(r[1:51]) > 0))
  expect_true(all(diff(r[51:101]) < 0))
})

test_that("swatches draw without error", {
  f <- tempfile(fileext = ".pdf")
  grDevices::pdf(f)
  on.exit({ grDevices::dev.off(); unlink(f) })
  expect_silent(plot(smoky_pal("smoky13")))
  expect_silent(plot(smoky_pal("haze", 100)))
  expect_silent(show_smoky())
  expect_silent(show_smoky("ridge"))
})
