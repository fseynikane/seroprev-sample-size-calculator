wilson_interval <- function(p, n, confidence = .95) {
  z <- stats::qnorm(1 - (1-confidence)/2); den <- 1 + z^2/n
  center <- (p + z^2/(2*n))/den; half <- z * sqrt(p*(1-p)/n + z^2/(4*n^2))/den
  c(max(0, center-half), min(1, center+half))
}

scenario_analysis <- function(n_recruited, dropout = .2, deff = 2, prevalences = c(.05,.10,.15,.20,.30,.50),
                              confidence = .95, target_margin = .025, ci_method = c("wilson", "wald"), p0 = NULL, p1 = NULL,
                              alpha = .05, alternative = "two.sided") {
  ci_method <- match.arg(ci_method); n_eval <- floor(n_recruited*(1-dropout)); n_eff <- n_eval/deff
  z <- stats::qnorm(1-(1-confidence)/2)
  rows <- lapply(prevalences, function(p) {
    se <- sqrt(p*(1-p)/n_eff); moe <- z*se
    ci <- if (ci_method == "wilson") wilson_interval(p, n_eff, confidence) else pmax(0, pmin(1, c(p-moe,p+moe)))
    data.frame(prevalence=p, n_recruited=n_recruited, n_evaluable=n_eval, n_effective=n_eff,
               expected_positive=n_eval*p, margin_error=moe, ci_lower=ci[1], ci_upper=ci[2],
               relative_precision=moe/p, sufficient=moe<=target_margin)
  })
  out <- do.call(rbind, rows)
  pa <- power_assessment(n_recruited, dropout, deff, p0, p1, alpha, alternative)
  out$power <- if (is.null(pa)) NA_real_ else pa$analytic_power
  out
}
