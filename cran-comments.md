## Resubmission

This is a resubmission of a new package, following the review of
version 0.6.2 (Leonore Hochhauser, 31 December 2026). Thank you. Changes:

* References in the Description field: every reference is now linked;
  the one that was not, Richardson et al. (1974), is given with its DOI,
  <doi:10.21273/HORTSCI.9.4.331>.
* `\dontrun{}` replaced: the examples of `worldclim_region()`,
  `worldclim_future_region()` and `chelsa_region()` now use `\donttest{}`.
  They need internet access, so the download is wrapped in `tryCatch()`
  and the example returns `NULL` instead of failing when the server cannot
  be reached. The example of `install_tempify()` installs software (a
  Python environment), so it is wrapped in `if (interactive())` instead.
* While testing the examples we found that the CHELSA data moved to a new
  bucket, with files that store the scale but not the offset;
  `chelsa_region()` now reads the new location and converts kelvin to
  degrees C. Results are unchanged.

## Test environments

Version 0.6.3:

* GitHub Actions: Ubuntu (R release and oldrel-1), Windows (R release),
  macOS (R release).
* win-builder: Windows, R-devel.
* Local: Ubuntu, R release, `R CMD check --as-cran`, with the
  `\donttest{}` examples and the online tests run against the servers.

Earlier versions with the same code apart from these changes: R-hub v2
(Linux, Windows and macOS, R-devel), win-builder (R-release) and the CRAN
incoming pretest (Windows and Debian, R-devel) for 0.6.1 and 0.6.2.

## R CMD check results

0 errors | 0 warnings | 1 note

* New submission. The same NOTE lists possibly misspelled words in the
  DESCRIPTION; they are correct (see "Spelling" below). This was the
  only NOTE on win-builder (R-devel and R-release).

## Notes for the CRAN team

* Network access. `worldclim_monthly()`, `worldclim_region()`,
  `worldclim_future_region()` and `chelsa_region()` download climate data
  (WorldClim 2.1 current climate and downscaled CMIP6 projections, CHELSA
  V2.1). Their examples are in `\donttest{}` and return `NULL` when the
  server cannot be reached, and the tests that read remote data run only
  when `THERMIFY_ONLINE_TESTS=true`. `worldclim_region()`,
  `worldclim_future_region()` and `chelsa_region()` read only the bytes of
  the requested region from the remote files instead of downloading the
  global files, and fail with an informative error when the server cannot
  be reached.
* Vignettes. The vignettes that need WorldClim data show their code
  without evaluating it during package checks; they are evaluated when
  the documentation website is built. The remaining vignettes run offline
  with small synthetic inputs.
* Python. The optional 'tempify' backend is a Python package reached
  through 'reticulate' (in Suggests). The package never installs or
  downloads Python or 'tempify' unless the user asks for it explicitly,
  either by calling `install_tempify()` or by setting
  `options(thermify.tempify_auto = TRUE)` (or `THERMIFY_TEMPIFY_AUTO=true`)
  before loading the package; this holds in interactive and
  non-interactive sessions alike. `tempify_available()` does not start
  Python unless one has been configured. Without Python, all computations
  use an equivalent native R engine (results agree to within 1e-13).
  `install_tempify()` installs software and its example therefore runs
  only in interactive sessions.
* Files. Files written by the package go only to the directories given by
  the user (`output_dir`, and `path`, which has no default) or to
  `tempdir()` in examples, tests and vignettes.
* Messages. When `thermify()` or `thermify_rast()` is called without
  `ch_methods`, or without `interpolation` for monthly input, a note about
  a change of default is shown once per session with `message()`, so it
  can be suppressed. Likewise, when the
  automatic engine falls back to the native one because 'tempify' is not
  installed, a note says once per session how to install it; it is never
  shown during package checks and can be turned off with
  `options(thermify.tempify_hint = FALSE)`.
* Spelling. The words flagged in the DESCRIPTION are spelled correctly:
  surnames of cited authors (Fick, Fishman, Hijmans, Linvill), "et al.",
  and the technical terms "agroclimatic", "climatologies", "densified"
  and "natively".
