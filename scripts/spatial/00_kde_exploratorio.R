# OPCIONAL. Recalculo KDE (no pertenece al baseline validado).
# El KDE90 original se conserva en data/spatial/kde90.gpkg.
# La estimacion puede variar con version de adehabitatHR, grilla y ancho de banda.
if (!requireNamespace('sf',quietly=TRUE) ||
    !requireNamespace('sp',quietly=TRUE) ||
    !requireNamespace('adehabitatHR',quietly=TRUE))
    stop('Instala sf, sp y adehabitatHR')
f <- file.path(gps_derived_dir,'foraging_reconstruidas.gpkg')
if (!file.exists(f)) stop('Ejecuta run_gps.R')
pts <- sf::st_read(f,quiet=TRUE)
xy <- sf::st_coordinates(pts)
res <- list()
for (bird in sort(unique(pts$bird_year))) {
  i <- which(pts$bird_year==bird)
  pp <- sp::SpatialPointsDataFrame(coords=xy[i,,drop=FALSE],
          data=data.frame(bird_year=factor(rep(bird,length(i)))))
  ud <- adehabitatHR::kernelUD(pp,h='href',grid=1000)
  v <- adehabitatHR::getverticeshr(ud,percent=90,unout='m2')
  f <- sf::st_as_sf(v)
  sf::st_crs(f) <- 25829
  f$id <- bird
  res[[bird]] <- f[,c('id','geometry')]
}
out <- do.call(rbind,res)
sf::st_write(out,file.path(spatial_derived_dir,'KDE90_reestimado_experimental.gpkg'),
             delete_dsn=TRUE,quiet=TRUE)
cat('KDE experimental generado. NO sustituye data/spatial/kde90.gpkg.\n')
