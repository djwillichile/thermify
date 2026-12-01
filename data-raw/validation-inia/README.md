# Validation with INIA agrometeorological stations

Second empirical validation of thermify against **observed** hourly air
temperature, after the CEAZA-Met validation in the semi-arid north
(`data-raw/validation-ceaza/`). It covers the secano and central valley of
the Maule region (provinces of Cauquenes, Linares, Talca and Curicó), with the same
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

Chanco – INIA (INIA-22), Lomas – INIA (INIA-212), Cauquenes – INIA
(INIA-46), Santa Sofía – INIA (INIA-7), Sauzal – INIA (INIA-11), Coronel de
Maule – INIA (INIA-12), Los Despachos – INIA (INIA-14), San Clemente – INIA
(INIA-135), Santa Amada – INIA (INIA-136), Miraflores – INIA (INIA-227), San
Jorge Los Niches – INIA (INIA-215) and Monte Flor-Tucapel – INIA (INIA-154).

## Steps

| Script | What it does |
|---|---|
| `inia-api.R` | API client; reads the key from `INIA_API_KEY` and never prints it. Aggregates 15-minute samples to hourly means. |
| `01-stations.R` | Writes the metadata of the authorised stations (`results/inia-stations.csv`). |
| `02-download.R` | Downloads the 15-minute air temperature one station-month at a time into a local cache, resuming where it stopped (a month cached only in part is downloaded again when a later run asks for more of it), and builds the hourly series. |
| `03-validate.R` | Runs `validate_station()` (base 10 degrees C, 0-7.2 degrees C chilling interval) with the WorldClim 2.1 30" cell of each station, keeps stations with at least 5 complete heat and chill seasons and writes the results. |
| `04-article-data.R` | Copies the derived metrics used by the article `vignettes/articles/validation-inia.Rmd`. |

```sh
# once, in ~/.Renviron (outside the repository):  INIA_API_KEY=...
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/01-stations.R
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/02-download.R
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/03-validate.R
LC_ALL=C.UTF-8 Rscript data-raw/validation-inia/04-article-data.R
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

## Stations and seasons

- 12 stations, all with at least 5 complete heat and chill seasons, latitude
  35.1-36.2 degrees S, elevation 116-548 m, in the Maule region.
- About 5.3 million 15-minute samples (1.33 million hours, 99.7-100 % of
  them valid), downloaded on 1 December 2026.
- Evaluated: 108 heat seasons (2009-2024) and 121 chill seasons
  (2010-2025); 158 seasons were excluded, at the edges of the records or
  for incomplete days.

## Results (pooled over stations and seasons)

Relative bias of the season total against the value computed from the
observed hourly series (`results/inia-metrics.csv`), with the CEAZA-Met
result (semi-arid north) for comparison.

**From daily extremes of the station**

| Index | Method | INIA | CEAZA-Met |
|---|---|---|---|
| Degree-days (base 10) | average | -1.5 % (lowest MAE, 54 degC day) | +5.4 % |
| | single triangle | +3.6 % | +7.2 % |
| | hourly Linvill | +4.4 % | +6.0 % |
| | single sine | +6.5 % | +8.4 % |
| | modified average | +15.5 % | +12.2 % |
| Chilling hours (0-7.2) | hourly Linvill | +10.2 % | +1.0 % |
| | sine | -6.6 % (lower MAE) | -9.4 % |
| Utah chill units | hourly Linvill | +0.9 % | -9.3 % |
| | hourly sine | -10.1 % | -43.6 % |
| Chill portions | hourly Linvill | -0.7 % | -4.3 % |
| | hourly sine | -5.7 % | -16.3 % |

**From the station's monthly climatology**: degree-days -2 to +5 %
(modified average +13 %); chilling hours +10 % (sine) to +34 % (Linvill),
the opposite sign of the north (-25 to -29 %); Utah units +12 to +25 %;
chill portions +1 to +6 %.

**From the WorldClim 2.1 30" cell**: degree-days -5 to -10 %, chilling
hours -5 to +12 %, chill portions +6 to +13 %, Utah units +12 to +25 %,
far smaller than in the north (+28 to +99 % for chill).

## Interpretation

- **The Linvill reconstruction is the method for chill portions and Utah
  units** in both regions (within ±1 % here).
- **The bias of daily degree-day methods depends on the climate.** The
  mid-range exceeds the true daily mean by 0.4 degrees C here (0.9 at
  Illapel), and the averaging method ignores heat on days whose mid-range is
  below the base, which are frequent in the cooler central-south: the
  averaging method ends slightly below the reference. The members no
  longer share one bias, so stacking and BMA split the weight between the
  averaging method and the single triangle, with a somewhat lower
  cross-validated error than the averaging method alone.
- **Chilling hours are the least transferable index**: the 0-7.2 degrees C
  window makes them sensitive to small shifts of the diurnal curve, and the
  monthly-climatology bias changes sign between regions.
- **WorldClim gives the right regional level** in this gentle terrain but
  does not rank nearby stations (negative correlation for chill portions).

## Limitations

- 12 stations of low relief in the Maule region; the Andean foothills,
  Ñuble, O'Higgins and the south are not covered.
- INIA values are not fully validated (range filter and 2-hour gap filling
  applied).
- Data to 31 December 2025 only; one base temperature and no upper
  threshold; season totals only.
