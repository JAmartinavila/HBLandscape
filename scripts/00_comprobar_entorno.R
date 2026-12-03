# Ejecutar con RStudio abierto en HBLandscape.Rproj
if (!file.exists("HBLandscape.Rproj")) {
  stop("Abre HBLandscape.Rproj y ejecuta desde la raiz del proyecto.")
}
source("scripts/config.R", local = FALSE)
source("scripts/validate_config.R", local = FALSE)
need <- c("lme4", "piecewiseSEM", "DHARMa", "ggplot2", "sf", "raster", "sp", "suncalc")
missing <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Instala paquetes antes de seguir: install.packages(c(",
       paste(sprintf('"%s"', missing), collapse=", "), "))")
}
output_dir <- file.path("outputs", scenario_id)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(model_derived_dir, showWarnings = FALSE, recursive = TRUE)
cat("Paquetes instalados:\n")
print(data.frame(package=need, version=vapply(need, function(x)
  as.character(utils::packageVersion(x)), character(1))))
cat("Escenario: ", scenario_id, "\n", sep="")

# Copia reproducible de parametros utilizados en este ajuste
file.copy('scripts/config.R',file.path(output_dir,'config_usada.R'),overwrite=TRUE)
capture.output(sessionInfo(),file=file.path(output_dir,'sessionInfo_R.txt'))
