source('scripts/config.R')
source('scripts/validate_config.R')
if (!requireNamespace('sf',quietly=TRUE)) stop('Instala sf')
dir.create(spatial_derived_dir,recursive=TRUE,showWarnings=FALSE)
# Celdas completas de una malla hexagonal regular, sin recortes de fronteras.
# La posición/orientación de las diez mallas se fija en grid_anchors.csv, recuperadas
# de la cuadrícula original; NO se decide a partir de los modelos ajustados.
hex_index <- function(xx,yy,s,ax,ay) {
  dx <- sqrt(3)*s/2
  i0 <- as.integer(round((xx-ax)/dx))
  best <- rep(Inf,length(xx));bi <- bj <- integer(length(xx))
  for (oi in -1:1) {
    i <- i0+oi
    jc <- as.integer(round((yy-ay-(i %% 2L)*s/2)/s))
    for (oj in -1:1) {
      j <- jc+oj
      dd <- (xx-(ax+i*dx))^2+(yy-(ay+j*s+(i %% 2L)*s/2))^2
      take <- dd < best
      best[take] <- dd[take];bi[take] <- i[take];bj[take] <- j[take]
    }
  }
  data.frame(col_idx=bi,row_idx=bj)
}
# Obtener puntos de forrajeo reconstruidos del GPS.
f <- file.path(gps_derived_dir,'foraging_reconstruidas.gpkg')
if (!file.exists(f)) stop('Ejecuta run_gps.R antes del muestreo')
pts <- sf::st_read(f,quiet=TRUE)
kde <- sf::st_read('data/spatial/kde90.gpkg',quiet=TRUE)
if (sf::st_crs(pts)!=sf::st_crs(kde)) kde <- sf::st_transform(kde,sf::st_crs(pts))
ii <- sf::st_intersects(pts,kde)
in90 <- vapply(seq_along(ii),function(i) any(kde$id[ii[[i]]]==pts$bird_year[i]),logical(1))
pts90 <- pts[in90,,drop=FALSE]
sf::st_write(pts90,file.path(spatial_derived_dir,'puntos_dentro_KDE90.gpkg'),
             quiet=TRUE,delete_dsn=TRUE)
anchor <- read.csv('data/inputs/grid_anchors.csv')
lookup <- read.csv('data/inputs/grid_ids_reference.csv')
xy <- sf::st_coordinates(pts90)
sample_list <- vector('list',length(scales_to_sample))
for (k in seq_along(scales_to_sample)) {
 s <- scales_to_sample[k];a <- anchor[anchor$escale==s,,drop=FALSE]
 if (nrow(a)!=1) stop('Falta origen de la malla a escala ',s)
 ij <- hex_index(xy[,1],xy[,2],s,a$anchor_x,a$anchor_y)
 selected <- unique(data.frame(escale=s,bird_year=pts90$bird_year,
                              col_idx=ij$col_idx,row_idx=ij$row_idx))
 ref <- lookup[lookup$escale==s,c('col_idx','row_idx','id')]
 selected <- merge(selected,ref,by=c('col_idx','row_idx'),all.x=TRUE,sort=FALSE)
 # Los ID nuevos son explícitos si al cambiar los filtros aparecen celdas nuevas.
 miss <- is.na(selected$id)
 if (any(miss)) selected$id[miss] <- paste0('new_',s,'_',selected$col_idx[miss],
                                           '_',selected$row_idx[miss])
 selected$UTM_X <- a$anchor_x+selected$col_idx*(sqrt(3)*s/2)
 selected$UTM_Y <- a$anchor_y+selected$row_idx*s+
                   (selected$col_idx %% 2L)*s/2
 selected$area <- sqrt(3)/2*s^2
 selected$Year <- as.integer(sub('.*_','',selected$bird_year))
 selected$id3 <- paste(selected$id,selected$bird_year,s,sep='_')
 sample_list[[k]] <- selected
 cat('Malla',s,'m:',nrow(selected),'combinaciones celda-individuo\n')
}
sampling <- do.call(rbind,sample_list)
stopifnot(!anyDuplicated(sampling$id3),all(sampling$escale %in% scales_to_sample))
write.csv(sampling,file.path(spatial_derived_dir,'01_muestra_hexagonal.csv'),row.names=FALSE)
# La comparación con las 14.984 celdas originales NO interviene en la selección.
refdata <- read.csv('data/model/analysis_table.csv')
missing_original <- setdiff(refdata$id3,sampling$id3)
extra <- setdiff(sampling$id3,refdata$id3)
report <- data.frame(metrica=c('KDE90_puntos','seleccion_hexagonal','faltan_de_original','nuevas_celdas'),
                     valor=c(nrow(pts90),nrow(sampling),length(missing_original),length(extra)))
write.csv(report,file.path(spatial_derived_dir,'auditoria_seleccion.csv'),row.names=FALSE)
write.csv(data.frame(id3=c(missing_original,extra),
                     diferencia=c(rep('falta',length(missing_original)),rep('extra',length(extra)))),
          file.path(spatial_derived_dir,'diferencias_seleccion.csv'),row.names=FALSE)
print(report)
