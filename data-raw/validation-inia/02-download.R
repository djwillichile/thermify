# Step 2: download the 15-minute air temperature of the authorised INIA
# stations into a local cache (never into the repository), then aggregate it
# to hourly means.
#
#   Rscript data-raw/validation-inia/02-download.R
#
# INIA asks for requests over short periods of time, so the series are
# requested one station-month at a time, with a pause between requests.
# Each month is cached as it arrives: if the run stops, running the script
# again resumes where it stopped. With 12 stations and about 15 years of
# record expect a few thousand requests and one to two hours.
#
# Options (environment variables):
#   THERMIFY_INIA_CACHE  cache directory
#                        (default tools::R_user_dir("thermify", "cache")/inia)
#   INIA_FROM, INIA_TO   period to download (default 2000-01-01 to
#                        2025-12-31, the last date the project's key may
#                        query); each station starts at its first record
#   INIA_PAUSE           seconds between requests (default 2)
#
# The access granted by INIA is valid until 31 December 2026.
# Data: Red Agrometeorologica de INIA, www.agrometeorologia.cl

source("data-raw/validation-inia/inia-api.R")
invisible(inia_key())
cache <- Sys.getenv("THERMIFY_INIA_CACHE",
                    file.path(tools::R_user_dir("thermify", "cache"), "inia"))
dir.create(file.path(cache, "raw"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(cache, "hourly"), recursive = TRUE, showWarnings = FALSE)
from <- as.Date(Sys.getenv("INIA_FROM", "2000-01-01"))
to <- as.Date(Sys.getenv("INIA_TO", "2025-12-31"))
pause <- as.numeric(Sys.getenv("INIA_PAUSE", "2"))

stations <- utils::read.csv("data-raw/validation-inia/results/inia-stations.csv",
                            fileEncoding = "UTF-8")

month_starts <- function(a, b) {
  seq(as.Date(format(a, "%Y-%m-01")), b, by = "month")
}

for (i in seq_len(nrow(stations))) {
  st <- stations[i, ]
  first <- max(from, as.Date(st$first_record), na.rm = TRUE)
  last <- min(to, as.Date(st$last_record), na.rm = TRUE)
  if (is.na(first) || is.na(last) || first > last) next
  months <- month_starts(first, last)
  dir.create(file.path(cache, "raw", st$station), showWarnings = FALSE)
  month_file <- function(m0) {
    file.path(cache, "raw", st$station, paste0(format(m0, "%Y-%m"), ".rds"))
  }
  # Last day each month must cover in this run (the end of the month, or
  # the end of the requested period).
  month_end <- function(m0) min(seq(m0, by = "month", length.out = 2)[2] - 1,
                                last)
  # A cached month is reused only if it covers the requested interval: a
  # month cached partially (because the period or the record ended within
  # it) is downloaded again when a later run asks for more of it.
  covered <- function(m0) {
    f <- month_file(m0)
    if (!file.exists(f)) return(FALSE)
    to <- attr(readRDS(f), "covered_to")
    !is.null(to) && as.Date(to) >= month_end(m0)
  }
  todo <- months[!vapply(seq_along(months), function(j) covered(months[j]),
                         TRUE)]
  message(sprintf("[%d/%d] %s: %d months, %d to download", i,
                  nrow(stations), st$label, length(months), length(todo)))
  for (k in seq_along(todo)) {
    m0 <- todo[k]
    m1 <- month_end(m0)
    x <- inia_samples(st$station, m0, m1, variable = 2002, pause = pause)
    attr(x, "covered_to") <- format(m1)
    saveRDS(x, month_file(m0))
    if (k %% 12 == 0) message("    ", format(m0, "%Y-%m"))
  }
  # Hourly means of the whole record.
  files <- list.files(file.path(cache, "raw", st$station), "\\.rds$",
                      full.names = TRUE)
  raw <- do.call(rbind, lapply(files, readRDS))
  raw <- raw[!duplicated(raw$time), ]
  h <- inia_hourly(raw, min_samples = 3)
  saveRDS(h, file.path(cache, "hourly", paste0(st$station, ".rds")))
  message(sprintf("    %d samples, %d hourly values (%.1f %% of hours valid)",
                  nrow(raw), nrow(h), 100 * mean(!is.na(h$temperature))))
}
message("Cache: ", cache)
