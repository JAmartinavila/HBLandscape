# Empezar aquí: mapa de los análisis

Este proyecto contiene **dos recorridos distintos**, que no hay que confundir:

1. **Reproducir los modelos del artículo:** `source('run_models.R')` con `scenario_id='baseline'` y `model_input='reference'`. Usa `data/model/analysis_table.csv` (matriz original). No necesita ejecutar GPS ni espacial antes. **Pendiente ejecutar en R y contrastar coeficientes/Fisher C/AIC.**
2. **Reconstruir desde los GPS:** primero definir en `scripts/config.R` un `scenario_id` distinto de `baseline` y `model_input='reconstructed'`. Con esa misma configuración: `source('run_gps.R')` → `source('run_sampling.R')` → `source('run_models.R')`. Reconstruye la matriz desde CSV/espacial, pero conserva las etiquetas QGIS y los KDE originales en modo histórico. **La altura del dosel aún muestra diferencias con la matriz histórica.**

La referencia histórica (archivos bajo `data/model`, `data/reference`, `data/gps_raw`, `data/spatial` y `reference`) no se modifica desde los scripts operativos. Las salidas están segregadas por escenario en `data/derived/<scenario_id>/` y `outputs/<scenario_id>/`.

## Dónde tocar cada decisión

| Decisión | Archivo de configuración | Se debe volver a ejecutar |
|---|---|---|
| Frecuencia GPS | `min_log_interval_mins` | GPS + espacial + modelos reconstruidos |
| Horario solar | `gps_mode` y `sunset_offset_hours` | GPS + espacial + modelos reconstruidos |
| Radio 50 m y qué nido | `nest_buffer_m`, `nest_selection` y modo independiente | GPS + espacial + modelos reconstruidos |
| KDE del 90 % | `kde_source` conserva original; recalcular es experimental | Revisar enfoque y validar, antes de usar para inferencia |
| Tamaño de hexágono | `scales_to_sample`, `scales_to_fit` | Espacial + modelos reconstruidos |
| Predictores del SEM | `pred_a`, `pred_b` | Solo modelos (si las variables ya están en matriz) |
| Ataques a *V. velutina* u otros | `response_b` | Solo modelos |

## Reglas antes de probar cambios

- No modificar `data/model/analysis_table.csv`: es el patrón de comparación.
- Para cualquier cambio conceptual crear `scenario_id` nuevo (por ejemplo `buffer_75m_v1`). `baseline` está protegido frente a cambios en los principales parámetros.
- Cambiar GPS sin reconstruir la matriz y con `model_input='reference'` **no cambia los resultados estadísticos**.
- El modo histórico depende de etiquetas de QGIS para día/noche y dentro/fuera de nidos. No es una reconstrucción enteramente independiente.
- Antes de interpretar un SEM reconstruido, consultar `data/derived/<escenario>/spatial/04_auditoria_matriz.csv`, en especial `canopy_mean`.
- Si cambia el conjunto de posiciones GPS, usar los KDE históricos es una **decisión metodológica**, no un recalculo automático.

## Verificaciones pendientes

No se han ejecutado los scripts nuevos en RStudio en este entorno: todavía NO están validados de punta a punta ni los LMM/GLMM/SEM. El filtro nuevo tiene 49 discrepancias frente a QGIS y el canopy presenta diferencias. La prioridad es comprobar ejecución y resultados sin tocar la referencia.
