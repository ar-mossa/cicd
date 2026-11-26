# Runs all tests in tests/testthat/.
# Use it locally:   Rscript run_tests.R
# If any test fails, R exits with an error, which makes GitHub Actions fail.

testthat::test_dir("tests/testthat", stop_on_failure = TRUE)
