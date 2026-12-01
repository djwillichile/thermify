# Validation across networks: summary

thermify has been validated against **observed hourly air temperature**
in two regions of Chile with contrasting climates. Each validation has
its own article, with the data, the stations, the figures station by
station and the interpretation for that region:

- [CEAZA-Met
  network](https://djwillichile.github.io/thermify/articles/validation-ceaza.md):
  semi-arid north-central Chile;
- [INIA agrometeorological
  network](https://djwillichile.github.io/thermify/articles/validation-inia.md):
  coastal secano and central valley of the Maule region.

This page puts the two side by side. Both follow the protocol of
[`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md),
which also gives the practical guidance for choosing a method. Data
sources and their citations are given in each article.

## Networks

| Network | Region | Stations | Elevation (m) | Heat seasons | Chill seasons | Period |
|:---|:---|---:|:---|---:|---:|:---|
| CEAZA-Met (semi-arid north) | Coquimbo and Atacama | 30 | 7-2543 | 264 | 313 | 2004-2025 |
| INIA (Maule) | Maule | 12 | 116-548 | 108 | 121 | 2009-2025 |

## From daily extremes

Relative bias of the season total, pooled over the stations of each
network, for every method:

| Index | Method | CEAZA-Met (semi-arid north) | INIA (Maule) |
|:---|:---|:---|:---|
| Degree-days (base 10 degC) | Average | +5.4 % | -1.5 % |
| Degree-days (base 10 degC) | Hourly (Linvill) | +6.0 % | +4.4 % |
| Degree-days (base 10 degC) | Single triangle | +7.2 % | +3.6 % |
| Degree-days (base 10 degC) | Double triangle | +7.2 % | +3.7 % |
| Degree-days (base 10 degC) | Single sine | +8.4 % | +6.5 % |
| Degree-days (base 10 degC) | Hourly (sine) | +8.4 % | +6.6 % |
| Degree-days (base 10 degC) | Double sine | +8.4 % | +6.6 % |
| Degree-days (base 10 degC) | Modified average | +12.2 % | +15.5 % |
| Chilling hours (0-7.2 degC) | Hourly (Linvill) | +1.0 % | +10.2 % |
| Chilling hours (0-7.2 degC) | Sine (daily) | -9.4 % | -6.6 % |
| Chilling hours (0-7.2 degC) | Hourly (sine) | -9.4 % | -6.4 % |
| Utah chill units | Hourly (Linvill) | -9.3 % | +0.9 % |
| Utah chill units | Hourly (sine) | -43.6 % | -10.1 % |
| Chill portions (Dynamic) | Hourly (Linvill) | -4.3 % | -0.7 % |
| Chill portions (Dynamic) | Hourly (sine) | -16.3 % | -5.7 % |

- **Consistent in both regions**: the Linvill reconstruction is the best
  method for chill portions and Utah units, and the sine underestimates
  them; the modified average overestimates degree-days the most.
- **Depends on the climate**: the bias of the daily degree-day methods
  (all overestimate in the north; the averaging method is nearly
  unbiased in Maule), and the bias of chilling hours with the Linvill
  reconstruction (+1 % in the north, +10 % in Maule).

## Three levels of information

Relative bias with the default method of each index, from the station’s
daily extremes, from its monthly climatology and from the WorldClim 2.1
30” cell:

![](validation-summary_files/figure-html/levels-1.png)

- **Monthly climatologies** change the sign of the chilling-hour bias
  between regions (about -25 % in the north, +34 % in Maule). Chill
  portions and degree-days are much less affected.
- **WorldClim cells** give large errors for chill in the mountainous
  north (+43 to +99 % with the Linvill reconstruction) and moderate ones
  in the gentler terrain of Maule (+12 to +25 %). In the north the error
  depends strongly on elevation; in Maule WorldClim gives the regional
  level but does not rank nearby stations.

## Monthly climatologies and WorldClim, all methods

Monthly climatology of each station

| Index | Method | CEAZA-Met (semi-arid north) | INIA (Maule) |
|:---|:---|:---|:---|
| Degree-days (base 10 degC) | Hourly (Linvill) | +4.1 % | +2.8 % |
| Degree-days (base 10 degC) | Average | +4.5 % | -2.2 % |
| Degree-days (base 10 degC) | Single triangle | +5.7 % | +2.3 % |
| Degree-days (base 10 degC) | Double triangle | +5.7 % | +2.3 % |
| Degree-days (base 10 degC) | Single sine | +6.6 % | +4.9 % |
| Degree-days (base 10 degC) | Hourly (sine) | +6.6 % | +4.9 % |
| Degree-days (base 10 degC) | Double sine | +6.6 % | +4.9 % |
| Degree-days (base 10 degC) | Modified average | +9.8 % | +13.3 % |
| Chilling hours (0-7.2 degC) | Hourly (Linvill) | -24.7 % | +34.1 % |
| Chilling hours (0-7.2 degC) | Hourly (sine) | -28.4 % | +10.3 % |
| Chilling hours (0-7.2 degC) | Sine (daily) | -28.5 % | +10.4 % |
| Utah chill units | Hourly (Linvill) | -0.9 % | +25.4 % |
| Utah chill units | Hourly (sine) | -40.8 % | +11.9 % |
| Chill portions (Dynamic) | Hourly (Linvill) | -10.7 % | +6.1 % |
| Chill portions (Dynamic) | Hourly (sine) | -31.6 % | +0.9 % |

WorldClim 2.1 cell of each station

| Index | Method | CEAZA-Met (semi-arid north) | INIA (Maule) |
|:---|:---|:---|:---|
| Degree-days (base 10 degC) | Modified average | -4.7 % | +1.0 % |
| Degree-days (base 10 degC) | Double sine | -8.5 % | -4.8 % |
| Degree-days (base 10 degC) | Hourly (sine) | -8.5 % | -4.8 % |
| Degree-days (base 10 degC) | Single sine | -8.5 % | -4.8 % |
| Degree-days (base 10 degC) | Double triangle | -9.7 % | -6.6 % |
| Degree-days (base 10 degC) | Single triangle | -9.7 % | -6.6 % |
| Degree-days (base 10 degC) | Hourly (Linvill) | -10.6 % | -6.5 % |
| Degree-days (base 10 degC) | Average | -11.8 % | -9.6 % |
| Chilling hours (0-7.2 degC) | Hourly (sine) | +27.9 % | -4.8 % |
| Chilling hours (0-7.2 degC) | Sine (daily) | +28.3 % | -5.2 % |
| Chilling hours (0-7.2 degC) | Hourly (Linvill) | +44.0 % | +12.0 % |
| Utah chill units | Hourly (sine) | +68.8 % | +12.3 % |
| Utah chill units | Hourly (Linvill) | +99.4 % | +25.4 % |
| Chill portions (Dynamic) | Hourly (sine) | +31.3 % | +6.3 % |
| Chill portions (Dynamic) | Hourly (Linvill) | +43.3 % | +12.5 % |

## What is not covered yet

Both networks are in Chile, between 29 and 36 degrees S, and below 2,600
m. Humid and cold climates, the south of Chile, the high Andes and the
northern hemisphere have not been validated. Validations in other
regions are welcome: [How to validate thermify with your own
stations](https://djwillichile.github.io/thermify/articles/validate-your-data.md).
