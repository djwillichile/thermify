# Getting started with thermify

``` r

library(thermify)
#> Loading required package: terra
```

## Architecture

`thermify` separates the stages of a thermal-index workflow so that each
can be tested and replaced independently:

![Diagram of the thermify pipeline: monthly normals are densified to
daily minimum and maximum temperatures, which are reconstructed to
hourly temperature; indices are computed from daily extremes or from
hourly temperature, then aggregated by season and written as data
frames, GeoTIFF or NetCDF with provenance.](architecture.svg)

1.  **Monthly normals** (12 values per site, or a 12-layer `SpatRaster`)
    become daily minimum and maximum temperatures with
    [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md).
2.  **Daily extremes**, observed or densified, give the daily indices
    ([`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md),
    [`chill_hours()`](https://djwillichile.github.io/thermify/reference/chill_hours.md))
    and are reconstructed to hourly temperature with
    [`hourly_temperatures()`](https://djwillichile.github.io/thermify/reference/hourly_temperatures.md).
3.  **Hourly temperature**, observed or reconstructed, gives the hourly
    indices
    ([`degree_hours()`](https://djwillichile.github.io/thermify/reference/degree_hours.md),
    [`chill_hours_hourly()`](https://djwillichile.github.io/thermify/reference/chill_hours_hourly.md),
    [`chill_units()`](https://djwillichile.github.io/thermify/reference/chill_units.md),
    [`chill_portions()`](https://djwillichile.github.io/thermify/reference/chill_portions.md)).
4.  **Seasons and aggregation**
    ([`season_days()`](https://djwillichile.github.io/thermify/reference/season_days.md),
    [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md),
    [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md))
    produce data frames, GeoTIFF or NetCDF files, with their provenance.

Scientific functions never read or write files;
[`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
and
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
orchestrate them.

## Inputs are explicit

Frequencies are never inferred from the number of values. Daily
functions take `tmin` and `tmax`; hourly functions take `temperature`;
monthly workflows are selected with `input = "monthly"`.

``` r

tmin <- c(2, 5, 9, 12)
tmax <- c(14, 19, 25, 31)
degree_days(tmin, tmax, method = "average", base = 10)
#> [1]  0.0  2.0  7.0 11.5
degree_days(tmin, tmax, method = "single_sine", base = 10)
#> [1]  1.016980  3.319749  7.106780 11.500000
chill_hours(tmin, tmax)
#> [1] 10.978366  6.227759  0.000000  0.000000
```

## Monthly climatology for one site

``` r

tmin_m <- c(11.4, 11.1, 9.2, 6.8, 5.3, 3.9, 3.1, 3.6, 4.6, 6.3, 8.4, 10.3)
tmax_m <- c(29.6, 29.2, 26.5, 21.9, 17.2, 13.9, 13.6, 15.3, 17.9, 21.2,
            24.9, 28.2)
res <- thermify(tmin_m, tmax_m, input = "monthly", latitude = -35.97,
                temporal = "native", gdd_methods = c("average", "single_sine"),
                base = c(5, 10))
#> `ch_methods` now defaults to "hourly" (thermify 0.5.0). Set `ch_methods = "sine"` for the previous estimate. This message is shown once per session.
#> `interpolation` now defaults to "pchip_mp_smooth" (thermify 0.6.0), which removes the steps at month boundaries. Set `interpolation = "pchip_mp"` for the previous estimate. This message is shown once per session.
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
```

The `daily`, `hourly` and `summary` elements are ordinary data frames:

``` r

with(res$daily, plot(date, cumsum(gdd_single_sine_b10), type = "l",
                     ylab = "Cumulative GDD base 10 (degC day)", xlab = ""))
```

![](thermify_files/figure-html/unnamed-chunk-4-1.png)

These values are **climatological estimates** for a reference 365-day
year, not observations of 2023.

## When is a requirement met?

[`threshold_date()`](https://djwillichile.github.io/thermify/reference/threshold_date.md)
accumulates daily (or hourly) values and returns the first date on which
a requirement is reached, for example a degree-day target or a
cultivar’s chill requirement. With observed daily data for a season:

``` r

dates <- seq(as.Date("2022-09-01"), as.Date("2023-04-30"), by = "day")
doy <- as.integer(format(dates, "%j"))
tmax <- 22 + 8 * cos(2 * pi * (doy - 15) / 365)
tmin <- tmax - 14
gdd <- degree_days(tmin, tmax, method = "single_sine", base = 10)
threshold_date(gdd, dates, threshold = 500)
#> [1] "2022-11-28"
```

Missing days before the threshold make the date `NA` unless
`na_action = "skip"` is chosen explicitly.

## Rasters

[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
takes two 12-layer monthly `SpatRaster` objects, or two daily series
with `input = "daily"`, and writes one multi-layer file per index
(season, annual and monthly totals), reporting progress by blocks with
elapsed and estimated remaining time (`progress = TRUE`, or
`options(thermify.progress = TRUE)`). For WorldClim 2.1 at 30
arc-seconds,
[`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md)
reads only the region of interest. See
[`vignette("cauquenes")`](https://djwillichile.github.io/thermify/articles/cauquenes.md).

## Citing thermify

If you use thermify in a publication, report or presentation, please
cite it:

``` r

citation("thermify")
```

Please also cite the original publications of the methods you use
(listed in the References of each function’s help page) and the sources
of the data, following their terms of use.
