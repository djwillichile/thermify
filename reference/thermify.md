# Compute several thermal indices for one location

Integrated workflow: (optionally) densify monthly climatologies to daily
extremes, (optionally) reconstruct hourly temperatures, and compute
growing degree-days, chilling hours, Utah chill units and Dynamic model
chill portions with explicit accumulation periods.

## Usage

``` r
thermify(
  tmin = NULL,
  tmax = NULL,
  temperature = NULL,
  input = c("monthly", "daily", "hourly"),
  dates = NULL,
  year = 2023,
  latitude = NULL,
  temporal = c("auto", "tempify", "native"),
  interpolation = "pchip_mp_smooth",
  consistency = c("check", "mean_range"),
  indices = c("gdd", "ch", "cu", "cp"),
  gdd_methods = c("average", "single_sine"),
  base = c(5, 10),
  upper = NULL,
  cutoff = "horizontal",
  ch_methods = "hourly",
  ch_lower = 0,
  ch_upper = 7.2,
  hourly_method = c("linvill", "sine"),
  chill_period = c("05-01", "08-31"),
  heat_period = c("09-01", "04-30"),
  gdd_weights = NULL
)
```

## Arguments

- tmin, tmax:

  Monthly (length 12) or daily minimum and maximum temperatures in
  degrees Celsius.

- temperature:

  Hourly temperatures (degrees Celsius) when `input = "hourly"`.

- input:

  `"monthly"`, `"daily"` or `"hourly"`.

- dates:

  Dates of the daily values (required for `"daily"` and `"hourly"`).

- year:

  Reference calendar year for monthly input. Default 2023.

- latitude:

  Latitude in decimal degrees, required for the Linvill hourly model.

- temporal:

  Densification engine for monthly input: `"auto"`, `"tempify"` or
  `"native"` (see
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md)).

- interpolation:

  Densification method: `"pchip_mp_smooth"` (default), `"pchip_mp"` (the
  tempify algorithm, with small steps at month boundaries) or `"pchip"`
  (see
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md)).

- consistency:

  `"check"` or `"mean_range"` (see
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md)).

- indices:

  Any of `"gdd"`, `"ch"`, `"cu"`, `"cp"`.

- gdd_methods:

  GDD methods: `"average"`, `"modified_average"`, `"single_sine"`,
  `"single_triangle"`, `"double_sine"`, `"double_triangle"`,
  `"ensemble"` (see
  [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md))
  or `"hourly"`, which uses
  [`degree_hours()`](https://djwillichile.github.io/thermify/reference/degree_hours.md)
  on observed or reconstructed hourly temperatures.

- base:

  Lower GDD thresholds (degrees Celsius); one result per value.

- upper, cutoff:

  Upper GDD threshold and cutoff (see
  [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)).

- ch_methods:

  Chilling-hours methods: `"hourly"` (the default; counted on observed
  or reconstructed hourly temperatures), and/or `"sine"`, `"triangle"`
  (analytical estimates from daily extremes). The default was `"sine"`
  before thermify 0.5.0. Against observed hourly records, the hourly
  count (Linvill reconstruction) was within 1 % in the semi-arid north
  (sine -9 %) and +10 % in the Maule region (sine -7 %); see
  [`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md).

- ch_lower, ch_upper:

  Chilling interval (degrees Celsius).

- hourly_method:

  Hourly reconstruction, `"linvill"` or `"sine"`.

- chill_period, heat_period:

  Accumulation windows as `c("MM-DD", "MM-DD")`. Defaults are
  southern-hemisphere conventions: chill from 1 May to 31 August, heat
  from 1 September to 30 April.

- gdd_weights:

  Weights for `gdd_methods = "ensemble"`, from
  [`gdd_ensemble_weights()`](https://djwillichile.github.io/thermify/reference/gdd_ensemble_weights.md)
  (estimated from observed data for the same base and upper threshold)
  or a named numeric vector. Required by the ensemble; there are no
  default weights.

## Value

An object of class `"thermify"`: a list with `daily` (data frame of
daily temperatures and index values), `hourly` (data frame, when hourly
temperatures were used or reconstructed), `summary` (long data frame of
seasonal, annual and monthly totals with units), `config` and
`provenance`.

## Input frequency

The frequency is never inferred from the number of values; set `input`:

- `"monthly"`: `tmin`, `tmax` are 12 climatological monthly means. They
  are densified with
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md)
  for the reference `year` and treated as a closed annual cycle. Results
  are climatological estimates, not observations of `year`.

- `"daily"`: `tmin`, `tmax` are daily extremes on `dates`.

- `"hourly"`: `temperature` holds `24 * length(dates)` hourly values
  starting at hour 0 of `dates[1]`. Daily extremes are taken from the
  hourly data, and chilling and degree-hour indices use the observations
  directly.

## Examples

``` r
tmin <- c(11.4, 11.1, 9.2, 6.8, 5.3, 3.9, 3.1, 3.6, 4.6, 6.3, 8.4, 10.3)
tmax <- c(29.6, 29.2, 26.5, 21.9, 17.2, 13.9, 13.6, 15.3, 17.9, 21.2,
          24.9, 28.2)
res <- thermify(tmin, tmax, input = "monthly", latitude = -35.97,
                temporal = "native")
#> `ch_methods` now defaults to "hourly" (thermify 0.5.0). Set `ch_methods = "sine"` for the previous estimate. This message is shown once per session.
res
#> <thermify> monthly input, 365 days (climatological cycle)
#> Densification: pchip_mp_smooth via native (max |monthly mean error| = 0 degC)
#> Hourly temperatures: linvill
#>                  key aggregation  value       units
#>       gdd_average_b5      season 2833.5    degC day
#>       gdd_average_b5      annual 3386.1    degC day
#>      gdd_average_b10      season 1623.6    degC day
#>      gdd_average_b10      annual 1663.1    degC day
#>   gdd_single_sine_b5      season 2834.8    degC day
#>   gdd_single_sine_b5      annual 3409.8    degC day
#>  gdd_single_sine_b10      season 1724.6    degC day
#>  gdd_single_sine_b10      annual 1915.5    degC day
#>            ch_hourly      season 1304.0           h
#>            ch_hourly      annual 1666.0           h
#>              cu_utah      season 1866.5 chill units
#>           cp_dynamic      season   81.9    portions
head(res$daily)
#>         date doy month     tmin     tmax gdd_average_b5 gdd_average_b10
#> 1 2023-01-01   1     1 11.10136 29.28254       15.19195        10.19195
#> 2 2023-01-02   2     1 11.14375 29.33081       15.23728        10.23728
#> 3 2023-01-03   3     1 11.18444 29.37672       15.28058        10.28058
#> 4 2023-01-04   4     1 11.22326 29.42013       15.32169        10.32169
#> 5 2023-01-05   5     1 11.26006 29.46090       15.36048        10.36048
#> 6 2023-01-06   6     1 11.29466 29.49890       15.39678        10.39678
#>   gdd_single_sine_b5 gdd_single_sine_b10 ch_hourly cu_utah cp_dynamic
#> 1           15.19195            10.19195         0      NA         NA
#> 2           15.23728            10.23728         0      NA         NA
#> 3           15.28058            10.28058         0      NA         NA
#> 4           15.32169            10.32169         0      NA         NA
#> 5           15.36048            10.36048         0      NA         NA
#> 6           15.39678            10.39678         0      NA         NA
```
