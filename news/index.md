# Changelog

## thermify 0.6.3

Resubmission to CRAN, following the review of 0.6.2. Computed results
are unchanged.

- [`chelsa_region()`](https://djwillichile.github.io/thermify/reference/chelsa_region.md)
  reads CHELSA V2.1 from its new location
  (`https://zhc-c.s3.cloud.switch.ch/chelsa02/chelsa/global/climatologies`,
  with the variable before the period in the path); the previous bucket
  now refuses requests. The new files store the scale but not the
  offset, so their values are read in kelvin and converted to degrees C;
  files that store both are still read directly.
- The examples of
  [`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md),
  [`worldclim_future_region()`](https://djwillichile.github.io/thermify/reference/worldclim_future_region.md)
  and
  [`chelsa_region()`](https://djwillichile.github.io/thermify/reference/chelsa_region.md)
  use `\donttest{}` instead of `\dontrun{}` and return `NULL` when the
  server cannot be reached; the example of
  [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  runs only in interactive sessions.
- The reference of the Utah model in `DESCRIPTION` (Richardson et
  al., 1974) is linked by its DOI.

## thermify 0.6.2

Resubmission to CRAN. Computed results are unchanged. Archived on
Zenodo: <https://doi.org/10.5281/zenodo.24758046>.

- A test of
  [`cauquenes_boundary()`](https://djwillichile.github.io/thermify/reference/cauquenes_boundary.md)
  compared the stored coordinate reference system with the EPSG:5360
  definition of the installed PROJ database, which differs in recent
  EPSG versions; it now checks the authority code.

## thermify 0.6.1

Prepares the first submission to CRAN. Computed results are unchanged.
Archived on Zenodo: <https://doi.org/10.5281/zenodo.24752057>.

- The maintainer’s contact address is now <guillermo.f1990@gmail.com>.
- `DESCRIPTION` declares the optional use of Python and the tempify
  package through reticulate (`SystemRequirements`).

### Documentation

- The README (English and Spanish),
  [`vignette("thermify")`](https://djwillichile.github.io/thermify/articles/thermify.md),
  the package help page
  ([`?"thermify-package"`](https://djwillichile.github.io/thermify/reference/thermify-package.md))
  and `citation("thermify")` ask users to cite thermify, the original
  publications of the methods and the sources of the data.

## thermify 0.6.0

Second empirical validation, a new default for monthly densification and
new inputs. Results computed from monthly climatologies change slightly
(see the first bullet); results from daily or hourly data are unchanged.
Archived on Zenodo: <https://doi.org/10.5281/zenodo.24749819>.

- **Changed default.** Monthly climatologies are now densified with
  `"pchip_mp_smooth"`, which removes the steps of the previous default,
  `"pchip_mp"`, at month boundaries. Season totals change by less than
  1.5 % at the validation stations; set `interpolation = "pchip_mp"` for
  the previous estimate. A one-time message per session announces it.
- Second validation against observed hourly records, at 12 INIA stations
  of the Maule region, and a summary across both networks.
- Daily rasters in
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md),
  CHELSA V2.1 climatologies with
  [`chelsa_region()`](https://djwillichile.github.io/thermify/reference/chelsa_region.md),
  and
  [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  for raster results.
- README in Spanish (`README.es.md`).

### New features

- [`chelsa_region()`](https://djwillichile.github.io/thermify/reference/chelsa_region.md)
  reads the CHELSA V2.1 monthly climatologies (1981-2010) of minimum and
  maximum temperature for a region only, like
  [`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md):
  partial remote reads, retries when the server throttles, a local cache
  and layers `m01` to `m12` in degrees C (the scale and offset stored in
  the files are applied once, and the result is checked)
  ([\#67](https://github.com/djwillichile/thermify/issues/67)).
- [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  accepts daily rasters with `input = "daily"`
  ([\#6](https://github.com/djwillichile/thermify/issues/6)): one layer
  per day (for example CR2MET or ERA5-Land daily extremes), with dates
  from `dates` or
  [`terra::time()`](https://rspatial.github.io/terra/reference/time.html).
  The series is processed block by block without a climatological cycle;
  each complete season and calendar year gets its own layer
  (`season_<year>`, `annual_<year>`), together with their means
  (`season`, `annual`) and mean monthly totals (`m01` to `m12`), so
  [`plot()`](https://rspatial.github.io/terra/reference/plot.html) and
  [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  work as for monthly input. With hourly-based indices the block size is
  capped to bound memory on long series.
- New densification method `"pchip_mp_smooth"` in
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md),
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  ([\#4](https://github.com/djwillichile/thermify/issues/4)). Like
  `"pchip_mp"` it reproduces the monthly means exactly, but it corrects
  the PCHIP curve smoothly instead of uniformly within each month: the
  changes from one day to the next at month boundaries (about 0.27
  degrees C with `"pchip_mp"` for a typical seasonal cycle) are no
  larger than those within months. Season totals hardly change: by less
  than 1.5 % at the 12 INIA validation stations.
- `"pchip_mp_smooth"` is the new default of
  [`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md),
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md);
  a one-time message per session announces the change, and
  `interpolation = "pchip_mp"` (the tempify algorithm) gives the
  previous estimate. The published results that use monthly
  densification were regenerated: the monthly and WorldClim levels of
  the CEAZA-Met and INIA validations, the climate-change article and the
  synthetic experiment. Pooled biases change by at most 0.5 percentage
  points and no conclusion changes.
- [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  method for the results of
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md):
  spatial statistics of one layer of every index (cells, mean, minimum,
  5th percentile, median, 95th percentile, maximum) with their units
  ([\#29](https://github.com/djwillichile/thermify/issues/29)).

### Verification

- The upper-threshold cutoffs of
  [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)
  are tested against the UC IPM definitions after Zalom et al. (1983),
  for the four sine and triangle methods and a worked single-triangle
  example ([\#2](https://github.com/djwillichile/thermify/issues/2)).
  While temperatures stay below 2U - L (U and L, the upper and lower
  thresholds), the intermediate cutoff equals the published rule, “the
  area above the upper threshold is subtracted twice”; above 2U - L
  thermify floors the development rate at zero, which the documentation
  now states.

### Documentation

- README in Spanish, `README.es.md`, linked from the English README
  ([\#30](https://github.com/djwillichile/thermify/issues/30)).

- Article “Projected change of thermal indices”: new section with the
  delta method at the 12 INIA stations of the Maule region
  (`data-raw/climate-change/04-inia-stations.R`), and a comparison of
  the north and the Maule region with the same method and per degree of
  warming. Winter chill is two to more than three times as sensitive to
  warming in the semi-arid north; degree-days respond alike. Under the
  same warming, the monthly method of the Cauquenes maps gives the same
  change of chill portions as the observed records but more than three
  times their loss of chilling hours; the text on chilling hours against
  chill portions is corrected accordingly.

- New article “Validation across networks: summary”: the CEAZA-Met and
  INIA validations side by side (all methods, the three levels of
  information). The two network articles now share one structure and the
  same tables and figures.

- [`vignette("thermify")`](https://djwillichile.github.io/thermify/articles/thermify.md):
  the architecture diagram is now a vector figure drawn with R
  (`data-raw/architecture.R`), laid out vertically so that it reads well
  on narrow and wide screens, followed by the same steps as a list.

- New article “Validation with observed hourly temperature: INIA
  agrometeorological network”: second empirical validation, at 12
  stations of the Maule region (108 heat and 121 chill seasons,
  2009-2025), with data of the Red Agrometeorológica de INIA obtained
  through its API in a collaboration between INIA and Universidad San
  Sebastián. The Linvill reconstruction is within 1 % for chill portions
  and Utah units; the averaging method is the closest for degree-days
  (-1.5 %); chilling hours are overestimated from daily extremes (+10 %,
  against +1 % in the north) and from monthly climatologies (+34 %,
  against -25 %). Scripts in `data-raw/validation-inia/`; the 15-minute
  records are not stored in the repository.

- [`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)
  compares the two validations and gives guidance for choosing a method;
  the documentation of `ch_methods` in
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md),
  the GDD methods vignette, the climate-change and synthetic-comparison
  articles and the Cauquenes tutorial now reflect both regions.

- New article “How to validate thermify with your own stations”: a
  step-by-step guide (reading the data, quality control, seasons in
  either hemisphere, the three levels of
  [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md),
  interpretation, several stations) with a reproducible synthetic
  example, and how to share the results.

## thermify 0.5.1

Prepares the package for CRAN and corrects the station results of the
climate-change article. Computed results of the package functions are
unchanged. Archived on Zenodo:
<https://doi.org/10.5281/zenodo.24421550>.

- thermify no longer downloads Python or tempify without the user’s
  explicit request (see “Changes”).
- The station results of the climate-change article published with 0.5.0
  counted part of the recent warming twice; they are corrected here (see
  “Documentation”). The province results are unchanged.

### Changes

- The automatic installation of the tempify Python backend is now
  opt-in: thermify never downloads Python or tempify unless the user
  asks for it, with
  [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  or with `options(thermify.tempify_auto = TRUE)` (or
  `THERMIFY_TEMPIFY_AUTO=true`) before loading the package. Before, it
  was on by default in interactive sessions. A Python chosen by the user
  and an existing
  [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  environment are used as before, and without tempify all computations
  use the equivalent native R engine. The error raised when the tempify
  engine is requested but unavailable now says how to install it.
- When `temporal = "auto"` (or `engine = "auto"`) falls back to the
  native engine because tempify is not installed, a note says, once per
  session, that tempify is optional and how to install it. It is not
  shown during package checks, and
  `options(thermify.tempify_hint = FALSE)` hides it.

### Documentation

- The climate-change article has a new section with degree-days and
  chill portions through time: the province of Cauquenes (WorldClim
  historical monthly weather 1951-2023 and CMIP6 projections) and the
  Vicuna station (observed seasons and projections), for four scenarios
  and four periods. Each model’s trajectory is interpolated through its
  20-year period means with a monotone spline, and the figure shows the
  median and likely range of the models year by year.
- Correction of the station results of the climate-change article: the
  delta method now applies each model’s change from the period of the
  station record (about 2015) to 2041-2060, instead of from 1970-2000,
  which counted the warming already contained in the records twice. The
  median loss of chill portions at the CEAZA-Met stations is 19 % under
  SSP2-4.5 and 25 % under SSP5-8.5 (previously reported as 37 % and 42
  %).
- The Vicuna panel of that figure adds the WorldClim historical series
  1951-2023 at the station’s cell and shows the observed seasons as a
  curve, as relative change from 2005-2023.
- README links to files outside the source package now point to GitHub,
  and the documentation site has a short description and a link-preview
  image.

## thermify 0.5.0

First release validated against observed hourly temperatures (30
CEAZA-Met stations), with a change of default that follows from that
validation, and WorldClim CMIP6 projections. Results of
[`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
and
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
change only for chilling hours when `ch_methods` is not set (see
“Breaking changes”); all other methods and indices are unchanged.
Archived on Zenodo: <https://doi.org/10.5281/zenodo.24407244>.

The validation covers the semi-arid north-central Chile (Coquimbo and
Atacama regions, from the coast to 2,543 m). It has not yet been
repeated in the central-south: hourly records were requested from INIA,
and the recommendations may need revision for wetter or colder climates.

Not yet included: the Winkler, Huglin and Cool Night viticultural
indices.

### Breaking changes

- [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  now count chilling hours on the hourly temperatures by default
  (`ch_methods = "hourly"`, from observed or reconstructed hourly
  series) instead of the analytical sine estimate from daily extremes
  (`"sine"`). In the CEAZA-Met validation the hourly count (Linvill
  reconstruction) was within 1 % of the observed chilling hours, against
  -9 % for the sine estimate. Results keyed `ch_sine` are now
  `ch_hourly`; set `ch_methods = "sine"` to keep the previous output. A
  note is shown once per session when the default is used
  ([\#43](https://github.com/djwillichile/thermify/issues/43)).

### New features

- [`worldclim_future_region()`](https://djwillichile.github.io/thermify/reference/worldclim_future_region.md)
  reads WorldClim 2.1 downscaled CMIP6 projections (monthly `tmin`,
  `tmax`, `prec` at 30 arc-seconds) for a region, reading only the bytes
  of the region from the global files (about 5 GB each) and caching the
  result. `worldclim_cmip6_gcms` lists the available global climate
  models.

### Changes

- [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  also evaluates degree-days computed on the hourly reconstructions from
  daily extremes (`"hourly_linvill"`, `"hourly_sine"`), at the daily,
  monthly and gridded levels.

### Documentation

- New article “Projected change of thermal indices: WorldClim CMIP6”:
  change of degree-days, chilling hours, Utah units and chill portions
  by 2041-2060 (14 GCMs, SSP2-4.5 and SSP5-8.5) over the province of
  Cauquenes, and at 29 CEAZA-Met stations with a delta method applied to
  the observed hourly records. Scripts in `data-raw/climate-change/`.
- New article “Validation with observed hourly temperature: CEAZA-Met
  network” with the results of the 30-station validation, per-station
  figures and practical guidance;
  [`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)
  summarises them.
- [`vignette("gdd-methods")`](https://djwillichile.github.io/thermify/articles/gdd-methods.md)
  (“Which method?”) and the synthetic comparison article are updated:
  the observed stations contradict the synthetic ranking of degree-day
  methods in semi-arid climates.

### Validation

- First empirical validation with observed hourly temperature: 30
  stations of the CEAZA-Met network (Coquimbo and Atacama regions), with
  scripts in `data-raw/validation-ceaza/`. Only derived seasonal totals
  and metrics are stored in the repository; the hourly records stay with
  CEAZA.

## thermify 0.4.0

Adds the modified average degree-day method and experimental ensembles
of degree-day methods, and documents a controlled comparison of all
methods on synthetic temperatures. Results of the existing methods are
unchanged. Archived on Zenodo:
<https://doi.org/10.5281/zenodo.24385014>.

Not yet included: validation against observed hourly station records
(data requested from CEAZA and INIA, issue
[\#3](https://github.com/djwillichile/thermify/issues/3)), and the
Winkler and Huglin viticultural indices.

### New features

- [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)
  gains `method = "modified_average"` (McMaster & Wilhelm 1997, method
  2): the daily extremes are bounded by the base and upper thresholds
  before averaging, as in the “86/50” rule for maize. It is also
  available in
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md),
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  and
  [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  through `gdd_methods`.
- GDD ensembles (experimental):
  [`gdd_ensemble_weights()`](https://djwillichile.github.io/thermify/reference/gdd_ensemble_weights.md)
  estimates the weights of a combination of daily GDD methods from
  [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  results with observed hourly data, by stacking (default), Bayesian
  model averaging or Akaike weights, and assesses it by
  leave-one-station-out cross-validation.
  `degree_days(method = "ensemble")`,
  [`gdd_ensemble()`](https://djwillichile.github.io/thermify/reference/gdd_ensemble.md)
  (weighted mean plus the spread between members) and
  `gdd_methods = "ensemble"` with `gdd_weights` in
  [`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md)
  and
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  apply the weights. No default weights are shipped: they depend on the
  climate, the base temperature and the data available.

### Documentation

- New article “Degree-day methods compared on synthetic temperatures”: a
  controlled experiment with **synthetic** daily and hourly temperatures
  generated from WorldClim normals at four sites in the Maule Region
  (Parton & Logan diurnal model), comparing every GDD method at the
  daily, monthly and climatological levels. Reproducible with
  `data-raw/gdd-synthetic/run.R`. It complements, and does not replace,
  validation against observed station data. Its figures show the bias of
  each method by level of information and site, and the seasonal bias
  next to the monthly reference degree-days.
- README with an animated demo, a one-line summary, the install command
  and a link to the live Cauquenes example; social preview image
  (`man/figures/social-preview.png`), rebuilt with
  `data-raw/readme-figures.R`.
- Contributing guide, Contributor Covenant code of conduct, issue forms
  (bug report, feature request) and a pull request template.

## thermify 0.3.1

Prepares the package for a CRAN submission: no Python is downloaded
during package checks or in non-interactive sessions, and the package
metadata cite the methods with DOIs. Results are unchanged. Archived on
Zenodo: <https://doi.org/10.5281/zenodo.23937033>.

### Changes

- The automatic tempify set-up now runs only in interactive sessions and
  never while a package is being checked; in scripts, enable it with
  `THERMIFY_TEMPIFY_AUTO=true`. A Python chosen by the user and the
  `"r-thermify"` environment of
  [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  are always used.
- [`tempify_available()`](https://djwillichile.github.io/thermify/reference/tempify_available.md)
  no longer starts Python when none is configured, so recent versions of
  ‘reticulate’ do not download one to answer it.

### Documentation

- `DESCRIPTION` cites the methods with DOIs and includes the
  maintainer’s ORCID; `Language: en-GB` and a word list for spell
  checks.
- Network examples write to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html);
  `cran-comments.md` documents the network and Python behaviour for a
  CRAN submission.

## thermify 0.3.0

Adds plot() and print() methods for raster results, sets up the tempify
backend automatically, and turns the Cauquenes tutorial into a worked
example with computed results for the whole province. Archived on
Zenodo: <https://doi.org/10.5281/zenodo.23922611>.

### Breaking changes

- [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  returns an object of class `"thermify_rast"` instead of a plain list.
  It is still a named list of `SpatRaster`, so `x$cp_dynamic`,
  `names(x)` and `lapply(x, ...)` work as before; only code that tests
  the class exactly (for example `identical(class(x), "list")`) is
  affected.

### New features

- [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  returns an object of class `"thermify_rast"` (still a named list of
  `SpatRaster`) with a
  [`plot()`](https://rspatial.github.io/terra/reference/plot.html)
  method: `variable` selects indices or families, `type` the layer
  (`"season"`, `"annual"`, `"monthly"` or months such as `"m07"`),
  `nrow`/`ncol` the layout, plus `col`, `boundary`, a common or
  per-panel colour scale and `titles`; and a
  [`print()`](https://rdrr.io/r/base/print.html) method that summarises
  indices, units, layers and files. Titles that do not fit in a panel
  are wrapped onto several lines; a single index shown month by month
  gets short titles (month and units) with the index name above the
  panels; months without data (outside the chill period) are left out.
  Default palettes are multi-hue sequential (`YlOrRd`, `YlGnBu`, `BuPu`,
  `YlGn`), Utah units crossing zero use a diverging palette centred on
  zero, and `col` accepts any
  [`hcl.colors()`](https://rdrr.io/r/grDevices/palettes.html) palette
  name such as `"Spectral"`.
- tempify is set up automatically. With `reticulate` (\>= 1.41) thermify
  declares it with
  [`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html)
  on load, and the first use of the tempify engine builds and caches a
  Python environment with it.
  [`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
  creates a persistent environment `"r-thermify"` instead, which is then
  used on load. A Python chosen by the user is respected;
  `options(thermify.tempify_auto = FALSE)` or
  `THERMIFY_TEMPIFY_AUTO=false` disables the setup.
- [`tempify_version()`](https://djwillichile.github.io/thermify/reference/tempify_version.md)
  records the tempify git commit also when tempify was installed from a
  git URL (PEP 610 `direct_url.json`).

### Documentation

- [`vignette("cauquenes")`](https://djwillichile.github.io/thermify/articles/cauquenes.md)
  is evaluated when the documentation site is built and shows results
  for the whole province of Cauquenes (4,554 WorldClim 2.1 cells at 30
  arc-seconds): climatology, seasonal indices for the town, maps drawn
  with [`plot()`](https://rspatial.github.io/terra/reference/plot.html),
  the annual cycle month by month, spatial statistics and method
  differences. Package checks still show the code only, with a link to
  the site.
- [`vignette("tempify-integration")`](https://djwillichile.github.io/thermify/articles/tempify-integration.md)
  explains how tempify is installed.

## thermify 0.2.0

Adds the tools for empirical validation against station records, the
official DPA 2023 boundaries of Cauquenes, and attaches `terra` with the
package. Validation results with real stations
([\#3](https://github.com/djwillichile/thermify/issues/3)) are not part
of this release. Archived on Zenodo:
<https://doi.org/10.5281/zenodo.23905378>.

### Breaking changes

- `terra` is now a dependency (`Depends`) instead of a suggested
  package: installing thermify installs terra, and
  [`library(thermify)`](https://github.com/djwillichile/thermify)
  attaches it, so
  [`vect()`](https://rspatial.github.io/terra/reference/vect.html),
  [`rast()`](https://rspatial.github.io/terra/reference/rast.html),
  [`plot()`](https://rspatial.github.io/terra/reference/plot.html) and
  the other `terra` functions are available without `terra::`. On Linux,
  terra needs the GDAL, GEOS and PROJ system libraries.

### New features

- `cauquenes` dataset: official DPA 2023 boundaries of the Cauquenes
  commune and province (packed `SpatVector`, EPSG:5360), replacing the
  undocumented `cauquenes.gpkg` referenced in earlier documentation.
- [`cauquenes_boundary()`](https://djwillichile.github.io/thermify/reference/cauquenes_boundary.md)
  returns one or both levels as a `SpatVector`, optionally projected
  (`crs`).
- Station validation
  ([\#3](https://github.com/djwillichile/thermify/issues/3)):
  [`prepare_station_hourly()`](https://djwillichile.github.io/thermify/reference/prepare_station_hourly.md)
  regularises hourly records, fills short gaps and flags incomplete
  days;
  [`validate_station()`](https://djwillichile.github.io/thermify/reference/validate_station.md)
  compares indices observed on hourly data with estimates from daily
  extremes, from the station’s densified monthly climatology and,
  optionally, from a gridded climatology;
  [`validation_metrics()`](https://djwillichile.github.io/thermify/reference/validation_metrics.md)
  returns bias, MAE, RMSE, relative bias and correlation. The protocol
  is tested on synthetic records; results with real stations are
  pending.

### Documentation

- The `cauquenes` dataset cites its source (SUBDERE, DPA 2023) and
  carries the DIFROL circulation notice (Resolución Nº 87 de 2023).
- [`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)
  documents the implementation; examples, the Cauquenes tutorial and the
  README use
  [`cauquenes_boundary()`](https://djwillichile.github.io/thermify/reference/cauquenes_boundary.md)
  and bare `terra` calls.
- Release and development version badges in the README and the site.

## thermify 0.1.0

Archived on Zenodo: <https://doi.org/10.5281/zenodo.23841857>.

First release. Functional, documented and tested package for
agroclimatic thermal indices: growing degree-days, chilling hours, Utah
chill units and Dynamic model chill portions, from hourly, daily or
monthly temperatures, for single sites and rasters.

Verified on Ubuntu (R release and oldrel), Windows and macOS. Results
based on monthly climatologies are model-based estimates; empirical
validation against station data is planned (see
[`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)).

### Breaking changes

- [`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)
  gains `method` as its third argument and defaults to `"single_sine"`.
  The previous behaviour (daily average) is `method = "average"`. Name
  `base` explicitly in existing calls.
- [`chill_hours()`](https://djwillichile.github.io/thermify/reference/chill_hours.md)
  gains `method` as its third argument; `lower` and `upper` must now be
  named when passed by position.

### New features

- Growing degree-days by the average, single/double sine and
  single/double triangle methods, with horizontal, vertical and
  intermediate upper cutoffs
  ([`degree_days()`](https://djwillichile.github.io/thermify/reference/degree_days.md)),
  and degree-hours
  ([`degree_hours()`](https://djwillichile.github.io/thermify/reference/degree_hours.md)).
- Chilling hours from daily extremes (analytical sine and triangle,
  numerical reference) and counted on hourly data
  ([`chill_hours_hourly()`](https://djwillichile.github.io/thermify/reference/chill_hours_hourly.md)).
- Utah model chill units
  ([`chill_units()`](https://djwillichile.github.io/thermify/reference/chill_units.md),
  [`utah_weights()`](https://djwillichile.github.io/thermify/reference/utah_weights.md)).
- Dynamic model chill portions with state carried across blocks
  ([`chill_portions()`](https://djwillichile.github.io/thermify/reference/chill_portions.md)).
- Hourly reconstruction with the Linvill and continuous sine models
  ([`hourly_temperatures()`](https://djwillichile.github.io/thermify/reference/hourly_temperatures.md),
  [`daylength()`](https://djwillichile.github.io/thermify/reference/daylength.md)).
- Monthly-to-daily densification through tempify or a native `pchip_mp`
  engine, with consistency checks and diagnostics
  ([`densify_monthly()`](https://djwillichile.github.io/thermify/reference/densify_monthly.md),
  [`densify_diagnostics()`](https://djwillichile.github.io/thermify/reference/densify_diagnostics.md),
  [`tempify_available()`](https://djwillichile.github.io/thermify/reference/tempify_available.md),
  [`tempify_version()`](https://djwillichile.github.io/thermify/reference/tempify_version.md)).
- Accumulation periods that may cross the year end
  ([`season_days()`](https://djwillichile.github.io/thermify/reference/season_days.md)).
- [`threshold_date()`](https://djwillichile.github.io/thermify/reference/threshold_date.md)
  returns the date on which an accumulated index reaches a requirement
  (for example a degree-day or chill-portion target).
- Progress reporting (blocks, percentage, elapsed time, ETA) in
  [`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
  and for archive downloads, controlled by `progress` or the option
  `thermify.progress`.
- Integrated workflows for one site
  ([`thermify()`](https://djwillichile.github.io/thermify/reference/thermify.md))
  and for monthly `SpatRaster` stacks processed in blocks
  ([`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)),
  with GeoTIFF, NetCDF and provenance output.
- WorldClim 2.1 helpers:
  [`worldclim_region()`](https://djwillichile.github.io/thermify/reference/worldclim_region.md)
  reads 30 arc-second normals for a region (extent or polygon, optional
  mask) through HTTP range requests on the remote tiles, without
  downloading global or country files;
  [`worldclim_monthly()`](https://djwillichile.github.io/thermify/reference/worldclim_monthly.md),
  [`study_window()`](https://djwillichile.github.io/thermify/reference/study_window.md),
  [`check_monthly_climate()`](https://djwillichile.github.io/thermify/reference/check_monthly_climate.md).
- Cauquenes case study in `examples/cauquenes`.

### Verification

- Cross-checks against chillR and degday in
  `inst/verification/verify_references.R`.

### Documentation

- User stories with acceptance tests (`docs/USER_STORIES.md`,
  `tests/testthat/test-story-*.R`) and a testing strategy
  (`docs/TESTING.md`): unit, acceptance, integration and error-path
  tests, 397 expectations and 94 % line coverage with all optional
  groups.
