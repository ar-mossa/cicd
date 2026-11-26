# ------------------------------------------------------------------
# Model tests: the "quality gate".
#
# If the model gets worse than these limits, the tests fail, the
# GitHub check turns red, and the report is NOT published.
# ------------------------------------------------------------------

library(ranger)

metrics <- read.csv(here::here("outputs", "metrics.csv"))
rf_model <- readRDS(here::here("outputs", "rf_model.rds"))
test_data <- readRDS(here::here("data", "test.rds"))

rf_metrics <- metrics[metrics$model == "random_forest", ]
lm_metrics <- metrics[metrics$model == "linear_regression", ]

test_that("metrics file has one row per model", {
  expect_equal(nrow(metrics), 2)
  expect_true(all(is.finite(metrics$rmse)))
})

test_that("random forest explains at least 70 % of test variance", {
  expect_gte(rf_metrics$r2, 0.70)
})

test_that("random forest beats the linear baseline", {
  expect_lt(rf_metrics$rmse, lm_metrics$rmse)
})

test_that("predictions are on a sensible scale", {
  pred <- predict(rf_model, data = test_data)$predictions
  # log10(zinc) for river floodplain soils: roughly 1.5 to 3.5
  expect_true(all(pred > 1.5 & pred < 3.5))
})

test_that("the model can predict for a brand-new location", {
  new_site <- data.frame(
    x = 180000, y = 331000, dist = 0.2, elev = 8, om = 7,
    ffreq = factor("1", levels = c("1", "2", "3")),
    soil = factor("1", levels = c("1", "2", "3")),
    lime = factor("0", levels = c("0", "1"))
  )
  pred <- predict(rf_model, data = new_site)$predictions
  expect_length(pred, 1)
  expect_false(is.na(pred))
})
