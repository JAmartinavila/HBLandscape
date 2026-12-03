# CONFIGURACION CENTRAL. Cambia el scenario_id en cuanto cambies la metodología.
scenario_id <- 'baseline'  # para cambios: p.ej., 'buffer_75m_v1'
# Modo historico = reproduce las etiquetas de dia/noche y QGIS archivadas.
# Modo independiente = recalcula desde tiempos solares y distancias.
gps_mode <- 'historical' # 'historical' o 'independent'
min_log_interval_mins <- 13
nest_buffer_m <- 50
nest_selection <- 'all_nests' # 'all_nests' como en proyecto QGIS o 'own_nest'
sunlight_lat <- 42.3
sunlight_lon <- -8.7
sunset_offset_hours <- 2
# KDE originales (13 polígonos 90%). Recalculo KDE posible en script opcional.
kde_source <- 'original'
scales_to_sample <- seq(100,1000,100)
# Modelos: 'reference' ajusta matriz final original; 'reconstructed' usa nueva matriz espacial.
model_input <- 'reference'
response_b <- 'AtackVLEventes'
scales_to_fit <- seq(100,1000,100)
scales_to_diagnose <- 700L
simulate_n <- 250L
random_effect <- 'bird_year'
pred_a <- c('dist_nest','dist_azor','areaforest','canopy_mean','dbordfores','dist_to_buildings')
pred_b <- c('log(foragEventes)','areaforest','canopy_mean','dbordfores','dist_to_buildings')
standardize_across_all_scales <- TRUE
# Operacion encontrada literalmente en reference/InOutNest.qgz (transformContext)
qgis_ed50_to_etrs89_pipeline <- paste(
  '+proj=pipeline +step +inv +proj=utm +zone=29 +ellps=intl',
  '+step +proj=push +v_3 +step +proj=cart +ellps=intl',
  '+step +proj=helmert +x=-84 +y=-97 +z=-117',
  '+step +inv +proj=cart +ellps=GRS80 +step +proj=pop +v_3',
  '+step +proj=utm +zone=29 +ellps=GRS80')

# Rutas de salidas calculadas por escenario. Los datos de entrada son inmutables.
scenario_root <- file.path('data','derived',scenario_id)
gps_derived_dir <- file.path(scenario_root,'gps')
spatial_derived_dir <- file.path(scenario_root,'spatial')
model_derived_dir <- file.path(scenario_root,'model')
