allocate_cohorts <- function(data, total, proportions = c(.6, .4), labels = paste("Cohorte", seq_along(proportions)), dropout = rep(.2, length(proportions))) {
  if (any(proportions < 0) || abs(sum(proportions) - 1) > 1e-8) stop("Les proportions de cohortes doivent totaliser 100 %.", call. = FALSE)
  if (length(dropout) == 1) dropout <- rep(dropout, length(proportions))
  if (length(dropout) != length(proportions) || any(dropout < 0 | dropout >= 1)) stop("Taux de perte de cohorte invalides.", call. = FALSE)
  cohort_totals <- hamilton_allocate(total, proportions)
  out <- lapply(seq_along(proportions), function(i) {
    d <- allocate_proportional(data, cohort_totals[i]); d$cohort <- labels[i]
    d$allocation <- d$allocation_final; d$expected_evaluable <- floor(d$allocation * (1 - dropout[i])); d$dropout <- dropout[i]
    d
  })
  do.call(rbind, out)
}
