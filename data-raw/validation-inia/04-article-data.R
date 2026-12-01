# Step 4: compact tables for the pkgdown article
# vignettes/articles/validation-inia.Rmd, from the results of 03-validate.R.
# Only derived metrics are copied: no temperature series and no per-season
# values.
#
#   LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/04-article-data.R

res <- "data-raw/validation-inia/results"
out <- "vignettes/articles/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

stations <- utils::read.csv(file.path(res, "inia-stations.csv"),
                            fileEncoding = "UTF-8")
stations <- stations[stations$selected,
                     c("station", "name", "label", "province", "lat", "lon",
                       "elevation", "heat_seasons", "chill_seasons")]
utils::write.csv(stations, file.path(out, "inia-stations.csv"),
                 row.names = FALSE, fileEncoding = "UTF-8")
for (f in c("inia-metrics.csv", "inia-per-station.csv",
            "inia-ensemble-weights.csv")) {
  file.copy(file.path(res, f), file.path(out, f), overwrite = TRUE)
}
