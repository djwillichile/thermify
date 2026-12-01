# Architecture diagram of thermify, drawn with grid and written as SVG to
# vignettes/architecture.svg, used by vignette("thermify").
#
# The diagram is vertical so that it fits narrow screens, and vector, so that
# it stays sharp at any width. Run from the package root after changing the
# pipeline:
#   Rscript data-raw/architecture.R

library(grid)

col_data <- "#0B5563"     # data at each temporal resolution
col_fun <- "#E8702A"      # functions
col_text <- "#1F2933"
col_line <- "#52606D"
font <- "sans"

draw_architecture <- function() {
  grid.newpage()
  pushViewport(viewport(xscale = c(0, 100), yscale = c(5, 118)))

  box <- function(x, y, w, h, title, sub = NULL, fill = col_data) {
    grid.roundrect(unit(x, "native"), unit(y, "native"), unit(w, "native"),
                   unit(h, "native"), r = unit(0.12, "snpc"),
                   gp = gpar(fill = fill, col = NA))
    dy <- if (is.null(sub)) 0 else 1.9
    grid.text(title, unit(x, "native"), unit(y + dy, "native"),
              gp = gpar(col = "white", fontsize = 13, fontface = "bold",
                        fontfamily = font))
    if (!is.null(sub)) {
      grid.text(sub, unit(x, "native"), unit(y - 2.4, "native"),
                gp = gpar(col = "white", fontsize = 10.5, fontfamily = font))
    }
  }
  fun_label <- function(x, y, label, just = "centre") {
    grid.text(label, unit(x, "native"), unit(y, "native"), just = just,
              gp = gpar(col = col_fun, fontsize = 11, fontface = "bold",
                        fontfamily = "mono"))
  }
  arrow_v <- function(x, y0, y1) {
    grid.lines(unit(c(x, x), "native"), unit(c(y0, y1), "native"),
               arrow = arrow(length = unit(2.2, "mm"), type = "closed"),
               gp = gpar(col = col_line, fill = col_line, lwd = 1.6))
  }
  idx_box <- function(x, y, w, h, title, funs) {
    grid.roundrect(unit(x, "native"), unit(y, "native"), unit(w, "native"),
                   unit(h, "native"), r = unit(0.08, "snpc"),
                   gp = gpar(fill = "#FDF1E7", col = col_fun, lwd = 1.2))
    grid.text(title, unit(x, "native"), unit(y + h / 2 - 3, "native"),
              gp = gpar(col = col_text, fontsize = 10.5, fontface = "bold",
                        fontfamily = font))
    for (i in seq_along(funs)) {
      grid.text(funs[i], unit(x, "native"),
                unit(y + h / 2 - 3 - 3.6 * i, "native"),
                gp = gpar(col = col_fun, fontsize = 10, fontfamily = "mono"))
    }
  }

  # Stage 1-3: temporal resolution, from top to bottom.
  box(50, 112, 64, 9, "Monthly normals",
      "12 values per site, or a 12-layer SpatRaster")
  arrow_v(50, 107.5, 98.5)
  fun_label(53, 103, "densify_monthly()", just = "left")
  box(50, 94, 64, 9, "Daily Tmin / Tmax", "observed, or densified")
  arrow_v(50, 89.5, 80.5)
  fun_label(53, 85, "hourly_temperatures()", just = "left")
  box(50, 76, 64, 9, "Hourly temperature", "observed, or reconstructed")

  # Indices: from daily extremes and from hourly temperature.
  idx_box(25, 54, 44, 22, "From daily extremes",
          c("degree_days()", "chill_hours()"))
  idx_box(75, 54, 44, 22, "From hourly temperature",
          c("degree_hours()", "chill_hours_hourly()", "chill_units()",
            "chill_portions()"))
  # Daily extremes also feed the daily indices directly.
  grid.lines(unit(c(18, 8, 8), "native"), unit(c(94, 94, 65), "native"),
             arrow = arrow(length = unit(2.2, "mm"), type = "closed"),
             gp = gpar(col = col_line, fill = col_line, lwd = 1.6))
  arrow_v(75, 71.5, 65)

  # Aggregation and outputs.
  arrow_v(25, 43, 35.5)
  arrow_v(75, 43, 35.5)
  box(50, 30, 90, 10, "Seasons and aggregation",
      "season_days()  |  thermify()  |  thermify_rast()", fill = col_fun)
  arrow_v(50, 25, 17.5)
  box(50, 12, 90, 10, "Outputs",
      "data frames  |  GeoTIFF  |  NetCDF  |  provenance")

  popViewport()
}

grDevices::svg("vignettes/architecture.svg", width = 6.4, height = 7.2,
               bg = "white")
draw_architecture()
grDevices::dev.off()
message("Written vignettes/architecture.svg")
