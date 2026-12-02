# thermify <img src="man/figures/logo.png" align="right" height="139" alt="thermify logo" />

<!-- badges: start -->
[![GitHub release](https://img.shields.io/github/v/release/djwillichile/thermify?label=release)](https://github.com/djwillichile/thermify/releases/latest)
[![Development version](https://img.shields.io/github/r-package/v/djwillichile/thermify?label=devel)](https://github.com/djwillichile/thermify/blob/main/DESCRIPTION)
[![R-CMD-check](https://github.com/djwillichile/thermify/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/djwillichile/thermify/actions/workflows/R-CMD-check.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.23841856.svg)](https://doi.org/10.5281/zenodo.23841856)
<!-- badges: end -->

**English** | [Español](https://github.com/djwillichile/thermify/blob/main/README.es.md)

**Degree-days and winter chill from any temperature data, from a weather
station to a whole region, in one R call.**

<p align="center">
  <img src="man/figures/thermify-demo.gif" width="620"
       alt="Animated map: monthly growing degree-days over the province of Cauquenes, Chile, computed by thermify from WorldClim 2.1">
</p>

```r
remotes::install_github("djwillichile/thermify@v0.6.1")
```

If you use thermify in your work, please [cite it](#citation).

**Live demo:** [worked example for the province of Cauquenes,
Chile](https://djwillichile.github.io/thermify/articles/cauquenes.html), with
maps, tables and code, recomputed from WorldClim 2.1 each time the site is built.

`thermify` computes heat and chill accumulation indices from daily or hourly
temperatures, and from monthly climatologies such as WorldClim after a
mean-preserving temporal densification.

| Family | Methods |
|---|---|
| Growing degree-days | average, modified average (McMaster & Wilhelm 1997, method 2), single sine, single triangle, double sine, double triangle; horizontal, vertical and intermediate upper cutoffs; degree-hours |
| Chilling hours | analytical sine and triangle estimates from daily extremes; counts on hourly data |
| Chill units | Utah model (Richardson et al. 1974) |
| Chill portions | Dynamic model (Fishman et al. 1987; Erez et al. 1990), resumable across blocks |
| Temporal reconstruction | monthly to daily (mean-preserving PCHIP, `pchip_mp_smooth`, natively or via [tempify](https://github.com/djwillichile/tempify)); daily to hourly (sine or Linvill) |
| Spatial | block-wise processing of `terra::SpatRaster` stacks, GeoTIFF and NetCDF output; regional WorldClim 2.1 reads; official DPA 2023 boundaries of Cauquenes (`cauquenes_boundary()`) |

> [!IMPORTANT]
> Monthly climate normals are not daily or hourly observations. Indices
> reconstructed from monthly climatologies are model-based estimates and must
> be validated against observations before decision-critical use.

## Installation

```r
remotes::install_github("djwillichile/thermify@v0.6.1")   # release
remotes::install_github("djwillichile/thermify")          # development
```

If `remotes` is missing, run `install.packages("remotes")` first.

`library(thermify)` also attaches `terra`, so `rast()`, `vect()`, `plot()`
and the other `terra` functions are available directly. The optional
[tempify](https://github.com/djwillichile/tempify) backend is installed
only when you ask for it, with `install_tempify()` or
`options(thermify.tempify_auto = TRUE)` (see `?install_tempify`). Without
it, `thermify` uses an equivalent native R engine.

## Quick start

```r
library(thermify)

tmin <- c(4, 8, 12, 15)
tmax <- c(16, 22, 28, 34)

# Growing degree-days (degC day)
degree_days(tmin, tmax, method = "single_sine", base = 10)
degree_days(tmin, tmax, method = "single_sine", base = 10, upper = 30,
            cutoff = "vertical")

# Chilling hours estimated from daily extremes (h)
chill_hours(c(-2, 4), c(10, 12), method = "sine")

# Hourly series (observed or reconstructed)
hourly <- hourly_temperatures(rep(3, 30), rep(13, 30), latitude = -35.97,
                              doy = 152:181)
chill_units(hourly, method = "utah", output = "total")
chill_portions(hourly, method = "dynamic", output = "total")
```

From monthly climatology to seasonal indices for one location:

```r
tmin <- c(11.4, 11.1, 9.2, 6.8, 5.3, 3.9, 3.1, 3.6, 4.6, 6.3, 8.4, 10.3)
tmax <- c(29.6, 29.2, 26.5, 21.9, 17.2, 13.9, 13.6, 15.3, 17.9, 21.2,
          24.9, 28.2)
res <- thermify(tmin, tmax, input = "monthly", latitude = -35.97,
                temporal = "auto", interpolation = "pchip_mp_smooth",
                indices = c("gdd", "ch", "cu", "cp"))
res$summary
```

WorldClim 2.1 at 30 arc-seconds can be read for a region only, transferring
just the bytes of that window (optionally masked by a polygon):

```r
win  <- study_window(lon = -72.3225, lat = -35.9671, size_km = 20)
tmin <- worldclim_region("tmin", win, path = "data")
tmax <- worldclim_region("tmax", win, path = "data")

# Official DPA 2023 boundary of the Cauquenes commune, as a mask
comuna <- cauquenes_boundary("comuna")        # or "provincia"
tmin_c <- worldclim_region("tmin", comuna, path = "data", mask = TRUE)
```

When does a crop reach its degree-day requirement, or a cultivar its chill
requirement?

```r
# station: data frame with daily date, tmin, tmax from 1 Sep to 30 Apr
gdd <- degree_days(station$tmin, station$tmax, method = "single_sine",
                   base = 10)
threshold_date(gdd, station$date, threshold = 500)
```

For rasters, `thermify_rast()` applies the same workflow block by block to
12-layer `SpatRaster` stacks and writes one file per index, reporting
progress (blocks done, elapsed time and estimated time remaining).

## Verification

* Unit tests cover every method against closed forms, numerical integration,
  an independent transcription of the Dynamic model equations, block
  equivalence and raster geometry.
* `inst/verification/verify_references.R` cross-checks thermify against
  `chillR` (Dynamic, Utah, chilling hours, day length, Linvill hours) and
  `degday` (UC IPM degree-day formulas). Current differences are below
  1e-12, except for one documented convention in the pre-dawn Linvill curve
  (`night = "chillr"` reproduces chillR exactly).
* The native engine reproduces tempify (`pchip`, `pchip_mp`) to within 1e-13 degC.
* A controlled experiment on **synthetic** temperatures (generated from
  WorldClim normals at four Maule sites) compares every degree-day method
  against hourly integrals at the daily, monthly and climatological levels:
  [Degree-day methods compared on synthetic temperatures](https://djwillichile.github.io/thermify/articles/gdd-synthetic.html).
  It complements, and does not replace, validation against observed
  stations.
* **Empirical validation** against observed hourly temperature at 30
  CEAZA-Met stations in north-central Chile (264 heat and 313 chill
  seasons):
  [results](https://djwillichile.github.io/thermify/articles/validation-ceaza.html).
  From daily extremes, chilling hours with the Linvill reconstruction are
  within 1 % and degree-days are overestimated by 5-8 % depending on the
  method.
* **Second empirical validation** at 12 stations of the INIA
  agrometeorological network in the Maule region (108 heat and 121 chill
  seasons):
  [results](https://djwillichile.github.io/thermify/articles/validation-inia.html).
  From daily extremes, chill portions and Utah units with the Linvill
  reconstruction are within 1 %, and the bias of degree-days with the
  averaging method is -1.5 %. Chilling hours with the Linvill
  reconstruction, within 1 % in the north, are overestimated by 10 % here.
* **Summary across networks**: both validations side by side,
  [summary](https://djwillichile.github.io/thermify/articles/validation-summary.html).

* About 730 expectations in unit, acceptance (one per
  [user story](https://github.com/djwillichile/thermify/blob/main/docs/USER_STORIES.md)), integration and error-path tests,
  with 89 % line coverage without the optional network and Python tests; see [`docs/TESTING.md`](https://github.com/djwillichile/thermify/blob/main/docs/TESTING.md).

Computational verification is not empirical validation; see
`vignette("validation")` for the station-based protocol.

## Case study

[`examples/cauquenes`](https://github.com/djwillichile/thermify/tree/main/examples/cauquenes) computes all indices for a
20 x 20 km window around Cauquenes (Maule, Chile) from WorldClim 2.1.

## Documentation

Site: <https://djwillichile.github.io/thermify/>. Articles cover GDD
methods, chill models, the tempify integration, the Cauquenes tutorial, the
validation protocol and how to validate thermify with your own stations,
the validations with CEAZA-Met and INIA stations and their summary, a
comparison of degree-day methods on synthetic temperatures, and the
projected change of the indices under climate change.

## Citation

If you use thermify in a publication, report or presentation, please cite
it. `citation("thermify")` gives the reference and a BibTeX entry:

```r
citation("thermify")
```

> Fuentes-Jaque, G. (2026). *thermify: Efficient Agroclimatic Thermal
> Indices* [R package]. Zenodo. https://doi.org/10.5281/zenodo.23841856

This DOI always resolves to the latest version. To cite a specific version,
use its own DOI from the [Zenodo record](https://doi.org/10.5281/zenodo.23841856)
(for example v0.6.1: 10.5281/zenodo.24752057) and the version reported by
`packageVersion("thermify")`.

Please also cite the original publications of the methods you use; they are
listed in each function's help page. Cite the sources of the data as well
(for example WorldClim, CHELSA or the station networks), following their
terms of use.

## Contributing

Bug reports, ideas and pull requests are welcome: see the
[contributing guide](https://github.com/djwillichile/thermify/blob/main/.github/CONTRIBUTING.md) and the issues labelled
[`good first issue`](https://github.com/djwillichile/thermify/labels/good%20first%20issue).
Questions go to [Discussions](https://github.com/djwillichile/thermify/discussions).
Please note that this project is released with a
[Contributor Code of Conduct](https://github.com/djwillichile/thermify/blob/main/.github/CODE_OF_CONDUCT.md); by participating
you agree to abide by its terms.

## Acknowledgements

Hourly temperature records for the validation of thermify were provided by
the [Centro de Estudios Avanzados en Zonas Áridas (CEAZA)](https://www.ceaza.cl)
through the CEAZA-Met network ([www.ceazamet.cl](https://www.ceazamet.cl)),
and by the Red Agrometeorológica de INIA
([www.agrometeorologia.cl](https://agrometeorologia.cl)) in a collaboration
between INIA and Universidad San Sebastián.

<img src="man/figures/inia-agromet-logo.png" alt="Red Agrometeorológica de INIA" width="240">

Monthly climate normals come from
[WorldClim 2.1](https://www.worldclim.org) (Fick & Hijmans 2017).

## License

MIT. Copyright (c) 2026 Guillermo Fuentes-Jaque. The MIT licence covers the
code; data from third parties keep their own terms of use.
