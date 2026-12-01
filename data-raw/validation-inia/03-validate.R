# Step 3: validate thermify against observed hourly temperature at the INIA
# stations, with the same protocol as the CEAZA-Met validation
# (data-raw/validation-ceaza/03-validate.R).
#
# Reference: indices computed directly from the observed hourly means.
# Estimates: (daily) the station's daily extremes with each daily method and
# the hourly reconstructions; (monthly) the station's monthly climatology
# densified with pchip_mp; (gridded) the WorldClim 2.1 30" cell containing
# the station.
#
#   Rscript data-raw/validation-inia/03-validate.R
#
# Reads the hourly cache written by 02-download.R and writes derived results
# only to data-raw/validation-inia/results/. The per-season values
# (inia-seasons.csv) are kept out of git until INIA confirms that they may
# be published (see .gitignore); the pooled metrics are published.
#
# Data: Red Agrometeorologica de INIA, www.agrometeorologia.cl (in
# collaboration with Universidad San Sebastian); WorldClim 2.1 (Fick &
# Hijmans 2017).

library(thermify)
cache <- Sys.getenv("THERMIFY_INIA_CACHE",
                    file.path(tools::R_user_dir("thermify", "cache"), "inia"))
wc_dir <- Sys.getenv("THERMIFY_DATA", file.path(tempdir(), "worldclim"))
out_dir <- "data-raw/validation-inia/results"
min_seasons <- 5

stations <- utils::read.csv(file.path(out_dir, "inia-stations.csv"),
                            fileEncoding = "UTF-8")
hourly_file <- function(code) file.path(cache, "hourly", paste0(code, ".rds"))
stations <- stations[file.exists(hourly_file(stations$station)), ]
message(nrow(stations), " stations with cached data")

# WorldClim 2.1 30" monthly normals at the stations.
pts <- terra::vect(stations, geom = c("lon", "lat"), crs = "EPSG:4326")
region <- terra::buffer(pts, 2000)
wc_tmin <- worldclim_region("tmin", region, path = wc_dir, mask = FALSE)
wc_tmax <- worldclim_region("tmax", region, path = wc_dir, mask = FALSE)
cell_tmin <- terra::extract(wc_tmin, pts, ID = FALSE)
cell_tmax <- terra::extract(wc_tmax, pts, ID = FALSE)

gdd_methods <- c("average", "modified_average", "single_sine",
                 "single_triangle", "double_sine", "double_triangle")
results <- list()
for (i in seq_len(nrow(stations))) {
  st <- stations[i, ]
  h <- readRDS(hourly_file(st$station))
  # Values are not fully validated by INIA: the plausible range removes
  # sensor spikes before gaps of up to 2 hours are filled.
  sh <- prepare_station_hourly(h$time, h$temperature, max_gap = 2,
                               range = c(-15, 45))
  gridded <- list(tmin = unlist(cell_tmin[i, ]), tmax = unlist(cell_tmax[i, ]))
  if (anyNA(gridded$tmin) || anyNA(gridded$tmax)) gridded <- NULL
  v <- validate_station(sh, latitude = st$lat, base = 10,
                        gdd_methods = gdd_methods, gridded = gridded,
                        temporal = "native")
  n_seasons <- tapply(v$seasons$season, v$seasons$index,
                      function(s) length(unique(s)))
  message(sprintf("[%d/%d] %s: %s", i, nrow(stations), st$label,
                  paste(names(n_seasons), n_seasons, sep = " ",
                        collapse = ", ")))
  results[[st$station]] <- v
}

# Stations with at least min_seasons complete heat and chill seasons.
n_of <- function(v, ix) length(unique(v$seasons$season[v$seasons$index == ix]))
selected <- vapply(results, function(v) {
  n_of(v, "gdd") >= min_seasons && n_of(v, "cp") >= min_seasons
}, TRUE)
stations$heat_seasons <- vapply(stations$station, function(k) {
  if (is.null(results[[k]])) 0L else n_of(results[[k]], "gdd")
}, 0L)
stations$chill_seasons <- vapply(stations$station, function(k) {
  if (is.null(results[[k]])) 0L else n_of(results[[k]], "cp")
}, 0L)
stations$selected <- stations$station %in% names(results)[selected]
results <- results[selected]
message(length(results), " stations with at least ", min_seasons,
        " complete heat and chill seasons")
if (!length(results)) stop("No station has enough complete seasons.")

seasons <- do.call(rbind, lapply(names(results), function(k) {
  s <- results[[k]]$seasons
  if (!nrow(s)) return(NULL)
  cbind(station = k, s)
}))
excluded <- do.call(rbind, lapply(names(results), function(k) {
  e <- results[[k]]$excluded
  if (!nrow(e)) return(NULL)
  cbind(station = k, e)
}))
quality <- do.call(rbind, lapply(names(results), function(k) {
  cbind(station = k, as.data.frame(as.list(unlist(results[[k]]$quality))))
}))

# Pooled metrics across stations, per index, level and method.
groups <- unique(seasons[, c("index", "level", "method")])
pooled <- do.call(rbind, lapply(seq_len(nrow(groups)), function(j) {
  g <- groups[j, ]
  d <- seasons[seasons$index == g$index & seasons$level == g$level &
                 seasons$method == g$method, ]
  cbind(g, stations = length(unique(d$station)),
        validation_metrics(d$estimate, d$observed), row.names = NULL)
}))

# Metrics per station (no season values).
per_station <- do.call(rbind, lapply(names(results), function(k) {
  s <- seasons[seasons$station == k, ]
  g <- unique(s[, c("index", "level", "method")])
  do.call(rbind, lapply(seq_len(nrow(g)), function(j) {
    d <- s[s$index == g$index[j] & s$level == g$level[j] &
             s$method == g$method[j], ]
    cbind(station = k, g[j, ], validation_metrics(d$estimate, d$observed),
          row.names = NULL)
  }))
}))

# Ensemble weights for daily GDD (leave one station out).
ens <- NULL
if (length(results) >= 3) {
  ens <- do.call(rbind, lapply(c("stacking", "bma", "akaike"), function(sc) {
    w <- gdd_ensemble_weights(results, level = "daily", scheme = sc,
                              methods = c("average", "single_sine",
                                          "single_triangle", "double_sine",
                                          "double_triangle"))
    data.frame(scheme = sc, method = names(w$weights),
               weight = unname(w$weights),
               cv_rmse = w$cv$rmse, cv_bias = w$cv$bias)
  }))
}

num <- function(d) {
  k <- vapply(d, is.numeric, TRUE)
  d[k] <- lapply(d[k], round, 3)
  d
}
utils::write.csv(stations, file.path(out_dir, "inia-stations.csv"),
                 row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(num(seasons), file.path(out_dir, "inia-seasons.csv"),
                 row.names = FALSE)
utils::write.csv(num(pooled), file.path(out_dir, "inia-metrics.csv"),
                 row.names = FALSE)
utils::write.csv(num(per_station), file.path(out_dir, "inia-per-station.csv"),
                 row.names = FALSE)
utils::write.csv(excluded, file.path(out_dir, "inia-excluded.csv"),
                 row.names = FALSE)
utils::write.csv(quality, file.path(out_dir, "inia-quality.csv"),
                 row.names = FALSE)
if (!is.null(ens)) {
  utils::write.csv(num(ens), file.path(out_dir, "inia-ensemble-weights.csv"),
                   row.names = FALSE)
}
writeLines(c(paste("thermify", as.character(utils::packageVersion("thermify"))),
             paste("stations:", length(results)),
             paste("created:", format(Sys.time(), tz = "UTC"))),
           file.path(out_dir, "inia-provenance.txt"))
message("Done")
