# Dependencias de R

Abre `HBLandscape.Rproj` e instala los paquetes necesarios para el recorrido que vayas a ejecutar.

- GPS: `sf`, `suncalc` (solo en modo independiente).
- Espacial: `sf`, `raster`, `sp`; KDE experimental: `adehabitatHR`.
- Estadística y figuras: `lme4`, `piecewiseSEM`, `DHARMa`, `ggplot2` (el código original también usaba `nlme` en exploraciones).

Instalación orientativa en RStudio:

```r
install.packages(c('sf','suncalc','raster','sp',
                   'lme4','piecewiseSEM','DHARMa','ggplot2'))
```

La compatibilidad concreta depende de tu versión de R y de las versiones disponibles de `piecewiseSEM`. Para archivarlas una vez que los modelos funcionen, registra `sessionInfo()` y considera inicializar `renv`. Aquí no se ha validado una instalación R.
