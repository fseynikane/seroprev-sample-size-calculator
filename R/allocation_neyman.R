allocate_neyman <- function(data, total, optimal_cost = FALSE) {
  p <- if ("expected_prevalence" %in% names(data)) data$expected_prevalence else rep(.5, nrow(data))
  s <- if ("stratum_sd" %in% names(data)) data$stratum_sd else sqrt(p * (1 - p))
  w <- data$population * s
  if (optimal_cost) {
    if (!"cost_per_participant" %in% names(data) || any(data$cost_per_participant <= 0, na.rm = TRUE)) stop("Coûts positifs requis pour l’allocation optimale.", call. = FALSE)
    w <- w / sqrt(data$cost_per_participant)
  }
  data$allocation_final <- hamilton_allocate(total, w, data$population)
  data
}
