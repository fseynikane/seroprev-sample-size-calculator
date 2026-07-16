apply_fpc <- function(n_srs, population, enabled = TRUE) {
  stopifnot(n_srs > 0, population > 0)
  if (!enabled) return(n_srs)
  n_srs / (1 + (n_srs - 1) / population)
}
