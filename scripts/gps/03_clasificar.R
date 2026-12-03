source('scripts/config.R')
source('scripts/validate_config.R')
f <- file.path(gps_derived_dir,'02_homogeneizados.csv')
if (!file.exists(f)) stop('Ejecuta primero 02_homogeneizar.R')
x <- read.csv(f,stringsAsFactors=FALSE)
ref <- read.csv('data/reference/gps_historical_flags.csv',stringsAsFactors=FALSE)
ref <- ref[,setdiff(names(ref),c('bird_year','datetime')),drop=FALSE]
x <- merge(x,ref,by='record_id',all.x=TRUE,sort=FALSE)
x <- x[order(x$record_id),,drop=FALSE]
if (gps_mode=='historical') {
  if (sunset_offset_hours!=2) stop('Para cambiar las horas solares, elige gps_mode=independent')
  if (anyNA(x$historical_daytime)) stop('Registros nuevos sin referencia historica. Usa gps_mode=independent')
  x$daytime <- x$historical_daytime
  x$sleeping <- x$historical_sleeping
} else if (gps_mode=='independent') {
  if (!requireNamespace('suncalc',quietly=TRUE)) stop('Instala suncalc')
  dates <- sort(unique(as.Date(x$UTC_date)))
  sun <- suncalc::getSunlightTimes(date=dates,lat=sunlight_lat,
                                   lon=sunlight_lon,keep=c('sunrise','sunset'))
  sun$UTC_date <- as.character(as.Date(sun$date))
  x$daytime <- FALSE
  t <- as.POSIXct(x$UTC_datetime,format='%Y-%m-%d %H:%M:%S',tz='UTC')
  idx <- match(x$UTC_date,sun$UTC_date)
  x$daytime <- !is.na(idx) & t>=sun$sunrise[idx] &
                t<=(sun$sunset[idx]-sunset_offset_hours*3600)
  x$sleeping <- FALSE
  t0 <- x$UTC_time >= '00:00:00' & x$UTC_time <= '02:00:00'
  pool <- which(t0)
  # Una posicion nocturna por ave y dia, la de mayor indice historico.
  sub <- x[pool,,drop=FALSE]
  gr <- split(pool,paste(sub$bird_year,sub$UTC_date))
  x$sleeping[vapply(gr,function(a) a[which.max(x$record_id[a])],integer(1))] <- TRUE
} else stop('gps_mode debe ser historical o independent')
# Criterios originales, incluido OR (|) de la selección de forrajeo.
x$foraging <- x$daytime & !is.na(x$speed_km_h) &
             (x$speed_km_h < 10 | (!is.na(x$acc_y) & x$acc_y <= -700))
x$flying <- x$daytime & !is.na(x$speed_km_h) &
            !is.na(x$acc_y) & x$speed_km_h >= 10 & x$acc_y >= -500
x$activity <- NA_character_
x$activity[x$foraging] <- 'foraging/perching'
x$activity[x$flying] <- 'flying'
x$activity[x$sleeping] <- 'sleeping'
# Son conjuntos distintos; no se imputan 156 posiciones diurnas sin categoria.
write.csv(x,file.path(gps_derived_dir,'03_clasificados.csv'),row.names=FALSE)
stat <- data.frame(clase=c('diurnas','dormir','forrajeo_potencial','vuelo'),
                   n=c(sum(x$daytime),sum(x$sleeping),sum(x$foraging),sum(x$flying)),
                   expected=c(27854,554,22784,4914))
write.csv(stat,file.path(gps_derived_dir,'auditoria_clasificacion.csv'),row.names=FALSE)
if (gps_mode=='historical' && min_log_interval_mins==13 && any(stat$n!=stat$expected))
  stop('Las cantidades de clasificacion no coinciden con el historico')
print(stat)
