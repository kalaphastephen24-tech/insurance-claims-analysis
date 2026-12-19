# Insurance Claims Analysis (R and Excel)

What drives motor insurance claim cost? An exploratory analysis and linear model on 60 policies.

## Key results
| Factor (others held constant) | Change in claim cost |
|---|---|
| Vehicle one year older | +2.06 |
| One more unit of mileage | +1.97 |
| Engine size up by 1.0 | +4.31 |
| One more no-claim year | -2.68 |
| Driver one year older | -0.35 |

- R² = 0.939 (adjusted 0.933).
- Leave-one-out cross-validation RMSE is 4.22, against 15.27 when predicting the average for everyone.
- Vehicle value was dropped: its correlation with engine size is 0.91.
- Policy 45 has the largest under-prediction (about 16) and is worth investigating.

## Files
- `data/claims_data.csv`: the input data
- `R/claims_analysis.R`: exploration, plots, model and validation (base R)
- `excel/claims_analysis.xlsx`: summary tables and charts, live `LINEST` model, claim cost calculator
- `output/`: plots, coefficients and predictions

## Run
From the project folder: `Rscript R/claims_analysis.R`

## Limitations
The sample is small and the data source and units are not documented. This models claim cost only,
not claim frequency, so it is not a full premium pricing model. The calculator should only be used
within the data ranges shown. A gamma GLM would be a sensible next step.
