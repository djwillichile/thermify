# Minimal client for the API v4 of the INIA agrometeorological network
# (Red Agrometeorologica de INIA, https://agrometeorologia.cl).
#
# Access is restricted: INIA grants a key to each authorised project, with
# conditions of use. The key must never be published, so it is read from the
# environment and never written in code, logs or results. Put it in your
# personal ~/.Renviron (outside the repository):
#
#   INIA_API_KEY=...
#
# Data are cached locally and are not redistributed with thermify. Cite as:
# Red Agrometeorologica de INIA. (day month year). Agrometeorologia: red
# agrometeorologica del Instituto de Investigaciones Agropecuarias (INIA).
# Available at: www.agrometeorologia.cl
#
# Samples are taken every 15 minutes at 2 m, in fixed UTC-4 (no daylight
# saving). Values are not fully validated by INIA.

inia_base <- "https://agromet.inia.cl/api/v4/"

inia_key <- function() {
  key <- Sys.getenv("INIA_API_KEY")
  if (!nzchar(key)) {
    stop("Set INIA_API_KEY (the key granted by INIA) in your ~/.Renviron.",
         call. = FALSE)
  }
  key
}

# One GET request; returns the parsed `response` element. Errors never show
# the URL, because it contains the key.
inia_get <- function(endpoint, ..., pause = 2, attempts = 4) {
  args <- list(...)
  query <- paste(names(args), vapply(args, as.character, ""), sep = "=",
                 collapse = "&")
  url <- paste0(inia_base, endpoint, "/?", query,
                if (nzchar(query)) "&" else "", "key=", inia_key())
  public <- paste0(endpoint, "/?", query)
  txt <- NULL
  for (attempt in seq_len(attempts)) {
    txt <- tryCatch(suppressWarnings(
      paste(readLines(url, warn = FALSE, encoding = "UTF-8"), collapse = "\n")),
      error = function(e) NULL)
    if (!is.null(txt)) break
    Sys.sleep(10 * attempt)
  }
  Sys.sleep(pause)
  if (is.null(txt)) {
    stop("The INIA API did not answer: ", public, call. = FALSE)
  }
  out <- tryCatch(jsonlite::fromJSON(txt), error = function(e) NULL)
  if (is.null(out) || !"response" %in% names(out)) {
    stop("Unexpected answer from the INIA API: ", public, call. = FALSE)
  }
  out$response
}

# Stations available to the key.
inia_stations <- function() {
  s <- inia_get("estaciones")
  num <- c("latitud", "longitud", "elevacion", "intervalo")
  s[num] <- lapply(s[num], as.numeric)
  s
}

# Samples of one variable between two dates (inclusive). Variable 2002 is
# air temperature. Returns time (POSIXct, Etc/GMT+4) and value.
inia_samples <- function(station, from, to, variable = 2002, pause = 2) {
  r <- inia_get("muestras", estacion = station, variable = variable,
                desde = format(as.Date(from)), hasta = format(as.Date(to)),
                pause = pause)
  empty <- data.frame(time = as.POSIXct(character(), tz = "Etc/GMT+4"),
                      value = numeric())
  # A period without data (e.g. a sensor failure) is answered with the text
  # "no se encontraron datos": an empty month, not an error.
  if (is.character(r) && any(grepl("no se encontraron datos", r,
                                   ignore.case = TRUE))) {
    return(empty)
  }
  if (length(r) && !is.data.frame(r)) {
    # The API answers with a text message instead of samples, e.g. when the
    # period is beyond the last date the key may query.
    stop("INIA API, station ", station, ", ", format(as.Date(from)), " to ",
         format(as.Date(to)), ": ", paste(as.character(r), collapse = " "),
         call. = FALSE)
  }
  if (!length(r) || !NROW(r)) return(empty)
  data.frame(time = as.POSIXct(r$tiempo, format = "%Y-%m-%d %H:%M",
                               tz = "Etc/GMT+4"),
             value = suppressWarnings(as.numeric(r$valor)))
}

# Hourly means from 15-minute samples. The samples at H:00, H:15, H:30 and
# H:45 form hour H (the hour is labelled by its start, as in the CEAZA-Met
# validation). Samples outside `range` (sensor spikes; INIA has not
# validated every value) are removed before counting and averaging, so a
# single spike cannot pull an hourly mean into the plausible range. An hour
# needs at least `min_samples` valid samples.
inia_hourly <- function(samples, min_samples = 3, range = c(-15, 45)) {
  v <- samples$value
  samples$value[!is.na(v) & (v < range[1] | v > range[2])] <- NA
  s <- samples[!is.na(samples$time) & !is.na(samples$value), ]
  if (!nrow(s)) {
    return(data.frame(time = as.POSIXct(character(), tz = "Etc/GMT+4"),
                      temperature = numeric(), n = integer()))
  }
  hour <- format(s$time, "%Y-%m-%d %H:00", tz = "Etc/GMT+4")
  n <- tapply(s$value, hour, length)
  m <- tapply(s$value, hour, mean)
  out <- data.frame(time = as.POSIXct(names(m), format = "%Y-%m-%d %H:%M",
                                      tz = "Etc/GMT+4"),
                    temperature = as.vector(m), n = as.vector(n))
  out$temperature[out$n < min_samples] <- NA
  out[order(out$time), ]
}
