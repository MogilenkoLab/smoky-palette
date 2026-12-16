# smokypalette

Colour palettes for scientific figures, taken from photographs of the Great
Smoky Mountains: rust-stained slate, yellow crust and pale lichen on the rock,
haircap moss, spruce, rhododendron and blue ridgelines fading into haze.

![Source photographs](man/figures/photos.jpg)

The hues come from the photographs. Lightness and chroma were then tuned in the
OKLCH colour space so that the colours separate well in print, on screen and
under colour vision deficiency (CVD).

![All palettes](man/figures/palettes.png)

## Installation

```r
# install.packages("remotes")
remotes::install_github("MogilenkoLab/smoky-palette")
```

The repository is called `smoky-palette`; the R package is `smokypalette`,
because R package names cannot contain a hyphen.

## Palettes

| Palette | Type | Use for |
|---|---|---|
| `smoky5` | qualitative, 5 | up to 5 unordered groups |
| `smoky7` | qualitative, 7 | up to 7 unordered groups |
| `smoky13` | qualitative, 13 | many groups, together with a second cue |
| `haze` | sequential, blue | continuous or ordered values |
| `ember` | sequential, orange-brown | continuous or ordered values |
| `moss` | sequential, green | continuous or ordered values |
| `ridge` | diverging, blue to rust | values around a meaningful midpoint |

The three qualitative sizes are nested: `smoky5` is the first five colours of
`smoky7`, which is the first seven of `smoky13`. A group keeps its colour when
a figure gains more groups, and the same group has the same colour across the
panels of a paper.

| # | Name | Hex | In |
|---|---|---|---|
| 1 | rust | `#D57B3E` | 5, 7, 13 |
| 2 | slate | `#345481` | 5, 7, 13 |
| 3 | ochre | `#F9B140` | 5, 7, 13 |
| 4 | moss | `#656819` | 5, 7, 13 |
| 5 | sky | `#90B0EA` | 5, 7, 13 |
| 6 | rhododendron | `#B95D82` | 7, 13 |
| 7 | spruce | `#204637` | 7, 13 |
| 8 | haze | `#5C97B2` | 13 |
| 9 | ember | `#772000` | 13 |
| 10 | clay | `#D3AF9A` | 13 |
| 11 | plum | `#4C1D4E` | 13 |
| 12 | lichen | `#DBD3C8` | 13 |
| 13 | char | `#2E2723` | 13 |

## Usage

```r
library(smokypalette)

smoky_pal("smoky5")            # five hex codes
smoky_pal("smoky13", 9)        # first nine of thirteen
smoky_pal("haze", 100)         # 100 interpolated colours
smoky_colors["rust"]           # one colour by name
show_smoky()                   # draw every palette
```

Base graphics:

```r
barplot(c(3, 5, 2, 6, 4), col = smoky_pal("smoky5"), border = NA)
image(volcano, col = smoky_pal("ember", 100, direction = -1))
```

ggplot2:

```r
library(ggplot2)

ggplot(iris, aes(Sepal.Length, Petal.Length, colour = Species)) +
  geom_point() +
  scale_colour_smoky_d()

ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_smoky_c("haze")

# Diverging: give symmetric limits so the neutral colour sits on the midpoint
ggplot(df, aes(x, y, fill = r)) +
  geom_tile() +
  scale_fill_smoky_c("ridge", limits = c(-1, 1))
```

`scale_colour_smoky_d()` and `scale_fill_smoky_d()` take as many colours as
there are groups, up to 13. `scale_colour_smoky_c()` and `scale_fill_smoky_c()`
are for continuous variables. `scale_color_*` spellings also work.

![Example figures](man/figures/examples.png)

## Colour vision deficiency

![Palettes under simulated colour vision deficiency](man/figures/cvd.png)

The table gives the smallest distance between any two colours of a palette
(Euclidean distance in OKLab × 100), for normal vision and for simulated
deuteranopia, protanopia and tritanopia (Machado et al. 2009, full severity).
As a rule of thumb, 10 or more is comfortable, 8 to 10 is adequate, and below 8
a second cue is needed.

| Palette | Normal | Deuteranopia | Protanopia | Tritanopia |
|---|---|---|---|---|
| `smoky5` | 15.0 | 14.4 | 12.0 | 11.0 |
| `smoky7` | 12.9 | 12.0 | 10.2 | 8.0 |
| `smoky13` | 9.7 | 7.2 | 7.3 | 5.6 |

Reproduce these numbers with `data-raw/validate.R`.

Here is the example figure above through a deuteranopia simulation:

![Example figures under simulated deuteranopia](man/figures/examples-deutan.png)

## Recommendations for figures

- Use `smoky5` or `smoky7` whenever the number of groups allows. Both keep
  every pair of colours apart under simulated CVD.
- `smoky13` is for cases where many groups are unavoidable. Thirteen colours
  cannot all be distinguished by colour alone under CVD, so pair it with point
  shapes, line types, facets or direct labels.
- `ochre`, `sky`, `clay` and `lichen` are light (contrast against white below
  3:1). They work well as fills. For thin lines or small points on a white
  background, draw them thicker or add a dark outline.
- Use a sequential palette for ordered or continuous data, and `ridge` only
  when the data have a meaningful midpoint (zero, a control, a reference).
- The sequential palettes have evenly spaced lightness and `ridge` has two
  arms of matched lightness, so they survive greyscale printing and do not
  suggest steps that are not in the data.

## How the palette was made

1. Pixels of three photographs were clustered in OKLab to find the dominant
   and the most vivid colours of each hue family.
2. Thirteen hue families were kept. For each, hue was confined to a narrow
   range around the photographed colour, with lightness and chroma free to
   move within a band.
3. Lightness and chroma were optimised to maximise the smallest pairwise
   distance under normal vision and three simulated colour vision
   deficiencies, jointly for the 5, 7 and 13 colour sets.
4. Sequential and diverging ramps were built in OKLCH with linear lightness,
   along the hues of the sky, rock and moss colours.

The photographed colours are muted, so the palette colours are more saturated
than the raw pixels; the hues are the photographs'.

## License

MIT
