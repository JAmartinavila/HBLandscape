# Sensibilidad del SEM: camino directo desde el nido de abejero hasta los ataques

## Estado: EXPERIMENTAL, sin modificar los resultados del manuscrito

### Motivo
El archivo local de salida `outputs/baseline/SEM_0700m.txt` generado el 5 de diciembre de 2026 con R 4.2, `lme4` 1.1-31 y `piecewiseSEM` 2.3.0 informa:
- Escala 700 m, N = 640 y 13 grupos `bird_year`.
- Modelo SEM original: Fisher's C = 10.772, gl = 4, **p = 0.029**. El manuscrito (14.01.26) imprime **p = 0.29**, pero el valor matemático de la cola superior de chi-cuadrado, `pchisq(10.772, 4, lower.tail = FALSE)`, es aprox. 0.02925. Esto debe corregirse en el texto y en el pie de la figura, tras comprobaciones finales.
- Independencia omitida `AtackVLEventes ~ dist_nest + ...`: p = 0.0156.
- Independencia omitida `AtackVLEventes ~ dist_azor + ...`: p = 0.2930.

La primera independencia omitida motiva evaluar **como hipótesis exploratoria** la existencia de un camino `dist_nest -> AtackVLEventes`. Su significación por sí sola no prueba causalidad ni justifica automáticamente cambiar el SEM: podría responder a estructura espacial, diseño, covariables omitidas o falta de independencia.

### Contraste propuesto

- **Referencia**: modelo A LMM sin cambios; modelo B Poisson GLMM con `log(foragEventes)`, `areaforest`, `canopy_mean`, `dbordfores`, `dist_to_buildings` y `(1|bird_year)`.
- **Alternativa**: mismo modelo A; modelo B anterior **más `dist_nest`**.
- Misma matriz original estandarizada globalmente, mismas observaciones de cada escala, misma variable respuesta y mismo efecto aleatorio; se reutilizan los ajustes de referencia sin tocarlos.
- Se registran Fisher's C y p del SEM, AIC log-likelihood del SEM, AIC del GLMM B, prueba LRT para los dos GLMM B anidados, coeficiente/p del camino adicional y singularidad.
- Repetir de 100 a 1000 m. **No elegir** modelo o escala únicamente por el menor p; contrastar predicciones y justificación ecológica.
- El resultado estadístico está **pendiente de ejecución en RStudio**. No inferir aceptación o rechazo de hipótesis antes de revisar los archivos y diagnósticos.

### Ejecución local

1. Abrir `HBLandscape.Rproj` y actualizar la rama de trabajo a `analysis/sem-direct-nest-path` con GitHub Desktop (sin sobrescribir `main`).
2. Comprobar que existen `outputs/baseline/models_all_scales.rds` y `data/derived/baseline/model/analysis_scaled.rds`. Estos archivos siguen siendo **locales** y están excluidos por `.gitignore`.
3. Ejecutar:
   ```r
   source("run_sem_nest_comparison.R")
   ```
   Para una prueba rápida únicamente a 700 m:
   ```r
   options(hblandscape.sem_scales = 700)
   source("run_sem_nest_comparison.R")
   options(hblandscape.sem_scales = NULL)
   ```
4. Examinar `outputs/sem_nest_direct_comparison/comparacion_SEM_todas_escalas.csv`, `comparacion_GLMM_LRT.csv`, `informe_0700m.txt`, y `errores.txt`.
5. **No publicar los ficheros .rds ni las matrices**: pueden contener registros y predictores espaciales. Compartir únicamente resúmenes verificados, cuando corresponda.

### Limitaciones y pruebas pendientes

- El SEM alternativo **no ha sido ejecutado todavía en una sesión R** por quien preparó la rama; la validación debe realizarse en RStudio.
- La significación de Fisher's C mide contradicción con las restricciones de independencia del modelo, no confirma causalidad.
- Si la falta de ajuste desaparece al incluir un camino, eso **no garantiza** que dicho camino tenga una interpretación causal verdadera.
- El contraste de GLMM anidados compara exclusivamente el componente de ataques, no sustituye la evaluación conjunta del SEM. Los AIC SEM se reportan con `AIC.type='loglik'`.
- Se deben inspeccionar dispersión, inflación de ceros, independencia espacial/residual, predicción y estabilidad de coeficientes entre escalas; un Poisson puede ser inadecuado si existe sobredispersión.
- La validación también deberá comprobar qué análisis y fecha/versiones generaron originalmente el manuscrito y su comparación con el modelo saturado. El AIC entre SEMs debe interpretarse con cautela cuando cambia la estructura de caminos.
