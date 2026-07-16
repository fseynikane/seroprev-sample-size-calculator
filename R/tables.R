summarise_allocation <- function(data, group, dropout = .2) {
  x <- stats::aggregate(cbind(population, allocation_final) ~ ., data[c(group,"population","allocation_final")], sum)
  x$proportion <- x$population/sum(x$population); x$allocation_raw <- sum(x$allocation_final)*x$proportion
  x$expected_evaluable <- floor(x$allocation_final*(1-dropout)); x$sampling_fraction <- x$allocation_final/x$population
  x$weight <- ifelse(x$allocation_final>0,x$population/x$allocation_final,NA_real_); x
}

diagnose_strata <- function(data, prevalence = .2, minimum = 30) {
  data$stratum <- paste(data$commune, data$age_group, sep=" × ")
  data$expected_positive <- data$allocation_final*prevalence; data$minimum <- minimum
  data$analysis_possible <- data$allocation_final>=minimum & data$expected_positive>=5
  data$comment <- ifelse(data$allocation_final<minimum,"Effectif sous le minimum",ifelse(data$expected_positive<5,"Trop peu de positifs attendus","Analyse descriptive possible"))
  data[c("stratum","allocation_final","expected_positive","minimum","analysis_possible","comment")]
}
