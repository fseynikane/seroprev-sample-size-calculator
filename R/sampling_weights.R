calculate_weights <- function(data, sample_col = "allocation_final", observed_col = NULL, normalize = c("none", "population", "sample")) {
  normalize <- match.arg(normalize); n <- data[[sample_col]]
  data$sampling_fraction <- ifelse(data$population > 0, n / data$population, NA_real_)
  data$base_weight <- ifelse(n > 0, data$population / n, NA_real_)
  data$weight_status <- "Théorique - à finaliser avec les effectifs observés"
  data$adjusted_weight <- data$base_weight
  if (!is.null(observed_col) && observed_col %in% names(data)) {
    obs <- data[[observed_col]]
    data$nonresponse_adjustment <- ifelse(obs > 0, n / obs, NA_real_)
    data$adjusted_weight <- data$base_weight * data$nonresponse_adjustment
    data$weight_status <- "Ajusté pour non-réponse observée"
  }
  if (normalize == "population") data$normalized_weight <- data$adjusted_weight * sum(data$population) / sum(data$adjusted_weight * n, na.rm = TRUE)
  if (normalize == "sample") data$normalized_weight <- data$adjusted_weight * sum(n) / sum(data$adjusted_weight * n, na.rm = TRUE)
  data
}
