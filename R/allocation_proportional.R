hamilton_allocate <- function(total, weights, capacities = rep(Inf, length(weights))) {
  if (total < 0 || total != floor(total) || any(weights < 0) || sum(weights) <= 0) stop("Total ou poids d’allocation invalides.", call. = FALSE)
  if (sum(capacities) < total) stop("La taille totale dépasse la population disponible.", call. = FALSE)
  alloc <- integer(length(weights)); remaining <- total; active <- capacities > 0
  while (remaining > 0) {
    w <- weights; w[!active] <- 0
    quotas <- remaining * w / sum(w)
    add <- pmin(floor(quotas), capacities - alloc)
    alloc <- alloc + add; remaining <- total - sum(alloc)
    if (!remaining) break
    remainders <- quotas - floor(quotas); remainders[!active | alloc >= capacities] <- -Inf
    ord <- order(remainders, decreasing = TRUE)
    for (i in ord) { if (remaining == 0 || !is.finite(remainders[i])) break; alloc[i] <- alloc[i] + 1L; remaining <- remaining - 1L }
    active <- alloc < capacities
    if (!any(active) && remaining) stop("Allocation impossible avec les capacités fournies.", call. = FALSE)
  }
  alloc
}

allocate_proportional <- function(data, total) {
  data$allocation_raw <- total * data$population / sum(data$population)
  data$allocation_final <- hamilton_allocate(total, data$population, data$population)
  data
}

allocate_hierarchical <- function(data, total) {
  communes <- stats::aggregate(population ~ commune, data, sum)
  communes$commune_n <- hamilton_allocate(total, communes$population, communes$population)
  pieces <- lapply(seq_len(nrow(communes)), function(i) {
    d <- data[data$commune == communes$commune[i], , drop = FALSE]
    d$allocation_final <- hamilton_allocate(communes$commune_n[i], d$population, d$population); d
  })
  do.call(rbind, pieces)
}
