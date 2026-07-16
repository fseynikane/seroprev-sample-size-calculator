analytic_one_sample_power <- function(n_effective, p0, p1, alpha = .05, alternative = c("two.sided", "one.sided")) {
  alternative <- match.arg(alternative)
  if (any(c(p0, p1) <= 0) || any(c(p0, p1) >= 1) || p0 == p1) stop("p0 et p1 doivent être distincts et compris entre 0 et 1.", call. = FALSE)
  zcrit <- stats::qnorm(1 - alpha / ifelse(alternative == "two.sided", 2, 1))
  delta <- abs(p1 - p0) * sqrt(n_effective) / sqrt(p1 * (1 - p1))
  null_scale <- sqrt(p0 * (1 - p0) / (p1 * (1 - p1)))
  if (alternative == "two.sided") stats::pnorm(-zcrit * null_scale - delta) + 1 - stats::pnorm(zcrit * null_scale - delta)
  else 1 - stats::pnorm(zcrit * null_scale - delta)
}

power_assessment <- function(n_recruited, dropout, deff, p0 = NULL, p1 = NULL,
                             alpha = .05, alternative = "two.sided", simulations = 0, seed = 2026) {
  if (is.null(p0) || is.null(p1) || is.na(p0) || is.na(p1)) return(NULL)
  n_eval <- floor(n_recruited * (1 - dropout)); n_eff <- max(1, floor(n_eval / deff))
  analytic <- analytic_one_sample_power(n_eff, p0, p1, alpha, alternative)
  sim <- NA_real_
  if (simulations > 0) {
    set.seed(seed); x <- stats::rbinom(simulations, n_eff, p1)
    pv <- vapply(x, function(k) stats::binom.test(k, n_eff, p = p0, alternative = alternative)$p.value, numeric(1))
    sim <- mean(pv < alpha)
  }
  warning_flag <- n_eff * min(p0, 1-p0, p1, 1-p1) < 5
  data.frame(n_evaluable = n_eval, n_effective = n_eff, analytic_power = analytic,
             simulated_power = sim, approximation_warning = warning_flag)
}

sample_size_power <- function(p0, p1, target_power = .80, alpha = .05, alternative = "two.sided",
                              deff = 1, dropout = 0, max_n = 1e7) {
  if (target_power < .80) warning("Une puissance cible inférieure à 80 % est méthodologiquement déconseillée.", call. = FALSE)
  f <- function(n) analytic_one_sample_power(n, p0, p1, alpha, alternative) - target_power
  upper <- 20
  while (f(upper) < 0 && upper < max_n) upper <- upper * 2
  n_eff <- ceiling(stats::uniroot(f, c(2, upper))$root)
  n_eval <- ceiling(n_eff * deff)
  data.frame(n_effective = n_eff, n_evaluable = n_eval, n_recruit = ceiling(n_eval / (1 - dropout)))
}
