# Validation with observed hourly temperature: CEAZA-Met network

This page compares thermify estimates with indices computed from
**observed hourly air temperature** at 30 stations of the CEAZA-Met
network in semi-arid north-central Chile. It was the first empirical
validation of the package; the second, in the Maule region, is in [a
companion
article](https://djwillichile.github.io/thermify/articles/validation-inia.md)
with the same structure. Both follow the protocol of
[`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md),
which also summarises what the two validations mean for the choice of a
method. The [summary across
networks](https://djwillichile.github.io/thermify/articles/validation-summary.md)
puts both side by side.

## Data

Centro de Estudios Avanzados en Zonas Áridas (CEAZA),
[www.ceazamet.cl](https://www.ceazamet.cl), 2026. The hourly records
were obtained through the CEAZA-Met web service with a research user
granted by CEAZA. They are not redistributed; this page uses only
metrics derived from them. Scripts: `data-raw/validation-ceaza/`.

## Stations and design

The 30 stations

| Station | Latitude (deg) | Elevation (m) | Heat seasons | Chill seasons |
|:---|---:|---:|---:|---:|
| Cachiyuyo | -29.06 | 950 | 7 | 10 |
| Punta de Choros | -29.25 | 7 | 11 | 14 |
| Punta Colorada | -29.35 | 379 | 5 | 6 |
| La Serena \[El Romeral\] | -29.75 | 162 | 8 | 10 |
| Llanos de Huanta | -29.83 | 1696 | 9 | 13 |
| La Serena \[CEAZA\] | -29.92 | 90 | 6 | 5 |
| La Serena \[Cerro Grande\] | -29.94 | 513 | 8 | 8 |
| Rivadavia | -29.96 | 900 | 7 | 9 |
| Gabriela Mistral | -29.98 | 198 | 12 | 11 |
| Coquimbo \[El Panul\] | -30.00 | 122 | 10 | 7 |
| Vicuña | -30.04 | 634 | 9 | 15 |
| Pan de Azúcar | -30.07 | 135 | 5 | 8 |
| Pisco Elqui | -30.13 | 1240 | 11 | 15 |
| Andacollo \[Collowara\] | -30.25 | 1281 | 7 | 9 |
| Las Cardas | -30.25 | 282 | 10 | 12 |
| Hurtado \[Lavaderos\] | -30.31 | 1462 | 10 | 12 |
| Pichasca | -30.41 | 670 | 9 | 12 |
| Quebrada Seca | -30.50 | 183 | 12 | 13 |
| Ovalle \[Talhuén\] | -30.59 | 292 | 11 | 11 |
| Rapel | -30.72 | 862 | 8 | 11 |
| Caleta El Toro | -30.74 | 23 | 8 | 9 |
| Los Molles \[Bocatoma\] | -30.75 | 2543 | 3 | 4 |
| Peñablanca | -30.90 | 370 | 7 | 8 |
| Combarbalá \[C.del Sur\] | -31.20 | 1136 | 8 | 10 |
| Canela | -31.39 | 350 | 10 | 9 |
| Huintil | -31.57 | 590 | 12 | 16 |
| Mincha Sur | -31.59 | 50 | 11 | 12 |
| Illapel | -31.65 | 275 | 13 | 14 |
| Salamanca \[Chillepín\] | -31.89 | 887 | 10 | 12 |
| Tilama | -32.08 | 499 | 7 | 8 |

- 30 of the 53 CEAZA-Met stations with an air temperature sensor have at
  least 5 complete heat and chill seasons: 29 in the Coquimbo region and
  1 in Atacama, latitude 29.1-32.1 degrees S, elevation 7-2,543 m, from
  the coast to the Andes.
- **Reference**: each index computed directly from the observed series,
  hourly means in local standard time (UTC-4).
- **Estimates** at three levels of information:
  - **daily**: the station’s own daily minimum and maximum, with each
    daily method and with the hourly reconstructions (Linvill, sine);
  - **monthly**: the station’s monthly climatology, densified with
    `pchip_mp_smooth`;
  - **gridded**: the WorldClim 2.1 30” cell of the station (1970-2000).
- Seasons: heat 1 September - 30 April (264 seasons), chill 1 May - 31
  August (313 seasons), 2004-2025. Seasons with a gap longer than 2
  hours are excluded.

## Pooled results from daily extremes

| Index | Method | Seasons | Relative bias | MAE | INIA (Maule) |
|:---|:---|---:|:---|---:|:---|
| Degree-days (base 10 degC) | Average | 264 | +5.4 % | 100.7 | -1.5 % |
| Degree-days (base 10 degC) | Hourly (Linvill) | 264 | +6.0 % | 97.0 | +4.4 % |
| Degree-days (base 10 degC) | Single triangle | 264 | +7.2 % | 116.6 | +3.6 % |
| Degree-days (base 10 degC) | Double triangle | 264 | +7.2 % | 117.2 | +3.7 % |
| Degree-days (base 10 degC) | Single sine | 264 | +8.4 % | 135.2 | +6.5 % |
| Degree-days (base 10 degC) | Hourly (sine) | 264 | +8.4 % | 135.6 | +6.6 % |
| Degree-days (base 10 degC) | Double sine | 264 | +8.4 % | 135.7 | +6.6 % |
| Degree-days (base 10 degC) | Modified average | 264 | +12.2 % | 196.5 | +15.5 % |
| Chilling hours (0-7.2 degC) | Hourly (Linvill) | 313 | +1.0 % | 29.5 | +10.2 % |
| Chilling hours (0-7.2 degC) | Sine (daily) | 313 | -9.4 % | 52.3 | -6.6 % |
| Chilling hours (0-7.2 degC) | Hourly (sine) | 313 | -9.4 % | 52.4 | -6.4 % |
| Utah chill units | Hourly (Linvill) | 313 | -9.3 % | 106.9 | +0.9 % |
| Utah chill units | Hourly (sine) | 313 | -43.6 % | 317.7 | -10.1 % |
| Chill portions (Dynamic) | Hourly (Linvill) | 313 | -4.3 % | 3.7 | -0.7 % |
| Chill portions (Dynamic) | Hourly (sine) | 313 | -16.3 % | 8.8 | -5.7 % |

Bias and mean absolute error (MAE, in the units of each index) of the
season total, pooled over 30 stations, with the relative bias of the
same method in the other network (INIA (Maule)). Methods ordered by
absolute bias within each index. {.table}

- **Degree-days: every method overestimates.** The averaging method
  (+5.4 %) and the Linvill reconstruction (+6.0 %, lowest MAE) are the
  closest; the methods that assume a symmetric day (triangle +7.2 %,
  sine +8.4 %) overestimate more, and the modified average most (+12.2
  %). Double and single variants differ by only about 0.03 percentage
  points over a season.
- **Chill: the Linvill reconstruction is clearly the best**: chilling
  hours +1.0 %, chill portions -4.3 %, Utah units -9.3 %, against -9 %,
  -16 % and -44 % with the sine.

## Station by station

![](validation-ceaza_files/figure-html/per-station-1.png)

Each point is one station (daily extremes); the orange bar is the
median; the grey band marks ±5 %. Values beyond ±60 % are drawn at the
edge. A few coastal stations accumulate very few chilling hours, so
their relative errors are large even when the absolute errors are small.

## Monthly climatologies and WorldClim

![](validation-ceaza_files/figure-html/levels-1.png)

- **Monthly climatologies lose the cold nights.** Densified monthly
  values have no day-to-day variability, so chilling hours are
  underestimated by about 25 %. Utah units are almost unbiased on
  average (-1.0 % with Linvill), but with a much larger error per
  season.
- **WorldClim cells are the least reliable here**, and the pooled bias
  hides two opposite errors (figure below). For chilling hours, the
  WorldClim cell gives **no chilling hours at all at 7 of the 8 stations
  below 200 m**, although some of them record 400-500 hours per season,
  and it **overestimates them 1.8 to 5.3 times at the 10 stations
  between 650 and 1,700 m**.

![](validation-ceaza_files/figure-html/elevation-1.png)

Each point is one station: the bias of the WorldClim cell (Linvill
reconstruction); values above 200 % are drawn at 200 %.

## Ensembles

All daily degree-day methods overestimate at these stations, so the bias
is shared by every member. Stacking, Bayesian model averaging and Akaike
weights all put the whole weight on the averaging method, and the
cross-validated error equals that of the averaging method.

| Scheme   | Member with weight | Weight | CV RMSE (degC day) | CV bias (degC day) |
|:---------|:-------------------|-------:|-------------------:|-------------------:|
| stacking | Average            |      1 |            117.695 |              87.62 |
| bma      | Average            |      1 |            117.695 |              87.62 |
| akaike   | Average            |      1 |            117.695 |              87.62 |

## Interpretation

- **Why degree-days are overestimated.** In this semi-arid climate the
  night is long and cool and the warm peak is short, so the daily
  mid-range (T_(min) + T_(max)) / 2 is above the true daily mean (by 0.9
  degrees C at Illapel). The synthetic experiment ([Degree-day methods
  compared on synthetic
  temperatures](https://djwillichile.github.io/thermify/articles/gdd-synthetic.md))
  assumed a less skewed day and did not reproduce this bias.
- **An ensemble cannot remove a bias that all of its members share.**
- **WorldClim in complex terrain.** The elevation pattern is consistent
  with cold-air drainage, which makes low valley bottoms colder at night
  than an interpolated surface predicts, and with warm thermal belts on
  mid-elevation slopes, but this analysis does not prove it. The
  reference periods also differ (1970-2000 normals against seasons of
  2004-2025, a period of warming), and that effect is not separated.

## Limitations

- Arid and semi-arid sites only; several conclusions change in the Maule
  region (degree-day and chilling-hour biases, see the [INIA
  validation](https://djwillichile.github.io/thermify/articles/validation-inia.md)).
- Hourly means, not instantaneous or sub-hourly values, are the
  reference.
- One base temperature (10 degrees C), no upper threshold; season
  totals, not daily or weekly sums.
