# Package index

## Growing degree-days

- [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)
  : Growing degree-days from daily minimum and maximum temperatures
- [`degree_hours()`](https://djwillichile.github.io/thermify/reference/degree_hours.md)
  : Degree-hours from hourly temperatures
- [`gdd_ensemble()`](https://djwillichile.github.io/thermify/reference/gdd_ensemble.md)
  **\[experimental\]** : Growing degree-days from an ensemble of methods
- [`gdd_ensemble_weights()`](https://djwillichile.github.io/thermify/reference/gdd_ensemble_weights.md)
  **\[experimental\]** : Ensemble weights for growing degree-day methods

## Chill models

- [`chill_hours()`](https://djwillichile.github.io/thermify/reference/chill_hours.md)
  : Chilling hours estimated from daily minimum and maximum temperatures
- [`chill_hours_hourly()`](https://djwillichile.github.io/thermify/reference/chill_hours_hourly.md)
  : Chilling hours counted from hourly temperatures
- [`chill_units()`](https://djwillichile.github.io/thermify/reference/chill_units.md)
  : Utah model chill units
- [`utah_weights()`](https://djwillichile.github.io/thermify/reference/utah_weights.md)
  : Utah model hourly weights
- [`chill_portions()`](https://djwillichile.github.io/thermify/reference/chill_portions.md)
  : Dynamic model chill portions

## Temporal reconstruction

- [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md)
  : Densify monthly climatologies to daily values
- [`densify_diagnostics()`](https://djwillichile.github.io/thermify/reference/densify_diagnostics.md)
  : Diagnostics of a monthly-to-daily densification
- [`tempify_available()`](https://djwillichile.github.io/thermify/reference/tempify_available.md)
  : Is the tempify Python package available?
- [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  : Install the tempify Python backend
- [`tempify_version()`](https://djwillichile.github.io/thermify/reference/tempify_version.md)
  : Version information of the tempify backend
- [`hourly_temperatures()`](https://djwillichile.github.io/thermify/reference/hourly_temperatures.md)
  : Reconstruct hourly temperatures from daily extremes
- [`daylength()`](https://djwillichile.github.io/thermify/reference/daylength.md)
  : Astronomical day length, sunrise and sunset

## Workflows and periods

- [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  : Compute several thermal indices for one location
- [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  : Thermal indices from monthly or daily temperature rasters
- [`plot(`*`<thermify_rast>`*`)`](https://djwillichile.github.io/thermify/reference/plot.thermify_rast.md)
  [`print(`*`<thermify_rast>`*`)`](https://djwillichile.github.io/thermify/reference/plot.thermify_rast.md)
  : Plot and print the maps produced by thermify_rast()
- [`summary(`*`<thermify_rast>`*`)`](https://djwillichile.github.io/thermify/reference/summary.thermify_rast.md)
  : Spatial statistics of the maps produced by thermify_rast()
- [`season_days()`](https://djwillichile.github.io/thermify/reference/season_days.md)
  : Select the days of an accumulation period
- [`threshold_date()`](https://djwillichile.github.io/thermify/reference/threshold_date.md)
  : Date on which an accumulated index reaches a threshold

## Validation

- [`prepare_station_hourly()`](https://djwillichile.github.io/thermify/reference/prepare_station_hourly.md)
  : Prepare an hourly station record for validation
- [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  : Validate thermal-index estimates against an hourly station record
- [`validation_metrics()`](https://djwillichile.github.io/thermify/reference/validation_metrics.md)
  : Agreement metrics between estimated and observed values

## Spatial data

- [`study_window()`](https://djwillichile.github.io/thermify/reference/study_window.md)
  : Square study window around a point
- [`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md)
  : Read WorldClim 2.1 at 30 arc-seconds for a region only
- [`worldclim_future_region()`](https://djwillichile.github.io/thermify/reference/worldclim_future_region.md)
  : Read WorldClim 2.1 CMIP6 future climate for a region
- [`chelsa_region()`](https://djwillichile.github.io/thermify/reference/chelsa_region.md)
  : Read CHELSA V2.1 monthly temperature climatologies for a region
- [`worldclim_cmip6_gcms`](https://djwillichile.github.io/thermify/reference/worldclim_cmip6_gcms.md)
  : Global climate models of the WorldClim 2.1 CMIP6 projections
- [`worldclim_monthly()`](https://djwillichile.github.io/thermify/reference/worldclim_monthly.md)
  : Download (or reuse) WorldClim 2.1 monthly temperature normals
- [`check_monthly_climate()`](https://djwillichile.github.io/thermify/reference/check_monthly_climate.md)
  : Validate a pair of monthly temperature rasters
- [`cauquenes`](https://djwillichile.github.io/thermify/reference/cauquenes.md)
  : Administrative boundaries of Cauquenes (DPA 2023)
- [`cauquenes_boundary()`](https://djwillichile.github.io/thermify/reference/cauquenes_boundary.md)
  : Cauquenes boundary at a given administrative level
