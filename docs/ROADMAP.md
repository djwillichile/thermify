# Development roadmap

Released versions are listed with what they delivered; open work is tracked
in [GitHub issues](https://github.com/djwillichile/thermify/issues) and
summarised under "Next". `NEWS.md` has the full change log.

## Released

### v0.1 — Numerical core and chill models
- [x] GDD: average, single/double sine, single/double triangle.
- [x] Horizontal, vertical and intermediate cutoffs; degree-hours.
- [x] Chilling hours (analytical, numerical reference, hourly counts).
- [x] Utah and Dynamic models; Dynamic state across blocks.
- [x] Verification against chillR and degday.

### v0.2 — Temporal reconstruction and spatial processing
- [x] tempify integration (reticulate) and native `pchip_mp` engine.
- [x] Tmin <= Tmax checks and joint mean/range densification.
- [x] Linvill and sine hourly reconstruction.
- [x] Block-wise `SpatRaster` processing, GeoTIFF/NetCDF, provenance.
- [x] Station validation tools: `prepare_station_hourly()`,
      `validate_station()`, `validation_metrics()`.

### v0.3 — Case study and documentation
- [x] Cauquenes experiment script, figures, report template.
- [x] Run the Cauquenes experiment with WorldClim 2.1 and publish outputs.
- [x] Region-only WorldClim 2.1 reads at 30 arc-seconds (`worldclim_region()`).
- [x] User stories with acceptance tests; integration and error-path tests.
- [x] Progress feedback for long raster runs.
- [x] pkgdown site, deployed on every merge to `main`.
- [x] Release process documented (`docs/RELEASING.md`) and automated;
      releases archived on Zenodo.

### v0.4 — More degree-day methods
- [x] Modified average method (`method = "modified_average"`).
- [x] Experimental weighted ensembles of degree-day methods
      (`gdd_ensemble_weights()`).
- [x] Controlled comparison of all methods on synthetic temperatures.

### v0.5 — First validation, climate change and CRAN readiness
- [x] First validation against observed hourly records: 30 CEAZA-Met
      stations, semi-arid north-central Chile.
- [x] WorldClim 2.1 downscaled CMIP6 projections for a region
      (`worldclim_future_region()`) and the climate-change article.
- [x] Chilling hours counted on hourly temperatures by default
      (`ch_methods = "hourly"`).
- [x] tempify installation only on request; R-hub and win-builder checks.

### v0.6 — Second validation, new default densification and new inputs
- [x] Second validation: 12 INIA agrometeorological stations in the Maule
      region (central-south Chile), with a common structure for the
      validation articles and a summary across networks.
- [x] Guide for validating thermify with your own stations.
- [x] Projections at the INIA stations in the climate-change article.
- [x] `pchip_mp_smooth`, without steps at month boundaries, as the default
      densification (#4).
- [x] Daily `SpatRaster` input in `thermify_rast()` (#6).
- [x] `summary()` method for `thermify_rast()` results (#29).
- [x] `chelsa_region()` for CHELSA V2.1 climatologies (#67).
- [x] Degree-day cutoffs verified against the UC IPM definitions of
      Zalom et al. (1983) (#2).
- [x] README in Spanish (#30).

## Next
- [ ] Submit to CRAN.
- [ ] Validations in other climates and countries (#59; regional calls
      #60-#63).
- [ ] CHELSA documented example in the Cauquenes tutorial (#31, PR #64).
