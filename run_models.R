# El modo de los modelos (reference/reconstructed) se define en scripts/config.R
stopifnot(file.exists('HBLandscape.Rproj'))
source('scripts/config.R')
source('scripts/validate_config.R')
source('scripts/02_ajustar_sem.R')
source('scripts/03_diagnosticos.R')
source('scripts/04_figuras_tablas.R')
