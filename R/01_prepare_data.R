# ------------------------------------------------------------------
# Step 1: Prepare the data
#
# Dataset: "meuse" (topsoil heavy metals along the river Meuse, NL).
# It ships inside the {sp} package, so nothing has to be downloaded.
# That makes it ideal for CI: the robot always gets the same data.
#
# Goal (regression): predict log10(zinc) in mg/kg from covariates.
# ------------------------------------------------------------------
library(sp)
zincMean <- mean(soil_data$zinc)

# Load the data that comes with the sp package
data(meuse, package = "sp")

# Keep only the columns we need
# x, y  = coordinates (RD New, metres)
# dist  = normalised distance to the river (0 = at the river)
# elev  = relative elevation (m)
# om    = organic matter (%)
# ffreq = flooding frequency class (1, 2, 3)
# soil  = soil type class (1, 2, 3)
# lime  = lime class (0, 1)
soil_data <- meuse[, c(
  "zinc",
  "x",
  "y",
  "dist",
  "elev",
  "om",
  "ffreq",
  "soil",
  "lime"
)]

# Organic matter has 2 missing values: drop those rows
soil_data <- soil_data[complete.cases(soil_data), ]

# Zinc is strongly right-skewed, so we model it on the log10 scale
soil_data$log_zinc <- log10(soil_data$zinc)

cat("Rows after cleaning:", nrow(soil_data), "\n")

# Split into training (80 %) and test (20 %) sets.
# set.seed() makes the split identical every time the script runs,
# locally AND on GitHub. Reproducibility is the heart of CI.
set.seed(42)
n_rows <- nrow(soil_data)
train_rows <- sample(seq_len(n_rows), size = round(0.8 * n_rows))

train_data <- soil_data[train_rows, ]
test_data <- soil_data[-train_rows, ]

cat("Training rows:", nrow(train_data), "\n")
cat("Test rows:", nrow(test_data), "\n")

# Save the results. .rds keeps the factor columns as factors.
dir.create("data", showWarnings = FALSE)
saveRDS(train_data, "data/train.rds")
saveRDS(test_data, "data/test.rds")

cat("Saved data/train.rds and data/test.rds\n")
