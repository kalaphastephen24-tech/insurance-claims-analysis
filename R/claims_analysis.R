# Motor insurance claim cost analysis (base R only)
# Run from the project root: Rscript R/claims_analysis.R
d <- read.csv("data/claims_data.csv")
stopifnot(!anyNA(d), !anyDuplicated(d$PolicyID))
dir.create("output", showWarnings = FALSE)
predictors <- c("DriverAge", "VehicleAge", "EngineSize", "Mileage",
                "VehicleValue", "NoClaimYears")

# 1. Explore
print(summary(d[, -1]))
print(round(cor(d[, -1])[, "ClaimCost"], 3))

png("output/claim_cost_distribution.png", 800, 500, res = 110)
hist(d$ClaimCost, main = "Distribution of claim cost", xlab = "Claim cost",
     col = "steelblue", border = "white")
dev.off()

png("output/claim_cost_vs_factors.png", 1200, 800, res = 110)
par(mfrow = c(2, 3), mar = c(4, 4, 1, 1))
for (v in predictors) {
  plot(d[[v]], d$ClaimCost, xlab = v, ylab = "ClaimCost", pch = 19, col = "steelblue")
  abline(lm(d$ClaimCost ~ d[[v]]), col = "firebrick", lwd = 2)
}
dev.off()

# 2. Model
model <- lm(reformulate(predictors, "ClaimCost"), data = d)
print(summary(model))

# 3. Validate: collinearity, then leave-one-out cross-validation
vif <- sapply(predictors, function(v)
  1 / (1 - summary(lm(reformulate(setdiff(predictors, v), v), data = d))$r.squared))
print(round(vif, 2))
# EngineSize and VehicleValue are highly correlated, so keep only EngineSize
predictors <- setdiff(predictors, "VehicleValue")
model <- lm(reformulate(predictors, "ClaimCost"), data = d)
print(summary(model))
write.csv(round(coef(summary(model)), 5), "output/model_coefficients.csv")
loo_rmse <- sqrt(mean((residuals(model) / (1 - hatvalues(model)))^2))
base_rmse <- sqrt(mean((d$ClaimCost - mean(d$ClaimCost))^2)) * nrow(d) / (nrow(d) - 1)
cat("LOOCV RMSE:", loo_rmse, " Mean-only RMSE:", base_rmse, "\n")

png("output/model_diagnostics.png", 1000, 900, res = 110)
par(mfrow = c(2, 2))
plot(model)
dev.off()

d$Predicted <- round(fitted(model), 2)
d$Residual <- round(residuals(model), 2)
write.csv(d, "output/predictions.csv", row.names = FALSE)
