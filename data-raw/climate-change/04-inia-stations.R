# Projected change of agroclimatic thermal indices at the INIA stations of
# the Maule region: delta method on the observed hourly series, as for the
# CEAZA-Met stations (02-ceaza-stations.R).
#
# For each global climate model (GCM) and scenario, the monthly change of
# minimum and maximum temperature at the station's WorldClim cell is taken
# from the period of the record to 2041-2060 (change_from_record() in
# helpers.R) and applied to every hour of the station's observed record
# (shift_hourly()). The indices are then computed from the modified hourly
# series, season by season, exactly as the reference of the validation.
#
# The same changes are also applied to the station's WorldClim 1970-2000
# monthly values, and the indices are computed from the monthly values with
# the method of the Cauquenes maps (01-cauquenes.R): densified to daily
# values and reconstructed hourly with the Linvill model. Both estimates
# then receive exactly the same warming, so their difference isolates the
# effect of the method (observed hourly record against a monthly
# climatology), not of the reference period.
#
#   Rscript data-raw/climate-change/04-inia-stations.R
#
# Needs the hourly cache of data-raw/validation-inia/02-download.R. The
# output contains only derived season means, never the INIA records.
# Data: Red Agrometeorologica de INIA, www.agrometeorologia.cl (data
# obtained in a collaboration between INIA and Universidad San Sebastian);
# WorldClim 2.1 and its CMIP6 projections.

library(thermify)
source("data-raw/climate-change/helpers.R")
wc_dir <- Sys.getenv("THERMIFY_DATA", file.path(tempdir(), "worldclim"))
cache <- Sys.getenv("THERMIFY_INIA_CACHE",
                    file.path(tools::R_user_dir("thermify", "cache"), "inia"))
out_dir <- "vignettes/articles/data"
cores <- as.integer(Sys.getenv("THERMIFY_CORES", "4"))

gcms <- c("ACCESS-CM2", "BCC-CSM2-MR", "CanESM5", "CMCC-ESM2",
          "CNRM-CM6-1-HR", "EC-Earth3-Veg", "GISS-E2-1-G", "HadGEM3-GC31-LL",
          "INM-CM5-0", "IPSL-CM6A-LR", "MIROC6", "MPI-ESM1-2-HR",
          "MRI-ESM2-0", "UKESM1-0-LL")
ssps <- c("245", "585")
period <- "2041-2060"

stations <- utils::read.csv("data-raw/validation-inia/results/inia-stations.csv",
                            fileEncoding = "UTF-8")
stations <- stations[stations$selected, ]
hourly_file <- function(code) file.path(cache, "hourly", paste0(code, ".rds"))
stations <- stations[file.exists(hourly_file(stations$station)), ]
if (!nrow(stations)) stop("No hourly INIA records in ", cache)
pts <- terra::vect(stations, geom = c("lon", "lat"), crs = "EPSG:4326")
region <- terra::ext(terra::buffer(pts, 2000))
cell <- function(r) as.matrix(terra::extract(r, pts, ID = FALSE))
wc_now <- list(tmin = cell(worldclim_region("tmin", region, wc_dir,
                                            mask = FALSE)),
               tmax = cell(worldclim_region("tmax", region, wc_dir,
                                            mask = FALSE)))

# Season indices from 12 monthly values (January to December), with the
# method of the Cauquenes maps.
monthly_indices <- function(tmin, tmax, latitude) {
  r <- thermify(tmin, tmax, input = "monthly", latitude = latitude,
                temporal = "native", indices = c("gdd", "ch", "cu", "cp"),
                gdd_methods = "average", base = 10, ch_methods = "hourly",
                hourly_method = "linvill")
  s <- r$summary[r$summary$aggregation == "season", ]
  stats::setNames(s$value, s$index)[c("gdd", "ch", "cu", "cp")]
}

# Fill the raster cache serially: the parallel workers below then only read
# it, and never write the same cache file at the same time.
for (s in ssps) for (g in gcms) for (p in unique(c(period, "2021-2040"))) {
  for (v in c("tmin", "tmax")) {
    worldclim_future_region(v, region, gcm = g, ssp = s, period = p,
                            path = wc_dir, mask = FALSE)
  }
}
future_cells <- function(v, g, s, p) {
  cell(worldclim_future_region(v, region, gcm = g, ssp = s, period = p,
                               path = wc_dir, mask = FALSE))
}

run_station <- function(i) {
  code <- stations$station[i]
  if (anyNA(c(wc_now$tmin[i, ], wc_now$tmax[i, ]))) {
    message(stations$label[i], ": no WorldClim data at the station's cell")
    return(NULL)
  }
  h <- readRDS(hourly_file(code))
  h$prom <- h$temperature          # column name used by shift_hourly()
  base <- season_indices(h$time, h$prom)
  if (is.null(base)) return(NULL)
  base_mean <- tapply(base$value, base$index, mean)
  n_seasons <- tapply(base$value, base$index, length)
  record_mid <- mean(as.integer(format(h$time[!is.na(h$prom)], "%Y")))
  w <- min(max((record_mid - 1985) / (2030 - 1985), 0), 1)
  rows <- list()
  for (s in ssps) for (g in gcms) {
    d50_min <- future_cells("tmin", g, s, period)[i, ] - wc_now$tmin[i, ]
    d50_max <- future_cells("tmax", g, s, period)[i, ] - wc_now$tmax[i, ]
    d30_min <- future_cells("tmin", g, s, "2021-2040")[i, ] - wc_now$tmin[i, ]
    d30_max <- future_cells("tmax", g, s, "2021-2040")[i, ] - wc_now$tmax[i, ]
    d_min <- change_from_record(d50_min, d30_min, record_mid)
    d_max <- change_from_record(d50_max, d30_max, record_mid)
    if (anyNA(c(d_min, d_max))) next
    fut <- season_indices(h$time, shift_hourly(h, d_min, d_max))
    fut_mean <- tapply(fut$value, fut$index, mean)
    # Monthly method with the same warming: from the record period
    # (WorldClim + w * 2021-2040 change) to 2041-2060.
    mon_base <- monthly_indices(wc_now$tmin[i, ] + w * d30_min,
                                wc_now$tmax[i, ] + w * d30_max,
                                stations$lat[i])
    mon_fut <- monthly_indices(wc_now$tmin[i, ] + d50_min,
                               wc_now$tmax[i, ] + d50_max, stations$lat[i])
    ix <- names(base_mean)
    rows[[length(rows) + 1L]] <- data.frame(
      station = code, ssp = s, gcm = g, index = ix,
      seasons = as.vector(n_seasons[ix]),
      baseline = as.vector(base_mean[ix]),
      future = as.vector(fut_mean[ix]),
      change = as.vector(fut_mean[ix] - base_mean[ix]),
      monthly_baseline = as.vector(mon_base[ix]),
      monthly_change = as.vector(mon_fut[ix] - mon_base[ix]),
      delta_tmin = mean(d_min), delta_tmax = mean(d_max),
      record_mid = round(record_mid, 1))
  }
  message(stations$label[i], ": done")
  do.call(rbind, rows)
}
res <- do.call(rbind, parallel::mclapply(seq_len(nrow(stations)), run_station,
                                         mc.cores = cores))
num <- vapply(res, is.numeric, TRUE)
res[num] <- lapply(res[num], round, 3)
utils::write.csv(res, file.path(out_dir, "cc-inia-stations.csv"),
                 row.names = FALSE)
message("Done")
