# Projected change of thermal indices: WorldClim CMIP6

How much would degree-days and winter chill change by mid-century? This
page uses the WorldClim 2.1 downscaled CMIP6 projections, read with
[`worldclim_future_region()`](https://djwillichile.github.io/thermify/reference/worldclim_future_region.md),
for **14 global climate models (GCMs)**, two scenarios (SSP2-4.5 and
SSP5-8.5) and the period **2041-2060**, against the WorldClim 1970-2000
baseline.

> **Read these numbers as changes, not as future values.** The
> validations with observed stations ([summary across
> networks](https://djwillichile.github.io/thermify/articles/validation-summary.md))
> showed that WorldClim and monthly climatologies have large errors for
> chill, so this page reports the **change** between the future and the
> baseline of the same data, where much of that error cancels. It also
> reports the spread between models: a single GCM can be far from the
> consensus.

Scripts: `data-raw/climate-change/`. Heat season 1 September - 30 April;
chill season 1 May - 31 August.

## Province of Cauquenes (Maule)

Indices computed with
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
from the monthly WorldClim surfaces (degree-days with the averaging
method; chill with the Linvill hourly reconstruction,
`ch_methods = "hourly"`).

| Scenario | Index | Baseline | Median change | Range of 14 GCMs |
|:---|:---|:---|:---|:---|
| SSP2-4.5 | Degree-days (base 10 degC) | 1247 degC day | +361 (+29 %) | +249 to +579 |
| SSP2-4.5 | Chilling hours (0-7.2 degC) | 1117 h | -542 (-49 %) | -828 to -310 |
| SSP2-4.5 | Utah chill units | 2087 units | -388 (-19 %) | -636 to -215 |
| SSP2-4.5 | Chill portions (Dynamic) | 93 portions | -7 (-8 %) | -14 to -3 |
| SSP5-8.5 | Degree-days (base 10 degC) | 1247 degC day | +450 (+36 %) | +334 to +726 |
| SSP5-8.5 | Chilling hours (0-7.2 degC) | 1117 h | -609 (-54 %) | -984 to -432 |
| SSP5-8.5 | Utah chill units | 2087 units | -474 (-23 %) | -908 to -322 |
| SSP5-8.5 | Chill portions (Dynamic) | 93 portions | -9 (-10 %) | -24 to -6 |

Province mean, 2041-2060 against 1970-2000. Baselines are WorldClim
values and inherit their errors; use the changes. {.table}

![](climate-change_files/figure-html/maps-1.png)

Median change across the 14 GCMs, 2041-2060. For degree-days, chilling
hours and Utah units all 14 models agree on the sign of the change in
every cell. For chill portions they do not everywhere: in the coldest
fifth of the province (winter mean temperature of about 6-8 degrees C)
the median change is close to zero, sometimes slightly positive, and the
models split; in the rest every model projects a loss, larger where
winters are milder. This is expected from the Dynamic model, in which
chill accumulates most efficiently at moderate temperatures: a cold site
can lose little chill, or even gain some, from a moderate warming.

### The choice of chill model changes the conclusion

In these maps, **chilling hours fall by about half, but chill portions
fall by less than a tenth**. Part of that contrast is real: chilling
hours count every hour between 0 and 7.2 degrees C and ignore that
slightly warmer hours still contribute to chill accumulation, while the
Dynamic model, which describes chill accumulation and its reversal by
heat, responds much less to a moderate warming (Luedeling et al. 2011).
But a large part comes from the monthly data: the observed hourly
records of the INIA stations in the same area show a much smaller loss
of chilling hours under the same warming
([below](#inia-stations-maule-region-delta-method)), while the change of
chill portions is the same with both kinds of data. For planning,
**prefer chill portions**: their change is robust to the data used, and
chilling hours are best reported only for comparison with older
literature.

## CEAZA-Met stations (north-central Chile): delta method

At 29 of the 30 stations of the
[validation](https://djwillichile.github.io/thermify/articles/validation-ceaza.md),
each model’s monthly change at the station’s WorldClim cell is applied
to **every hour of the station’s observed record**: the shift goes from
the change of the minimum at the daily minimum to the change of the
maximum at the daily maximum. The indices are then computed from the
modified hourly series, season by season, exactly as the reference of
the validation. This keeps the observed day-to-day and year-to-year
variability, and the present-day baseline is the observed index.

The change applied is each model’s change **from the period of the
record to 2041-2060**, not from 1970-2000: the records cover about
2004-2025 and already contain part of the warming since 1970-2000, which
would otherwise be counted twice. WorldClim gives each model’s change
from 1970-2000 (centred on 1985) to each future period; the change at
the record’s midpoint (about 2015) is interpolated linearly between 1985
and the model’s 2021-2040 change and subtracted. The model’s own
trajectory is used, not the observed warming, because the two differ: in
the semi-arid north the historical series shows almost no winter warming
since 1970-2000, while the models warm winters, and mixing both would
exaggerate the projected loss of chill. Punta de Choros is excluded: the
station is on the shoreline and its WorldClim cell is sea (no data), so
there is no model change to apply.

A simpler variant, adding the change to the station’s monthly
climatology, is **not** used: monthly climatologies lose the cold
nights, give zero chill portions at several interior stations that
actually accumulate 27-31 portions per season, and make marginal sites
lose all their chill under any warming.

![](climate-change_files/figure-html/stations-1.png)

Each point is a station and scenario (median of the 14 GCMs).

| Scenario | Index | Median over stations | Stations losing all chill |
|:---|:---|:---|:---|
| SSP2-4.5 | Degree-days (base 10 degC) | +13 % | \- |
| SSP2-4.5 | Chilling hours (0-7.2 degC) | -30 % | 0 |
| SSP2-4.5 | Utah chill units | -37 % | 2 |
| SSP2-4.5 | Chill portions (Dynamic) | -19 % | 0 |
| SSP5-8.5 | Degree-days (base 10 degC) | +19 % | \- |
| SSP5-8.5 | Chilling hours (0-7.2 degC) | -38 % | 1 |
| SSP5-8.5 | Utah chill units | -49 % | 2 |
| SSP5-8.5 | Chill portions (Dynamic) | -25 % | 0 |

Median relative change over the stations (each station: median of 14
GCMs). Median warming at the stations from the record period to
2041-2060: SSP2-4.5 +1.0 degC (Tmin) and +1.0 degC (Tmax); SSP5-8.5 +1.3
and +1.4 degC. {.table}

Because the changes are measured from the period of the records (about
2015), the warming applied at the stations, about +1.0 degrees C under
SSP2-4.5 and +1.4 degrees C under SSP5-8.5, is smaller than in the
Cauquenes maps, which are measured from 1970-2000. The median station
loses about **a fifth of its chill portions** (19 % under SSP2-4.5, 25 %
under SSP5-8.5); the comparison with the Maule region, with the same
method, is given in the next section. Under SSP2-4.5 the losses are
largest on the coast (about 37 % at Coquimbo and Caleta El Toro and
31-33 % at La Serena, below 170 m) and smallest at the highest station
(4 % at Los Molles, 2,543 m). No station loses all its chill portions.
Chilling hours fall by about a third at the median station and disappear
only at Caleta El Toro under SSP5-8.5, where the observed baseline is
below 2 hours per season. Utah units can be negative because the Utah
model subtracts chill for warm hours, so their relative changes are
unstable near zero and exceed -100 % at some stations; use them with
care in mild climates.

## INIA stations (Maule region): delta method

The same delta method is applied to the 12 stations of the [INIA
validation](https://djwillichile.github.io/thermify/articles/validation-inia.md),
in the coastal secano and central valley of the Maule region; 7 of them
are in the province of Cauquenes. Their records cover 2009-2025, and
their midpoints (about 2017-2021) are later than those of the CEAZA-Met
records, so the warming applied to them is smaller.

![Red Agrometeorológica de
INIA](../reference/figures/inia-agromet-logo.png)

Red Agrometeorológica de INIA

Data: Red Agrometeorológica de INIA (1 December 2026). Agrometeorología:
red agrometeorológica del Instituto de Investigaciones Agropecuarias
(INIA). Available at:
[www.agrometeorologia.cl](https://agrometeorologia.cl). The data were
obtained in a collaboration between INIA and Universidad San Sebastián;
only season means derived from them are published. Script:
`data-raw/climate-change/04-inia-stations.R`.

To test the method of the Cauquenes maps, **the same warming** is also
applied to the WorldClim 1970-2000 monthly values of each station’s
cell, and the indices are computed with the method of the maps (monthly
values densified to daily, hourly reconstruction with the Linvill
model). Both estimates then receive exactly the same change, so their
difference isolates the effect of the data: observed hourly records
against a monthly climatology.

| Scenario | Index | Observed records | Monthly climatology | Stations where all GCMs agree on the sign |
|:---|:---|:---|:---|:---|
| SSP2-4.5 | Degree-days (base 10 degC) | +10 % (+9 to +16) | +12 % (+11 to +13) | 12 of 12 |
| SSP2-4.5 | Chilling hours (0-7.2 degC) | -12 % (-20 to -7) | -40 % (-75 to -16) | 12 of 12 |
| SSP2-4.5 | Utah chill units | -9 % (-15 to -6) | -12 % (-14 to -10) | 12 of 12 |
| SSP2-4.5 | Chill portions (Dynamic) | -6 % (-9 to -5) | -6 % (-9 to +0) | 12 of 12 |
| SSP5-8.5 | Degree-days (base 10 degC) | +15 % (+13 to +23) | +17 % (+16 to +19) | 12 of 12 |
| SSP5-8.5 | Chilling hours (0-7.2 degC) | -15 % (-27 to -10) | -47 % (-86 to -22) | 12 of 12 |
| SSP5-8.5 | Utah chill units | -13 % (-21 to -10) | -18 % (-21 to -15) | 12 of 12 |
| SSP5-8.5 | Chill portions (Dynamic) | -8 % (-14 to -7) | -9 % (-12 to -2) | 12 of 12 |

INIA stations, relative change to 2041-2060: median over the 12 stations
(each station: median of 14 GCMs) and range over the stations, from the
observed hourly records and from the WorldClim monthly values with the
same warming. Median warming applied: SSP2-4.5 +0.7 degC (Tmin) and +0.8
degC (Tmax); SSP5-8.5 +1.0 and +1.2 degC. {.table}

![](climate-change_files/figure-html/inia-methods-1.png)

Each row is a station, ordered by elevation (median of 14 GCMs,
SSP2-4.5; both estimates receive the same warming).

- **Chill portions are robust to the data, chilling hours are not.**
  With the same warming, the observed records and the monthly
  climatology give almost the same change of chill portions, but the
  monthly climatology more than triples the loss of chilling hours, and
  at some coastal stations it loses more than half of them where the
  observed records lose a fifth or less. The validation showed the same
  weakness: densified monthly climatologies overestimate present-day
  chilling hours by about a third in this region. A plausible
  explanation, not tested here, is that a climatology without day-to-day
  variability puts most winter nights inside the 0-7.2 degrees C window,
  so that a warming moves them out of it together; in the observed
  records, part of the loss is offset by frosty hours below 0 degrees C
  that warm into the window.
- **Every model projects a loss of chill and a gain of degree-days at
  every station.** Under SSP2-4.5 the loss of chill portions ranges from
  -4.5 % at Lomas – INIA to -8.9 % at Chanco – INIA, far less than in
  the north.

### The north and the Maule region compared

Both networks are now analysed with the same method, but the warming
applied differs between them, because their records cover different
periods. The table therefore also gives the change per degree of warming
(the mean of the changes of the minimum and maximum temperature).

| Scenario | Index                       | North (CEAZA-Met)  | Maule (INIA)       |
|:---------|:----------------------------|:-------------------|:-------------------|
| SSP2-4.5 | Degree-days (base 10 degC)  | +13 % (+14 %/degC) | +10 % (+13 %/degC) |
| SSP2-4.5 | Chilling hours (0-7.2 degC) | -30 % (-32 %/degC) | -12 % (-15 %/degC) |
| SSP2-4.5 | Utah chill units            | -37 % (-37 %/degC) | -9 % (-11 %/degC)  |
| SSP2-4.5 | Chill portions (Dynamic)    | -19 % (-20 %/degC) | -6 % (-7 %/degC)   |
| SSP5-8.5 | Degree-days (base 10 degC)  | +19 % (+14 %/degC) | +15 % (+13 %/degC) |
| SSP5-8.5 | Chilling hours (0-7.2 degC) | -38 % (-29 %/degC) | -15 % (-14 %/degC) |
| SSP5-8.5 | Utah chill units            | -49 % (-38 %/degC) | -13 % (-12 %/degC) |
| SSP5-8.5 | Chill portions (Dynamic)    | -25 % (-19 %/degC) | -8 % (-8 %/degC)   |

Median relative change over the stations of each network to 2041-2060,
and change per degree of warming, from the observed hourly records
(delta method). Median warming applied (mean of Tmin and Tmax): SSP2-4.5
+1.0 degC in the north and +0.8 degC in the Maule region; SSP5-8.5 +1.3
and +1.1 degC. {.table}

- **Degree-days respond alike in both regions**, about 13 % more per
  degree of warming.
- **Winter chill is two to more than three times as sensitive in the
  semi-arid north.** Per degree of warming, chill portions fall by about
  20 % in the north against 7 % in the Maule region, chilling hours by
  32 % against 15 %, and Utah units by 37 % against 11 %. This is
  consistent with the Dynamic model, in which a cold winter loses little
  chill from a moderate warming while a mild one loses much more, as the
  coldest part of the province of Cauquenes already showed in the maps
  above.

## Through time: historical series and four scenarios

The figure below follows degree-days and chill portions through time, in
the style of the CMIP6 projection plots of Brunner et al. (2020), for
four scenarios (SSP1-2.6, SSP2-4.5, SSP3-7.0 and SSP5-8.5) and the four
20-year periods of WorldClim (2021-2040 to 2081-2100). WorldClim
provides 20-year means, not yearly projections. Each model’s trajectory
is therefore drawn through its four period means, placed at the centre
of each period (2030, 2050, 2070 and 2090), from a common starting point
(the WorldClim 1970-2000 value, centred on 1985, for the province; the
observed mean, centred on the record’s midpoint, for the station), with
a monotone spline; the curves end in 2090, the centre of the last
period. The line is the median of the models’ trajectories and the
shaded band the likely range (17th to 83rd percentile, 66 % of the
models), year by year. The curves describe the climate around each year,
not a forecast of individual years: unlike yearly model runs, they carry
no year-to-year variability, which the historical and observed series
show.

- **Cauquenes (left).** The historical series 1951-2023 comes from the
  WorldClim 2.1 historical monthly weather data (CRU-TS 4.09 downscaled
  with WorldClim, 2.5 arc-minutes), and the projections from the CMIP6
  surfaces; all values are computed with the same monthly method from
  the province-mean temperatures, so the past and the projections are
  directly comparable. As monthly-based estimates, their absolute values
  carry the biases measured in the validation.
- **Vicuna (right; CEAZA-Met, Elqui valley, 634 m).** The historical
  series 1951-2023 at the station’s WorldClim cell (same monthly method
  as for the province), the observed seasons of the station’s hourly
  record, and projections with the delta method on that record. Each
  model’s change is taken from the period of the record (centred on
  about 2015) to each future period, so that the warming already
  contained in the record is not counted twice. All three are shown as
  **relative change from 2005-2023**, the period of the record: the
  historical series and the observed record differ in level (about 76
  chill portions per season at the 2.5-arc-minute cell with the monthly
  method, against 37 observed at the station; the cell averages about
  4.6 km of terrain around a station on the valley floor, and the
  monthly method has its own biases), so only their changes and
  variability are comparable.

![](climate-change_files/figure-html/timeseries-1.png)

What the figure shows:

- **Degree-days have already risen.** In Cauquenes the historical series
  rises from 1189 degree-days in 1971-1980 to 1413 in 2011-2020 (+19 %),
  and the 2021-2040 projections continue that trend. After mid-century
  the scenarios separate: by 2081-2100 the median reaches 1553
  degree-days under SSP1-2.6 and 2252 under SSP5-8.5.

- **Chill has not yet changed in Cauquenes, but it will under high
  emissions.** Chill portions have stayed near 91 per season since 1951.
  Under SSP1-2.6 they hardly change (89 in 2081-2100); under SSP5-8.5
  they fall to 60 by 2081-2100.

- **The semi-arid north is far more exposed.** At Vicuna the observed
  mean is 37 chill portions per season; by 2081-2100 the median is 28
  under SSP1-2.6 and 7 under SSP5-8.5, too few for most temperate fruit
  trees. The scenario chosen matters far more than the model: the bands
  of SSP1-2.6 and SSP5-8.5 do not overlap after 2060.

- **Monthly data hide the year-to-year variability of chill.** At Vicuna
  the historical series and the observed seasons agree on degree-days
  (year-to-year standard deviation of about 6 % and 5 % in 2005-2023),
  but the observed chill portions vary far more than the monthly series
  (21 % against 8 %): monthly means smooth out the cold spells that
  drive chill accumulation. The historical series also shows that
  degree-days at Vicuna have risen by about 12 % since 1971-1980, while
  chill has not changed.

Two details are worth reading correctly. The WorldClim 1970-2000 value
of chill portions (95) is higher than the mean of the historical seasons
over the same years (91), while for degree-days both agree: the Dynamic
model is non-linear, and the index of a mean climate is not the mean of
the indices of individual years. The projections are built on the
WorldClim climatology, so compare them with the dashed line rather than
with single historical seasons. Second, the interpolation between period
centres is a smooth guide, not a model result in its own right: only the
values at 2030, 2050, 2070 and 2090 come from the projections.

## Limitations

- **Changes, not forecasts.** WorldClim future surfaces add each model’s
  change to the 1970-2000 baseline; the results describe a climate
  centred on 2041-2060, not any particular year.
- **Monthly data in Cauquenes.** The province maps are computed from
  monthly climatologies, which lose day-to-day variability and bias
  absolute chill values. The sign depends on the climate: chilling hours
  from monthly climatologies were underestimated by about 25 % in the
  semi-arid north and overestimated by 34 % in the Maule region, which
  includes Cauquenes; chill portions were less affected (-11 % and +6
  %). Changes are less affected than absolute values but not immune: at
  the INIA stations, under the same warming, the monthly method gives
  the same change of chill portions as the observed records but more
  than three times their loss of chilling hours. The station analysis
  avoids this by using the observed hourly records, but assumes that
  day-to-day and diurnal variability stay as they are.
- **Model spread.** The table shows the range of 14 GCMs; some (for
  example CanESM5 and UKESM1-0-LL) warm more than most models. The
  median is the summary to use.
- **Baseline period.** The Cauquenes maps and table measure changes from
  1970-2000, part of which has already happened. The station analysis
  measures them from the period of each record, interpolating each
  model’s trajectory between 1985 and 2021-2040; this assumes that the
  model’s warming is roughly linear over those decades.
- **Validation.** The estimates have been validated against observed
  hourly records in the semi-arid north (CEAZA-Met) and in the Maule
  region (INIA, including 7 stations in the province of Cauquenes); see
  the [summary across
  networks](https://djwillichile.github.io/thermify/articles/validation-summary.md).

## References

Luedeling, E., Girvetz, E. H., Semenov, M. A., & Brown, P. H. (2011).
Climate change affects winter chill for temperate fruit and nut trees.
*PLoS ONE*, 6(5), e20155. <https://doi.org/10.1371/journal.pone.0020155>

Brunner, L., Pendergrass, A. G., Lehner, F., Merrifield, A. L., Lorenz,
R., & Knutti, R. (2020). Reduced global warming from CMIP6 projections
when weighting models by performance and independence. *Earth System
Dynamics*, 11(4), 995-1012. <https://doi.org/10.5194/esd-11-995-2020>

Fick, S. E., & Hijmans, R. J. (2017). WorldClim 2: new 1-km spatial
resolution climate surfaces for global land areas. *International
Journal of Climatology*, 37(12), 4302-4315.
<https://doi.org/10.1002/joc.5086>

Harris, I., Osborn, T. J., Jones, P., & Lister, D. (2020). Version 4 of
the CRU TS monthly high-resolution gridded multivariate climate dataset.
*Scientific Data*, 7, 109. <https://doi.org/10.1038/s41597-020-0453-3>
