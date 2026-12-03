# Baseline fiel al script original: lmer (intercepto aleatorio) + glmer Poisson.
source("scripts/config.R", local=FALSE)
source("scripts/00_comprobar_entorno.R", local=FALSE)
source("scripts/01_preparar_base.R",local=FALSE) # siempre recalcular tras cambios en config.R
dat <- readRDS(file.path(model_derived_dir,"analysis_scaled.rds"))
stopifnot(response_b %in% c("AtackVLEventes","AtackEventes","AtackVPEventes"))
stopifnot(random_effect == "bird_year")

# No se modifica la estructura de caminos del manuscrito:
form_a <- stats::as.formula(paste("log(foragEventes) ~",
                               paste(pred_a,collapse=" + "), "+ (1|bird_year)"))
form_b <- stats::as.formula(paste(response_b,"~",paste(pred_b,collapse=" + "),
                               "+ (1|bird_year)"))

extract_fixed <- function(model,scale,submodel) {
  # Los LMM de lme4 no muestran columna de p; los GLMM Poisson si.
  # Unificar ambas tablas evita rbind con distinto numero de columnas.
  x <- summary(model)$coefficients
  stat_name <- if ("t value" %in% colnames(x)) "t value" else "z value"
  p_col <- grep("^Pr\\(",colnames(x),value=TRUE)
  data.frame(scale=scale, submodel=submodel,
             predictor=rownames(x),
             estimate=as.numeric(x[,"Estimate"]),
             std_error=as.numeric(x[,"Std. Error"]),
             statistic=as.numeric(x[,stat_name]),
             p_value=if(length(p_col)) as.numeric(x[,p_col[1]]) else NA_real_,
             row.names=NULL)
}

results <- vector("list",length(scales_to_fit))
names(results) <- as.character(scales_to_fit)
coeffs <- list()

for (s in scales_to_fit) {
  d <- dat[dat$escale == s, , drop=FALSE]
  vars <- unique(c("foragEventes",response_b,pred_a,
                     all.vars(stats::as.formula(paste("~",paste(pred_b,collapse="+")))),
                     "bird_year"))
  d <- d[stats::complete.cases(d[,vars,drop=FALSE]), ,drop=FALSE]
  stopifnot(nrow(d)>0, all(d$foragEventes>0))
  d$bird_year <- droplevels(d$bird_year)

  # Igual que lmer/glmer sin parametros especiales del original.
  model_a <- lme4::lmer(form_a, data=d)
  model_b <- lme4::glmer(form_b, data=d, family=stats::poisson(link="log"))
  sem <- piecewiseSEM::psem(model_a,model_b)

  fit <- list(scale=s, n=nrow(d), A=model_a, B=model_b, sem=sem)
  results[[as.character(s)]] <- fit
  saveRDS(fit,file.path(output_dir,sprintf("modelos_%04dm.rds",s)))
  coeffs[[paste0(s,"_A")]] <- extract_fixed(model_a,s,"A: log(busqueda)")
  coeffs[[paste0(s,"_B")]] <- extract_fixed(model_b,s,paste("B:",response_b))

  # Conservar resumen completo del piecewiseSEM y advertencias visibles en consola.
  logfile <- file.path(output_dir,sprintf("SEM_%04dm.txt",s))
  writeLines(c(
    sprintf("ESCALA %d m; N=%d; respuesta B=%s",s,nrow(d),response_b),
    "Modelo A:",capture.output(summary(model_a)),
    "Modelo B:",capture.output(summary(model_b)),
    "piecewiseSEM (conserve=TRUE):",
    tryCatch(capture.output(print(summary(sem, conserve=TRUE))),
             error=function(e) paste("ERROR en summary(SEM):",conditionMessage(e)))
  ), logfile)
  cat("Escala",s,": N=",nrow(d)," / guardado en ",logfile,"\n")
}
saveRDS(results,file.path(output_dir,"models_all_scales.rds"))
# Formula fija entre escalas y caminos definidos por literatura, no seleccion automatica.
co <- do.call(rbind,coeffs)
utils::write.csv(co,file.path(output_dir,"coeficientes_no_estandarizados.csv"),
                 row.names=FALSE)
writeLines(c("Formula A:",deparse(form_a),"Formula B:",deparse(form_b),
             "Estandarizacion global de predictores: SI",
             sprintf("Respuesta B: %s",response_b)),
           file.path(output_dir,"especificacion_modelos.txt"))
