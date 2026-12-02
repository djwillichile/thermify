daily_fixture <- function(from = "2019-03-15", to = "2021-10-20", seed = 1) {
  set.seed(seed)
  dates <- seq(as.Date(from), as.Date(to), by = "day")
  n <- length(dates)
  doy <- as.integer(format(dates, "%j"))
  base <- 8 + 6 * cos(2 * pi * (doy - 15) / 365)
  r <- terra::rast(nrows = 2, ncols = 3, nlyrs = n, xmin = -72.4,
                   xmax = -72.1, ymin = -36.1, ymax = -35.9)
  mn <- t(vapply(c(0, 1, 2, -1, 0, 0.5), function(o) base + o +
                   stats::rnorm(n, 0, 2), numeric(n)))
  mn[5, ] <- NA
  mx <- mn + 10 + matrix(stats::runif(6 * n, 0, 6), 6)
  tmin <- terra::setValues(r, mn)
  tmax <- terra::setValues(r, mx)
  terra::time(tmin) <- dates
  list(tmin = tmin, tmax = tmax, mn = mn, mx = mx, dates = dates)
}

test_that("daily rasters reproduce thermify() cell by cell", {
  f <- daily_fixture()
  out <- thermify_rast(f$tmin, f$tmax, withr::local_tempdir(),
                       input = "daily", indices = c("gdd", "ch", "cu", "cp"),
                       gdd_methods = c("average", "double_sine"), base = 10,
                       temporal_aggregation = c("season", "annual"),
                       progress = FALSE)
  expect_s3_class(out, "thermify_rast")
  for (cell in c(1, 6)) {
    ref <- thermify(f$mn[cell, ], f$mx[cell, ], input = "daily",
                    dates = f$dates,
                    latitude = terra::yFromCell(f$tmin, cell),
                    indices = c("gdd", "ch", "cu", "cp"),
                    gdd_methods = c("average", "double_sine"), base = 10)$summary
    for (k in names(out)) {
      v <- terra::values(out[[k]])[cell, ]
      seasons <- grep("^season_", names(v), value = TRUE)
      expect_equal(unname(v[seasons]),
                   ref$value[match(seasons, ref$aggregation[ref$key == k]) +
                               min(which(ref$key == k)) - 1L],
                   tolerance = 1e-5)
    }
  }
})

test_that("only complete seasons, years and months are reported", {
  f <- daily_fixture()
  out <- thermify_rast(f$tmin, f$tmax, withr::local_tempdir(),
                       input = "daily", indices = c("gdd", "cp"),
                       gdd_methods = "average", base = 10,
                       temporal_aggregation = c("season", "annual",
                                                "monthly"),
                       progress = FALSE)
  # Heat season 1 Sep - 30 Apr: 2019/20 and 2020/21 are complete.
  expect_identical(names(out$gdd_average_b10)[1:5],
                   c("season", "season_2019", "season_2020", "annual",
                     "annual_2020"))
  # Chill season 1 May - 31 Aug: 2019, 2020 and 2021.
  expect_identical(names(out$cp_dynamic)[1:4],
                   c("season", "season_2019", "season_2020", "season_2021"))
  v <- terra::values(out$gdd_average_b10)
  expect_equal(v[, "season"], rowMeans(v[, c("season_2019", "season_2020")]),
               tolerance = 1e-5)
  # Cells with missing days are NA.
  expect_true(all(is.na(v[5, ])))
  # Utah and Dynamic monthly layers outside the chill period are NA.
  cp <- terra::values(out$cp_dynamic)
  expect_true(all(is.na(cp[1, c("m01", "m10")])))
  expect_true(all(cp[1, c("m05", "m06", "m07", "m08")] > 0))
})

test_that("results do not depend on the block size", {
  f <- daily_fixture()
  run <- function(mc) {
    out <- thermify_rast(f$tmin, f$tmax, withr::local_tempdir(),
                         input = "daily", indices = c("gdd", "cp"),
                         gdd_methods = "single_sine", base = 10,
                         max_cells = mc, progress = FALSE)
    lapply(out, terra::values)
  }
  expect_equal(run(1), run(6))
})

test_that("dates can be given explicitly", {
  f <- daily_fixture()
  tmin <- terra::rast(nrows = 2, ncols = 3, nlyrs = length(f$dates),
                      xmin = -72.4, xmax = -72.1, ymin = -36.1, ymax = -35.9)
  terra::values(tmin) <- f$mn
  a <- thermify_rast(tmin, f$tmax, withr::local_tempdir(), input = "daily",
                     dates = f$dates, indices = "gdd",
                     gdd_methods = "average", base = 10, progress = FALSE)
  b <- thermify_rast(f$tmin, f$tmax, withr::local_tempdir(),
                     input = "daily", indices = "gdd",
                     gdd_methods = "average", base = 10, progress = FALSE)
  expect_equal(terra::values(a[[1]]), terra::values(b[[1]]))
  expect_identical(attr(a, "provenance")$input, "daily")
  expect_identical(attr(a, "provenance")$dates,
                   format(range(f$dates)))
})

test_that("invalid daily input is rejected", {
  f <- daily_fixture()
  d <- withr::local_tempdir()
  tmin <- terra::rast(nrows = 2, ncols = 3, nlyrs = length(f$dates),
                      xmin = -72.4, xmax = -72.1, ymin = -36.1, ymax = -35.9)
  terra::values(tmin) <- f$mn
  expect_error(thermify_rast(tmin, f$tmax, d, input = "daily",
                             indices = "gdd", progress = FALSE),
               "needs `dates`")
  expect_error(thermify_rast(f$tmin, f$tmax, d, input = "daily",
                             dates = f$dates[-1], indices = "gdd",
                             progress = FALSE), "layers")
  expect_error(thermify_rast(f$tmin, f$tmax, d, input = "daily",
                             dates = rev(f$dates), indices = "gdd",
                             progress = FALSE), "consecutive")
  expect_error(thermify_rast(f$tmax, f$tmin, d, input = "daily",
                             dates = f$dates, indices = "gdd",
                             progress = FALSE),
               "exceeds `tmax`")
  short <- f$tmin[[1:60]]
  expect_error(thermify_rast(short, f$tmax[[1:60]], d, input = "daily",
                             dates = f$dates[1:60], indices = "cp",
                             temporal_aggregation = "season",
                             progress = FALSE),
               "no complete season")
})

test_that("wide rows are computed in batches with the same result", {
  f <- daily_fixture()
  run <- function(cap) {
    withr::local_options(thermify.max_hourly_values = cap)
    out <- thermify_rast(f$tmin, f$tmax, withr::local_tempdir(),
                         input = "daily", indices = c("cp", "ch"),
                         progress = FALSE)
    list(values = lapply(out, terra::values),
         batch = attr(out, "provenance")$max_cells_per_batch)
  }
  # A cap of 2 cells per batch, smaller than one row of 3 cells.
  small <- run(2 * 24 * length(f$dates))
  big <- run(2e7)
  expect_identical(small$batch, 2L)
  expect_equal(small$values, big$values)
})

test_that("monthly calls with a positional year keep working", {
  r <- terra::rast(nrows = 2, ncols = 2, nlyrs = 12, xmin = -72.4,
                   xmax = -72.3, ymin = -36, ymax = -35.9)
  tmin <- terra::setValues(r, rep(c(11, 11, 9, 7, 5, 4, 3, 4, 5, 6, 8, 10),
                                  each = 4))
  tmax <- tmin + 15
  out <- thermify_rast(tmin, tmax, withr::local_tempdir(), 2020,
                       temporal = "native", indices = "gdd",
                       gdd_methods = "average", base = 10, progress = FALSE)
  expect_identical(attr(out, "provenance")$year, 2020)
  expect_identical(attr(out, "provenance")$input, "monthly")
})
