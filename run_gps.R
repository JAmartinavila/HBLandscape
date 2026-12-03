# Abrir HBLandscape.Rproj. Ejecutar source('run_gps.R') desde la raiz.
stopifnot(file.exists('HBLandscape.Rproj'))
source('scripts/config.R')
source('scripts/validate_config.R')
for (script in c('01_importar.R','02_homogeneizar.R','03_clasificar.R',
                 '04_buffer_nidos.R','05_periodo_campo.R')) {
  cat('\n===== GPS:',script,'=====\n')
  source(file.path('scripts/gps',script),local=FALSE)
}
cat('\nGPS finalizados. Comprobar data/derived/gps/auditoria_final.csv\n')
