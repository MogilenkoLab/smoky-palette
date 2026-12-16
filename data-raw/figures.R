# Builds the README figures in man/figures/.
# Not part of the installed package. Needs: ggplot2, patchwork, ragg, colorspace.

devtools::load_all(quiet = TRUE)
library(ggplot2)
library(patchwork)

out <- function(f) file.path("man", "figures", f)
ink <- function(cols) smokypalette:::label_ink(cols)

# ---- 1. palette overview ---------------------------------------------------
ragg::agg_png(out("palettes.png"), 2000, 1500, res = 220)
layout(matrix(1:7), heights = c(1.5, 1.5, 1.9, 1, 1, 1, 1))
par(mar = c(0.4, 5.5, 0.4, 0.5), family = "sans")
for (nm in names(smoky_palettes)) {
  qual <- nm %in% c("smoky5", "smoky7", "smoky13")
  cols <- if (qual) smoky_palettes[[nm]] else as.character(smoky_pal(nm, 256))
  n <- length(cols)
  gap <- if (qual) 0.025 else 0
  plot(NA, xlim = c(0, n), ylim = c(0, 1), axes = FALSE, xlab = "", ylab = "",
       xaxs = "i", yaxs = "i")
  rect(seq_len(n) - 1 + gap, 0, seq_len(n) - gap, 1, col = cols, border = NA)
  mtext(nm, 2, las = 1, line = 0.6, cex = 0.75)
  if (qual) {
    lab <- names(smoky_colors)[seq_len(n)]
    if (nm == "smoky13") lab <- sub("rhododendron", "rhodo-\ndendron", lab)
    text(seq_len(n) - 0.5, 0.62, lab, col = ink(cols), cex = if (n > 7) 0.62 else 0.8)
    text(seq_len(n) - 0.5, if (n > 7) 0.25 else 0.32, cols, col = ink(cols),
         cex = if (n > 7) 0.5 else 0.65)
  }
}
dev.off()

# ---- 2. colour-vision-deficiency simulation --------------------------------
sims <- list("normal vision" = identity, deuteranopia = colorspace::deutan,
             protanopia = colorspace::protan, tritanopia = colorspace::tritan)
ragg::agg_png(out("cvd.png"), 2000, 720, res = 220)
par(mfrow = c(1, 3), mar = c(0.3, 0.3, 1.6, 0.3), oma = c(0, 6.5, 0, 0))
for (nm in c("smoky5", "smoky7", "smoky13")) {
  cols <- smoky_palettes[[nm]]
  n <- length(cols)
  plot(NA, xlim = c(0, n), ylim = c(0, 4), axes = FALSE, xlab = "", ylab = "",
       xaxs = "i", yaxs = "i")
  title(nm, font.main = 1, cex.main = 1, adj = 0, line = 0.5)
  for (k in seq_along(sims)) {
    rect(seq_len(n) - 1 + 0.03, 4 - k + 0.06, seq_len(n) - 0.03, 5 - k - 0.06,
         col = sims[[k]](cols), border = NA)
    if (nm == "smoky5") {
      mtext(names(sims)[k], 2, at = 4.5 - k, las = 1, line = 0.4, cex = 0.62)
    }
  }
}
dev.off()

# ---- 3. example figures ----------------------------------------------------
theme_set(
  theme_minimal(base_size = 9) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = "grey92", linewidth = 0.3),
          axis.line = element_line(colour = "grey35", linewidth = 0.3),
          axis.ticks = element_line(colour = "grey35", linewidth = 0.3),
          plot.title = element_text(size = 9, face = "bold"),
          plot.title.position = "plot",
          legend.key.size = unit(0.75, "lines"),
          legend.title = element_text(size = 8),
          legend.text = element_text(size = 7.5))
)

peng <- na.omit(datasets::penguins[, c("species", "flipper_len", "body_mass")])
p1 <- ggplot(peng, aes(flipper_len, body_mass / 1000, colour = species,
                       shape = species)) +
  geom_point(size = 1.5, alpha = 0.85) +
  scale_colour_smoky_d() +
  labs(title = "3 groups: first colours of smoky5", x = "Flipper length (mm)",
       y = "Body mass (kg)", colour = NULL, shape = NULL) +
  theme(legend.position = "inside", legend.position.inside = c(0.2, 0.85))

p2 <- ggplot(diamonds, aes(carat, colour = cut)) +
  geom_density(linewidth = 0.7, key_glyph = "path") +
  scale_x_log10() +
  scale_colour_smoky_d("smoky5") +
  labs(title = "5 groups: smoky5", x = "Carat (log scale)", y = "Density",
       colour = NULL)

p3 <- ggplot(mpg, aes(reorder(class, hwy, median), hwy, fill = class)) +
  geom_boxplot(linewidth = 0.3, outlier.size = 0.6, colour = "grey20",
               show.legend = FALSE) +
  scale_fill_smoky_d("smoky7") +
  labs(title = "7 groups: smoky7", x = NULL, y = "Highway miles per gallon") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1),
        panel.grid.major.x = element_blank())

tx <- subset(txhousing, !is.na(sales))
top <- names(sort(tapply(tx$sales, tx$city, sum), decreasing = TRUE))[1:13]
tx <- aggregate(sales ~ city + year, subset(tx, city %in% top & year < 2015), sum)
tx$city <- factor(tx$city, levels = top)
p4 <- ggplot(tx, aes(year, sales / 1000, fill = city)) +
  geom_area(colour = "white", linewidth = 0.2) +
  scale_fill_smoky_d("smoky13") +
  labs(title = "13 groups: smoky13", x = NULL,
       y = "Home sales (thousands per year)", fill = NULL) +
  guides(fill = guide_legend(ncol = 2)) +
  theme(legend.key.size = unit(0.6, "lines"), legend.text = element_text(size = 6.5))

p5 <- ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_smoky_c("haze") +
  coord_cartesian(expand = FALSE) +
  labs(title = "Sequential: haze", x = "Waiting time (min)",
       y = "Eruption time (min)", fill = "Density")

cm <- cor(mtcars)
ord <- hclust(as.dist(1 - cm))$order
cd <- as.data.frame(as.table(cm[ord, ord]))
p6 <- ggplot(cd, aes(Var1, Var2, fill = Freq)) +
  geom_tile(colour = "white", linewidth = 0.4) +
  scale_fill_smoky_c("ridge", limits = c(-1, 1)) +
  coord_fixed(expand = FALSE) +
  labs(title = "Diverging: ridge", x = NULL, y = NULL, fill = "Pearson r") +
  theme(axis.line = element_blank(), axis.ticks = element_blank(),
        axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

ggsave(out("examples.png"), (p1 + p2) / (p3 + p4) / (p5 + p6),
       width = 8.2, height = 9.6, dpi = 220, device = ragg::agg_png, bg = "white")

# Same figure through a deuteranopia simulation, to check it still reads.
img <- png::readPNG(out("examples.png"))
d <- dim(img)
hex <- grDevices::rgb(img[, , 1], img[, , 2], img[, , 3])
u <- unique(hex)
sim <- grDevices::col2rgb(colorspace::deutan(u))[, match(hex, u)] / 255
img[, , 1:3] <- array(t(sim), c(d[1], d[2], 3))
png::writePNG(img, out("examples-deutan.png"))
