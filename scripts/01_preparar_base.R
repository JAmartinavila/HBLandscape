source("scripts/config.R", local = FALSE)
source("scripts/validate_config.R", local = FALSE)
stopifnot(file.exists("HBLandscape.Rproj"),
          file.exists(if (model_input=="reference") "data/model/analysis_table.csv" else file.path(spatial_derived_dir,"03_matriz_reconstruida.csv")))
dir.create(model_derived_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(file.path("outputs",scenario_id), recursive=TRUE, showWarnings=FALSE)

raw <- utils::read.csv(if (model_input=="reference") "data/model/analysis_table.csv" else file.path(spatial_derived_dir,"03_matriz_reconstruida.csv"), stringsAsFactors=FALSE,
                       check.names=FALSE, fileEncoding="UTF-8")
required <- c("id3", "bird_year", "id", "escale", "Year", "foragEventes",
              "AtackVLEventes", "dist_nest", "dist_azor", "areaforest",
              "canopy_mean", "dbordfores", "dist_to_buildings")
stopifnot(all(required %in% names(raw)))
stopifnot(if (model_input=="reference") nrow(raw)==14984L else nrow(raw)>0L,
          !anyDuplicated(raw$id3),
          all(raw$foragEventes > 0),
          (if (model_input=="reference")
             isTRUE(all.equal(as.numeric(sort(unique(raw$escale))),as.numeric(seq(100,1000,100))))
           else all(as.numeric(scales_to_fit) %in% as.numeric(unique(raw$escale)))))
stopifnot(all(raw$AtackVLEventes >= 0),
          all(raw$AtackVLEventes == floor(raw$AtackVLEventes)))

# Este paso ES IMPORTANTE: en SEMconCanopy.R se estandarizan de una vez
# las columnas explicativas del dataset ENTERO, antes de filtrar cada escala.
# Seleccionamos solo los seis predictores del SEM: las otras columnas
# estandarizadas en el codigo antiguo no alteran los valores de estas.
dat <- raw
stopifnot(isTRUE(standardize_across_all_scales))
for (nm in pred_a) {
  stopifnot(is.numeric(dat[[nm]]))
  dat[[nm]] <- as.numeric(scale(dat[[nm]]))
}
dat$bird_year <- factor(dat$bird_year)

inventory <- data.frame(
  scale=sort(unique(raw$escale)),
  n_rows=vapply(sort(unique(raw$escale)), function(s) sum(raw$escale==s), integer(1)),
  n_complete=vapply(sort(unique(raw$escale)), function(s)
    sum(stats::complete.cases(dat[dat$escale==s,
      c("foragEventes", response_b, pred_a)])), integer(1)),
  n_na_canopy=vapply(sort(unique(raw$escale)), function(s)
    sum(is.na(raw$canopy_mean[raw$escale==s])),integer(1))
)
utils::write.csv(inventory,file.path("outputs",scenario_id,"inventario_por_escala.csv"),row.names=FALSE)
saveRDS(dat, file.path(model_derived_dir,"analysis_scaled.rds"))
cat("Dataset:",nrow(dat),"filas;",nlevels(dat$bird_year),"grupos bird_year\n")
print(inventory)
