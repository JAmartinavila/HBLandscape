# Diccionario rápido de variables

| Variable | Qué representa | Unidad / tratamiento |
| --- | --- | --- |
| `id3` | Clave única `id_bird_year_escale` | identificador |
| `bird_year` | Individuo y estación de cría | factor / intercepto aleatorio |
| `id` | Hexágono dentro de una escala | identificador |
| `escale` | Ancho de celda | metros, 100–1000 |
| `UTM_X`, `UTM_Y` | Centro del hexágono | m ETRS89/UTM 29N |
| `UTM_X_Nest`, `UTM_Y_Nest` | Coordenadas del nido del abejero | m |
| `Year` | Temporada de cría | 2021, 2022 |
| `foragEventes` | Conteo de posiciones de búsqueda | entero positivo; se aplica log |
| `AtackVLEventes` | Ataques a *Vespa velutina* | entero ≥0; respuesta B Poisson |
| `AtackEventes` | Ataques de todos los véspidos | entero ≥0; sensibilidad opcional |
| `AtackVPEventes` | Ataques a *Vespula* | entero ≥0; sensibilidad opcional |
| `dist_nest` | Centro de hexágono a nido propio | m; Z global |
| `dist_azor` | Centro a nido de azor más cercano del año | m; Z global |
| `areaforest` | Superficie forestal dentro de celda | m²; Z global |
| `bordfores` | Longitud de borde forestal | m; trazabilidad, NO fórmula final |
| `dbordfores` | `bordfores / areaforest` | m⁻¹; Z global |
| `dist_to_buildings` | Distancia a construcciones cartografiadas | m; Z global |
| `canopy_mean` | Altura media de dosel | m; Z global; 719 NA |

"Z global" = media y desviación típica calculadas en las 14.984 filas,
antes de separar escalas; no representa una transformación de la cartografía.

## GPS y nuevas matrices del workflow

- `record_id`: índice del registro GPS al concatenar los 13 CSV en el orden documentado, base para cotejar cada observación histórica.
- `daytime`, `sleeping`, `foraging`, `flying`: criterios aplicados antes del filtro de nido.
- `inside_buffer_historical`: clasificación QGIS original, usada solo en modo `historical`.
- `inside_buffer_recomputed`: pertenencia geométrica calculada a menos de 50 m de un nido, usada en modo `independent`.
- `id3`: identificador `id` de hexágono más `bird_year` más ancho de escala.
- `col_idx`,`row_idx`: posición en la retícula hexagonal fija; las celdas nuevas reciben un ID explícito `new_*`.
- `AtackVLEventes`: número de puntos de ataques a *Vespa velutina* de ese ave-año en la celda (sin contar otros véspidos).

Revisa también `docs/WORKFLOW.md` y `docs/DATUM_Y_BUFFER.md` antes de modificar criterios.
