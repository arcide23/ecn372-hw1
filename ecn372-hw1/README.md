# lecture-08

Lecture materials for **cross-validation** in R using `tidymodels` and `rsample`.

## Contents

- **2-fold cross-validation**: data split into 2 folds; two fits, each with one fold held out.
- **Leave-one-out (n-fold) cross-validation**: each observation is held out once (n folds).
- **K-fold cross-validation**: with **k = 5** and **k = 10**; common default choices for model assessment.

The script fits one linear model (OLS with all allowed predictors) and compares CV performance estimates across these resampling schemes.

## How to run

From the project root, run:

Outputs (figures) are written to `output/figures/`.

## Dependencies

- **tidymodels** (includes `rsample`, `parsnip`, `recipes`, `workflows`, `yardstick`)

Install from CRAN if needed; the script will attempt to install `tidymodels` and `rsample` if they are missing.
