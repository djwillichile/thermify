# Read CHELSA V2.1 monthly temperature climatologies for a region

Reads the 12 monthly CHELSA V2.1 climatologies of mean daily minimum
(`tasmin`) or maximum (`tasmax`) air temperature at 30 arc-seconds for a
region only. Each monthly GeoTIFF is opened remotely through GDAL
(`/vsicurl/`) and only the bytes of the region are transferred, as in
[`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md).
The result is cached in `path` and reused by later calls.

## Usage

``` r
chelsa_region(
  var = c("tmin", "tmax"),
  region,
  path,
  period = "1981-2010",
  mask = TRUE,
  touches = TRUE,
  overwrite = FALSE,
  retries = 4
)
```

## Arguments

- var:

  `"tmin"` (CHELSA `tasmin`) or `"tmax"` (`tasmax`).

- region:

  A `SpatExtent`, a numeric vector `c(xmin, xmax, ymin, ymax)` in
  longitude/latitude, or a `SpatVector` (any CRS; polygons can be used
  as a mask).

- path:

  Cache directory.

- period:

  Climatological period. Only `"1981-2010"` is available for CHELSA V2.1
  monthly climatologies.

- mask:

  If `TRUE` and `region` is a polygon `SpatVector`, mask cells outside
  the polygons.

- touches:

  Passed to
  [`terra::mask()`](https://rspatial.github.io/terra/reference/mask.html):
  keep cells touched by the polygon boundary.

- overwrite:

  Ignore and replace a cached file.

- retries:

  Number of attempts for each monthly layer.

## Value

A 12-layer `SpatRaster` in EPSG:4326 at 30 arc-seconds, in degrees C,
with layers named `m01` to `m12`, ready for
[`check_monthly_climate()`](https://djwillichile.github.io/thermify/reference/check_monthly_climate.md)
and
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md).
Attribute `"source"` lists the remote files read (or `"cache"`).

## Units

CHELSA stores temperature as integers in tenths of a kelvin, with the
scale (0.1) written in each file; terra applies it when reading. Files
that also store the offset (-273.15) are read directly in degrees C;
files that store only the scale, as the copies published since December
2026 do, are read in kelvin and converted. The values returned are in
degrees C and must not be converted again (converting twice gives values
near -271 degrees C). The function checks that the values are in a
plausible range for degrees C and stops otherwise.

## Server

The CHELSA server throttles requests under load (HTTP 503, "SlowDown")
and its paths have changed between releases. Each monthly layer is read
with up to `retries` attempts and increasing pauses; a layer that still
fails stops the function with a message naming it. If the files move,
set `options(thermify.chelsa_base = "<new base URL>")`, where the base
URL is the part before `/<variable>/<period>/` (see the value of the
`"source"` attribute for the current one). The files moved to
`https://zhc-c.s3.cloud.switch.ch/chelsa02/chelsa/global/climatologies`
in December 2026.

## Terms of use

CHELSA V2.1 is published on EnviDat
([doi:10.16904/envidat.228](https://doi.org/10.16904/envidat.228) )
under the CC0 1.0 public domain dedication (checked on 2 December 2026).
Good scientific practice still asks you to cite Karger et al. (2017) and
the dataset (Karger et al. 2021) when you use it; see
<https://chelsa-climate.org>.

## References

Karger, D. N., Conrad, O., Böhner, J., Kawohl, T., Kreft, H.,
Soria-Auza, R. W., Zimmermann, N. E., Linder, H. P., & Kessler, M.
(2017). Climatologies at high resolution for the earth's land surface
areas. *Scientific Data*, 4, 170122.

Karger, D. N., Conrad, O., Böhner, J., Kawohl, T., Kreft, H.,
Soria-Auza, R. W., Zimmermann, N. E., Linder, H. P., & Kessler, M.
(2021). Climatologies at high resolution for the earth's land surface
areas (Version 2.1). EnviDat.
[doi:10.16904/envidat.228](https://doi.org/10.16904/envidat.228)

## See also

[`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md),
[`check_monthly_climate()`](https://djwillichile.github.io/thermify/reference/check_monthly_climate.md),
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md).

## Examples

``` r
# \donttest{
# Needs internet access; returns NULL if the CHELSA server cannot be
# reached.
prov <- cauquenes_boundary("provincia")
tmin <- tryCatch(chelsa_region("tmin", prov, path = tempdir()),
                 error = function(e) NULL)
if (!is.null(tmin)) {
  tmin
}
#> class       : SpatRaster
#> size        : 88, 98, 12  (nrow, ncol, nlyr)
#> resolution  : 0.008333333, 0.008333333  (x, y)
#> extent      : -72.79181, -71.97514, -36.26681, -35.53347  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : CHELSA_V2.1_tmin_1981-2010_region_29b78fc1.tif
#> names       :   m01,   m02,   m03,   m04,   m05,   m06, ...
#> min values  : 10.95, 10.95,  9.75,  7.45,  5.55,  3.95, ...
#> max values  : 14.05, 14.05, 13.45, 12.05, 10.95, 10.25, ...
# }
```
