# Runs the whole pipeline from start to finish.
# Use it locally:   Rscript run_pipeline.R
# GitHub Actions runs exactly the same command.

source("R/01_prepare_data.R")
source("R/02_train_model.R")
source("R/03_evaluate_model.R")

cat("\nPipeline finished.\n")
