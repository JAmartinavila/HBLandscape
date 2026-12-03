source('scripts/config.R')
source('scripts/validate_config.R')
if (!requireNamespace('sf',quietly=TRUE)) stop('Instala sf')
if (!requireNamespace('raster',quietly=TRUE) || !requireNamespace('sp',quietly=TRUE))
  stop('Instala raster y sp (para reproducir la extracción de alturas)')
source_file <- file.path(spatial_derived_dir,'02_respuestas_por_celda.csv')
if (!file.exists(source_file)) stop('Ejecuta primero 02_conteos.R')
sampling <- read.csv(source_file,stringsAsFactors=FALSE)
unique_cells <- sampling[!duplicated(paste(sampling$escale,sampling$id)),
                         c('escale','id','UTM_X','UTM_Y'),drop=FALSE]
forest <- sf::st_read('data/spatial/forest.gpkg',quiet=TRUE)
edge <- sf::st_read('data/spatial/forest_edges.gpkg',quiet=TRUE)
urban <- sf::st_read('data/spatial/buildings.gpkg',quiet=TRUE)
nests <- sf::st_read('data/spatial/raptor_nests.gpkg',quiet=TRUE)
r <- raster::raster('data/spatial/canopy_2020.tif')
# Hexagono regular: 700 m = altura total; hexagono entero sin recorte.
make_hex <- function(cx,cy,s) {
 dx <- s/sqrt(3)
 sf::st_polygon(list(matrix(c(cx-dx,cy, cx-dx/2,cy-s/2,
                               cx+dx/2,cy-s/2,cx+dx,cy,
                               cx+dx/2,cy+s/2,cx-dx/2,cy+s/2,
                               cx-dx,cy),ncol=2,byrow=TRUE)))
}
# Guardar datos 2021/2022 por nidos de azor. El calculo historico utiliza
# UTM_X/UTM_Y de los ATRIBUTOS, no la geometria reproyectada del shapefile.
azor <- nests[as.character(nests$Ave)=='azor' &
              as.integer(nests[['Año']]) %in% c(2021L,2022L) &
              (is.na(nests$Reokupa_ab) | nests$Reokupa_ab!='1'),,drop=FALSE]
pred <- list()
for (s in scales_to_sample) {
  u <- unique_cells[unique_cells$escale==s,,drop=FALSE]
  geom <- sf::st_sfc(lapply(seq_len(nrow(u)),function(i)
      make_hex(u$UTM_X[i],u$UTM_Y[i],s)),crs=25829)
  hex <- sf::st_sf(cell_i=seq_len(nrow(u)),geometry=geom)
  # Agrupar por geometria unica; la variable del paisaje no depende del individuo.
  fa <- numeric(nrow(hex));el <- numeric(nrow(hex))
  fi <- suppressWarnings(sf::st_intersection(hex,forest))
  if (nrow(fi)) {
    vals <- tapply(as.numeric(sf::st_area(fi)),fi$cell_i,sum)
    fa[as.integer(names(vals))] <- as.numeric(vals)
  }
  ei <- suppressWarnings(sf::st_intersection(hex,edge))
  if (nrow(ei)) {
    vals <- tapply(as.numeric(sf::st_length(ei)),ei$cell_i,sum)
    el[as.integer(names(vals))] <- as.numeric(vals)
  }
  # Urban es una unica geometria multipoligono; distancia al borde mas proximo.
  disturban <- as.numeric(sf::st_distance(sf::st_centroid(hex),urban))
  # Extraer TODOS los pixeles de cada poligono y hacer media sin NA.
  # Existen diferencias menores en canopy respecto a merged2.csv; registrarlas.
  rawvals <- raster::extract(r,methods::as(hex,'Spatial'))
  canopy <- vapply(rawvals,function(v) if (!length(v)||all(is.na(v)))
      NA_real_ else mean(v,na.rm=TRUE),numeric(1))
  pred[[as.character(s)]] <- data.frame(escale=s,id=u$id,
       areaforest=fa,bordfores=el,
       dbordfores=ifelse(fa>0,el/fa,0),
       dist_to_buildings=disturban,canopy_mean=canopy)
  cat('Predictores calculados:',s,'m;',nrow(u),'celdas\n')
}
land <- do.call(rbind,pred)
# Join por id de celda y escala; repetir predictores para individuos que comparten celda.
base <- merge(sampling,land,by=c('escale','id'),all.x=TRUE,sort=FALSE)
# Distancias a sus nidos: usa coordenadas UTM numericas historicas sin reproyectar,
# como en Interseccion_bien.R (ver docs/DATUM_Y_BUFFER.md).
bn <- read.csv('data/inputs/nests_by_bird_year.csv')
b <- match(base$bird_year,bn$bird_year)
base$UTM_X_Nest <- bn$utm_ed50_x[b]
base$UTM_Y_Nest <- bn$utm_ed50_y[b]
base$dist_nest <- sqrt((base$UTM_X-base$UTM_X_Nest)^2+
                       (base$UTM_Y-base$UTM_Y_Nest)^2)
base$dist_azor <- NA_real_
for (yr in c(2021L,2022L)) {
   i <- which(base$Year==yr)
   target <- azor[as.integer(azor[['Año']])==yr,,drop=FALSE]
   if (!nrow(target)) stop('No hay nidos de azor para el ano ',yr)
   xy <- cbind(as.numeric(target$UTM_X),as.numeric(target$UTM_Y))
   base$dist_azor[i] <- vapply(i,function(j)
     min(sqrt((xy[,1]-base$UTM_X[j])^2+(xy[,2]-base$UTM_Y[j])^2)),numeric(1))
}
cols <- c('id3','bird_year','id','escale','UTM_X','UTM_Y','area','Year',
          'UTM_X_Nest','UTM_Y_Nest','dist_nest','foragEventes','dist_azor',
          'areaforest','canopy_mean','dbordfores','dist_to_buildings',
          'AtackEventes','AtackVPEventes','AtackVLEventes','bordfores')
base <- base[,cols,drop=FALSE]
write.csv(base,file.path(spatial_derived_dir,'03_matriz_reconstruida.csv'),row.names=FALSE)
cat('Matriz reconstruida:',nrow(base),'filas\n')
