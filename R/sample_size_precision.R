sample_size_precision <- function(prevalence = .20, margin = .025, confidence = .95,
                                  deff = 2, dropout = .20, population = Inf, fpc = FALSE) {
  if (prevalence <= 0 || prevalence >= 1) stop("La prévalence doit être comprise entre 0 et 1.", call. = FALSE)
  if (margin <= 0 || margin >= 1 || confidence <= 0 || confidence >= 1) stop("Marge ou confiance invalide.", call. = FALSE)
  if (deff < 1 || dropout < 0 || dropout >= 1) stop("DEFF ou taux de perte invalide.", call. = FALSE)
  z <- stats::qnorm(1 - (1 - confidence) / 2)
  n_srs <- z^2 * prevalence * (1 - prevalence) / margin^2
  n_fpc <- if (fpc && is.finite(population)) apply_fpc(n_srs, population, TRUE) else n_srs
  n_deff <- n_fpc * deff
  n_recruit <- ceiling(n_deff / (1 - dropout))
  data.frame(z = z, n_srs = n_srs, n_after_fpc = n_fpc, n_after_deff = n_deff,
             n_recruit = n_recruit, n_evaluable = floor(n_recruit * (1 - dropout)),
             n_effective = floor(n_recruit * (1 - dropout)) / deff)
}
