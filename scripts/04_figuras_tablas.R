source("scripts/config.R",local=FALSE)
source("scripts/00_comprobar_entorno.R",local=FALSE)
f <- file.path(output_dir,"models_all_scales.rds")
if (!file.exists(f)) stop("Ejecuta antes scripts/02_ajustar_sem.R")
fits <- readRDS(f)
all_coefs <- list()
for (s in names(fits)) {
  sem <- fits[[s]]$sem
  # Mantener tabla de caminos estandarizados calculada por piecewiseSEM.
  paths <- tryCatch(as.data.frame(piecewiseSEM::coefs(sem, standardize="scale")),
                    error=function(e) {
                      warning("Error estandarizando en ",s,": ",conditionMessage(e))
                      NULL
                    })
  if (!is.null(paths)) {
    paths$escale <- as.integer(s)
    all_coefs[[s]] <- paths
  }
}
if (length(all_coefs)) {
  coef <- do.call(rbind,all_coefs)
  utils::write.csv(coef,file.path(output_dir,"caminos_SEM_estandarizados.csv"),row.names=FALSE)
  if (all(c("Predictor","Std.Estimate","Response") %in% names(coef))) {
    fig <- ggplot2::ggplot(coef,ggplot2::aes(x=factor(escale),y=Std.Estimate,
      group=Predictor,color=Predictor)) +
      ggplot2::geom_line() + ggplot2::geom_point() +
      ggplot2::facet_wrap(~Response, scales="free_y")+
      ggplot2::labs(x="Tamano de celda (m)",y="Coeficiente estandarizado",
                    title="Sensibilidad de los caminos del SEM a la escala")+
      ggplot2::theme_minimal()
    ggplot2::ggsave(file.path(output_dir,"sensibilidad_escalas.png"),fig,
                    width=12,height=7,dpi=220)
  }
}
# Representacion descriptiva (no sustituye el diagrama SEM maquetado del articulo)
if (!is.null(all_coefs[["700"]])) {
  utils::write.csv(all_coefs[["700"]],file.path(output_dir,"efectos_SEM_700m.csv"),row.names=FALSE)
}
cat("Tablas y graficos guardados en ",output_dir,"\n")
