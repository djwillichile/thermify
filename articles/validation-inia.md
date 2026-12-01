# Validation with observed hourly temperature: INIA agrometeorological network

![Red Agrometeorológica de
INIA](../reference/figures/inia-agromet-logo.png)

Red Agrometeorológica de INIA

This page compares thermify estimates with indices computed from
**observed hourly air temperature** at 12 stations of the
agrometeorological network of the Instituto de Investigaciones
Agropecuarias (INIA), in the Maule region of central-south Chile. It is
the second empirical validation of the package, after the one in the
semi-arid north ([CEAZA-Met
network](https://djwillichile.github.io/thermify/articles/validation-ceaza.md)),
and follows the same protocol
([`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)).

Data: Red Agrometeorológica de INIA (1 December 2026). Agrometeorología:
red agrometeorológica del Instituto de Investigaciones Agropecuarias
(INIA). Available at:
[www.agrometeorologia.cl](https://agrometeorologia.cl). The data were
obtained through the network’s API in a collaboration between INIA and
Universidad San Sebastián. The 15-minute records are not redistributed;
this page uses only metrics derived from them. Scripts:
`data-raw/validation-inia/`.

## Stations and design

| Station | Province | Elevation (m) | Heat seasons | Chill seasons |
|:---|:---|---:|---:|---:|
| San Jorge Los Niches – INIA | Curicó | 310 | 6 | 5 |
| San Clemente – INIA | Talca | 221 | 7 | 11 |
| Chanco – INIA | Cauquenes | 116 | 10 | 14 |
| Sauzal – INIA | Cauquenes | 164 | 11 | 13 |
| Santa Amada – INIA | Linares | 150 | 5 | 9 |
| Miraflores – INIA | Linares | 124 | 5 | 6 |
| Lomas – INIA | Cauquenes | 172 | 5 | 6 |
| Cauquenes – INIA | Cauquenes | 162 | 11 | 9 |
| Santa Sofía – INIA | Cauquenes | 151 | 14 | 13 |
| Coronel de Maule – INIA | Cauquenes | 172 | 13 | 12 |
| Los Despachos – INIA | Cauquenes | 167 | 13 | 13 |
| Monte Flor-Tucapel – INIA | Linares | 548 | 8 | 10 |

- 12 stations of the coastal secano and central valley of the Maule
  region (provinces of Cauquenes, Linares, Talca and Curicó), latitude
  35.1-36.2 degrees S, elevation 116-548 m. Every station has at least 5
  complete heat and chill seasons.
- **Reference**: each index computed directly from the observed series.
  INIA records air temperature at 2 m every 15 minutes in fixed UTC-4;
  the four samples of each hour are averaged (at least 3 valid samples
  per hour), as in the CEAZA-Met validation, which uses hourly means.
- **Estimates** at three levels of information:
  - **daily**: the station’s own daily minimum and maximum, with each
    daily method and with the hourly reconstructions (Linvill, sine);
  - **monthly**: the station’s monthly climatology, densified with
    `pchip_mp`;
  - **gridded**: the WorldClim 2.1 30” cell of the station (1970-2000).
- Seasons: heat 1 September - 30 April (108 seasons, 2009-2024), chill 1
  May - 31 August (121 seasons, 2010-2025). The data available to the
  project end on 31 December 2025. Seasons with a gap longer than 2
  hours are excluded, as are values outside -15 to 45 degrees C, since
  not every value has been validated by INIA.

## Pooled results from daily extremes

| Index | Method | Seasons | Relative bias | MAE | CEAZA-Met (north) |
|:---|:---|---:|:---|---:|:---|
| Degree-days (base 10 degC) | Average | 108 | -1.5 % | 53.9 | +5.4 % |
| Degree-days (base 10 degC) | Single triangle | 108 | +3.6 % | 61.9 | +7.2 % |
| Degree-days (base 10 degC) | Double triangle | 108 | +3.7 % | 63.1 | +7.2 % |
| Degree-days (base 10 degC) | Hourly (Linvill) | 108 | +4.4 % | 69.2 | +6.0 % |
| Degree-days (base 10 degC) | Single sine | 108 | +6.5 % | 100.8 | +8.4 % |
| Degree-days (base 10 degC) | Double sine | 108 | +6.6 % | 102.1 | +8.4 % |
| Degree-days (base 10 degC) | Hourly (sine) | 108 | +6.6 % | 102.3 | +8.4 % |
| Degree-days (base 10 degC) | Modified average | 108 | +15.5 % | 240.6 | +12.2 % |
| Chilling hours (0-7.2 degC) | Hourly (sine) | 121 | -6.4 % | 65.1 | -9.4 % |
| Chilling hours (0-7.2 degC) | Sine (daily) | 121 | -6.6 % | 66.6 | -9.4 % |
| Chilling hours (0-7.2 degC) | Hourly (Linvill) | 121 | +10.2 % | 99.3 | +1.0 % |
| Utah chill units | Hourly (Linvill) | 121 | +0.9 % | 40.8 | -9.3 % |
| Utah chill units | Hourly (sine) | 121 | -10.1 % | 162.5 | -43.6 % |
| Chill portions (Dynamic) | Hourly (Linvill) | 121 | -0.7 % | 1.5 | -4.3 % |
| Chill portions (Dynamic) | Hourly (sine) | 121 | -5.7 % | 4.7 | -16.3 % |

Bias and mean absolute error (MAE, in the units of each index) of the
season total, pooled over 12 stations, with the relative bias of the
same method at the 30 CEAZA-Met stations. Methods ordered by absolute
bias within each index. {.table}

- **Chill portions and Utah units: the Linvill reconstruction is almost
  unbiased** (-0.7 % and +0.9 %), and again much better than the sine
  (-5.7 % and -10.1 %). With the CEAZA-Met results, this is the most
  consistent result of both validations.
- **Degree-days: the averaging method is the closest** (-1.5 %, lowest
  MAE), followed by the triangles (+3.6 %) and the Linvill
  reconstruction (+4.4 %); the sines overestimate by +6.5 % and the
  modified average by +15.5 %. In the north every method overestimated.
- **Chilling hours are the least stable index across climates**: the
  Linvill reconstruction overestimates them by +10.2 % here (+1.0 % in
  the north), and the sine underestimates them by about 6 % (about 9 %
  in the north).

Why the averaging method is nearly unbiased here: the daily mid-range
(T_(min) + T_(max)) / 2 is still above the true daily mean, but by less
than in the north (0.4 degrees C on average over the heat seasons of
these stations, against 0.9 degrees C at Illapel). In addition, the
averaging method gives no degree-days to a day whose mid-range is below
the base, even if part of the day was above it; such days are frequent
in the cooler spring and autumn of the central-south. The two effects
have opposite signs and largely cancel. This explanation is consistent
with the data but the two effects were not separated.

## Station by station

![](validation-inia_files/figure-html/per-station-1.png)

Each point is one station (daily extremes); the orange bar is the
median; the grey band marks ±5 %. The Linvill reconstruction
overestimates chilling hours at every station (+4 to +16 %). For
degree-days the averaging method is within ±5 % at 9 of the 12 stations;
it underestimates most at Lomas – INIA, San Jorge Los Niches – INIA and
Chanco – INIA (-8 to -12 %).

## Monthly climatologies and WorldClim

![](validation-inia_files/figure-html/levels-1.png)

- **Monthly climatologies overestimate chilling hours here** (+34 % with
  Linvill, +10 % with the sine), while they underestimated them by about
  a quarter in the north. A densified climatology has no day-to-day
  variability. In Maule the mean winter night falls inside the 0-7.2
  degrees C window, and the real variability (frosts below 0 degrees C,
  cloudy nights above 7.2 degrees C) moves hours out of it; in the north
  the mean night is above the window and the variability moves hours
  into it. This interpretation is not tested here. Utah units show the
  same sign (+25 % with Linvill); chill portions (+6 %) and degree-days
  (-2 %) are much less affected.
- **WorldClim cells perform far better than in the north**: degree-days
  -5 to -10 % (except the modified average, +1 %), chilling hours -5 to
  +12 %, chill portions +6 to +13 % and Utah units +12 to +25 %, against
  +28 to +99 % for chill at the CEAZA-Met stations. The terrain here is
  gentler than the valleys and slopes of the north. Even so, WorldClim
  does not rank the stations: the correlation between its chill portions
  and the observed seasons, pooled over stations, is negative (r =
  -0.4). It gives the right regional level but not the differences
  between nearby sites.

![](validation-inia_files/figure-html/gridded-cp-1.png)

Each point is one station. WorldClim overestimates chill portions at
every station, from +3 % at Santa Amada – INIA to +22 % at Santa Sofía –
INIA. The three highest stations (221-548 m) lie between +5 and +6 %;
below 175 m the bias ranges from +3 to +22 %, with no clear relation to
elevation. The reference periods also differ (1970-2000 normals against
seasons of 2009-2025, a period of warming), and that effect is not
separated.

## Ensembles

Unlike in the north, the daily degree-day methods do not share one bias:
the averaging method slightly underestimates and the triangles and sines
overestimate. Stacking and Bayesian model averaging split the weight
between the averaging method and the single triangle, and their
cross-validated error (leaving one station out) is somewhat lower than
the error of the averaging method alone (RMSE 63-64 against 70 degC
day). Akaike weights put the whole weight on the averaging method.

| Scheme   | Member with weight | Weight | CV RMSE (degC day) | CV bias (degC day) |
|:---------|:-------------------|-------:|-------------------:|-------------------:|
| stacking | Average            |  0.553 |             63.260 |             10.975 |
| stacking | Single triangle    |  0.447 |             63.260 |             10.975 |
| bma      | Average            |  0.658 |             64.175 |              2.708 |
| bma      | Single triangle    |  0.342 |             64.175 |              2.708 |
| akaike   | Average            |  0.999 |             81.082 |            -10.366 |

## What this means in practice

Taking both validations together:

- **Chill portions and Utah units from daily extremes**: use the Linvill
  reconstruction (`hourly_method = "linvill"`, the default). Its bias
  was within ±10 % in both regions, and within ±1 % here.
- **Degree-days from daily extremes**: the averaging method is the best
  general choice (lowest error here, second to the Linvill
  reconstruction in the north); expect from about -2 % (central-south)
  to +5 % (semi-arid north). Avoid the modified average except to
  reproduce a published convention.
- **Chilling hours**: prefer chill portions where possible. Chilling
  hours depend on a fixed 0-7.2 degrees C window, and small shifts of
  the diurnal curve change the count: with the Linvill reconstruction
  their bias changed by about 9 points (daily extremes) and 60 points
  (monthly climatologies) between the two regions.
- **Monthly climatologies and WorldClim**: useful for regional levels,
  not for differences between nearby sites; report chill from them as
  approximate.

## Limitations

- 12 stations in a small area of low relief (116-548 m) in the Maule
  region; the Andean foothills, Ñuble, O’Higgins and the south of Chile
  are not covered.
- INIA data are published without full validation; values outside -15 to
  45 degrees C were removed and gaps of up to 2 hours were filled.
- Whether each 15-minute value is an instantaneous sample or the mean of
  the preceding interval shifts the hours by at most 15 minutes, with a
  negligible effect on season totals.
- One base temperature (10 degrees C), no upper threshold; season
  totals, not daily or weekly sums.
