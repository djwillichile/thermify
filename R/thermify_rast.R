#' Thermal indices from monthly or daily temperature rasters
#'
#' Spatial version of [thermify()]. With `input = "monthly"` (the default)
#' `tmin` and `tmax` are 12-layer monthly climatologies (for example
#' WorldClim 2.1); with `input = "daily"` they are daily series, one layer
#' per day (for example CR2MET or ERA5-Land daily extremes). Rasters are
#' processed in blocks of rows: for each block, valid cells are densified to
#' daily values (monthly input), hourly temperatures are reconstructed when
#' needed, indices are computed and only the aggregated layers are written
#' to disk. Hourly rasters are never held for the whole extent.
#'
#' @section Daily input:
#' `dates` gives the date of each layer (consecutive days); when it is
#' `NULL`, the dates are taken from `terra::time(tmin)`. The series is not
#' treated as a climatological cycle: indices are accumulated over each
#' season in the series, and only complete seasons, years and months are
#' reported. With `temporal_aggregation`:
#' * `"season"`: one layer per complete season, `season_<year>` (the year in
#'   which the season starts), and `season`, their mean;
#' * `"annual"` (GDD and chilling hours): `annual_<year>` for each complete
#'   calendar year, and `annual`, their mean;
#' * `"monthly"`: `m01` ... `m12`, the mean total of each calendar month
#'   over its complete occurrences (for Utah and Dynamic models, days inside
#'   the chill period only).
#' The mean layers keep [plot()][plot.thermify_rast] and
#' [summary()][summary.thermify_rast] working as for monthly input. Cells
#' with any missing day are `NA`. Double sine and triangle methods need the
#' next day's minimum, so they are `NA` for the last day of the series, and
#' a season that ends on that day is left out of their mean.
#'
#' @section Outputs:
#' One GeoTIFF per index key (for example `gdd_single_sine_b10.tif`) is
#' written to `output_dir`, with layers named after the temporal aggregation:
#' `season` (accumulation period), `annual` (1 January to 31 December, GDD
#' and chilling hours only) and `m01`...`m12` (monthly totals; for Utah and
#' Dynamic models only months inside the chill period are filled). The CRS,
#' extent, resolution and NA mask of `tmin` are preserved. With
#' `format = "netCDF"` the same layers are also written to one NetCDF file
#' per index. A `provenance.json` (or `.txt` without jsonlite) file records
#' parameters and versions.
#'
#' @section Memory:
#' Peak memory is roughly proportional to `max_cells` times the number of
#' hours in the series (8760 values per cell and year) when hourly-based
#' indices are requested. Lower `max_cells` to reduce memory; results do not
#' depend on the block size. With daily input and hourly-based indices the
#' cells are also computed in batches of at most about 20 million hourly
#' values (also within a single raster row), so long series need bounded
#' memory.
#'
#' @param tmin,tmax `SpatRaster` objects in degrees Celsius with identical
#'   geometry: 12 monthly layers (January to December) for
#'   `input = "monthly"`, or one layer per day for `input = "daily"`.
#' @param input `"monthly"` (climatology) or `"daily"` (daily series).
#' @param dates Dates of the layers for `input = "daily"` (class Date,
#'   consecutive days). By default `terra::time(tmin)`.
#' @param output_dir Directory for the output files (created if needed).
#' @param latitude Optional fixed latitude for the Linvill model. By default
#'   the latitude of each cell centre is used (cells are projected to
#'   EPSG:4326 when the CRS is not geographic).
#' @param temporal_aggregation Any of `"season"`, `"annual"`, `"monthly"`.
#' @param max_cells Maximum number of cells per processing block.
#' @param format `"GTiff"` and/or `"netCDF"`.
#' @param keep_daily If `TRUE`, also write the reconstructed daily `tmin` and
#'   `tmax` (365 or 366 layers each) for diagnosis.
#' @param overwrite Overwrite existing files.
#' @param progress Show progress (blocks done, percentage, elapsed time and
#'   estimated time remaining). Defaults to the option `thermify.progress`,
#'   or `TRUE` in interactive sessions. In non-interactive runs a status line
#'   is written at most every 10 seconds, so logs show the process is alive.
#' @inheritParams thermify
#' @return An object of class `"thermify_rast"`: a named list of file-backed
#'   `SpatRaster` objects, one per index key, with attribute `"provenance"`.
#'   It has [plot()][plot.thermify_rast] and `print()` methods.
#' @examples
#' \donttest{
#' r <- rast(nrows = 3, ncols = 3, nlyrs = 12,
#'           xmin = -72.4, xmax = -72.3, ymin = -36, ymax = -35.9)
#' base_min <- c(11, 11, 9, 7, 5, 4, 3, 4, 5, 6, 8, 10)
#' base_max <- c(29, 29, 26, 22, 17, 14, 13, 15, 18, 21, 25, 28)
#' tmin <- setValues(r, rep(base_min, each = 9))
#' tmax <- setValues(r, rep(base_max, each = 9))
#' out <- thermify_rast(tmin, tmax, output_dir = tempfile(),
#'                      temporal = "native", indices = c("gdd", "cp"),
#'                      gdd_methods = "single_sine", base = 10)
#' out$gdd_single_sine_b10
#'
#' # Daily input: one layer per day, dates in terra::time() or `dates`
#' dates <- seq(as.Date("2020-05-01"), as.Date("2021-08-31"), by = "day")
#' doy <- as.integer(format(dates, "%j"))
#' d <- rast(nrows = 3, ncols = 3, nlyrs = length(dates),
#'           xmin = -72.4, xmax = -72.3, ymin = -36, ymax = -35.9)
#' cycle <- 8 + 6 * cos(2 * pi * (doy - 15) / 365)
#' dmin <- setValues(d, rep(cycle, each = 9))
#' dmax <- dmin + 12
#' out_d <- thermify_rast(dmin, dmax, output_dir = tempfile(),
#'                        input = "daily", dates = dates,
#'                        indices = c("gdd", "cp"), gdd_methods = "average",
#'                        base = 10, temporal_aggregation = "season")
#' names(out_d$cp_dynamic)   # season (mean), season_2020, season_2021
#' }
#' @export
thermify_rast <- function(tmin, tmax, output_dir, year = 2023,
                          latitude = NULL,
                          temporal = c("auto", "tempify", "native"),
                          interpolation = "pchip_mp_smooth",
                          consistency = c("check", "mean_range"),
                          indices = c("gdd", "ch", "cu", "cp"),
                          gdd_methods = c("average", "single_sine"),
                          base = c(5, 10), upper = NULL,
                          cutoff = "horizontal", ch_methods = "hourly",
                          ch_lower = 0, ch_upper = 7.2,
                          hourly_method = c("linvill", "sine"),
                          chill_period = c("05-01", "08-31"),
                          heat_period = c("09-01", "04-30"),
                          gdd_weights = NULL,
                          temporal_aggregation = c("season", "annual",
                                                   "monthly"),
                          max_cells = 2000L, format = "GTiff",
                          keep_daily = FALSE, overwrite = FALSE,
                          progress = getOption("thermify.progress",
                                               interactive()),
                          input = c("monthly", "daily"), dates = NULL) {
  if (missing(ch_methods) && "ch" %in% indices) note_ch_default()
  input <- match.arg(input)
  if (missing(interpolation) && input == "monthly") {
    note_interpolation_default()
  }
  temporal <- match.arg(temporal)
  consistency <- match.arg(consistency)
  hourly_method <- match.arg(hourly_method)
  temporal_aggregation <- match.arg(temporal_aggregation,
                                    several.ok = TRUE)
  format <- match.arg(format, c("GTiff", "netCDF"), several.ok = TRUE)
  daily_input <- input == "daily"
  if (daily_input) {
    dates <- check_daily_rasters(tmin, tmax, dates)
  } else {
    check_monthly_rasters(tmin, tmax)
  }
  cfg <- thermal_config(indices, gdd_methods, base, upper, cutoff,
                        ch_methods, ch_lower, ch_upper, hourly_method,
                        chill_period, heat_period, gdd_weights)
  if (daily_input) {
    temporal <- "none"
  } else if (temporal == "auto") {
    temporal <- if (tempify_available()) "tempify" else "native"
    if (temporal == "native") note_tempify_fallback()
  }
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

  if (!daily_input) {
    dates <- seq(as.Date(sprintf("%d-01-01", year)),
                 as.Date(sprintf("%d-12-31", year)), by = "day")
  }
  keys <- expected_keys(cfg)
  layer_names <- if (daily_input) {
    series_layers(keys, dates, cfg, temporal_aggregation)
  } else {
    expected_layers(keys, temporal_aggregation)
  }
  empty <- lengths(layer_names) == 0L
  if (any(empty)) {
    stop("The series contains no complete season, year or month for: ",
         paste(keys[empty], collapse = ", "), call. = FALSE)
  }

  outputs <- lapply(keys, function(k) {
    r <- terra::rast(tmin, nlyrs = length(layer_names[[k]]))
    names(r) <- layer_names[[k]]
    r
  })
  names(outputs) <- keys
  files <- file.path(output_dir, paste0(keys, ".tif"))
  names(files) <- keys
  existing <- file.exists(files)
  if (any(existing) && !overwrite) {
    stop("Output files exist; set overwrite = TRUE: ",
         paste(basename(files[existing]), collapse = ", "), call. = FALSE)
  }
  wopt <- list(gdal = c("COMPRESS=DEFLATE", "TILED=YES"), datatype = "FLT4S")
  for (k in keys) {
    terra::writeStart(outputs[[k]], files[[k]], overwrite = TRUE,
                      wopt = wopt)
  }
  daily_out <- NULL
  if (keep_daily && !daily_input) {
    daily_out <- list(
      tmin = terra::rast(tmin, nlyrs = length(dates)),
      tmax = terra::rast(tmin, nlyrs = length(dates)))
    for (v in names(daily_out)) {
      names(daily_out[[v]]) <- format(dates)
      terra::writeStart(daily_out[[v]],
                        file.path(output_dir, sprintf("daily_%s.tif", v)),
                        overwrite = TRUE, wopt = wopt)
    }
  }
  terra::readStart(tmin)
  terra::readStart(tmax)
  on.exit({
    terra::readStop(tmin)
    terra::readStop(tmax)
  }, add = TRUE)

  nc <- terra::ncol(tmin)
  block_cells <- max_cells
  # Cells computed together: with daily input and hourly-based indices, at
  # most about 2e7 hourly values, also when one row is wider than that.
  batch_cells <- .Machine$integer.max
  if (daily_input && needs_hourly(cfg)) {
    batch_cells <- max(1L, as.integer(
      getOption("thermify.max_hourly_values", 2e7) %/% (24 * length(dates))))
    block_cells <- min(max_cells, batch_cells)
  }
  rows_per_block <- max(1L, as.integer(block_cells %/% nc))
  starts <- seq(1L, terra::nrow(tmin), by = rows_per_block)
  n_valid <- 0L
  max_mean_error <- 0
  t0 <- proc.time()[["elapsed"]]
  bar <- progress_start(length(starts), "thermify_rast", progress)

  for (b in seq_along(starts)) {
    row <- starts[b]
    nr <- min(rows_per_block, terra::nrow(tmin) - row + 1L)
    vmin <- terra::readValues(tmin, row, nr, 1, nc, mat = TRUE)
    vmax <- terra::readValues(tmax, row, nr, 1, nc, mat = TRUE)
    valid <- stats::complete.cases(vmin) & stats::complete.cases(vmax)
    n_valid <- n_valid + sum(valid)
    block_out <- lapply(layer_names, function(l)
      matrix(NA_real_, nrow(vmin), length(l)))
    dmin_all <- dmax_all <- NULL
    if (daily_input && any(valid)) {
      bad <- sum(vmin[valid, , drop = FALSE] > vmax[valid, , drop = FALSE])
      if (bad > 0L) {
        stop(sprintf("Daily `tmin` exceeds `tmax` in %d cell-day(s) of rows %d-%d.",
                     bad, row, row + nr - 1L), call. = FALSE)
      }
      lat_all <- latitude
      if (is.null(lat_all) && needs_hourly(cfg) &&
          hourly_method == "linvill") {
        cells <- terra::cellFromRowCol(tmin, rep(row:(row + nr - 1L),
                                                 each = nc),
                                       rep(seq_len(nc), nr))[valid]
        lat_all <- cell_latitude(tmin, cells)
      }
      rows_valid <- which(valid)
      batches <- split(seq_along(rows_valid),
                       ceiling(seq_along(rows_valid) / batch_cells))
      for (bi in batches) {
        rv <- rows_valid[bi]
        lat <- if (length(lat_all) > 1L) lat_all[bi] else lat_all
        daily <- compute_daily(vmin[rv, , drop = FALSE],
                               vmax[rv, , drop = FALSE], dates,
                               cyclic = FALSE, cfg = cfg, latitude = lat)
        agg <- aggregate_series(daily, dates, cfg, temporal_aggregation)
        for (k in keys) block_out[[k]][rv, ] <- agg[[k]][, layer_names[[k]],
                                                         drop = FALSE]
      }
    } else if (any(valid)) {
      dens <- densify_monthly(vmin[valid, , drop = FALSE],
                              vmax[valid, , drop = FALSE], year = year,
                              method = interpolation, engine = temporal,
                              consistency = consistency)
      max_mean_error <- max(max_mean_error,
                            dens$provenance$max_abs_mean_error)
      lat <- latitude
      if (is.null(lat) && needs_hourly(cfg) && hourly_method == "linvill") {
        cells <- terra::cellFromRowCol(tmin, rep(row:(row + nr - 1L),
                                                 each = nc),
                                       rep(seq_len(nc), nr))[valid]
        lat <- cell_latitude(tmin, cells)
      }
      daily <- compute_daily(dens$tmin, dens$tmax, dates, cyclic = TRUE,
                             cfg = cfg, latitude = lat)
      agg <- aggregate_daily(daily, dates, cyclic = TRUE, cfg = cfg,
                             temporal = temporal_aggregation)
      for (k in keys) block_out[[k]][valid, ] <- agg[[k]][, layer_names[[k]],
                                                         drop = FALSE]
      if (keep_daily) {
        dmin_all <- dmax_all <- matrix(NA_real_, nrow(vmin), length(dates))
        dmin_all[valid, ] <- dens$tmin
        dmax_all[valid, ] <- dens$tmax
      }
    }
    for (k in keys) {
      terra::writeValues(outputs[[k]], block_out[[k]], row, nr)
    }
    if (!is.null(daily_out)) {
      if (is.null(dmin_all)) dmin_all <- dmax_all <-
          matrix(NA_real_, nrow(vmin), length(dates))
      terra::writeValues(daily_out$tmin, dmin_all, row, nr)
      terra::writeValues(daily_out$tmax, dmax_all, row, nr)
    }
    progress_tick(bar, b, sprintf("%d valid cells", n_valid))
  }
  elapsed <- proc.time()[["elapsed"]] - t0

  result <- lapply(keys, function(k) {
    r <- terra::writeStop(outputs[[k]])
    terra::units(r) <- rep(index_units(k), terra::nlyr(r))
    r
  })
  names(result) <- keys
  if (!is.null(daily_out)) {
    for (v in names(daily_out)) terra::writeStop(daily_out[[v]])
  }

  if ("netCDF" %in% format) {
    for (k in keys) {
      terra::writeCDF(result[[k]], file.path(output_dir, paste0(k, ".nc")),
                      varname = k, unit = index_units(k),
                      overwrite = TRUE)
    }
  }

  provenance <- list(
    thermify = as.character(utils::packageVersion("thermify")),
    terra = as.character(utils::packageVersion("terra")),
    created = format(Sys.time(), tz = "UTC"),
    input = input,
    year = if (daily_input) NULL else year,
    dates = if (daily_input) format(range(dates)) else NULL,
    n_days = length(dates),
    engine = if (daily_input) NULL else temporal,
    interpolation = if (daily_input) NULL else interpolation,
    consistency = if (daily_input) NULL else consistency,
    tempify = if (temporal == "tempify") tempify_version() else NULL,
    max_abs_monthly_mean_error = if (daily_input) NULL else max_mean_error,
    config = cfg, temporal_aggregation = temporal_aggregation,
    crs = terra::crs(tmin, describe = TRUE)$code,
    resolution = terra::res(tmin), extent = as.vector(terra::ext(tmin)),
    n_cells = terra::ncell(tmin), n_valid_cells = n_valid,
    max_cells_per_block = block_cells,
    max_cells_per_batch = if (daily_input && needs_hourly(cfg)) batch_cells
                          else NULL,
    n_blocks = length(starts),
    elapsed_seconds = elapsed, outputs = unname(basename(files)))
  write_provenance(provenance, output_dir)
  attr(result, "provenance") <- provenance
  class(result) <- c("thermify_rast", "list")
  result
}

check_monthly_rasters <- function(tmin, tmax) {
  if (!inherits(tmin, "SpatRaster") || !inherits(tmax, "SpatRaster")) {
    stop("`tmin` and `tmax` must be SpatRaster objects.", call. = FALSE)
  }
  if (terra::nlyr(tmin) != 12L || terra::nlyr(tmax) != 12L) {
    stop("`tmin` and `tmax` must have 12 monthly layers.", call. = FALSE)
  }
  if (!isTRUE(terra::compareGeom(tmin, tmax, stopOnError = FALSE))) {
    stop("`tmin` and `tmax` must share CRS, extent and resolution.",
         call. = FALSE)
  }
  invisible(TRUE)
}

check_daily_rasters <- function(tmin, tmax, dates) {
  if (!inherits(tmin, "SpatRaster") || !inherits(tmax, "SpatRaster")) {
    stop("`tmin` and `tmax` must be SpatRaster objects.", call. = FALSE)
  }
  if (terra::nlyr(tmin) != terra::nlyr(tmax)) {
    stop("`tmin` and `tmax` must have the same number of daily layers.",
         call. = FALSE)
  }
  if (!isTRUE(terra::compareGeom(tmin, tmax, stopOnError = FALSE))) {
    stop("`tmin` and `tmax` must share CRS, extent and resolution.",
         call. = FALSE)
  }
  if (is.null(dates)) {
    tm <- terra::time(tmin)
    if (is.null(tm) || all(is.na(tm))) {
      stop("Daily input needs `dates`, or layers with dates in ",
           "terra::time(tmin).", call. = FALSE)
    }
    dates <- as.Date(tm)
  }
  if (!inherits(dates, "Date") || anyNA(dates)) {
    stop("`dates` must be a Date vector without missing values.",
         call. = FALSE)
  }
  if (length(dates) != terra::nlyr(tmin)) {
    stop(sprintf("`dates` has %d values but the rasters have %d layers.",
                 length(dates), terra::nlyr(tmin)), call. = FALSE)
  }
  if (length(dates) > 1L && any(diff(dates) != 1)) {
    stop("`dates` must be consecutive days.", call. = FALSE)
  }
  dates
}

# Complete seasons, calendar years and months of a daily series, for each
# index key. Returns, per key, the layer names in output order.
series_periods <- function(key, dates, cfg) {
  is_chill <- !startsWith(key, "gdd_")
  period <- if (is_chill) cfg$chill_period else cfg$heat_period
  idx <- season_days(dates, period[1], period[2], cyclic = FALSE)
  lab <- attr(idx, "season")
  seasons <- unique(lab)
  complete <- vapply(seasons, function(s) {
    sum(lab == s) == window_length(s, period)
  }, logical(1))
  year <- as.integer(format(dates, "%Y"))
  years <- unique(year)
  full_year <- vapply(years, function(y) {
    sum(year == y) == (if (ncol_days(y) == 366L) 366L else 365L)
  }, logical(1))
  ym <- format(dates, "%Y-%m")
  months <- unique(ym)
  full_month <- vapply(months, function(m) {
    first <- as.Date(paste0(m, "-01"))
    n <- as.integer(seq(first, by = "month", length.out = 2L)[2] - first)
    sum(ym == m) == n
  }, logical(1))
  list(idx = idx, season = lab, seasons = seasons[complete],
       years = years[full_year], months = months[full_month])
}

series_layers <- function(keys, dates, cfg, temporal) {
  out <- lapply(keys, function(k) {
    p <- series_periods(k, dates, cfg)
    l <- character()
    if ("season" %in% temporal && length(p$seasons)) {
      l <- c(l, "season", paste0("season_", p$seasons))
    }
    if ("annual" %in% temporal && !k %in% c("cu_utah", "cp_dynamic") &&
        length(p$years)) {
      l <- c(l, "annual", paste0("annual_", p$years))
    }
    if ("monthly" %in% temporal && length(p$months)) {
      l <- c(l, sprintf("m%02d", 1:12))
    }
    l
  })
  names(out) <- keys
  out
}

# Aggregate the daily index matrices of a (non-cyclic) daily series to
# complete seasons, years and months, and their means.
aggregate_series <- function(daily, dates, cfg, temporal) {
  res <- list()
  month <- format(dates, "%m")
  ym <- format(dates, "%Y-%m")
  year <- as.integer(format(dates, "%Y"))
  for (key in names(daily)) {
    v <- daily[[key]]
    p <- series_periods(key, dates, cfg)
    layers <- list()
    mean_of <- function(m) {
      if (is.null(dim(m))) return(m)
      out <- rowMeans(m, na.rm = TRUE)
      out[is.nan(out)] <- NA_real_
      out
    }
    if ("season" %in% temporal && length(p$seasons)) {
      s <- vapply(p$seasons, function(x) {
        rowSums(v[, p$idx[p$season == x], drop = FALSE])
      }, numeric(nrow(v)))
      s <- matrix(s, nrow = nrow(v))
      layers$season <- mean_of(s)
      for (j in seq_along(p$seasons)) {
        layers[[paste0("season_", p$seasons[j])]] <- s[, j]
      }
    }
    if ("annual" %in% temporal && !key %in% c("cu_utah", "cp_dynamic") &&
        length(p$years)) {
      a <- vapply(p$years, function(y) {
        rowSums(v[, year == y, drop = FALSE])
      }, numeric(nrow(v)))
      a <- matrix(a, nrow = nrow(v))
      layers$annual <- mean_of(a)
      for (j in seq_along(p$years)) {
        layers[[paste0("annual_", p$years[j])]] <- a[, j]
      }
    }
    if ("monthly" %in% temporal && length(p$months)) {
      in_window <- seq_along(dates) %in% p$idx
      for (m in sprintf("%02d", 1:12)) {
        occ <- p$months[substr(p$months, 6, 7) == m]
        layers[[paste0("m", m)]] <- if (!length(occ)) {
          rep(NA_real_, nrow(v))
        } else {
          tot <- vapply(occ, function(o) {
            cols <- ym == o
            if (key %in% c("cu_utah", "cp_dynamic")) cols <- cols & in_window
            if (!any(cols)) return(rep(NA_real_, nrow(v)))
            rowSums(v[, cols, drop = FALSE])
          }, numeric(nrow(v)))
          mean_of(matrix(tot, nrow = nrow(v)))
        }
      }
    }
    res[[key]] <- do.call(cbind, layers)
  }
  res
}

cell_latitude <- function(r, cells) {
  xy <- terra::xyFromCell(r, cells)
  if (!terra::is.lonlat(r)) {
    v <- terra::vect(xy, crs = terra::crs(r))
    xy <- terra::crds(terra::project(v, "EPSG:4326"))
  }
  xy[, 2]
}

expected_keys <- function(cfg) {
  keys <- character()
  if ("gdd" %in% cfg$indices) {
    for (m in cfg$gdd_methods) for (b in cfg$base) {
      keys <- c(keys, sprintf("gdd_%s_b%s", m, format(b)))
    }
  }
  if ("ch" %in% cfg$indices) keys <- c(keys, paste0("ch_", cfg$ch_methods))
  if ("cu" %in% cfg$indices) keys <- c(keys, "cu_utah")
  if ("cp" %in% cfg$indices) keys <- c(keys, "cp_dynamic")
  keys
}

expected_layers <- function(keys, temporal) {
  out <- lapply(keys, function(k) {
    l <- character()
    if ("season" %in% temporal) l <- c(l, "season")
    if ("annual" %in% temporal && !k %in% c("cu_utah", "cp_dynamic")) {
      l <- c(l, "annual")
    }
    if ("monthly" %in% temporal) l <- c(l, sprintf("m%02d", 1:12))
    l
  })
  names(out) <- keys
  out
}

write_provenance <- function(provenance, output_dir) {
  if (requireNamespace("jsonlite", quietly = TRUE)) {
    jsonlite::write_json(provenance, file.path(output_dir, "provenance.json"),
                         auto_unbox = TRUE, pretty = TRUE, null = "null",
                         digits = NA)
  } else {
    utils::capture.output(utils::str(provenance),
                          file = file.path(output_dir, "provenance.txt"))
  }
}
