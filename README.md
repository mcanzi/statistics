# Statistics

Slides and tutorials for Statistics by Dr Massimiliano Canzi, an introduction to data analysis in R for linguists. The course runs from the tidyverse and descriptive statistics to linear models, interactions, significance testing, mixed models (`lme4`) and mixed-effects logistic regression. The lectures follow Winter (2019), *Statistics for Linguists: An Introduction Using R* (Routledge), with new examples and data sets. The course is not endorsed by Winter or Routledge. From lecture 5 on, the examples use simulated linguistic data from the [`simling`](https://mcanzi.de/simling/) package, and so do most exercise sheets.

The course works on its own: start with lecture 1 and tutorial 1, which install everything it needs. It is also taught to MA students at the University of Konstanz.

| | Lecture | Winter (2019) |
|---|---|---|
| 1 | Course introduction | 1 |
| 2 | Data wrangling | 2 |
| 3 | Descriptive statistics | 3 |
| 4 | Linear models | 4 |
| 5 | Transformations | 5 |
| 6 | Multiple regression | 6 |
| 7 | Categorical predictors | 7 |
| 8 | Interactions | 8 |
| 9 | Significance testing | 9 |
| 10 | Linear mixed models | 14, 15 |
| 11 | Mixed logistic regression | 12, 15.8 |
| 12 | Power and model building | 10, 11, 16 |

The slides are online at [mcanzi.de/statistics](https://mcanzi.de/statistics/01_course_introduction.html). `docs/index.html` is the course page at [mcanzi.de/statistics](https://mcanzi.de/statistics/), which mcanzi/mcanzi.github.io builds.

## Rendering the slides

The lectures are [Quarto](https://quarto.org) revealjs decks (`source/*.qmd`). Run `quarto render` in `source` to render every lecture into `docs`, which GitHub Pages serves; `quarto render 04_linear_models.qmd`, or the Render button in RStudio, renders a single one. The options all lectures share (slide size, transitions, chunk defaults) are in `source/theme.yml`, which comes from mcanzi/theme and which `source/_quarto.yml` loads; each lecture's YAML has only its title, subtitle and footer, and the few options in which it differs. The decks use the shared theme from [mcanzi/theme](https://github.com/mcanzi/theme). The lightbulb or `T` switches between dark and light mode. The decks work offline. Headings are in Charis, text in Fira Sans and code in Fira Mono, which cover the IPA. `source/theme.R` sets the plot colours, adds the QR code and lecture number to the title slide, and defines `frames()`: in a chunk with `results: asis`, it stacks a list of ggplots on one slide, and each click shows the next one. The fonts are in `source/fonts` (declared in `source/fonts.css`) and are embedded in each HTML file, so every deck is a single file that works offline.

The slides of the tutorials are rendered by `source/tutorials/render_tutorials.qmd` with the same options and theme as the lectures.

Requires [Quarto](https://quarto.org) (bundled with RStudio), `tidyverse`, `withr` (tutorials), `palmerpenguins`, `simling`, `broom`, `lme4`, `lmerTest` and `effsize`; `svglite`, `xml2` and `jsonlite` (animated graphs); optional: `qrcode` (QR codes), `ragg` and `systemfonts` (Fira Sans in the figures).

## Tutorials

Each tutorial is one file with its solutions in `source/tutorials`, named like its lecture (`03_descriptive_statistics.qmd`). Tutorial 1 is a guided tutorial, which shows the code of every step: installing konstats, a first look at simling, and the R basics of lecture 1. Its .qmd keeps all the code (`guided: true` in its YAML header). Every solution sits in a `::: solution` block. Tutorials 1 to 10 follow lectures 1 to 10. Lecture 11 includes the logistic regression exercises. Run `quarto render render_tutorials.qmd` in `source/tutorials` to make two versions of each tutorial in `docs/tutorials`:

- `03_descriptive_statistics.qmd`, the exercise sheet for students: the same file without the solutions, with an empty chunk where each piece of solution code was. It renders to a plain page with the `darkly` theme.
- `03_descriptive_statistics.html`, the slides: a deck like the lectures, one exercise at a time, each followed by its solution.

`render_tutorials.qmd` explains how solution blocks and slide breaks work. The teaching page of mcanzi.de links each tutorial's slides and exercise sheet.

| | Tutorial | Slides | Exercise sheet |
|---|---|---|---|
| 1 | Getting started (guided) | [01_getting_started.html](https://mcanzi.de/statistics/tutorials/01_getting_started.html) | [01_getting_started.qmd](https://mcanzi.de/statistics/tutorials/01_getting_started.qmd) |
| 2 | Data wrangling | [02_data_wrangling.html](https://mcanzi.de/statistics/tutorials/02_data_wrangling.html) | [02_data_wrangling.qmd](https://mcanzi.de/statistics/tutorials/02_data_wrangling.qmd) |
| 3 | Descriptive statistics | [03_descriptive_statistics.html](https://mcanzi.de/statistics/tutorials/03_descriptive_statistics.html) | [03_descriptive_statistics.qmd](https://mcanzi.de/statistics/tutorials/03_descriptive_statistics.qmd) |
| 4 | Linear models | [04_linear_models.html](https://mcanzi.de/statistics/tutorials/04_linear_models.html) | [04_linear_models.qmd](https://mcanzi.de/statistics/tutorials/04_linear_models.qmd) |
| 5 | Transformations | [05_transformations.html](https://mcanzi.de/statistics/tutorials/05_transformations.html) | [05_transformations.qmd](https://mcanzi.de/statistics/tutorials/05_transformations.qmd) |
| 6 | Multiple regression | [06_multiple_regression.html](https://mcanzi.de/statistics/tutorials/06_multiple_regression.html) | [06_multiple_regression.qmd](https://mcanzi.de/statistics/tutorials/06_multiple_regression.qmd) |
| 7 | Categorical predictors | [07_categorical_predictors.html](https://mcanzi.de/statistics/tutorials/07_categorical_predictors.html) | [07_categorical_predictors.qmd](https://mcanzi.de/statistics/tutorials/07_categorical_predictors.qmd) |
| 8 | Interactions | [08_interactions.html](https://mcanzi.de/statistics/tutorials/08_interactions.html) | [08_interactions.qmd](https://mcanzi.de/statistics/tutorials/08_interactions.qmd) |
| 9 | Significance testing | [09_significance_testing.html](https://mcanzi.de/statistics/tutorials/09_significance_testing.html) | [09_significance_testing.qmd](https://mcanzi.de/statistics/tutorials/09_significance_testing.qmd) |
| 10 | Linear mixed models | [10_mixed_models.html](https://mcanzi.de/statistics/tutorials/10_mixed_models.html) | [10_mixed_models.qmd](https://mcanzi.de/statistics/tutorials/10_mixed_models.qmd) |

## Licence

Course materials © Massimiliano Canzi, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (see `LICENSE.md`). Code is licensed under the MIT License (see `LICENSE-CODE.md`). The fonts used in the slide theme (Charis, with fewer characters and renamed Theme Serif, Fira Sans, Fira Mono, Reenie Beanie) are licensed under the SIL Open Font License 1.1 (see `source/fonts/OFL-*.txt`). The contour lines behind the slides are drawn from the Terrain Tiles on AWS: SRTM data courtesy of the U.S. Geological Survey, and produced using Copernicus data and information funded by the European Union - EU-DEM layers.
