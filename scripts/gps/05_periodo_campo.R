source('scripts/config.R')
source('scripts/validate_config.R')
if (!requireNamespace('sf',quietly=TRUE)) stop('Instala sf')
f <- file.path(gps_derived_dir,'04_buffer_nidos.csv')
if (!file.exists(f)) stop('Ejecuta primero 04_buffer_nidos.R')
x <- read.csv(f,stringsAsFactors=FALSE)
periods <- read.csv('data/inputs/fieldwork_periods.csv')
i <- match(x$bird_year,periods$bird_year)
if (anyNA(i)) stop('Falta periodo para algun bird_year')
x$in_fieldwork <- as.Date(x$UTC_date)>=as.Date(periods$first_date[i]) &
                  as.Date(x$UTC_date)<=as.Date(periods$last_date[i])
x <- x[x$in_fieldwork & !is.na(x$activnest),,drop=FALSE]
write.csv(x,file.path(gps_derived_dir,'05_final_todas.csv'),row.names=FALSE)
foraging <- x[x$activity=='foraging/perching' & x$nest=='out',,drop=FALSE]
foraging <- foraging[is.finite(foraging$Latitude) & is.finite(foraging$Longitude) &
                       foraging$Latitude!=0 & foraging$Longitude!=0,,drop=FALSE]
write.csv(foraging,file.path(gps_derived_dir,'05_foraging_validas.csv'),row.names=FALSE)
pts <- sf::st_as_sf(foraging,coords=c('Longitude','Latitude'),crs=4326,remove=FALSE)
pts <- sf::st_transform(pts,25829)
sf::st_write(pts,file.path(gps_derived_dir,'foraging_reconstruidas.gpkg'),
             delete_dsn=TRUE,quiet=TRUE)
ref <- read.csv('data/reference/final_legacy_reference.csv')
passed <- setequal(x$record_id,ref$record_id)
nref <- ref[ref$activity=='foraging/perching'&ref$nest=='out'&
              ref$Latitude!=0&ref$Longitude!=0,,drop=FALSE]
passed_forag <- setequal(foraging$record_id,nref$record_id)
audit <- data.frame(metrica=c('final_todas','forrajeo_valido','registros_finales_iguales','forrajeo_igual'),
                    observed=as.character(c(nrow(x),nrow(foraging),passed,passed_forag)),
                    expected=as.character(c(21195,14248,TRUE,TRUE)))
write.csv(audit,file.path(gps_derived_dir,'auditoria_final.csv'),row.names=FALSE)
print(audit)
if (gps_mode=='historical' && min_log_interval_mins==13 &&
    (!passed || !passed_forag)) stop('Diferencias respecto a la muestra original')
