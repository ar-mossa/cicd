# ------------------------------------------------------------------
# Step 3: Evaluate both models on the test set
#
# Writes:
#   outputs/metrics.csv          RMSE and R2 for each model
#   outputs/test_predictions.csv observed vs predicted values
#   outputs/pred_vs_obs.png      a plot of the above
# ------------------------------------------------------------------

library(ranger)
library(ggplot2)

test_data <- readRDS("data/test.rds")
lm_model <- readRDS("outputs/lm_model.rds")
rf_model <- readRDS("outputs/rf_model.rds")

# Predictions on the test set
lm_pred <- predict(lm_model, newdata = test_data)
rf_pred <- predict(rf_model, data = test_data)$predictions

observed <- test_data$log_zinc

# RMSE = typical size of the error (in log10 units)
lm_rmse <- sqrt(mean((observed - lm_pred)^2))
rf_rmse <- sqrt(mean((observed - rf_pred)^2))

# R2 = share of variance explained (1 = perfect)
total_ss <- sum((observed - mean(observed))^2)
lm_r2 <- 1 - sum((observed - lm_pred)^2) / total_ss
rf_r2 <- 1 - sum((observed - rf_pred)^2) / total_ss

metrics <- data.frame(
  model = c("linear_regression", "random_forest"),
  rmse = round(c(lm_rmse, rf_rmse), 4),
  r2 = round(c(lm_r2, rf_r2), 4)
)

print(metrics)
write.csv(metrics, "outputs/metrics.csv", row.names = FALSE)

# Observed vs predicted, in long format for plotting
predictions <- data.frame(
  model = rep(c("linear_regression", "random_forest"), each = length(observed)),
  observed = c(observed, observed),
  predicted = c(lm_pred, rf_pred)
)
write.csv(predictions, "outputs/test_predictions.csv", row.names = FALSE)

plot_pred <- ggplot(predictions, aes(x = observed, y = predicted)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(alpha = 0.7) +
  facet_wrap(~model) +
  coord_equal() +
  labs(x = "Observed log10(zinc)", y = "Predicted log10(zinc)",
       title = "Test set: observed vs predicted") +
  theme_bw()

ggsave("outputs/pred_vs_obs.png", plot_pred, width = 8, height = 4.5, dpi = 120)

cat("Saved metrics, predictions and plot to outputs/\n")
