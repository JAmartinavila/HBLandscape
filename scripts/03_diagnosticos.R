source("scripts/config.R",local=FALSE)
source("scripts/00_comprobar_entorno.R",local=FALSE)
f <- file.path(output_dir,"models_all_scales.rds")
if (!file.exists(f)) stop("Ejecuta antes scripts/02_ajustar_sem.R")
fits <- readRDS(f)
set.seed(20261116) # reproducibilidad de las simulaciones DHARMa
for (s in scales_to_diagnose) {
  fit <- fits[[as.character(s)]]
  if (is.null(fit)) stop("No hay modelo para escala ",s)
  for (sub in c("A","B")) {
    m <- fit[[sub]]
    res <- DHARMa::simulateResiduals(fittedModel=m,n=simulate_n,plot=FALSE)
    png(file.path(output_dir,sprintf("DHARMa_%04dm_%s.png",s,sub)),
        width=1500,height=1000,res=160)
    plot(res)
    grDevices::dev.off()
    report <- c(
      sprintf("Escala %d; Modelo %s; N=%d",s,sub,fit$n),
      paste("Singular:",lme4::isSingular(m)),
      "Uniformidad:",capture.output(DHARMa::testUniformity(res)),
      "Dispersion:",capture.output(DHARMa::testDispersion(res)),
      "Zero inflation:",capture.output(DHARMa::testZeroInflation(res))
    )
    writeLines(report,file.path(output_dir,sprintf("DHARMa_%04dm_%s.txt",s,sub)))
    if (sub=="A") {
      png(file.path(output_dir,sprintf("QQ_LMM_%04dm.png",s)),width=1000,height=900,res=160)
      stats::qqnorm(stats::residuals(m));stats::qqline(stats::residuals(m))
      grDevices::dev.off()
    }
  }
}
cat("Diagnosticos guardados en ",output_dir,"\n")
