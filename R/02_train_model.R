# ------------------------------------------------------------------
# Step 2: Train two models
#
#   1. A linear regression (a simple baseline)
#   2. A random forest (the "machine learning" model)
#
# The random forest gets the coordinates (x, y) as extra predictors,
# which is a very simple way to let it learn spatial patterns.
# ------------------------------------------------------------------

library(ranger)

train_data <- readRDS("data/train.rds")

# Model 1: linear regression baseline
lm_model <- lm(
  log_zinc ~ dist + elev + om + ffreq + soil + lime,
  data = train_data
)

print(summary(lm_model))

# Model 2: random forest
set.seed(42)
rf_model <- ranger(
  log_zinc ~ x + y + dist + elev + om + ffreq + soil + lime,
  data = train_data,
  num.trees = 1000,
  importance = "permutation"
)

print(rf_model)

# Save both models so the next script (and the tests) can use them
dir.create("outputs", showWarnings = FALSE)
saveRDS(lm_model, "outputs/lm_model.rds")
saveRDS(rf_model, "outputs/rf_model.rds")

# Save variable importance as a small table
importance_table <- data.frame(
  variable = names(rf_model$variable.importance),
  importance = rf_model$variable.importance
)
importance_table <- importance_table[order(-importance_table$importance), ]
write.csv(
  importance_table,
  "outputs/variable_importance.csv",
  row.names = FALSE
)

cat("Saved models to outputs/\n")
