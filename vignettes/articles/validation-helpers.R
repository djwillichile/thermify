# Shared tables and figures for the validation articles
# (validation-ceaza.Rmd, validation-inia.Rmd). Both articles source this
# file, so that every network is presented in the same way. The articles
# read only derived metrics from data/; no temperature series.

val_label <- c(average = "Average", modified_average = "Modified average",
               single_triangle = "Single triangle",
               double_triangle = "Double triangle",
               single_sine = "Single sine", double_sine = "Double sine",
               hourly_linvill = "Hourly (Linvill)",
               hourly_sine = "Hourly (sine)", sine = "Sine (daily)")
val_index <- c(gdd = "Degree-days (base 10 degC)",
               ch = "Chilling hours (0-7.2 degC)", cu = "Utah chill units",
               cp = "Chill portions (Dynamic)")
val_level_col <- c(daily = "#0B5563", monthly = "#E8702A",
                   gridded = "#8E5BA8")
val_networks <- c(ceaza = "CEAZA-Met (semi-arid north)",
                  inia = "INIA (Maule)")

# Derived results of one network: metrics, per-station metrics, stations
# (with the number of evaluated heat and chill seasons) and ensemble weights.
val_read <- function(network) {
  f <- function(x) file.path("data", paste0(network, "-", x, ".csv"))
  metrics <- utils::read.csv(f("metrics"))
  per_station <- utils::read.csv(f("per-station"))
  stations <- utils::read.csv(f("stations"), fileEncoding = "UTF-8")
  if (is.null(stations$label)) stations$label <- stations$name
  n_of <- function(ix, m) {
    x <- per_station[per_station$index == ix & per_station$level == "daily" &
                       per_station$method == m, ]
    x$n[match(stations$station, x$station)]
  }
  stations$heat_seasons <- n_of("gdd", "average")
  stations$chill_seasons <- n_of("cp", "hourly_linvill")
  list(metrics = metrics, per_station = per_station, stations = stations,
       weights = utils::read.csv(f("ensemble-weights")))
}

val_stations_table <- function(stations) {
  st <- stations[order(-stations$lat), ]
  knitr::kable(data.frame(Station = st$label,
                          `Latitude (deg)` = round(st$lat, 2),
                          `Elevation (m)` = st$elevation,
                          `Heat seasons` = st$heat_seasons,
                          `Chill seasons` = st$chill_seasons,
                          check.names = FALSE), row.names = FALSE)
}

# Pooled metrics from daily extremes, with the relative bias of the same
# method in the other network.
val_daily_table <- function(metrics, other, other_name, n_stations) {
  d <- metrics[metrics$level == "daily", ]
  o <- other[other$level == "daily", c("index", "method", "rel_bias")]
  names(o)[3] <- "rel_bias_other"
  d <- merge(d, o, by = c("index", "method"), all.x = TRUE)
  d$index <- factor(val_index[d$index], levels = val_index)
  d <- d[order(d$index, abs(d$rel_bias)), ]
  tab <- data.frame(Index = d$index, Method = val_label[d$method],
                    Seasons = d$n,
                    `Relative bias` = sprintf("%+.1f %%", d$rel_bias),
                    MAE = round(d$mae, 1),
                    other = sprintf("%+.1f %%", d$rel_bias_other),
                    check.names = FALSE)
  names(tab)[6] <- other_name
  knitr::kable(tab, row.names = FALSE, caption = paste0(
    "Bias and mean absolute error (MAE, in the units of each index) of the ",
    "season total, pooled over ", n_stations, " stations, with the relative ",
    "bias of the same method in the other network (", other_name, "). ",
    "Methods ordered by absolute bias within each index."))
}

val_per_station_plot <- function(per_station) {
  methods <- list(gdd = c("average", "hourly_linvill", "single_triangle",
                          "single_sine", "modified_average"),
                  ch = c("hourly_linvill", "sine", "hourly_sine"),
                  cu = c("hourly_linvill", "hourly_sine"),
                  cp = c("hourly_linvill", "hourly_sine"))
  op <- graphics::par(mfrow = c(2, 2), mar = c(4, 9, 2.5, 1))
  on.exit(graphics::par(op))
  for (ix in names(methods)) {
    ms <- rev(methods[[ix]])
    x <- per_station[per_station$index == ix & per_station$level == "daily", ]
    vals <- lapply(ms, function(m) x$rel_bias[x$method == m])
    lim <- pmax(pmin(range(unlist(vals), 0), 60), -60)
    plot(NA, xlim = lim, ylim = c(0.5, length(ms) + 0.5), yaxt = "n",
         xlab = "Relative bias per station (%)", ylab = "",
         main = val_index[[ix]], bty = "n", cex.main = 0.95)
    graphics::rect(-5, 0.4, 5, length(ms) + 0.6, col = "grey94", border = NA)
    graphics::abline(v = 0, col = "grey40")
    graphics::axis(2, at = seq_along(ms), labels = val_label[ms], las = 1,
                   tick = FALSE, cex.axis = 0.85)
    for (i in seq_along(ms)) {
      v <- pmax(pmin(vals[[i]], 60), -60)
      graphics::points(v, jitter(rep(i, length(v)), amount = 0.12), pch = 21,
                       bg = grDevices::adjustcolor("#0B5563", 0.6),
                       col = "white", cex = 1.1)
      graphics::segments(stats::median(v), i - 0.3, stats::median(v), i + 0.3,
                         lwd = 3, col = "#E8702A")
    }
  }
}

# Relative bias at the three levels of information, with the method used
# by default in thermify for each index.
val_levels_plot <- function(metrics) {
  sel <- c(gdd = "average", ch = "hourly_linvill", cu = "hourly_linvill",
           cp = "hourly_linvill")
  mat <- sapply(names(sel), function(ix) {
    sapply(c("daily", "monthly", "gridded"), function(lv) {
      metrics$rel_bias[metrics$index == ix & metrics$level == lv &
                         metrics$method == sel[[ix]]]
    })
  })
  graphics::par(mar = c(4, 4.5, 1, 1))
  graphics::barplot(mat, beside = TRUE, col = val_level_col, border = NA,
                    names.arg = c("Degree-days\n(average)",
                                  "Chilling hours\n(Linvill)",
                                  "Utah units\n(Linvill)",
                                  "Chill portions\n(Linvill)"),
                    ylab = "Relative bias of the season total (%)",
                    ylim = range(mat, 0) * 1.15, las = 1)
  graphics::abline(h = 0, col = "grey40")
  graphics::legend("topleft", legend = c("Daily extremes",
                                         "Monthly climatology",
                                         "WorldClim cell"),
                   fill = val_level_col, border = NA, bty = "n")
}

# Bias of the WorldClim cell against station elevation, for chilling hours
# and chill portions (Linvill reconstruction). Values beyond 200 % are drawn
# at 200 %.
val_elevation_plot <- function(per_station, stations) {
  op <- graphics::par(mfrow = c(1, 2), mar = c(4, 4.5, 2.5, 1))
  on.exit(graphics::par(op))
  for (ix in c("ch", "cp")) {
    g <- per_station[per_station$index == ix &
                       per_station$level == "gridded" &
                       per_station$method == "hourly_linvill", ]
    g <- merge(g, stations, by = "station")
    y <- pmin(g$rel_bias, 200)
    plot(g$elevation, y, pch = 21,
         bg = grDevices::adjustcolor("#8E5BA8", 0.7), col = "white",
         cex = 1.3, las = 1, ylim = range(y, 0),
         xlab = "Station elevation (m)", ylab = "Bias of WorldClim (%)",
         main = val_index[[ix]], cex.main = 0.95)
    graphics::abline(h = 0, col = "grey40")
  }
}

val_weights_table <- function(weights) {
  w <- weights[weights$weight > 0.005, c("scheme", "method", "weight",
                                         "cv_rmse", "cv_bias")]
  w$method <- val_label[w$method]
  names(w) <- c("Scheme", "Member with weight", "Weight",
                "CV RMSE (degC day)", "CV bias (degC day)")
  knitr::kable(w, row.names = FALSE, digits = 3)
}

# ---- Comparison across networks (validation-summary.Rmd) ------------------

# One row per network: region, stations, elevation and seasons evaluated.
val_networks_table <- function(nets, region, period) {
  rows <- lapply(names(nets), function(k) {
    v <- nets[[k]]
    n <- function(ix, m) {
      v$metrics$n[v$metrics$index == ix & v$metrics$level == "daily" &
                    v$metrics$method == m]
    }
    data.frame(Network = val_networks[[k]], Region = region[[k]],
               Stations = nrow(v$stations),
               `Elevation (m)` = paste(range(v$stations$elevation),
                                       collapse = "-"),
               `Heat seasons` = n("gdd", "average"),
               `Chill seasons` = n("cp", "hourly_linvill"),
               Period = period[[k]], check.names = FALSE)
  })
  knitr::kable(do.call(rbind, rows), row.names = FALSE)
}

# Relative bias of every method and level, one column per network.
val_compare_table <- function(nets, level = "daily") {
  cols <- lapply(names(nets), function(k) {
    m <- nets[[k]]$metrics
    m <- m[m$level == level, c("index", "method", "rel_bias")]
    names(m)[3] <- k
    m
  })
  d <- Reduce(function(a, b) merge(a, b, by = c("index", "method"),
                                   all = TRUE), cols)
  d$index <- factor(val_index[d$index], levels = val_index)
  d <- d[order(d$index, abs(d[[names(nets)[1]]])), ]
  tab <- data.frame(Index = d$index, Method = val_label[d$method])
  for (k in names(nets)) tab[[val_networks[[k]]]] <- sprintf("%+.1f %%", d[[k]])
  knitr::kable(tab, row.names = FALSE)
}

# Relative bias at the three levels of information, by network, for the
# default method of each index.
val_compare_plot <- function(nets) {
  sel <- c(gdd = "average", ch = "hourly_linvill", cu = "hourly_linvill",
           cp = "hourly_linvill")
  levels <- c("daily", "monthly", "gridded")
  op <- graphics::par(mfrow = c(2, 2), mar = c(3, 4.5, 2.5, 1),
                      oma = c(2.5, 0, 0, 0))
  on.exit(graphics::par(op))
  for (ix in names(sel)) {
    mat <- sapply(names(nets), function(k) {
      m <- nets[[k]]$metrics
      sapply(levels, function(lv) {
        m$rel_bias[m$index == ix & m$level == lv & m$method == sel[[ix]]]
      })
    })
    graphics::barplot(mat, beside = TRUE, col = val_level_col, border = NA,
                      names.arg = c(ceaza = "CEAZA-Met (north)",
                                    inia = "INIA (Maule)")[names(nets)],
                      ylim = range(mat, 0) * 1.15, las = 1,
                      ylab = "Relative bias (%)",
                      main = paste0(val_index[[ix]], ", ",
                                    val_label[[sel[[ix]]]]),
                      cex.main = 0.9)
    graphics::abline(h = 0, col = "grey40")
  }
  # One legend below the four panels.
  graphics::par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0),
                new = TRUE)
  graphics::plot.new()
  graphics::legend("bottom", legend = c("Daily extremes",
                                        "Monthly climatology",
                                        "WorldClim cell"),
                   fill = val_level_col, border = NA, bty = "n", horiz = TRUE)
}
