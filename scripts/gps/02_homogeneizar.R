source('scripts/config.R')
source('scripts/validate_config.R')
f <- file.path(gps_derived_dir,'01_importados.csv')
if (!file.exists(f)) stop('Ejecuta primero 01_importar.R')
d <- read.csv(f,stringsAsFactors=FALSE)
d$when <- as.POSIXct(d$UTC_datetime,format='%Y-%m-%d %H:%M:%S',tz='UTC')
if (anyNA(d$when)) stop('Fechas GPS incorrectas')
# Copia explicita del algoritmo original. NO es la frecuencia modal por individuo.
# Cada seguimiento se recorre en el orden original de los registros, no se reordena.
groups <- split(seq_len(nrow(d)),d$bird_year)
keep <- integer(0)
for (g in groups) {
  current <- 1L
  kept <- 1L
  if (length(g)>1L) {
    while (current < length(g)) {
      next_idx <- current+1L
      while (next_idx < length(g) &&
             as.numeric(difftime(d$when[g[next_idx]],d$when[g[current]],units='mins')) <=
             min_log_interval_mins) next_idx <- next_idx+1L
      # El algoritmo historico conserva el ultimo registro cuando no hay otro >13 min.
      kept <- c(kept,next_idx)
      current <- next_idx
    }
  }
  keep <- c(keep,g[kept])
}
h <- d[keep,,drop=FALSE]
h$period <- NA_real_
for (g in split(seq_len(nrow(h)),h$bird_year)) {
  if (length(g)>1L) h$period[g[-1]] <- round(as.numeric(diff(h$when[g]),units='mins'),1)
}
h$when <- NULL
write.csv(h,file.path(gps_derived_dir,'02_homogeneizados.csv'),row.names=FALSE)
ref <- read.csv('data/reference/homogenized_ids.csv')
correct <- setequal(as.integer(h$record_id),as.integer(ref$record_id))
write.csv(data.frame(comprobacion='ids_homogeneizados',observados=nrow(h),
                     esperados=nrow(ref),iguales=correct),
          file.path(gps_derived_dir,'auditoria_homogeneizacion.csv'),row.names=FALSE)
if (min_log_interval_mins==13 && !correct) stop('La homogeneizacion NO coincide con la historica')
cat('Homogeneizados:',nrow(h),'coincidencia historica:',correct,'\n')
