# Requiere haber ejecutado run_gps.R. Calcula respuestas y todos los predictores.
stopifnot(file.exists('HBLandscape.Rproj'))
source('scripts/config.R')
source('scripts/validate_config.R')
for (f in c('01_hexagonos.R','02_conteos.R','03_predictores.R',
            '04_contrastar_matriz.R')) {
 cat('\n===== ESPACIAL:',f,'=====\n')
 source(file.path('scripts/spatial',f),local=FALSE)
}
cat('Terminado: comprobar data/derived/spatial/04_auditoria_matriz.csv\n')
