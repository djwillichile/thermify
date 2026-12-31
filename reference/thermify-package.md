# thermify: Efficient Agroclimatic Thermal Indices

Computes growing degree-days (average, single and double sine, single
and double triangle methods with horizontal, vertical and intermediate
cutoffs; Allen (1976)
[doi:10.1093/ee/5.3.388](https://doi.org/10.1093/ee/5.3.388) ),
degree-hours, chilling hours, Utah model chill units (Richardson et al.
(1974)
[doi:10.21273/HORTSCI.9.4.331](https://doi.org/10.21273/HORTSCI.9.4.331)
) and Dynamic model chill portions (Fishman et al. (1987)
[doi:10.1016/S0022-5193(87)80237-0](https://doi.org/10.1016/S0022-5193%2887%2980237-0)
) from daily or hourly temperatures. Monthly climatologies such as
'WorldClim' 2.1 (Fick and Hijmans (2017)
[doi:10.1002/joc.5086](https://doi.org/10.1002/joc.5086) ) can be
densified to daily values with a mean-preserving interpolation, natively
or through the 'tempify' 'Python' package, and then to hourly values
with sine or Linvill (1990)
[doi:10.21273/HORTSCI.25.1.14](https://doi.org/10.21273/HORTSCI.25.1.14)
diurnal models. Raster workflows based on 'terra' process data in
blocks. Outputs based on monthly climatologies are model-based
estimates, not observations.

## Citation

If you use thermify in a publication, report or presentation, please
cite it; `citation("thermify")` gives the reference and a BibTeX entry,
with the concept DOI 10.5281/zenodo.23841856, which always resolves to
the latest version. Please also cite the original publications of the
methods you use (listed in the References of each function's help page)
and the sources of the data.

## See also

Useful links:

- <https://github.com/djwillichile/thermify>

- <https://djwillichile.github.io/thermify/>

- Report bugs at <https://github.com/djwillichile/thermify/issues>

## Author

**Maintainer**: Guillermo Fuentes-Jaque <guillermo.f1990@gmail.com>
([ORCID](https://orcid.org/0000-0002-7864-4899))
