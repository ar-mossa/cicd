# ------------------------------------------------------------------
# Data tests: is the prepared data what we expect?
#
# here::here() always points to the project's top folder, no matter
# which folder testthat runs the tests from.
# ------------------------------------------------------------------

train_data <- readRDS(here::here("data", "train.rds"))
test_data <- readRDS(here::here("data", "test.rds"))

test_that("train and test sets have rows", {
  expect_gt(nrow(train_data), 100)
  expect_gt(nrow(test_data), 20)
})

test_that("all needed columns are present", {
  needed <- c("log_zinc", "x", "y", "dist", "elev", "om", "ffreq", "soil", "lime")
  expect_true(all(needed %in% names(train_data)))
  expect_true(all(needed %in% names(test_data)))
})

test_that("there are no missing values", {
  expect_equal(sum(is.na(train_data)), 0)
  expect_equal(sum(is.na(test_data)), 0)
})

test_that("no sample is in both train and test (no data leakage)", {
  shared_rows <- intersect(rownames(train_data), rownames(test_data))
  expect_length(shared_rows, 0)
})

test_that("values are in a physically sensible range", {
  expect_true(all(train_data$zinc > 0))
  expect_true(all(train_data$dist >= 0 & train_data$dist <= 1))
  expect_true(all(train_data$om >= 0 & train_data$om <= 100))
})

test_that("log_zinc really is log10 of zinc", {
  expect_equal(train_data$log_zinc, log10(train_data$zinc))
})
