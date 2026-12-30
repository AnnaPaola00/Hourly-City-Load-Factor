# Hourly City Load Factor

Bayesian analysis of the hourly electricity load factor of Tetouan (Morocco) in 2017, using Beta mixture models fitted by MCMC in JAGS.

The load factor compares the city's average power in one hour with the peak of the same day. Its distribution has several modes, so a single Beta model cannot describe it. We select a mixture of four Beta components, interpret them as load regimes of the day (night, day, evening transition, evening peak), and model how likely each regime is at each hour.

Project for the course *Bayesian Learning and Monte Carlo Simulation* (Prof. Federico Bassetti), Politecnico di Milano.

![Posterior predictive density of the four-component mixture over the histogram of the load factor](docs/images/posterior_predictive.png)

## Data

For day `d` and hour `h`, the load factor is the hourly mean of the city-wide active power divided by the daily peak:

```
LF(d, h) = P(d, h) / max_h' P(d, h')
```

`Data/hourly_load_factor.csv` has 2,000 observations and three columns: `date`, `hour` (0 to 23) and `load_factor`. They cover 362 days, with about 5.5 observed hours per day. Values are clamped to (0.001, 0.999), so that the Beta log-density stays finite.

## Method

1. **Exploratory analysis.** The average load factor is lowest at 6:00 and highest at 20:00.
2. **Models.** A single Beta model and Beta mixtures with H = 2 to 5 components, each fitted in JAGS with 3 chains (2,000 adaptation, 5,000 burn-in and 10,000 sampling iterations, thinning 5).
3. **Model selection.** WAIC computed with the `loo` package, followed by posterior predictive checks.
4. **Regime assignment.** Components are sorted by their mean to resolve label switching, then each observation goes to its most probable component (MAP).
5. **Regime by hour.** A Bayesian multinomial logistic regression links the regimes to the hour of the day through K Fourier harmonics, with weakly informative Student-t priors.

## Results

| H | Model | WAIC | ΔWAIC |
|---|---|---:|---:|
| 1 | Single Beta | −1634.18 | 1486.38 |
| 2 | Beta mixture | −2689.29 | 431.27 |
| 3 | Beta mixture | −3065.88 | 54.68 |
| **4** | **Beta mixture (selected)** | **−3120.56** | **0** |
| 5 | Beta mixture | −3119.72 | 0.84 |

H = 4 and H = 5 are almost equivalent by WAIC, so we keep the simpler model. The four component means are about 0.56 (night), 0.74 (day), 0.85 (evening transition) and 0.97 (evening peak).

For the hourly model we chose K = 3. DIC keeps decreasing up to K = 5, but more slowly after K = 3, so this is a compromise between fit and simplicity. The predicted regime probabilities closely follow the observed fractions.

![Regime fractions by hour: observed on the left, predicted by the hourly model with K = 3 on the right](docs/images/regimes_by_hour.png)

Clusters 1 to 4 are night, day, evening transition and evening peak.

## Limitations

- Dividing by the daily peak creates a pile-up of values at the upper bound, which would be better modelled as a separate point mass.
- Only part of each day is observed, so the analysis does not model the time series within a day.
- The regime labels are treated as observed in the hourly model. A joint model would propagate their uncertainty.

## Repository structure

| Path | Content |
|---|---|
| `Scripts/01_data_analysis.Rmd` | Exploratory analysis |
| `Scripts/02_Jags_models.Rmd` | Fits the single Beta and the mixture models |
| `Scripts/03_model_selection.Rmd` | WAIC comparison and posterior predictive checks |
| `Scripts/04_components_classification.Rmd` | Regime assignment and hourly model |
| `Scripts/functions.R` | Shared functions |
| `Data/` | Dataset |
| `Output/` | Figures, tables and saved models |
| `docs/images/` | Images used in this README |
| `presentation.pptx` | Project presentation |

## How to run

You need R, RStudio and [JAGS](https://mcmc-jags.sourceforge.io/), plus these R packages:

```r
install.packages(c("rjags", "coda", "loo", "rmarkdown", "rstudioapi"))
```

Open `Hourly-City-Load-Factor.Rproj` in RStudio, so that the relative paths work, and run the notebooks in `Scripts/` in numerical order. The fitted mixture models are already in `Output/saved_models/`, so you can skip notebook 02 and start from 03. Notebook 04 fits the hourly model again.

## Authors

- [Anna Paola Izzo](https://github.com/AnnaPaola00)
- [Jasmin Spinetto](https://github.com/JasminSpinetto)
- Amirali Moradmand
- Gines Lara Carlo Aspren
