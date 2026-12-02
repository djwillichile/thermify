# thermify

[![GitHub
release](https://img.shields.io/github/v/release/djwillichile/thermify?label=release)](https://github.com/djwillichile/thermify/releases/latest)
[![Development
version](https://img.shields.io/github/r-package/v/djwillichile/thermify?label=devel)](https://github.com/djwillichile/thermify/blob/main/DESCRIPTION)
[![R-CMD-check](https://github.com/djwillichile/thermify/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/djwillichile/thermify/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.23841856.svg)](https://doi.org/10.5281/zenodo.23841856)

[English](https://djwillichile.github.io/thermify/README.md) \|
**Español**

**Grados-día y frío invernal a partir de cualquier dato de temperatura,
desde una estación meteorológica hasta una región completa, con una sola
llamada en R.**

![Mapa animado: grados-día mensuales en la provincia de Cauquenes,
Chile, calculados por thermify a partir de WorldClim
2.1](reference/figures/thermify-demo.gif)

``` r

remotes::install_github("djwillichile/thermify@v0.6.0")
```

Si usas thermify en tu trabajo, por favor [cítalo](#cita).

**Demostración:** [ejemplo completo para la provincia de Cauquenes,
Chile](https://djwillichile.github.io/thermify/articles/cauquenes.html),
con mapas, tablas y código, recalculado desde WorldClim 2.1 cada vez que
se construye el sitio (en inglés).

`thermify` calcula índices de acumulación de calor y de frío a partir de
temperaturas diarias u horarias, y de climatologías mensuales como
WorldClim después de una densificación temporal que conserva las medias.

| Familia | Métodos |
|----|----|
| Grados-día | promedio, promedio modificado (McMaster & Wilhelm 1997, método 2), seno simple, triángulo simple, seno doble, triángulo doble; cortes superiores horizontal, vertical e intermedio; grados-hora |
| Horas de frío | estimaciones analíticas con seno y triángulo a partir de extremos diarios; conteo sobre datos horarios |
| Unidades de frío | modelo Utah (Richardson et al. 1974) |
| Porciones de frío | modelo dinámico (Fishman et al. 1987; Erez et al. 1990), reanudable entre bloques |
| Reconstrucción temporal | de mensual a diario (PCHIP que conserva las medias, `pchip_mp_smooth`, de forma nativa o con [tempify](https://github.com/djwillichile/tempify)); de diario a horario (seno o Linvill) |
| Espacial | procesamiento por bloques de pilas [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html), salida GeoTIFF y NetCDF; lectura regional de WorldClim 2.1; límites oficiales DPA 2023 de Cauquenes ([`cauquenes_boundary()`](https://djwillichile.github.io/thermify/reference/cauquenes_boundary.md)) |

> \[!IMPORTANT\] Las normales climáticas mensuales no son observaciones
> diarias ni horarias. Los índices reconstruidos a partir de
> climatologías mensuales son estimaciones basadas en modelos y deben
> validarse con observaciones antes de usarlos en decisiones críticas.

## Instalación

``` r

remotes::install_github("djwillichile/thermify@v0.6.0")   # release
remotes::install_github("djwillichile/thermify")          # development
```

Si falta `remotes`, ejecuta primero `install.packages("remotes")`.

[`library(thermify)`](https://github.com/djwillichile/thermify) también
carga `terra`, de modo que
[`rast()`](https://rspatial.github.io/terra/reference/rast.html),
[`vect()`](https://rspatial.github.io/terra/reference/vect.html),
[`plot()`](https://rspatial.github.io/terra/reference/plot.html) y las
demás funciones de `terra` quedan disponibles directamente. El motor
opcional [tempify](https://github.com/djwillichile/tempify) solo se
instala cuando lo pides, con
[`install_tempify()`](https://djwillichile.github.io/thermify/reference/install_tempify.md)
u `options(thermify.tempify_auto = TRUE)` (ver
[`?install_tempify`](https://djwillichile.github.io/thermify/reference/install_tempify.md)).
Sin él, `thermify` usa un motor nativo en R equivalente.

## Inicio rápido

``` r

library(thermify)

tmin <- c(4, 8, 12, 15)
tmax <- c(16, 22, 28, 34)

# Growing degree-days (degC day)
degree_days(tmin, tmax, method = "single_sine", base = 10)
degree_days(tmin, tmax, method = "single_sine", base = 10, upper = 30,
            cutoff = "vertical")

# Chilling hours estimated from daily extremes (h)
chill_hours(c(-2, 4), c(10, 12), method = "sine")

# Hourly series (observed or reconstructed)
hourly <- hourly_temperatures(rep(3, 30), rep(13, 30), latitude = -35.97,
                              doy = 152:181)
chill_units(hourly, method = "utah", output = "total")
chill_portions(hourly, method = "dynamic", output = "total")
```

De la climatología mensual a los índices de la temporada para un punto:

``` r

tmin <- c(11.4, 11.1, 9.2, 6.8, 5.3, 3.9, 3.1, 3.6, 4.6, 6.3, 8.4, 10.3)
tmax <- c(29.6, 29.2, 26.5, 21.9, 17.2, 13.9, 13.6, 15.3, 17.9, 21.2,
          24.9, 28.2)
res <- thermify(tmin, tmax, input = "monthly", latitude = -35.97,
                temporal = "auto", interpolation = "pchip_mp_smooth",
                indices = c("gdd", "ch", "cu", "cp"))
res$summary
```

WorldClim 2.1 a 30 segundos de arco se puede leer solo para una región,
transfiriendo únicamente los bytes de esa ventana (opcionalmente
enmascarada por un polígono):

``` r

win  <- study_window(lon = -72.3225, lat = -35.9671, size_km = 20)
tmin <- worldclim_region("tmin", win, path = "data")
tmax <- worldclim_region("tmax", win, path = "data")

# Official DPA 2023 boundary of the Cauquenes commune, as a mask
comuna <- cauquenes_boundary("comuna")        # or "provincia"
tmin_c <- worldclim_region("tmin", comuna, path = "data", mask = TRUE)
```

¿Cuándo alcanza un cultivo su requerimiento de grados-día, o una
variedad su requerimiento de frío?

``` r

# station: data frame with daily date, tmin, tmax from 1 Sep to 30 Apr
gdd <- degree_days(station$tmin, station$tmax, method = "single_sine",
                   base = 10)
threshold_date(gdd, station$date, threshold = 500)
```

Para rásteres,
[`thermify_rast()`](https://djwillichile.github.io/thermify/reference/thermify_rast.md)
aplica el mismo flujo bloque a bloque sobre pilas `SpatRaster` de 12
capas y escribe un archivo por índice, informando el avance (bloques
terminados, tiempo transcurrido y tiempo restante estimado).

## Verificación

- Las pruebas unitarias cubren cada método frente a formas cerradas,
  integración numérica, una transcripción independiente de las
  ecuaciones del modelo dinámico, la equivalencia entre bloques y la
  geometría de los rásteres.

- `inst/verification/verify_references.R` contrasta thermify con
  `chillR` (modelo dinámico, Utah, horas de frío, duración del día,
  horas de Linvill) y con `degday` (fórmulas de grados-día de UC IPM).
  Las diferencias actuales son menores que 1e-12, salvo una convención
  documentada en la curva de Linvill antes del amanecer
  (`night = "chillr"` reproduce chillR exactamente).

- El motor nativo reproduce tempify (`pchip`, `pchip_mp`) con
  diferencias menores que 1e-13 °C.

- Un experimento controlado con temperaturas **sintéticas** (generadas a
  partir de normales de WorldClim en cuatro sitios del Maule) compara
  cada método de grados-día con integrales horarias a nivel diario,
  mensual y climatológico: [Degree-day methods compared on synthetic
  temperatures](https://djwillichile.github.io/thermify/articles/gdd-synthetic.html).
  Complementa, sin reemplazarla, la validación con estaciones
  observadas.

- **Validación empírica** con temperatura horaria observada en 30
  estaciones de CEAZA-Met en el centro-norte de Chile (264 temporadas de
  calor y 313 de frío):
  [resultados](https://djwillichile.github.io/thermify/articles/validation-ceaza.html).
  A partir de los extremos diarios, las horas de frío con la
  reconstrucción de Linvill quedan dentro de 1 % y los grados-día se
  sobrestiman entre 5 y 8 %, según el método.

- **Segunda validación empírica** en 12 estaciones de la red
  agrometeorológica de INIA en la región del Maule (108 temporadas de
  calor y 121 de frío):
  [resultados](https://djwillichile.github.io/thermify/articles/validation-inia.html).
  A partir de los extremos diarios, las porciones de frío y las unidades
  Utah con la reconstrucción de Linvill quedan dentro de 1 %, y el sesgo
  de los grados-día con el método del promedio es de -1,5 %. Las horas
  de frío con la reconstrucción de Linvill, dentro de 1 % en el norte,
  aquí se sobrestiman en 10 %.

- **Síntesis entre redes**: ambas validaciones lado a lado,
  [síntesis](https://djwillichile.github.io/thermify/articles/validation-summary.html).

- Unas 730 expectativas en pruebas unitarias, de aceptación (una por
  [historia de
  usuario](https://github.com/djwillichile/thermify/blob/main/docs/USER_STORIES.md)),
  de integración y de rutas de error, con 89 % de cobertura de líneas
  sin las pruebas opcionales de red y de Python; ver
  [`docs/TESTING.md`](https://github.com/djwillichile/thermify/blob/main/docs/TESTING.md).

La verificación computacional no es validación empírica; ver
[`vignette("validation")`](https://djwillichile.github.io/thermify/articles/validation.md)
para el protocolo basado en estaciones.

## Caso de estudio

[`examples/cauquenes`](https://github.com/djwillichile/thermify/tree/main/examples/cauquenes)
calcula todos los índices para una ventana de 20 x 20 km en torno a
Cauquenes (Maule, Chile) a partir de WorldClim 2.1.

## Documentación

Sitio: <https://djwillichile.github.io/thermify/> (en inglés). Los
artículos cubren los métodos de grados-día, los modelos de frío, la
integración con tempify, el tutorial de Cauquenes, el protocolo de
validación y cómo validar thermify con tus propias estaciones, las
validaciones con estaciones de CEAZA-Met e INIA y su síntesis, una
comparación de métodos de grados-día con temperaturas sintéticas y el
cambio proyectado de los índices bajo cambio climático.

## Cita

Si usas thermify en una publicación, informe o presentación, por favor
cítalo. `citation("thermify")` entrega la referencia y una entrada
BibTeX:

``` r

citation("thermify")
```

> Fuentes-Jaque, G. (2026). *thermify: Efficient Agroclimatic Thermal
> Indices* \[R package\]. Zenodo.
> <https://doi.org/10.5281/zenodo.23841856>

Este DOI siempre apunta a la versión más reciente. Para citar una
versión específica, usa su propio DOI del [registro en
Zenodo](https://doi.org/10.5281/zenodo.23841856) (por ejemplo, v0.6.0:
10.5281/zenodo.24749819) y la versión que entrega
`packageVersion("thermify")`.

Cita también las publicaciones originales de los métodos que uses; están
en la página de ayuda de cada función. Cita además las fuentes de los
datos (por ejemplo WorldClim, CHELSA o las redes de estaciones), según
sus condiciones de uso.

## Contribuir

Los reportes de errores, las ideas y los pull requests son bienvenidos:
ver la [guía de
contribución](https://github.com/djwillichile/thermify/blob/main/.github/CONTRIBUTING.md)
y los issues con la etiqueta
[`good first issue`](https://github.com/djwillichile/thermify/labels/good%20first%20issue).
Las preguntas van en
[Discussions](https://github.com/djwillichile/thermify/discussions).
Este proyecto se publica con un [Código de Conducta para
Contribuyentes](https://github.com/djwillichile/thermify/blob/main/.github/CODE_OF_CONDUCT.md);
al participar, aceptas respetar sus términos.

## Agradecimientos

Los registros horarios de temperatura para la validación de thermify
fueron proporcionados por el [Centro de Estudios Avanzados en Zonas
Áridas (CEAZA)](https://www.ceaza.cl) a través de la red CEAZA-Met
([www.ceazamet.cl](https://www.ceazamet.cl)), y por la Red
Agrometeorológica de INIA
([www.agrometeorologia.cl](https://agrometeorologia.cl)) en una
colaboración entre INIA y la Universidad San Sebastián.

![Red Agrometeorológica de
INIA](reference/figures/inia-agromet-logo.png)

Las normales climáticas mensuales provienen de [WorldClim
2.1](https://www.worldclim.org) (Fick & Hijmans 2017).

## Licencia

MIT. Copyright (c) 2026 Guillermo Fuentes-Jaque. La licencia MIT cubre
el código; los datos de terceros mantienen sus propios términos de uso.
