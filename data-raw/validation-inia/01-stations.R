# Step 1: metadata of the INIA stations authorised for this project.
# Writes only station metadata (code, name, coordinates, elevation, period
# of record), which INIA publishes at agrometeorologia.cl; no temperature
# values.
#
# Run from the package root with INIA_API_KEY set in ~/.Renviron:
#   Rscript data-raw/validation-inia/01-stations.R
#
# Data: Red Agrometeorologica de INIA, www.agrometeorologia.cl

source("data-raw/validation-inia/inia-api.R")
# Station names have accents and the labels an en dash: in a non-UTF-8
# locale (e.g. LANG=C) write.csv() would corrupt them.
if (!isTRUE(l10n_info()[["UTF-8"]])) {
  stop("Run in a UTF-8 locale, e.g. LC_ALL=C.UTF-8 Rscript ...")
}
out_dir <- "data-raw/validation-inia/results"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Stations authorised by INIA for the project (secano and central valley of
# the Maule region, around the province of Cauquenes).
authorised <- c("INIA-22", "INIA-212", "INIA-46", "INIA-7", "INIA-11",
                "INIA-12", "INIA-14", "INIA-135", "INIA-136", "INIA-227",
                "INIA-215", "INIA-154")

s <- inia_stations()
s <- s[s$identificador %in% authorised, ]
missing <- setdiff(authorised, s$identificador)
if (length(missing)) {
  warning("Not available to this key: ", paste(missing, collapse = ", "))
}

stations <- data.frame(
  station = s$identificador,
  # INIA asks that names are not altered and are published with the
  # institution's acronym, e.g. "Remehue - INIA".
  name = s$nombre,
  label = paste(s$nombre, "– INIA"),
  commune = s$comuna, province = s$provincia, region = s$region,
  lat = s$latitud, lon = s$longitud, elevation = s$elevacion,
  interval_min = s$intervalo,
  first_record = substr(s$primer_dato, 1, 10),
  last_record = substr(s$ultimo_dato, 1, 10))
stations <- stations[order(stations$lat, decreasing = TRUE), ]
utils::write.csv(stations, file.path(out_dir, "inia-stations.csv"),
                 row.names = FALSE, fileEncoding = "UTF-8")
message(nrow(stations), " stations written")
print(stations[c("station", "label", "elevation", "first_record",
                 "last_record")], row.names = FALSE)
