# Procedencia de la fase GPS

Datos originales: 13 CSV Ornitela guardados en `data/gps_raw/`; extractos intactos de `Landscape.zip`.
El orden de concatenacion esta fijado en `data/inputs/gps_files_birds.csv` y reproduce el orden de `breedmove.csv` fila a fila (171.132/171.132).

La tabla `gps_historical_flags.csv` es una **referencia derivada de las clasificaciones manuales originales de QGIS**. En modo `historical` mantiene el producto analizado en el manuscrito. No se debe confundir con una clasificación independiente nueva.

El proyecto QGIS original `reference/InOutNest.qgz` incluye la operacion PROJ explicita ED50 a ETRS89, extraida de su `transformContext`. El .prj original de `EBHNests` declaraba WGS84 aunque sus coordenadas numericas son ED50 UTM 29N; **no confiar en ese PRJ**.

`Homogenizing frequencies.Rmd` contiene las fechas de campo que reproducen el archivo final. `ClassifyingPoints.R` contiene una tabla distinta, descartada para referencia.

Los GPS originales incluyen 0,0 en latitud/longitud; no se deben usar como coordenadas reales.
