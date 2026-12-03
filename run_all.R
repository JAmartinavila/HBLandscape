# Proceso completo. ATENCION: los modelos usan model_input (scripts/config.R).
stopifnot(file.exists('HBLandscape.Rproj'))
source('scripts/config.R')
source('scripts/validate_config.R')
source('run_gps.R')
source('run_sampling.R')
source('run_models.R')
