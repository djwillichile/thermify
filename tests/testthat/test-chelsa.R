# A local CHELSA-like layer: integers in tenths of a kelvin with the scale
# and offset stored in the file (through a VRT, which carries them).
local_chelsa <- function(dir, var = "tasmin", period = "1981-2010",
                         kelvin10 = NULL, offset = -273.15) {
  d <- file.path(dir, var, period)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (m in 1:12) {
    raw <- terra::rast(nrows = 12, ncols = 12, xmin = -73, xmax = -72,
                       ymin = -37, ymax = -36, crs = "EPSG:4326")
    v <- if (is.null(kelvin10)) 2731.5 + 10 * (m + seq_len(144) / 100) else
      kelvin10
    terra::values(raw) <- round(v)
    tif <- file.path(d, sprintf("raw_%02d.tif", m))
    terra::writeRaster(raw, tif, datatype = "INT2U", overwrite = TRUE)
    vrt <- sprintf(paste0(
      '<VRTDataset rasterXSize="12" rasterYSize="12">',
      '<SRS>EPSG:4326</SRS>',
      '<GeoTransform>-73, %s, 0, -36, 0, -%s</GeoTransform>',
      '<VRTRasterBand dataType="UInt16" band="1">',
      '<Offset>', offset, '</Offset><Scale>0.1</Scale>',
      '<SimpleSource><SourceFilename relativeToVRT="1">%s</SourceFilename>',
      '<SourceBand>1</SourceBand></SimpleSource>',
      '</VRTRasterBand></VRTDataset>'), 1 / 12, 1 / 12, basename(tif))
    # Name it like a CHELSA file so that chelsa_urls() finds it.
    writeLines(vrt, file.path(d, sprintf("CHELSA_%s_%02d_%s_V.2.1.tif", var,
                                         m, period)))
  }
  invisible(dir)
}

test_that("CHELSA URLs follow the V2.1 layout", {
  u <- thermify:::chelsa_urls("tmax", "1981-2010",
                              base = "https://example.org/chelsa/")
  expect_length(u, 12)
  expect_identical(u[7], paste0("/vsicurl/https://example.org/chelsa/",
                                "tasmax/1981-2010/",
                                "CHELSA_tasmax_07_1981-2010_V.2.1.tif"))
  expect_false(any(startsWith(thermify:::chelsa_urls("tmin", "1981-2010",
                                                     base = "/data"),
                              "/vsicurl/")))
})

test_that("chelsa_region() applies the stored scale once and caches", {
  src <- withr::local_tempdir()
  local_chelsa(src)
  withr::local_options(thermify.chelsa_base = src)
  out <- withr::local_tempdir()
  r <- chelsa_region("tmin", c(-72.8, -72.3, -36.8, -36.2), path = out)
  expect_s4_class(r, "SpatRaster")
  expect_identical(names(r), sprintf("m%02d", 1:12))
  v <- terra::values(r)
  # Degrees C, converted once: month m is about m degrees C.
  expect_true(all(v > 0 & v < 15))
  expect_equal(mean(v[, 7]), 7 + mean(seq_len(144) / 100), tolerance = 0.1)
  expect_length(attr(r, "source"), 12)
  expect_identical(attr(chelsa_region("tmin", c(-72.8, -72.3, -36.8, -36.2),
                                      path = out), "source"), "cache")
})

test_that("files that store only the scale are converted from kelvin", {
  # The copies published since December 2026 store the scale (0.1) but no
  # offset, so terra returns kelvin.
  src <- withr::local_tempdir()
  local_chelsa(src, offset = 0)
  withr::local_options(thermify.chelsa_base = src)
  r <- chelsa_region("tmin", c(-72.8, -72.3, -36.8, -36.2),
                     path = withr::local_tempdir())
  v <- terra::values(r)
  expect_true(all(v > 0 & v < 15))
  expect_equal(mean(v[, 7]), 7 + mean(seq_len(144) / 100), tolerance = 0.1)
})

test_that("chelsa_region() masks with polygons", {
  src <- withr::local_tempdir()
  local_chelsa(src)
  withr::local_options(thermify.chelsa_base = src)
  poly <- terra::vect("POLYGON ((-72.9 -36.9, -72.1 -36.9, -72.5 -36.1, -72.9 -36.9))",
                      crs = "EPSG:4326")
  r <- chelsa_region("tmin", poly, path = withr::local_tempdir())
  expect_true(anyNA(terra::values(r[[1]])))
  expect_false(all(is.na(terra::values(r[[1]]))))
})

test_that("values that are not degrees C stop with a clear message", {
  r <- terra::rast(nrows = 2, ncols = 2, nlyrs = 12, vals = 2800)
  expect_error(thermify:::check_celsius(r, "tmin"), "not degrees C")
  r2 <- terra::rast(nrows = 2, ncols = 2, nlyrs = 12, vals = -271)
  expect_error(thermify:::check_celsius(r2, "tmin"), "applied twice")
  expect_silent(thermify:::check_celsius(r2 + 280, "tmin"))
})

test_that("failed reads are retried and then reported", {
  e <- terra::ext(-72.8, -72.3, -36.8, -36.2)
  expect_error(
    thermify:::chelsa_read_layer("/no/such/CHELSA_tasmin_01.tif", e,
                                 retries = 2, label = "tmin, month 01",
                                 pause = function(k) 0),
    "Could not read CHELSA tmin, month 01 after 2 attempts")
  src <- withr::local_tempdir()
  local_chelsa(src)
  f <- thermify:::chelsa_urls("tmin", "1981-2010", base = src)[1]
  expect_error(thermify:::chelsa_read_layer(f, terra::ext(10, 11, 10, 11)),
               "outside the CHELSA grid")
})

test_that("invalid arguments are rejected", {
  expect_error(chelsa_region("tavg", c(-73, -72, -37, -36), path = tempdir()))
  expect_error(chelsa_region("tmin", c(-73, -72, -37, -36), path = tempdir(),
                             period = "2041-2070"))
})

test_that("CHELSA can be read remotely (online)", {
  skip_if_not(identical(Sys.getenv("THERMIFY_ONLINE_TESTS"), "true"),
              "online tests disabled")
  r <- chelsa_region("tmin", c(-72.4, -72.3, -36.0, -35.9),
                     path = withr::local_tempdir())
  expect_equal(terra::nlyr(r), 12)
  v <- terra::values(r)
  # July is the coldest month near Cauquenes: a few degrees C.
  expect_true(all(v[, 7] > -5 & v[, 7] < 12))
  expect_gt(mean(v[, 1]), mean(v[, 7]))
})
