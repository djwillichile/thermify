# Validation with INIA agrometeorological stations

Second empirical validation of thermify against **observed** hourly air
temperature, after the CEAZA-Met validation in the semi-arid north
(`data-raw/validation-ceaza/`). It covers the secano and central valley of
the Maule and Ñuble regions, around the province of Cauquenes, with the same
protocol (`vignette("validation")`).

Data: Red Agrometeorológica de INIA, www.agrometeorologia.cl, in
collaboration with Universidad San Sebastián. Access through the API v4 of
the network was granted by INIA for this project, with conditions of use:

- the data are used for research only, are not sold and are **not
  redistributed**: the 15-minute and hourly series stay in a local cache
  and never enter this repository;
- the access key is personal to the project and **must never be published**:
  the scripts read it from the `INIA_API_KEY` environment variable;
- publications cite the source and the collaboration between INIA and the
  authorised institution, show the logo of the network
  (<https://agrometeorologia.cl/download/logo.png>) and keep the station
  names with the acronym, e.g. "Chanco – INIA".

Citation: Red Agrometeorológica de INIA. (day month year).
Agrometeorología: red agrometeorológica del Instituto de Investigaciones
Agropecuarias (INIA). Available at: www.agrometeorologia.cl

## Stations

INIA-22 Chanco, INIA-212 Lomas, INIA-46 Cauquenes, INIA-7 Santa Sofía,
INIA-11 Sauzal, INIA-12 Coronel de Maule, INIA-14 Los Despachos, INIA-135
San Clemente, INIA-136 Santa Amada, INIA-227 Miraflores, INIA-215 San Jorge
Los Niches and INIA-154 Monte Flor-Tucapel.

## Steps

| Script | What it does |
|---|---|
| `inia-api.R` | API client; reads the key from `INIA_API_KEY` and never prints it. Aggregates 15-minute samples to hourly means. |
| `01-stations.R` | Writes the metadata of the authorised stations (`results/inia-stations.csv`). |
| `02-download.R` | Downloads the 15-minute air temperature one station-month at a time into a local cache, resuming where it stopped (a month cached only in part is downloaded again when a later run asks for more of it), and builds the hourly series. |
| `03-validate.R` | Runs `validate_station()` (base 10 degrees C, 0-7.2 degrees C chilling interval) with the WorldClim 2.1 30" cell of each station, keeps stations with at least 5 complete heat and chill seasons and writes the results. |

```sh
# once, in ~/.Renviron (outside the repository):  INIA_API_KEY=...
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/01-stations.R
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/02-download.R
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/03-validate.R
```

The access is valid until 31 December 2026 and covers data up to 31 December
2025, so the last complete heat season is 2024 (September 2024 - April 2025)
and the last chill season is 2025. During the first month INIA
does not restrict the IP address; afterwards requests are accepted only
from the registered server.

## Processing

- Samples every 15 minutes, at 2 m, in fixed UTC-4 (`Etc/GMT+4`, no daylight
  saving).
- Hourly means of the samples at H:00, H:15, H:30 and H:45, labelled by the
  start of the hour as in the CEAZA-Met validation; an hour needs at least 3
  valid samples. (Whether each sample is instantaneous or the mean of the
  preceding 15 minutes shifts the hours by at most 15 minutes, which has a
  negligible effect on season totals.)
- INIA has not validated all values: samples outside -15 to 45 degrees C
  are removed before the hourly means are computed, then gaps of up to 2
  hours are filled; days still incomplete
  exclude their season (`results/inia-excluded.csv`, `results/inia-quality.csv`).
- Seasons: heat 1 September - 30 April, chill 1 May - 31 August.

## Results

Written by `03-validate.R` to `results/`:

| File | Content | In git |
|---|---|---|
| `inia-stations.csv` | station metadata and number of complete seasons | yes |
| `inia-metrics.csv` | metrics pooled over stations, per index, level and method | yes |
| `inia-per-station.csv` | metrics per station | yes |
| `inia-excluded.csv`, `inia-quality.csv` | excluded seasons and gap-filling counts | yes |
| `inia-ensemble-weights.csv` | ensemble weights for daily degree-days | yes |
| `inia-seasons.csv` | estimate and observed index per season | **no**, until INIA confirms it may be published |

Results are pending: the series are downloaded in December 2026.
