# Thermal indices from monthly or daily temperature rasters

Spatial version of
[`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md).
With `input = "monthly"` (the default) `tmin` and `tmax` are 12-layer
monthly climatologies (for example WorldClim 2.1); with
`input = "daily"` they are daily series, one layer per day (for example
CR2MET or ERA5-Land daily extremes). Rasters are processed in blocks of
rows: for each block, valid cells are densified to daily values (monthly
input), hourly temperatures are reconstructed when needed, indices are
computed and only the aggregated layers are written to disk. Hourly
rasters are never held for the whole extent.

## Usage

``` r
thermify_rast(
  tmin,
  tmax,
  output_dir,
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
  gdd_weights = NULL,
  temporal_aggregation = c("season", "annual", "monthly"),
  max_cells = 2000L,
  format = "GTiff",
  keep_daily = FALSE,
  overwrite = FALSE,
  progress = getOption("thermify.progress", interactive()),
  input = c("monthly", "daily"),
  dates = NULL
)
```

## Arguments

- tmin, tmax:

  `SpatRaster` objects in degrees Celsius with identical geometry: 12
  monthly layers (January to December) for `input = "monthly"`, or one
  layer per day for `input = "daily"`.

- output_dir:

  Directory for the output files (created if needed).

- year:

  Reference calendar year for monthly input. Default 2023.

- latitude:

  Optional fixed latitude for the Linvill model. By default the latitude
  of each cell centre is used (cells are projected to EPSG:4326 when the
  CRS is not geographic).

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

- temporal_aggregation:

  Any of `"season"`, `"annual"`, `"monthly"`.

- max_cells:

  Maximum number of cells per processing block.

- format:

  `"GTiff"` and/or `"netCDF"`.

- keep_daily:

  If `TRUE`, also write the reconstructed daily `tmin` and `tmax` (365
  or 366 layers each) for diagnosis.

- overwrite:

  Overwrite existing files.

- progress:

  Show progress (blocks done, percentage, elapsed time and estimated
  time remaining). Defaults to the option `thermify.progress`, or `TRUE`
  in interactive sessions. In non-interactive runs a status line is
  written at most every 10 seconds, so logs show the process is alive.

- input:

  `"monthly"` (climatology) or `"daily"` (daily series).

- dates:

  Dates of the layers for `input = "daily"` (class Date, consecutive
  days). By default `terra::time(tmin)`.

## Value

An object of class `"thermify_rast"`: a named list of file-backed
`SpatRaster` objects, one per index key, with attribute `"provenance"`.
It has
[plot()](https://djwillichile.github.io/thermify/reference/plot.thermify_rast.md)
and [`print()`](https://rdrr.io/r/base/print.html) methods.

## Daily input

`dates` gives the date of each layer (consecutive days); when it is
`NULL`, the dates are taken from `terra::time(tmin)`. The series is not
treated as a climatological cycle: indices are accumulated over each
season in the series, and only complete seasons, years and months are
reported. With `temporal_aggregation`:

- `"season"`: one layer per complete season, `season_<year>` (the year
  in which the season starts), and `season`, their mean;

- `"annual"` (GDD and chilling hours): `annual_<year>` for each complete
  calendar year, and `annual`, their mean;

- `"monthly"`: `m01` ... `m12`, the mean total of each calendar month
  over its complete occurrences (for Utah and Dynamic models, days
  inside the chill period only). The mean layers keep
  [plot()](https://djwillichile.github.io/thermify/reference/plot.thermify_rast.md)
  and
  [summary()](https://djwillichile.github.io/thermify/reference/summary.thermify_rast.md)
  working as for monthly input. Cells with any missing day are `NA`.
  Double sine and triangle methods need the next day's minimum, so they
  are `NA` for the last day of the series, and a season that ends on
  that day is left out of their mean.

## Outputs

One GeoTIFF per index key (for example `gdd_single_sine_b10.tif`) is
written to `output_dir`, with layers named after the temporal
aggregation: `season` (accumulation period), `annual` (1 January to 31
December, GDD and chilling hours only) and `m01`...`m12` (monthly
totals; for Utah and Dynamic models only months inside the chill period
are filled). The CRS, extent, resolution and NA mask of `tmin` are
preserved. With `format = "netCDF"` the same layers are also written to
one NetCDF file per index. A `provenance.json` (or `.txt` without
jsonlite) file records parameters and versions.

## Memory

Peak memory is roughly proportional to `max_cells` times the number of
hours in the series (8760 values per cell and year) when hourly-based
indices are requested. Lower `max_cells` to reduce memory; results do
not depend on the block size. With daily input and hourly-based indices
the cells are also computed in batches of at most about 20 million
hourly values (also within a single raster row), so long series need
bounded memory.

## Examples

``` r
# \donttest{
r <- rast(nrows = 3, ncols = 3, nlyrs = 12,
          xmin = -72.4, xmax = -72.3, ymin = -36, ymax = -35.9)
base_min <- c(11, 11, 9, 7, 5, 4, 3, 4, 5, 6, 8, 10)
base_max <- c(29, 29, 26, 22, 17, 14, 13, 15, 18, 21, 25, 28)
tmin <- setValues(r, rep(base_min, each = 9))
tmax <- setValues(r, rep(base_max, each = 9))
out <- thermify_rast(tmin, tmax, output_dir = tempfile(),
                     temporal = "native", indices = c("gdd", "cp"),
                     gdd_methods = "single_sine", base = 10)
out$gdd_single_sine_b10
#> class       : SpatRaster
#> size        : 3, 3, 14  (nrow, ncol, nlyr)
#> resolution  : 0.03333333, 0.03333333  (x, y)
#> extent      : -72.4, -72.3, -36, -35.9  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : gdd_single_sine_b10.tif
#> names       :      season,      annual, m01, m02,        m03,        m04, ...
#> min values  : 1686.115479, 1865.506104, 310, 280, 236.399139, 152.888092, ...
#> max values  : 1686.115479, 1865.506104, 310, 280, 236.399139, 152.888092, ...
#> unit        : degC day

# Daily input: one layer per day, dates in terra::time() or `dates`
dates <- seq(as.Date("2020-05-01"), as.Date("2021-08-31"), by = "day")
doy <- as.integer(format(dates, "%j"))
d <- rast(nrows = 3, ncols = 3, nlyrs = length(dates),
          xmin = -72.4, xmax = -72.3, ymin = -36, ymax = -35.9)
cycle <- 8 + 6 * cos(2 * pi * (doy - 15) / 365)
dmin <- setValues(d, rep(cycle, each = 9))
dmax <- dmin + 12
out_d <- thermify_rast(dmin, dmax, output_dir = tempfile(),
                       input = "daily", dates = dates,
                       indices = c("gdd", "cp"), gdd_methods = "average",
                       base = 10, temporal_aggregation = "season")
names(out_d$cp_dynamic)   # season (mean), season_2020, season_2021
#> [1] "season"      "season_2020" "season_2021"
# }
```
