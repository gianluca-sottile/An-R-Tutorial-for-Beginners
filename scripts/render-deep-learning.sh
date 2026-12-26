#!/usr/bin/env bash
# Executes the deep-learning lessons (61-66) and stores their results in _freeze/.
# Run it on a computer with R and Quarto, from any folder:
#   bash scripts/render-deep-learning.sh            # all six lessons
#   bash scripts/render-deep-learning.sh 62 64      # only some of them
set -u
export LC_TIME=en_US.UTF-8   # English month names in the figures
cd "$(dirname "$0")/.." || exit 1

echo "== 1. R packages"
Rscript -e '
  options(repos = c(CRAN = "https://cloud.r-project.org"))
  pkgs <- c("keras3", "reticulate", "tsibbledata", "Matrix", "glmnet", "xgboost",
            "dplyr", "tidyr", "readr", "tibble", "ggplot2", "patchwork",
            "here", "knitr", "rmarkdown")
  new <- setdiff(pkgs, rownames(installed.packages()))
  # lesson 62 uses xgb.params(), which older versions of xgboost do not have
  if (!"xgboost" %in% new && !"xgb.params" %in% getNamespaceExports("xgboost"))
    new <- c(new, "xgboost")
  if (length(new) > 0) install.packages(new)
  stopifnot(all(pkgs %in% rownames(installed.packages())))
' || { echo "STOP: some R packages could not be installed."; exit 1; }

echo "== 2. Keras (the first time this downloads several hundred MB)"
Rscript -e '
  source("_common.R")
  if (!keras_ready()) quit(status = 1)
  library(keras3)
  m <- keras_model_sequential(input_shape = 2) |> layer_dense(units = 1)
  cat("Keras works, backend:", config_backend(), "\n")
' || { echo "STOP: Keras does not work. In R, run keras3::install_keras() and try again.";
       echo "Nothing has been changed."; exit 1; }

echo "== 3. Lessons"
failed=0
for id in "${@:-6}"; do
  for f in lessons/13-deep-learning/"$id"*.qmd; do
    start=$(date +%s)
    if quarto render "$f"; then
      name=$(basename "$f" .qmd)
      json="_freeze/lessons/13-deep-learning/$name/execute-results/html.json"
      # the introduction of each lesson contains the words once
      n=$(grep -o '\*not computed\*' "$json" | wc -l)
      if [ "$n" -gt 1 ]; then echo "PROBLEM: $name was rendered without keras"; failed=1
      else echo "OK: $name ($(( $(date +%s) - start )) s)"; fi
    else
      echo "PROBLEM: $f"; failed=1
    fi
  done
done

if [ "$failed" -eq 0 ]; then echo "== FINISHED: everything is fine"
else echo "== FINISHED WITH PROBLEMS: see the lines above"; fi
exit "$failed"
