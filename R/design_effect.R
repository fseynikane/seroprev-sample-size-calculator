calculate_deff <- function(icc = NULL, mean_cluster_size = NULL, cluster_cv = 0) {
  if (is.null(icc) || is.null(mean_cluster_size)) stop("ICC et taille moyenne de grappe requis.", call. = FALSE)
  if (icc < 0 || icc > 1 || mean_cluster_size < 1 || cluster_cv < 0) stop("Paramètres ICC/grappes invalides.", call. = FALSE)
  1 + (((1 + cluster_cv^2) * mean_cluster_size) - 1) * icc
}
