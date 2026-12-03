source('scripts/config.R')
source('scripts/validate_config.R')
if (!requireNamespace('sf',quietly=TRUE)) stop('Instala sf')
if (!exists('hex_index',mode='function')) source('scripts/spatial/01_hexagonos.R')
f <- file.path(spatial_derived_dir,'01_muestra_hexagonal.csv')
if (!file.exists(f)) stop('Ejecuta primero 01_hexagonos.R')
sampling <- read.csv(f,stringsAsFactors=FALSE)
anchor <- read.csv('data/inputs/grid_anchors.csv')
forag <- sf::st_read(file.path(gps_derived_dir,'foraging_reconstruidas.gpkg'),quiet=TRUE)
attack <- sf::st_read('data/spatial/attacks.gpkg',quiet=TRUE)
if (sf::st_crs(forag)$epsg!=25829) forag<-sf::st_transform(forag,25829)
if (sf::st_crs(attack)$epsg!=25829) attack<-sf::st_transform(attack,25829)
fxy <- sf::st_coordinates(forag);axy <- sf::st_coordinates(attack)
result <- vector('list',length(scales_to_sample))
for (k in seq_along(scales_to_sample)) {
  s <- scales_to_sample[k];a <- anchor[anchor$escale==s,,drop=FALSE]
  sub <- sampling[sampling$escale==s,,drop=FALSE]
  indexed <- function(xy,birds) {
    ij <- hex_index(xy[,1],xy[,2],s,a$anchor_x,a$anchor_y)
    data.frame(bird_year=birds,col_idx=ij$col_idx,row_idx=ij$row_idx)
  }
  f <- indexed(fxy,forag$bird_year)
  at <- indexed(axy,attack$bird_year)
  at$species <- attack$species
  make_key <- function(d) paste(d$bird_year,d$col_idx,d$row_idx,sep='__')
  subkey <- make_key(sub)
  counts <- table(make_key(f))
  allatt <- table(make_key(at))
  vv <- table(make_key(at[at$species=='VL',,drop=FALSE]))
  vp <- table(make_key(at[at$species=='VP',,drop=FALSE]))
  get <- function(tab,key) {
    z <- as.integer(tab[key]);z[is.na(z)]<-0L;z
  }
  sub$foragEventes <- get(counts,subkey)
  sub$AtackEventes <- get(allatt,subkey)
  sub$AtackVLEventes <- get(vv,subkey)
  sub$AtackVPEventes <- get(vp,subkey)
  result[[k]] <- sub
}
out <- do.call(rbind,result)
if (any(out$foragEventes<=0)) warning('Hay celdas sin forrajeo: revisar selección KDE')
write.csv(out,file.path(spatial_derived_dir,'02_respuestas_por_celda.csv'),row.names=FALSE)
ref <- read.csv('data/model/analysis_table.csv')
m <- merge(out,ref[,c('id3','foragEventes','AtackEventes','AtackVLEventes','AtackVPEventes')],
           by='id3',suffixes=c('_calc','_original'),all.x=TRUE)
cols <- c('foragEventes','AtackEventes','AtackVLEventes','AtackVPEventes')
summary <- data.frame(variable=cols,coincidencias=vapply(cols,function(v)
 sum(m[[paste0(v,'_calc')]]==m[[paste0(v,'_original')]],na.rm=TRUE),integer(1)),
 total=nrow(out))
write.csv(summary,file.path(spatial_derived_dir,'auditoria_conteos.csv'),row.names=FALSE)
print(summary)
