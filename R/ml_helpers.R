# R/ml_helpers.R ---------------------------------------------------------------
# The small functions written step by step in lesson 44 ("The machine-learning
# workflow"), collected here so that lessons 45-49 can use them with
#   source(here::here("R", "ml_helpers.R"))
# They use base R only. Read them: nothing is hidden.

# Data -------------------------------------------------------------------------
# In this file missing values are coded "?". The event of interest ("yes" =
# survived) is the SECOND level, as glm() expects.
read_titanic <- function(path) {
  d <- read.csv(path, na.strings = c("", "NA", "?"))
  data.frame(
    survived = factor(d$survived, levels = 0:1, labels = c("no", "yes")),
    pclass   = factor(d$pclass, levels = 1:3, labels = c("1st", "2nd", "3rd")),
    sex      = factor(d$sex),
    age      = d$age,
    sibsp    = d$sibsp,
    parch    = d$parch,
    fare     = d$fare,
    embarked = factor(d$embarked)
  )
}

# Splitting --------------------------------------------------------------------
# Row numbers of the training set, sampled separately within each class
stratified_split <- function(y, prop = 0.75) {
  rows <- split(seq_along(y), y)
  picked <- lapply(rows, \(i) i[sample.int(length(i), round(prop * length(i)))])
  sort(unlist(picked, use.names = FALSE))
}

# Fold number (1, ..., v) of every row, balanced within each class
stratified_folds <- function(y, v = 5) {
  fold <- integer(length(y))
  for (i in split(seq_along(y), y)) {
    fold[i] <- sample(rep_len(seq_len(v), length(i)))
  }
  fold
}

# Preprocessing: learn on the training data, apply anywhere ---------------------
learn_fill <- function(train) {
  lapply(train, \(x) {
    if (is.numeric(x)) median(x, na.rm = TRUE) else names(which.max(table(x)))
  })
}
fill_na <- function(data, fill) {
  for (v in names(data)) data[[v]][is.na(data[[v]])] <- fill[[v]]
  data
}

# Metrics ----------------------------------------------------------------------
# AUC = probability that a random event scores higher than a random non-event
# (ties count one half); computed from ranks
auc <- function(truth, prob, event = "yes") {
  is_event <- truth == event
  n1 <- sum(is_event)
  n0 <- sum(!is_event)
  (sum(rank(prob)[is_event]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}

class_metrics <- function(truth, prob, event = "yes", threshold = 0.5) {
  y <- truth == event
  pred <- prob > threshold
  p <- pmin(pmax(prob, 1e-15), 1 - 1e-15)          # avoid log(0)
  c(roc_auc     = auc(truth, prob, event),
    accuracy    = mean(pred == y),
    sensitivity = mean(pred[y]),
    specificity = mean(!pred[!y]),
    brier       = mean((prob - y)^2),
    log_loss    = -mean(ifelse(y, log(p), log(1 - p))))
}

# One row per threshold, ready to draw a ROC curve
roc_points <- function(truth, prob, event = "yes") {
  y <- truth == event
  cuts <- c(Inf, sort(unique(prob), decreasing = TRUE))
  data.frame(threshold   = cuts,
             sensitivity = sapply(cuts, \(t) mean(prob[y] >= t)),
             specificity = sapply(cuts, \(t) mean(prob[!y] < t)))
}

# Cross-validation -------------------------------------------------------------
# `fit_predict(train, test, ...)` learns EVERYTHING it needs from `train` and
# returns the predicted probability of the event for the rows of `test`.
cv_predict <- function(data, fold, fit_predict, ...) {
  prob <- numeric(nrow(data))
  for (k in sort(unique(fold))) {
    held_out <- fold == k
    prob[held_out] <- fit_predict(data[!held_out, ], data[held_out, ], ...)
  }
  prob
}

# Metrics in each fold, then their mean and standard error
cv_scores <- function(truth, prob, fold) {
  t(sapply(split(seq_along(fold), fold),
           \(i) class_metrics(truth[i], prob[i])))
}
cv_summary <- function(scores) {
  data.frame(mean = colMeans(scores),
             std_err = apply(scores, 2, sd) / sqrt(nrow(scores)))
}

# Repeat the cross-validation for every row of a grid of tuning parameters
tune_cv <- function(grid, data, fold, fit_predict, outcome = "survived") {
  res <- lapply(seq_len(nrow(grid)), \(i) {
    prob <- do.call(cv_predict,
                    c(list(data, fold, fit_predict), as.list(grid[i, ])))
    s <- cv_summary(cv_scores(data[[outcome]], prob, fold))
    data.frame(roc_auc = s["roc_auc", "mean"],
               std_err = s["roc_auc", "std_err"],
               brier   = s["brier", "mean"])
  })
  cbind(grid, do.call(rbind, res))
}

# Variable importance ----------------------------------------------------------
# Bar chart of the importance stored in a ranger fit (importance = "impurity" or
# "permutation") or of the gain of an xgboost fit
plot_importance <- function(model, n = 10) {
  if (inherits(model, "ranger")) {
    imp <- model$variable.importance
    label <- paste0("Importance (", model$importance.mode, ")")
  } else {
    tab <- xgboost::xgb.importance(model = model)
    imp <- setNames(tab$Gain, tab$Feature)
    label <- "Importance (gain)"
  }
  d <- data.frame(variable = names(imp), importance = unname(imp))
  d <- head(d[order(-d$importance), ], n)
  ggplot2::ggplot(d, ggplot2::aes(importance, reorder(variable, importance))) +
    ggplot2::geom_col(fill = "#2160B8") +
    ggplot2::labs(x = label, y = NULL)
}

# Permutation importance for ANY model: shuffle one variable at a time and
# record how much the AUC drops. `predict_prob(data)` must return the predicted
# probability of the event.
permutation_importance <- function(predict_prob, data, outcome, nsim = 10) {
  auc_now <- auc(data[[outcome]], predict_prob(data))
  res <- lapply(setdiff(names(data), outcome), \(v) {
    drops <- replicate(nsim, {
      shuffled <- data
      shuffled[[v]] <- sample(shuffled[[v]])
      auc_now - auc(data[[outcome]], predict_prob(shuffled))
    })
    data.frame(variable = v, importance = drops)
  })
  do.call(rbind, res)
}
