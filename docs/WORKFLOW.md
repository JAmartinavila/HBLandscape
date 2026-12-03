# Flujo de trabajo paso a paso

## A. GPS de los 13 seguimientos

| Paso | Script | Entrada | Producto | Verificación |
|---|---|---|---|---|
| 1 | `scripts/gps/01_importar.R` | 13 CSV Ornitela | `01_importados.csv` | 171132; 13 ave-año; 11 individuos físicos |
| 2 | `02_homogeneizar.R` | registros concatenados | `02_homogeneizados.csv` | 37240; igualdad exacta de `record_id` |
| 3 | `03_clasificar.R` | homogeneizados | `03_clasificados.csv` | 27854 diurnos, 22784 potencial forrajeo, 4914 vuelo, 554 nocturnos (modo histórico) |
| 4 | `04_buffer_nidos.R` | clasificados + 10 nidos ED50 | `04_buffer_nidos.csv`, `diferencias_buffer_50m.csv` | comparación con etiquetas QGIS |
| 5 | `05_periodo_campo.R` | buffer + fechas Rmd | `05_final_todas.csv`, `05_foraging_validas.csv`, `foraging_reconstruidas.gpkg` | 21195 finales; 14248 forrajeo válido (modo histórico) |

En modo histórico, los filtros horarios y buffer admiten etiquetas recuperadas de los archivos originales, porque la decisión exacta de QGIS no está íntegramente descrita en un script. En modo independiente se calculan desde fecha/posición/nidos, y pueden cambiar los resultados.

Las categorías de comportamiento originales no son exhaustivas: quedan 156 posiciones diurnas sin clasificar por los criterios de vuelo o forrajeo. Se excluyen de `NiceData`.

### Umbral de frecuencia

La regla real del código histórico fue conservar la primera posición y la siguiente registrada **más de 13 minutos** después de la última conservada, repetido por `bird_year`. No se estimó una moda individual para aplicar un intervalo diferente. Conviene tenerlo presente al redactar métodos.

### Umbral de comportamiento

El criterio original de forrajeo es `speed_km_h < 10 | acc_y <= -700` (OR). Por tanto, se pueden incluir algunos registros de más de 10 km/h. No se cambia silenciosamente el filtro al reconstruir el artículo.

## B. Selección espacial y muestreo

1. `scripts/spatial/01_hexagonos.R`: del forrajeo GPS reconstruido, selecciona puntos que caen **dentro del KDE 90 % del mismo ave-año**. A partir de la malla hexagonal fija por escala asigna cada punto a una celda. Una misma celda puede aparecer para varios seguimientos, pero el identificador `id3` es único.
2. `02_conteos.R`: en las celdas seleccionadas cuenta **todos los puntos válidos** del ave-año, incluso si alguno cae fuera del KDE, reproduciendo `Interseccion_bien.R`. Cuenta los ataques a `VL`, `VP` y el total, por ave-año y celda. La regla de selección no se retroalimenta desde la matriz final.
3. `03_predictores.R`: superficie forestal, longitud de borde, densidad, distancia a construcciones, distancia a los nidos de abejero y azor y altura del dosel. Las distancias históricas de nidos usan los atributos numéricos UTM originales conforme al script antiguo; el buffer GPS utiliza una transformación ED50->ETRS89 distinta y explícita.
4. `04_contrastar_matriz.R`: comparación fila a fila contra la matriz de referencia y resumen de discrepancias. Separa valores exactos de pequeñas diferencias de extracción del dosel.

El origen fijo de cada malla (por escala) se guarda en `data/inputs/grid_anchors.csv`. Esto permite generar hexágonos completos sin tener que distribuir grandes shapefiles de mallas recortadas. Se guardan los identificadores originales en `grid_ids_reference.csv`: un ID nuevo se crea si aparecen celdas fuera del muestreo anterior. Estas tablas usan la geometría/origen del muestreo original, pero **no deciden qué celdas entran** en un escenario nuevo.

El KDE se conserva en su versión original para separar cambios del filtro GPS de cambios de estimación KDE. Si cambia el filtrado GPS, la superficie KDE puede requerir recalcularse y validarse metodológicamente (pendiente como posible modificación conceptual).

## C. Estadística

1. `scripts/01_preparar_base.R`: lee matriz histórica o reconstruida, estandariza los 6 predictores **sobre todas las escalas**, conserva `bird_year` como grupo.
2. `02_ajustar_sem.R`: para cada una de las 10 escalas, ajusta `lme4::lmer()` con respuesta log(forrajeo) y `lme4::glmer(..., family=poisson)` con respuesta ataques a *V. velutina*; ambos con `(1|bird_year)`. Integra con `piecewiseSEM`.
3. `03_diagnosticos.R`: DHARMa y QQ residual para la escala de 700 m (otras escalas si cambias configuración).
4. `04_figuras_tablas.R`: tablas de coeficientes estandarizados y figura de sensibilidad por escala.

### Qué conviene cambiar primero si replanteamos hipótesis

- `scripts/config.R` → `pred_a`, `pred_b`, `response_b`, `scales_to_fit` y `scenario_id`.
- `gps_mode = 'independent'` y `nest_buffer_m` para explorar filtros de posiciones/nidos.
- `model_input = 'reconstructed'` para probar el impacto de las transformaciones espaciales (tras revisar la auditoría de canopy).

**No tomar el ajuste estadístico como validado** hasta ejecutar RStudio con las dependencias y comparar coeficientes, AIC, Fisher's C y diagnósticos contra los originales.
