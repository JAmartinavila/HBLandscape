# Probar una modificación conceptual con seguridad

1. Copia el proyecto o trabaja en una rama de Git.
2. En `scripts/config.R` cambia `scenario_id <- 'prueba_X'` antes de ejecutar los modelos.
3. Decide qué cambia y mantenlo separado:
   - **GPS:** `min_log_interval_mins`, criterio del umbral de movimiento, `nest_buffer_m`, 'own_nest' frente a 'all_nests'. Con cambios en GPS usa `gps_mode='independent'`; comparar contra `historical`.
   - **Distribución espacial:** recalcular KDE90 es una decisión nueva y debe quedar documentada. El script de muestreo usa los 13 KDE90 originales por defecto.
   - **Paisaje:** examinar `03_predictores.R` y contrastar canopy. No alterar la estandarización global por escala sin anotarlo.
   - **SEM:** `pred_a`, `pred_b` y `response_b` (separa claramente pruebas exploratorias del modelo del manuscrito).
4. Ejecuta fases modificadas y contrasta primero conteos, después predictores, después ajustes.
5. Guarda fecha, pregunta conceptual y razonamiento ecológico en un archivo de notas del escenario. No sustituyas cifras del manuscrito hasta tener diagnósticos completos.

No subir datos de localización precisa de nidos sin revisar restricciones éticas y permisos.
