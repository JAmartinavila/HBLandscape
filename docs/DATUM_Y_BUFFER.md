# Nidos, sistemas de coordenadas y el buffer GPS de 50 m

## Evidencia directa

- Los 10 nidos territoriales están en `reference/EBHNests.shp` y `data/inputs/nests_ED50_original.csv` con coordenadas de magnitud UTM (p. ej., X 528116, Y 4703915). El `.prj` entregado declara **WGS84 geográfico**, inconsistente con los valores: no se puede usar sin corregir.
- `reference/InOutNest.qgz` declara explícitamente **EPSG:23029 (ED50/UTM29N)** y en `transformContext` contiene esta operación PROJ hacia EPSG:25829:

```
+proj=pipeline +step +inv +proj=utm +zone=29 +ellps=intl +step +proj=push +v_3 +step +proj=cart +ellps=intl +step +proj=helmert +x=-84 +y=-97 +z=-117 +step +inv +proj=cart +ellps=GRS80 +step +proj=pop +v_3 +step +proj=utm +zone=29 +ellps=GRS80
```

- El código reconstruido la emplea para calcular la distancia GPS a los 10 nidos, no la transforma automáticamente con la operación por defecto de otra versión de PROJ.

## Lo comprobado

En **22.603 registros de forrajeo con coordenadas válidas**, aplicando esa operación y distancia euclídea a cualquiera de los 10 nidos, la clasificación coincidió en **22.554** y difirió en **49** (99,78 %). Las discrepancias quedaron cerca de los 50 m. Una traslación optimizada *a posteriori* dio ocho discrepancias, pero **no es un método geodésico documentado y NO se usa en el nuevo repositorio**.

El modo `historical` preserva las etiquetas QGIS que seleccionaron los puntos de las publicaciones. El modo `independent` calcula la pertenencia actual al buffer. La comparación está en `diferencias_buffer_50m.csv` cuando se ejecute R.

## Posible causa

La aproximación de polígonos circulares en QGIS, la coordenada real que usó cada una de las capas originales o una transformación distinta por capa podrían explicar diferencias marginales. Sin recuperar los buffers exactos no debe afirmarse que se ha rehecho exactamente el procedimiento GIS.

## Diferencia con la distancia al nido en el SEM

El script `Interseccion_bien.R` calcula `dist_nest` usando directamente las coordenadas UTM numéricas de `Territories.xlsx`, sin la transformación ED50 que se usa para el filtro de 50 m. Este comportamiento histórico se preserva **para reproducir el SEM**, pero conviene revisarlo si se va a hacer una modificación conceptual.
