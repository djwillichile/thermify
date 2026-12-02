# Verification and validation protocol

## Two different questions

- **Computational verification**: does the code implement the published
  equations correctly? Answered by unit tests (closed forms, numerical
  integration, independent transcriptions, block equivalence) and by
  cross-checks against `chillR` and `degday`
  (`inst/verification/verify_references.R`).
- **Empirical validation**: do the estimates agree with indices computed
  from independent observations? This requires station data and is not
  answered by any WorldClim experiment.

No claim of predictive superiority of one method over another should be
made without empirical validation.

## Empirical validation so far

thermify has been validated against observed hourly temperature in two
regions of Chile:

- 30 stations of the CEAZA-Met network in the semi-arid north (264 heat
  and 313 chill seasons, 7-2,543 m): [CEAZA-Met
  validation](https://djwillichile.github.io/thermify/articles/validation-ceaza.html);
- 12 stations of the INIA agrometeorological network in the Maule
  region, central-south (108 heat and 121 chill seasons, 116-548 m):
  [INIA
  validation](https://djwillichile.github.io/thermify/articles/validation-inia.html).

Relative bias of the season total from daily extremes (north / Maule);
the [summary across
networks](https://djwillichile.github.io/thermify/articles/validation-summary.html)
compares all methods and levels:

| Index                      | Method                 | Semi-arid north | Maule   |
|----------------------------|------------------------|-----------------|---------|
| Degree-days, base 10 degC  | average                | +5.4 %          | -1.5 %  |
|                            | Linvill reconstruction | +6.0 %          | +4.4 %  |
|                            | sine                   | +8.4 %          | +6.5 %  |
| Chilling hours, 0-7.2 degC | Linvill reconstruction | +1.0 %          | +10.2 % |
|                            | sine                   | -9.4 %          | -6.6 %  |
| Utah chill units           | Linvill reconstruction | -9.3 %          | +0.9 %  |
| Chill portions             | Linvill reconstruction | -4.3 %          | -0.7 %  |

The Linvill reconstruction is the method for chill portions and Utah
units in both regions. The bias of the daily degree-day methods and of
chilling hours depends on the climate. Monthly climatologies
underestimate chilling hours in the north and overestimate them in
Maule; WorldClim cells give large, elevation-dependent errors in the
mountainous north and much smaller ones in Maule.

## Choosing a method: what the two validations suggest

- **Chill portions and Utah units from daily extremes**: use the Linvill
  reconstruction (`hourly_method = "linvill"`, the default). Its bias
  was within ±10 % in both regions, and within ±1 % in Maule; the sine
  underestimates, by up to 44 % for Utah units in the north.
- **Degree-days from daily extremes**: the averaging method is the best
  general choice (lowest error in Maule, second to the Linvill
  reconstruction in the north); expect from about -2 % (Maule) to +5 %
  (semi-arid north). Avoid the modified average except to reproduce a
  published convention.
- **Chilling hours**: prefer chill portions where possible. Chilling
  hours depend on a fixed 0-7.2 degrees C window, and small shifts of
  the diurnal curve change the count: with the Linvill reconstruction
  their bias changed by about 9 points (daily extremes) and 60 points
  (monthly climatologies) between the two regions.
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  count them on the hourly reconstruction by default
  (`ch_methods = "hourly"`).
- **Monthly climatologies and WorldClim**: useful for regional levels,
  not for differences between nearby sites; report chill from them as
  approximate, and treat WorldClim in mountainous terrain with great
  caution.

## Verification summary

| Check | Reference | Max. abs. difference |
|----|----|----|
| Dynamic model (cumulative, lag-aligned) | chillR 0.77 | \< 1e-13 |
| Utah model | chillR 0.77 | 0 |
| Chilling hours 0-7.2 | chillR 0.77 | 0 |
| Day length | chillR 0.77 | \< 1e-14 |
| Linvill hourly (`night = "chillr"`) | chillR 0.77 | \< 1e-13 |
| GDD sine/triangle, single/double, horizontal | degday 0.4.0 (UC IPM) | \< 1e-12 |
| GDD cutoffs: horizontal, intermediate (below $`2T_u - T_b`$), vertical | UC IPM definitions (Zalom et al. 1983); worked triangle example | \< 1e-12 |
| `pchip_mp`, 365 and 366 days | tempify 0.1.6 | \< 1e-13 |

## Protocol for empirical validation with hourly stations

1.  **Data.** Stations with hourly temperature (e.g. agrometeorological
    networks such as Agromet INIA or CEAZA in Chile), at least 5
    complete years, with documented quality control. Reject days with
    more than 2 missing hours; fill isolated gaps of 1-2 hours by linear
    interpolation and report them.
2.  **Reference values.** Compute “observed” indices directly from
    hourly data: `degree_hours(by_day = TRUE)`,
    [`chill_hours_hourly()`](https://djwillichile.github.io/thermify/reference/chill_hours_hourly.md),
    [`chill_units()`](https://djwillichile.github.io/thermify/reference/chill_units.md),
    [`chill_portions()`](https://djwillichile.github.io/thermify/reference/chill_portions.md),
    over the same accumulation periods.
3.  **Estimates to evaluate.**
    1.  daily extremes from the station plus each daily method
        (analytical GDD and chilling hours; Linvill or sine
        reconstruction for Utah/Dynamic);
    2.  monthly station climatology densified with `pchip_mp_smooth`;
    3.  WorldClim cell containing the station. Level (a) isolates the
        diurnal model error, (b) adds densification error,
    4.  adds spatial interpolation error.
4.  **Metrics** per index, period and station: bias $`= \bar{e}`$, MAE,
    RMSE, relative error $`e / O`$ where $`O`$ is not near zero (not for
    Utah units, which can be zero or negative), and Pearson correlation
    across years.
5.  **Stratification.** By season (monthly), by threshold (sensitivity
    to the base temperature and chilling interval), and by geographic
    setting (coast, valley, foothills).
6.  **Spatial evaluation.** Leave-one-station-out comparison of level
    (c); map residuals against elevation and distance to the coast.
7.  **Reporting.** Report sample sizes, gaps filled, the exact package
    versions
    ([`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html),
    [`tempify_version()`](https://djwillichile.github.io/thermify/reference/tempify_version.md)),
    and uncertainty intervals (bootstrap across years).

## Implementation

A step-by-step guide for validating thermify with your own stations,
with a reproducible example, is on the package website:
<https://djwillichile.github.io/thermify/articles/validate-your-data.html>.

The protocol is implemented by three functions:

- [`prepare_station_hourly()`](https://djwillichile.github.io/thermify/reference/prepare_station_hourly.md)
  puts the record on a regular hourly grid, fills gaps of up to
  `max_gap` hours by linear interpolation and flags incomplete days;
- [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  computes the observed indices from the hourly data and the estimates
  at the daily, monthly and (optionally) gridded levels, for complete
  seasons only, and reports excluded seasons;
- [`validation_metrics()`](https://djwillichile.github.io/thermify/reference/validation_metrics.md)
  returns bias, MAE, RMSE, relative bias and correlation.

``` r

st <- prepare_station_hourly(obs$time, obs$temperature, max_gap = 2)
st
v <- validate_station(
  st, latitude = -35.97,
  gridded = list(tmin = wc_tmin_cell, tmax = wc_tmax_cell))
v$metrics      # one row per index, level and method
v$seasons      # estimate and observed value per season
v$excluded     # seasons not evaluated and why
```

At the monthly and gridded levels a single climatological estimate is
compared with every season, so the error includes interannual
variability and correlation is not defined. Daily minima taken from
hourly records can fall in the evening when the following night is
colder; this is part of the error being measured.
