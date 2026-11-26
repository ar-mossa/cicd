# Checks code style with {lintr}. Settings live in the .lintr file.
# Use it locally:   Rscript run_lint.R
# Any style problem makes the script exit with status 1 (= CI fails).

lints <- c(
  lintr::lint_dir("R"),
  lintr::lint_dir("tests"),
  lintr::lint("run_pipeline.R"),
  lintr::lint("run_tests.R"),
  lintr::lint("run_lint.R")
)

if (length(lints) > 0) {
  print(lints)
  cat("\nFound", length(lints), "style problem(s).\n")
  quit(status = 1)
}

cat("No style problems found.\n")
