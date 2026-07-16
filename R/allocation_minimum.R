allocate_minimum <- function(data, total, minimum = 30) {
  k <- nrow(data)
  if (total < k * minimum) stop(sprintf("Allocation impossible : %s < %s strates × minimum %s.", total, k, minimum), call. = FALSE)
  if (any(data$population < minimum)) stop("Le minimum dépasse la population d’au moins une strate.", call. = FALSE)
  base <- rep(as.integer(minimum), k)
  extra <- hamilton_allocate(total - sum(base), data$population, data$population - base)
  data$allocation_final <- base + extra
  data
}
