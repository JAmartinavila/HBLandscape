source('scripts/config.R')
source('scripts/validate_config.R')
f <- file.path(spatial_derived_dir,'03_matriz_reconstruida.csv')
if (!file.exists(f)) stop('Ejecuta primero 03_predictores.R')
x <- read.csv(f,stringsAsFactors=FALSE)
ref <- read.csv('data/model/analysis_table.csv',stringsAsFactors=FALSE)
keys <- c('id3','bird_year','escale')
j <- merge(x,ref,by=keys,all=TRUE,suffixes=c('_calc','_ref'))
cols <- intersect(setdiff(names(x),keys),setdiff(names(ref),keys))
summary <- do.call(rbind,lapply(cols,function(v) {
 a <- j[[paste0(v,'_calc')]];b <- j[[paste0(v,'_ref')]]
 dif <- suppressWarnings(abs(as.numeric(a)-as.numeric(b)))
 data.frame(variable=v,rows=nrow(j),coincidentes=sum(dif<1e-6,na.rm=TRUE),
            na_distinto=sum(is.na(a)!=is.na(b)),
            diferencia_media=mean(dif,na.rm=TRUE),
            diferencia_maxima=if (all(is.na(dif))) NA_real_ else max(dif,na.rm=TRUE))
}))
write.csv(summary,file.path(spatial_derived_dir,'04_auditoria_matriz.csv'),row.names=FALSE)
write.csv(j,file.path(spatial_derived_dir,'04_comparacion_fila_a_fila.csv'),row.names=FALSE)
cat('Filas reconstruidas:',nrow(x),' referencia:',nrow(ref),
    'id3 coincidentes:',sum(x$id3 %in% ref$id3),'\n')
print(summary)
