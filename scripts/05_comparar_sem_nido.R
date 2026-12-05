# Comparacion exploratoria de dos SEM, sin alterar el baseline.
# Usar desde la raiz del proyecto (HBLandscape.Rproj):
#   source("run_sem_nest_comparison.R")
# Solo para probar 700 m:
#   options(hblandscape.sem_scales = 700)
#   source("run_sem_nest_comparison.R")
#   options(hblandscape.sem_scales = NULL)
#
# Se usan los modelos baseline ya ajustados y su matriz estandarizada.
# No se recalculan GPS, celdas, KDE, ni predictores.
stopifnot(file.exists("HBLandscape.Rproj"))
source("scripts/config.R", local = FALSE)
source("scripts/validate_config.R", local = FALSE)

if (scenario_id != "baseline" || model_input != "reference") {
  stop("Esta comparacion exige scenario_id='baseline' y model_input='reference'. No edites baseline.")
}
need <- c("lme4", "piecewiseSEM")
missing <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Instala los paquetes: ", paste(missing, collapse = ", "))

input_fits <- "outputs/baseline/models_all_scales.rds"
input_data <- "data/derived/baseline/model/analysis_scaled.rds"
if (!file.exists(input_fits) || !file.exists(input_data)) {
  stop("Faltan modelos/datos escalados del baseline. Ejecuta source('scripts/02_ajustar_sem.R') primero.")
}
fits <- readRDS(input_fits)
dat <- readRDS(input_data)

scales_to_compare <- getOption("hblandscape.sem_scales", scales_to_fit)
if (!is.numeric(scales_to_compare) || !length(scales_to_compare) ||
    anyNA(scales_to_compare) ||
    !all(scales_to_compare %in% scales_to_fit)) {
  stop("hblandscape.sem_scales debe ser un subconjunto numerico de scales_to_fit.")
}
scales_to_compare <- unique(scales_to_compare)

out_dir <- file.path("outputs", "sem_nest_direct_comparison")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
capture.output(sessionInfo(), file = file.path(out_dir, "sessionInfo_R.txt"))
file.copy("scripts/config.R", file.path(out_dir, "config_baseline_leida.R"),
          overwrite = TRUE)

# summary.psem devuelve tablas CStat (Fisher.C, df, P.Value) y AIC.
# Si una version cambia la estructura, conservar los resúmenes de texto.
number_from <- function(x, column) {
  if (is.null(x)) return(NA_real_)
  x <- as.data.frame(x)
  if (!column %in% names(x) || !nrow(x)) return(NA_real_)
  suppressWarnings(as.numeric(x[[column]][1]))
}

analyse_scale <- function(s) {
  original <- fits[[as.character(s)]]
  if (is.null(original) || is.null(original$A) ||
      is.null(original$B) || is.null(original$sem)) {
    stop("No hay modelos baseline completos para escala ", s)
  }

  # Misma selección de casos completos usada en 02_ajustar_sem.R.
  vars <- unique(c(all.vars(stats::formula(original$A)),
                   all.vars(stats::formula(original$B)), "dist_nest", "bird_year"))
  if (!all(vars %in% names(dat))) stop("Faltan columnas en analysis_scaled.rds")
  d <- dat[dat$escale == s, , drop = FALSE]
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  if (nrow(d) != original$n) {
    stop("Filas distintas del baseline a escala ", s, ": ",
         nrow(d), " frente a ", original$n)
  }
  d$bird_year <- droplevels(d$bird_year)

  # Verificar orden y respuesta de filas: comparación anidada válida.
  original_y <- as.numeric(stats::model.response(stats::model.frame(original$B)))
  if (!identical(original_y, as.numeric(d[[response_b]]))) {
    stop("La respuesta/orden de las filas no coincide con el GLMM baseline a ", s)
  }

  # Un único camino añadido: dist_nest -> AtackVLEventes.
  formula_alt <- stats::update.formula(stats::formula(original$B),
                                       . ~ . + dist_nest)
  model_b_alt <- lme4::glmer(formula_alt, data = d,
                            family = stats::poisson(link = "log"))
  if (stats::nobs(model_b_alt) != stats::nobs(original$B)) {
    stop("Los GLMM comparados no tienen el mismo numero de observaciones.")
  }
  sem_alt <- piecewiseSEM::psem(original$A, model_b_alt)

  # Mismo criterio para ambos SEM. El AIC SEM es de tipo log-likelihood;
  # no confundirlo con AIC basado en d-separation.
  sem_base_summary <- summary(original$sem, conserve = TRUE,
                              AIC.type = "loglik", .progressBar = FALSE)
  sem_alt_summary <- summary(sem_alt, conserve = TRUE,
                             AIC.type = "loglik", .progressBar = FALSE)

  ll_base <- stats::logLik(original$B)
  ll_alt <- stats::logLik(model_b_alt)
  lrt_chisq <- 2 * (as.numeric(ll_alt) - as.numeric(ll_base))
  lrt_df <- as.numeric(attr(ll_alt, "df") - attr(ll_base, "df"))
  lrt_p <- if (lrt_df > 0) stats::pchisq(max(0, lrt_chisq), lrt_df,
                                       lower.tail = FALSE) else NA_real_

  cf <- summary(model_b_alt)$coefficients
  if (!"dist_nest" %in% rownames(cf)) stop("El efecto directo no esta en el GLMM")
  p_col <- grep("^Pr\\(", colnames(cf), value = TRUE)
  p_dist <- if (length(p_col)) as.numeric(cf["dist_nest", p_col[1]]) else NA_real_

  summarise_one <- function(sm, label, b_model) {
    data.frame(
      scale_m = s, model = label, n = original$n,
      fisher_C = number_from(sm$CStat, "Fisher.C"),
      fisher_df = number_from(sm$CStat, "df"),
      fisher_p = number_from(sm$CStat, "P.Value"),
      sem_AIC_loglik = number_from(sm$AIC, "AIC"),
      glmm_B_AIC = as.numeric(stats::AIC(b_model)),
      B_singular = lme4::isSingular(b_model),
      direct_nest_estimate = if (label == "direct_nest") as.numeric(cf["dist_nest", "Estimate"]) else NA_real_,
      direct_nest_p = if (label == "direct_nest") p_dist else NA_real_,
      stringsAsFactors = FALSE
    )
  }
  rows <- rbind(summarise_one(sem_base_summary, "baseline", original$B),
                summarise_one(sem_alt_summary, "direct_nest", model_b_alt))

  file_prefix <- sprintf("%04dm", s)
  saveRDS(list(A_baseline = original$A, B_baseline = original$B,
               sem_baseline = original$sem, B_alternative = model_b_alt,
               sem_alternative = sem_alt),
          file.path(out_dir, paste0("comparacion_", file_prefix, ".rds")))
  utils::write.csv(as.data.frame(sem_base_summary$dTable),
                   file.path(out_dir, paste0("dsep_baseline_", file_prefix, ".csv")),
                   row.names = FALSE)
  utils::write.csv(as.data.frame(sem_alt_summary$dTable),
                   file.path(out_dir, paste0("dsep_direct_nest_", file_prefix, ".csv")),
                   row.names = FALSE)
  writeLines(c(
    sprintf("Escala %s m; N=%d. Comparacion exploratoria, no validacion causal.", s, original$n),
    "Baseline original (sin recalcular):",
    capture.output(print(sem_base_summary)),
    "SEM alternativo (+ dist_nest -> ataques):",
    capture.output(print(sem_alt_summary)),
    "Comparacion de GLMM anidados (misma respuesta y mismas filas):",
    capture.output(print(stats::anova(original$B, model_b_alt, test = "Chisq"))),
    sprintf("LRT GLMM: Chi2=%.5f; df=%.0f; p=%.8g", lrt_chisq, lrt_df, lrt_p),
    sprintf("Delta AIC GLMM (alternativo - baseline)=%.5f",
            stats::AIC(model_b_alt) - stats::AIC(original$B)),
    sprintf("Singular baseline B: %s; B alternativo: %s",
            lme4::isSingular(original$B), lme4::isSingular(model_b_alt)),
    "Los diagnosticos de residuos y la justificacion ecologica siguen pendientes."
  ), file.path(out_dir, paste0("informe_", file_prefix, ".txt")))
  list(rows = rows, test = data.frame(
    scale_m = s, n = original$n, LRT_Chi2 = lrt_chisq,
    LRT_df = lrt_df, LRT_p = lrt_p,
    delta_AIC_B_alt_minus_base = as.numeric(stats::AIC(model_b_alt) -
                                             stats::AIC(original$B))
  ))
}

all_rows <- list()
all_tests <- list()
errors <- character()
for (s in scales_to_compare) {
  cat("Comparando SEM, escala ", s, " m ...\n", sep = "")
  ans <- tryCatch(analyse_scale(s), error = function(e) e)
  if (inherits(ans, "error")) {
    errors <- c(errors, paste0(s, " m: ", conditionMessage(ans)))
    warning("Fallo en ", s, " m: ", conditionMessage(ans), call. = FALSE)
  } else {
    all_rows[[as.character(s)]] <- ans$rows
    all_tests[[as.character(s)]] <- ans$test
    cat("OK: ", s, " m\n", sep = "")
  }
}
if (length(all_rows)) {
  utils::write.csv(do.call(rbind, all_rows),
                   file.path(out_dir, "comparacion_SEM_todas_escalas.csv"),
                   row.names = FALSE)
  utils::write.csv(do.call(rbind, all_tests),
                   file.path(out_dir, "comparacion_GLMM_LRT.csv"),
                   row.names = FALSE)
}
writeLines(if (length(errors)) errors else "Sin errores de ejecucion.",
           file.path(out_dir, "errores.txt"))
cat("Resultados guardados en ", out_dir, "\n", sep = "")
if (length(errors)) {
  cat("IMPORTANTE: algunas escalas fallaron. Lee errores.txt\n")
}
