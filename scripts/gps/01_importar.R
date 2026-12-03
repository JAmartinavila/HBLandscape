source('scripts/config.R')
source('scripts/validate_config.R')
dir.create(gps_derived_dir,recursive=TRUE,showWarnings=FALSE)
m <- read.csv('data/inputs/gps_files_birds.csv',stringsAsFactors=FALSE)
parts <- vector('list',nrow(m))
for (i in seq_len(nrow(m))) {
  d <- read.csv(file.path('data/gps_raw',paste0(m$file_stem[i],'.csv')),
                stringsAsFactors=FALSE)
  # El orden de los 13 archivos es historico y establece record_id (1:171132).
  d$bird <- m$file_stem[i]
  d$territory <- m$territory[i]
  d$sex <- if (grepl('H[0-9]{2}$',m$file_stem[i])) 'H' else 'M'
  d$year <- m$year[i]
  d$bird_id <- m$bird_id[i]
  d$bird_year <- m$bird_year[i]
  parts[[i]] <- d
}
dat <- do.call(rbind,parts)
dat$record_id <- seq_len(nrow(dat))
stopifnot(nrow(dat)==171132L, length(unique(dat$bird_year))==13L,
          !anyDuplicated(dat$record_id))
write.csv(dat,file.path(gps_derived_dir,'01_importados.csv'),row.names=FALSE)
cat('GPS originales:',nrow(dat),'posiciones de',length(unique(dat$bird_year)),'seguimientos\n')
