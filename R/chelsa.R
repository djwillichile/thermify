#' Read CHELSA V2.1 monthly temperature climatologies for a region
#'
#' Reads the 12 monthly CHELSA V2.1 climatologies of mean daily minimum
#' (`tasmin`) or maximum (`tasmax`) air temperature at 30 arc-seconds for
#' a region only. Each monthly GeoTIFF is opened remotely through GDAL
#' (`/vsicurl/`) and only the bytes of the region are transferred, as in
#' [worldclim_region()]. The result is cached in `path` and reused by later
#' calls.
#'
#' @section Units:
#' CHELSA stores temperature as integers in tenths of a kelvin, with the
#' scale (0.1) written in each file; terra applies it when reading. Files
#' that also store the offset (-273.15) are read directly in degrees C;
#' files that store only the scale, as the copies published since December
#' 2026 do, are read in kelvin and converted. The values returned are in
#' degrees C and must not be converted again (converting twice gives values
#' near -271 degrees C). The function checks that the values are in a
#' plausible range for degrees C and stops otherwise.
#'
#' @section Server:
#' The CHELSA server throttles requests under load (HTTP 503, "SlowDown")
#' and its paths have changed between releases. Each monthly layer is read
#' with up to `retries` attempts and increasing pauses; a layer that still
#' fails stops the function with a message naming it. If the files move,
#' set `options(thermify.chelsa_base = "<new base URL>")`, where the base
#' URL is the part before `/<variable>/<period>/` (see the value of the
#' `"source"` attribute for the current one). The files moved to
#' `https://zhc-c.s3.cloud.switch.ch/chelsa02/chelsa/global/climatologies`
#' in December 2026.
#'
#' @section Terms of use:
#' CHELSA V2.1 is published on EnviDat (\doi{10.16904/envidat.228}) under
#' the CC0 1.0 public domain dedication (checked on 2 December 2026). Good
#' scientific practice still asks you to cite Karger et al. (2017) and the
#' dataset (Karger et al. 2021) when you use it; see
#' <https://chelsa-climate.org>.
#'
#' @inheritParams worldclim_region
#' @param var `"tmin"` (CHELSA `tasmin`) or `"tmax"` (`tasmax`).
#' @param period Climatological period. Only `"1981-2010"` is available for
#'   CHELSA V2.1 monthly climatologies.
#' @param retries Number of attempts for each monthly layer.
#' @return A 12-layer `SpatRaster` in EPSG:4326 at 30 arc-seconds, in
#'   degrees C, with layers named `m01` to `m12`, ready for
#'   [check_monthly_climate()] and [thermify_rast()]. Attribute `"source"`
#'   lists the remote files read (or `"cache"`).
#' @references
#' Karger, D. N., Conrad, O., Böhner, J., Kawohl, T., Kreft, H.,
#' Soria-Auza, R. W., Zimmermann, N. E., Linder, H. P., & Kessler, M.
#' (2017). Climatologies at high resolution for the earth's land surface
#' areas. *Scientific Data*, 4, 170122.
#'
#' Karger, D. N., Conrad, O., Böhner, J., Kawohl, T., Kreft, H.,
#' Soria-Auza, R. W., Zimmermann, N. E., Linder, H. P., & Kessler, M.
#' (2021). Climatologies at high resolution for the earth's land surface
#' areas (Version 2.1). EnviDat. \doi{10.16904/envidat.228}
#' @seealso [worldclim_region()], [check_monthly_climate()],
#'   [thermify_rast()].
#' @examples
#' \donttest{
#' # Needs internet access; returns NULL if the CHELSA server cannot be
#' # reached.
#' prov <- cauquenes_boundary("provincia")
#' tmin <- tryCatch(chelsa_region("tmin", prov, path = tempdir()),
#'                  error = function(e) NULL)
#' if (!is.null(tmin)) {
#'   tmin
#' }
#' }
#' @export
chelsa_region <- function(var = c("tmin", "tmax"), region, path,
                          period = "1981-2010", mask = TRUE, touches = TRUE,
                          overwrite = FALSE, retries = 4) {
  var <- match.arg(var)
  period <- match.arg(period, "1981-2010")
  check_scalar(retries, "retries")
  region_info <- worldclim_region_info(region)
  e <- region_info$extent
  polygons <- region_info$polygons
  do_mask <- isTRUE(mask) && !is.null(polygons)

  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  key <- paste(c(sprintf("%.6f", as.vector(e)), period), collapse = "_")
  if (do_mask) {
    key <- paste0(key, "_mask", if (touches) "t" else "c",
                  sprintf("%08x", checksum32(terra::geom(polygons, wkt = TRUE))))
  }
  cache <- file.path(path, sprintf("CHELSA_V2.1_%s_%s_region_%s.tif", var,
                                   period, checksum_name(key)))
  if (!overwrite && file.exists(cache)) {
    r <- terra::rast(cache)
    attr(r, "source") <- "cache"
    return(r)
  }

  urls <- chelsa_urls(var, period)
  old <- set_gdal_remote()
  on.exit(restore_gdal(old), add = TRUE)
  layers <- lapply(seq_along(urls), function(m) {
    chelsa_read_layer(urls[m], e, retries = retries,
                      label = sprintf("%s, month %02d", var, m))
  })
  r <- terra::rast(layers)
  check_celsius(r, var)
  if (do_mask) r <- terra::mask(r, polygons, touches = touches)
  names(r) <- sprintf("m%02d", 1:12)
  r <- terra::writeRaster(r, cache, overwrite = TRUE,
                          gdal = c("COMPRESS=DEFLATE"))
  attr(r, "source") <- sub("^/vsicurl/", "", urls)
  r
}

chelsa_default_base <- function() {
  "https://zhc-c.s3.cloud.switch.ch/chelsa02/chelsa/global/climatologies"
}

# The 12 monthly files of CHELSA V2.1, for example
# <base>/tasmin/1981-2010/CHELSA_tasmin_07_1981-2010_V.2.1.tif. Remote bases
# are read through /vsicurl/; a local directory can be used for tests.
chelsa_urls <- function(var, period,
                        base = getOption("thermify.chelsa_base",
                                         chelsa_default_base())) {
  tas <- c(tmin = "tasmin", tmax = "tasmax")[[var]]
  base <- sub("/+$", "", base)
  urls <- sprintf("%s/%s/%s/CHELSA_%s_%02d_%s_V.2.1.tif", base, tas, period,
                  tas, 1:12, period)
  if (grepl("^https?://", base)) urls <- paste0("/vsicurl/", urls)
  urls
}

# Crop one remote layer, retrying with increasing pauses when the server
# fails or throttles.
chelsa_read_layer <- function(url, e, retries = 4, label = url,
                              pause = function(k) 2^k) {
  last <- NULL
  for (k in seq_len(max(1L, retries))) {
    out <- tryCatch({
      r <- suppressWarnings(terra::rast(url))
      if (is.null(terra::intersect(terra::ext(r), e))) {
        stop("The region is outside the CHELSA grid.", call. = FALSE)
      }
      x <- terra::crop(r, e, snap = "out")
      # A file that stores only the scale (0.1) gives kelvin; one that also
      # stores the offset (-273.15) already gives degrees C.
      if (chelsa_in_kelvin(r)) x <- x - 273.15
      x
    }, error = function(err) err)
    if (!inherits(out, "error")) return(out)
    if (grepl("outside the CHELSA grid", conditionMessage(out))) stop(out)
    last <- out
    if (k < retries) Sys.sleep(pause(k))
  }
  stop("Could not read CHELSA ", label, " after ", retries, " attempts (",
       sub("^/vsicurl/", "", url), "): ", conditionMessage(last),
       ". The server may be busy, or the file may have moved; see ",
       "?chelsa_region.", call. = FALSE)
}

# TRUE when the file's stored scale is applied but no offset is stored, so
# the values read are in kelvin.
chelsa_in_kelvin <- function(r) {
  so <- terra::scoff(r)
  isTRUE(abs(so[1, 2]) < 1e-9 && abs(so[1, 1] - 1) > 1e-9)
}

# Temperatures must be in degrees C: values far outside -90..60 suggest raw
# scaled integers (tenths of a kelvin) or a double conversion.
check_celsius <- function(r, var) {
  rng <- range(unlist(terra::global(r, "range", na.rm = TRUE)), na.rm = TRUE)
  if (all(is.finite(rng)) && (rng[1] < -90 || rng[2] > 60)) {
    stop(sprintf(paste(
      "CHELSA %s values range from %.1f to %.1f, which is not degrees C.",
      "The scale and offset stored in the files may not have been applied,",
      "or they were applied twice."), var, rng[1], rng[2]), call. = FALSE)
  }
  invisible(rng)
}
