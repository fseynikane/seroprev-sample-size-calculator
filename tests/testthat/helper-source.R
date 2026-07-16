root <- normalizePath(file.path(testthat::test_path(), "..", ".."), mustWork = TRUE)
invisible(lapply(list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE), source))

example_population <- data.frame(
  commune = rep(paste("Commune", 1:6), each = 7),
  age_group = rep(c("1-9","10-19","20-39","40-59","60-69","70-79","80+"), 6),
  population = rep(c(120000,110000,180000,90000,25000,12000,5000), 6) * rep(c(.8,.9,1,1.1,1.2,1.3), each=7)
)
