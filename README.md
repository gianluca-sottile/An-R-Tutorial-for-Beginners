[![Publish site](https://github.com/gianluca-sottile/An-R-Tutorial-for-Beginners/actions/workflows/publish.yml/badge.svg)](https://github.com/gianluca-sottile/An-R-Tutorial-for-Beginners/actions/workflows/publish.yml)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/gianluca-sottile/An-R-Tutorial-for-Beginners?style=social)](https://github.com/gianluca-sottile/An-R-Tutorial-for-Beginners)

# From Data to Models with R

*A beginner's course in statistics and machine learning*

**A free, open course that takes you from your first line of R to statistical modelling and machine learning — written for students without a strong statistics background.**

🌐 **Website:** <https://gianluca-sottile.github.io/An-R-Tutorial-for-Beginners/>

- **73 lessons** in four levels: R foundations → describe & explore → uncertainty & inference → models & learning (+ optional deep learning and a capstone project)
- **360+ exercises** with hints and solutions, **130+ of them runnable in the browser** (webR) — nothing to install
- Intuition first: every statistical idea starts from a concrete problem, a plot or a simulation; formulas live in collapsible "Going deeper" boxes
- Modern, reproducible R: native pipe, tidyverse, the original modelling packages (`lme4`, `survival`, `mgcv`, `glmnet`, `ranger`, `xgboost`…) and **caret** for model comparison, Quarto, project-based workflows
- Can support a university module of up to **9 ECTS / 72 hours**
- 🇮🇹 **Italian version** of the whole course (except the optional deep-learning track): <https://gianluca-sottile.github.io/An-R-Tutorial-for-Beginners/it/>

## Course structure

| Level | Modules |
|---|---|
| 1 · R foundations | Getting started · Working with data · Programming · Data in and out |
| 2 · Describe & explore | Descriptive statistics · Visualisation |
| 3 · Uncertainty & inference | Probability & simulation · Statistical inference |
| 4 · Models & learning | Regression models · Supervised learning · Dimensionality reduction · Clustering |
| Optional | Deep learning with keras3 · Capstone project |

See the [learning path](https://gianluca-sottile.github.io/An-R-Tutorial-for-Beginners/learning-path.html) for the full list.

## For students

1. Install R (≥ 4.5) from <https://cran.r-project.org> and RStudio or Positron.
2. Install all course packages:
   ```r
   source("https://raw.githubusercontent.com/gianluca-sottile/An-R-Tutorial-for-Beginners/master/scripts/install-packages.R")
   ```
3. Start from [Start here](https://gianluca-sottile.github.io/An-R-Tutorial-for-Beginners/setup.html).

## For instructors and contributors

The site is a [Quarto](https://quarto.org) website.

Once after cloning: install the interactive-exercise extension (commit `_extensions/`) and the packages; then preview while editing and render the full site into `_site/`.

```bash
quarto add r-wasm/quarto-live
Rscript scripts/install-packages.R
quarto preview
quarto render
```

**Computations are frozen.** `execute: freeze: auto` stores every result in `_freeze/`; commit it with your `.qmd` changes. The GitHub Action (`.github/workflows/publish.yml`) then builds the site *without running R*, so heavy lessons (e.g. deep learning) only ever run on your machine.

**Deep-learning lessons (61–66)** use `freeze: true`: a full render never re-runs them. After editing one, run it on a computer with R, Quarto and Keras, then commit the lesson together with `_freeze/`:

```bash
bash scripts/render-deep-learning.sh        # all six lessons
bash scripts/render-deep-learning.sh 64     # only lesson 64
```

The script installs the missing R packages, checks that Keras works and stops without changing anything if it does not.

Repository layout:

```
_quarto.yml           site configuration, navigation
index.qmd, setup.qmd, learning-path.qmd, glossary.qmd, about.qmd
lessons/              73 lessons, one folder per module
it/                   Italian version (same file names; no deep-learning track)
assets/               theme (SCSS), custom CSS, language switch, icon tags and visit counter
_common.R             options and ggplot theme shared by all lessons
R/                    ml_helpers.R, the functions written in lesson 44 and reused later
_freeze/              stored results of every lesson (commit it)
data/                 datasets used in lessons (see data/README.md)
images/               figures, logo and Home Screen icons
scripts/              install-packages.R, render-deep-learning.sh
_legacy/              the previous R Markdown version (not rendered)
_dev/                 authoring and translation guides (not rendered)
```

Old lesson URLs (`R-course_lesson-N.html`) redirect automatically to the new pages.

## License

© Gianluca Sottile, University of Palermo. Since 2 January 2027 the course is licensed under [CC BY-NC-SA 4.0](LICENSE): you may reuse and adapt it for non-commercial purposes, with attribution and under the same license. For commercial use, write to gianluca.sottile@unipa.it.

Versions published before that date (up to commit `4b58628`) remain available under [CC BY-SA 4.0](https://github.com/gianluca-sottile/An-R-Tutorial-for-Beginners/blob/4b58628/LICENSE). Datasets and other third-party materials keep their own terms.
