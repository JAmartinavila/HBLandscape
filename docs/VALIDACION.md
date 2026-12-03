# Validación y asuntos pendientes

## Ejecutado independientemente (Python, desde los archivos originales)

- Datos originales: 171132 filas; correspondencia exacta con el orden de `breedmove.csv`.
- Homogeneización temporal >13 minutos: 37240 registros; mismos identificadores, **100 %**.
- Clasificación por reglas originales y etiquetas diurnas archivadas: 22784 potenciales de forrajeo, 4914 vuelo; coincidencia exacta con los listados históricos.
- Periodos de seguimiento del Rmd: 21195 registros, 14248 de forrajeo válido fuera del nido; mismas identidades, **100 %**.
- KDE del 90 % original: 13679 posiciones de forrajeo dentro del polígono de su ave-año.
- Mallas desde el origen y tamaño originales: **14984/14984** combinaciones celda-ave-año, las diez escalas; **14984/14984** conteos de forrajeo.
- Tres variables de ataques: **44952/44952** conteos correctos (= 14984 filas × 3 variables) en las diez escalas.
- Distancia a nidos de azor, superficies forestales, bordes y construcciones fueron contrastados en la auditoría anterior; resultados en `Landscape_Auditoria_v4.zip` (no sustituyen la ejecución R actual).

## Pendiente de validar con RStudio

1. Ejecutar todos los scripts nuevos en R y comparar sus tablas con estas comprobaciones independientes.
2. Completar verificación de `canopy_mean`: la extracción independiente anterior tuvo diferencias medias pequeñas y algunas puntuales mayores. La versión de R y la regla de píxeles/bordes pueden influir.
3. Reproducir **exactamente** modelos de `piecewiseSEM`, comparaciones de escalas y diagnósticos. No se dispuso de intérprete R en el entorno de construcción.
4. Si se modifica GPS, decidir si se mantienen o se recalculan KDE90 y límites de selección; no mezclar ambos cambios sin documentarlo.
5. Comprobar si el QGIS original aplicó la operación de `transformContext` a todas las capas y por qué restan 49 discrepancias junto al umbral.

## Archivos de comprobación

`docs/auditoria_independiente_seleccion.csv` y `docs/auditoria_independiente_forrajeo.csv`: comprobaciones ya ejecutadas.

En R, los propios scripts escriben `data/derived/<scenario_id>/gps/auditoria_*` y `data/derived/<scenario_id>/spatial/auditoria_*`. Hay que leer los CSV de discrepancias y no ignorar advertencias.
