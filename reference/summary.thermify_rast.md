# Spatial statistics of the maps produced by thermify_rast()

Summarises one layer of every index returned by
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
over the cells with data: number of cells, mean, minimum, 5th
percentile, median, 95th percentile and maximum.

## Usage

``` r
# S3 method for class 'thermify_rast'
summary(object, type = "season", digits = NULL, ...)
```

## Arguments

- object:

  An object returned by
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md).

- type:

  Layer to summarise: `"season"` (default), `"annual"`, or a month layer
  such as `"m07"`. Indices without that layer (Utah units and chill
  portions have no `"annual"` layer) are left out with a message.

- digits:

  Number of decimal places of the statistics, or `NULL` (default) to
  keep them unrounded.

- ...:

  Not used.

## Value

A data frame with one row per index and the columns `index`, `layer`,
`units`, `cells`, `mean`, `min`, `p05`, `median`, `p95` and `max`. The
values of each layer are read into memory.

## See also

[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md),
[`plot.thermify_rast()`](https://djwillichile.github.io/thermify/reference/plot.thermify_rast.md)

## Examples

``` r
r <- rast(nrows = 4, ncols = 4, nlyrs = 12,
          xmin = -72.4, xmax = -72.3, ymin = -36, ymax = -35.9)
base_min <- c(11, 11, 9, 7, 5, 4, 3, 4, 5, 6, 8, 10)
base_max <- c(29, 29, 26, 22, 17, 14, 13, 15, 18, 21, 25, 28)
tmin <- setValues(r, outer(seq(-1, 1, length.out = 16), base_min, "+"))
tmax <- setValues(r, outer(seq(-1, 1, length.out = 16), base_max, "+"))
maps <- thermify_rast(tmin, tmax, output_dir = tempfile(),
                      temporal = "native", indices = c("gdd", "cp"),
                      gdd_methods = "single_sine", base = 10,
                      progress = FALSE)
summary(maps)
#>                 index  layer    units cells       mean        min        p05
#> 1 gdd_single_sine_b10 season degC day    16 1688.34604 1495.11951 1513.64145
#> 2          cp_dynamic season portions    16   84.00272   83.16486   83.39154
#>       median        p95        max
#> 1 1686.14166 1868.20959 1888.96826
#> 2   84.00507   84.65689   84.73389
summary(maps, type = "m07", digits = 1)
#>                 index layer    units cells mean  min  p05 median  p95  max
#> 1 gdd_single_sine_b10   m07 degC day    16 22.8 12.1 13.0   22.4 33.5 34.9
#> 2          cp_dynamic   m07 portions    16 22.1 21.7 21.7   22.1 22.8 23.5
```
