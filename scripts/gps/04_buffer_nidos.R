source('scripts/config.R')
source('scripts/validate_config.R')
if (!requireNamespace('sf',quietly=TRUE)) stop('Instala sf')
f <- file.path(gps_derived_dir,'03_clasificados.csv')
if (!file.exists(f)) stop('Ejecuta primero 03_clasificar.R')
x <- read.csv(f,stringsAsFactors=FALSE)
n <- read.csv('data/inputs/nests_ED50_original.csv',stringsAsFactors=FALSE)
# EBHNests.shp tenia .prj erroneo (WGS84) para coordenadas ED50 UTM29N.
n_sf <- sf::st_as_sf(n,coords=c('utm_ed50_x','utm_ed50_y'),crs=23029)
# Operacion encontrada en transformContext del InOutNest.qgz original.
n_etrs <- sf::st_transform(n_sf,crs=25829,
                           pipeline=qgis_ed50_to_etrs89_pipeline)
valid <- is.finite(x$Longitude) & is.finite(x$Latitude) &
         x$Longitude!=0 & x$Latitude!=0 &
         abs(x$Latitude)<=90 & abs(x$Longitude)<=180
x$distance_to_nearest_nest_m <- NA_real_
x$inside_buffer_recomputed <- FALSE
if (any(valid)) {
  pts <- sf::st_as_sf(x[valid,,drop=FALSE],coords=c('Longitude','Latitude'),crs=4326)
  pts <- sf::st_transform(pts,25829)
  if (nest_selection=='all_nests') {
    dist <- sf::st_distance(pts,n_etrs)
    closest <- apply(dist,1,min)
  } else if (nest_selection=='own_nest') {
    nest_for_bird <- read.csv('data/inputs/nests_by_bird_year.csv')
    idx <- match(nest_for_bird$territory,n_etrs$territory)
    b <- match(x$bird_year[valid],nest_for_bird$bird_year)
    coords <- sf::st_coordinates(n_etrs)[idx[b],,drop=FALSE]
    xy <- sf::st_coordinates(pts)
    closest <- sqrt(rowSums((xy-coords)^2))
  } else stop('nest_selection no valido')
  x$distance_to_nearest_nest_m[valid] <- as.numeric(closest)
  x$inside_buffer_recomputed[valid] <- as.numeric(closest)<=nest_buffer_m
}
# El articulo se hizo con una selección QGIS preexistente. Preservarla siempre.
x$inside_buffer_historical <- NA
idx_f <- x$foraging | x$sleeping
x$inside_buffer_historical[which((!is.na(x$historical_foraging_in) & x$historical_foraging_in) |
                                   (!is.na(x$historical_sleep_in) & x$historical_sleep_in))] <- TRUE
x$inside_buffer_historical[which((!is.na(x$historical_foraging_out) & x$historical_foraging_out) |
                                   (!is.na(x$historical_sleep_out) & x$historical_sleep_out))] <- FALSE
if (gps_mode=='historical') {
  if (nest_buffer_m!=50 || nest_selection!='all_nests')
    stop('Para cambiar el radio o el criterio de nidos, elige gps_mode=independent')
  if (anyNA(x$inside_buffer_historical[idx_f])) stop('Sin clasificación historica para registros nuevos; usa modo independent')
  x$inside_buffer <- x$inside_buffer_historical
} else x$inside_buffer <- x$inside_buffer_recomputed
# El modelo original asignó a vuelo nest=out independientemente de su distancia.
x$nest <- NA_character_
x$nest[idx_f] <- ifelse(x$inside_buffer[idx_f],'in','out')
x$nest[x$flying] <- 'out'
x$activnest <- ifelse(!is.na(x$activity)&!is.na(x$nest),paste(x$activity,x$nest),NA_character_)
write.csv(x,file.path(gps_derived_dir,'04_buffer_nidos.csv'),row.names=FALSE)
q <- x[idx_f & valid & !is.na(x$inside_buffer_historical),,drop=FALSE]
dis <- q[q$inside_buffer_recomputed!=q$inside_buffer_historical,
         c('record_id','bird_year','UTC_datetime','Latitude','Longitude',
           'distance_to_nearest_nest_m','inside_buffer_recomputed','inside_buffer_historical'),drop=FALSE]
write.csv(dis,file.path(gps_derived_dir,'diferencias_buffer_50m.csv'),row.names=FALSE)
write.csv(data.frame(validas=nrow(q),coincidentes=nrow(q)-nrow(dis),
                     discrepantes=nrow(dis),
                     metodo='pipeline original QGIS ED50->ETRS89; 10 nidos'),
          file.path(gps_derived_dir,'auditoria_buffer_50m.csv'),row.names=FALSE)
cat('Buffer 50m: discrepancias con QGIS=',nrow(dis),'sobre',nrow(q),'posiciones validas\n')
