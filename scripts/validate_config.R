# Comprobaciones no científicas: evitan sobrescribir resultados de otro escenario.
if (!grepl('^[A-Za-z0-9][A-Za-z0-9_-]*$',scenario_id))
  stop('scenario_id debe contener solo letras, numeros, _ o -')
if (!gps_mode %in% c('historical','independent')) stop('gps_mode invalido')
if (!model_input %in% c('reference','reconstructed')) stop('model_input invalido')
if (!nest_selection %in% c('all_nests','own_nest')) stop('nest_selection invalido')
if (!kde_source %in% c('original')) stop('KDE experimental no integrado: usar original')
if (!is.numeric(min_log_interval_mins) || min_log_interval_mins<=0) stop('intervalo GPS invalido')
if (!is.numeric(nest_buffer_m) || nest_buffer_m<=0) stop('buffer invalido')
if (scenario_id == 'baseline') {
  if (gps_mode != 'historical' || min_log_interval_mins != 13 ||
      nest_buffer_m != 50 || nest_selection != 'all_nests' ||
      model_input != 'reference' || response_b != 'AtackVLEventes' ||
      !isTRUE(standardize_across_all_scales) || random_effect != 'bird_year' ||
      !identical(as.numeric(scales_to_fit),as.numeric(seq(100,1000,100))) ||
      !identical(as.numeric(scales_to_sample),as.numeric(seq(100,1000,100))) ||
      !identical(pred_a,c('dist_nest','dist_azor','areaforest',
                          'canopy_mean','dbordfores','dist_to_buildings')) ||
      !identical(pred_b,c('log(foragEventes)','areaforest','canopy_mean',
                          'dbordfores','dist_to_buildings')))
    stop('El escenario baseline esta reservado: cambia scenario_id antes de modificar metodos, datos o formulas')
}
if (model_input=='reference' && scenario_id != 'baseline') {
  message('ATENCION: model_input=reference usa la MATRIZ HISTORICA; cambios GPS/espaciales no afectaran a los modelos')
}
if (gps_mode=='independent' && kde_source=='original') {
  message('ATENCION: KDE originales: cambios en GPS no recalculan automaticamente los KDE')
}
