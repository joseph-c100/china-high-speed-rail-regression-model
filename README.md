# China Railway Spatial Analysis

## Spatial Error Model Results

This analysis models the relationship between railway access and population density across Chinese prefectures using a spatial error model to account for spatial autocorrelation in the residuals.

### Model Specification

**Dependent variable:** Log of annual average (outcome variable)  
**Independent variables:**
- `log_pop` — log population
- `log_rrw_distance` — log distance to nearest railway

---

### Coefficients

| Variable | Estimate | Std. Error | z value | p value |
|---|---|---|---|---|
| (Intercept) | 4.3284 | 0.1202 | 36.007 | < 2.2e-16 |
| log_pop | -0.0997 | 0.0081 | -12.319 | < 2.2e-16 |
| log_rrw_distance | 0.1774 | 0.0090 | 19.744 | < 2.2e-16 |

All coefficients are highly significant (p < 2.2e-16).

### Spatial Error Parameter

| Parameter | Value |
|---|---|
| Lambda (λ) | 0.94472 |
| LR test value | 7474.9 |
| LR test p-value | < 2.22e-16 |
| Asymptotic std. error | 0.0045549 |
| z-value | 207.41 |
| Wald statistic | 43019 |

The near-unity lambda (λ = 0.945) indicates strong positive spatial autocorrelation in the error term, confirming that a spatial error model is appropriate.

### Model Fit

| Metric | Value |
|---|---|
| Log likelihood | -4914.02 |
| Sigma squared (σ²) | 0.22977 |
| Sigma (σ) | 0.47935 |
| AIC (spatial error) | 9838 |
| AIC (OLS baseline) | 17311 |
| Observations | 6257 |
| Parameters estimated | 5 |

The spatial error model (AIC = 9,838) substantially outperforms the OLS baseline (AIC = 17,311), a reduction of 7,473 points.

### Residuals

| Min | 1Q | Median | 3Q | Max |
|---|---|---|---|---|
| -3.1599 | -0.0665 | 0.0594 | 0.1912 | 1.6960 |

### Interpretation

- **Population** (`log_pop`): A 1% increase in population is associated with a ~0.10% decrease in the outcome, holding distance constant.
- **Railway distance** (`log_rrw_distance`): A 1% increase in distance to the nearest railway is associated with a ~0.18% increase in the outcome, holding population constant.
- **Spatial lag (λ)**: The strong spatial error dependence suggests that unobserved factors influencing the outcome are highly spatially clustered — neighbouring areas share common omitted influences beyond what population and railway distance capture.
