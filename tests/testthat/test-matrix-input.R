testthat::test_that("matrix input supports age rows and sites in columns", {
  x <- data.frame(age_group=c("1-9","10-19"), `Commune I`=c(10,20), `Commune II`=c(11,21), check.names=FALSE)
  y <- validate_population_data(x)
  testthat::expect_equal(nrow(y), 4)
  testthat::expect_equal(sum(y$population), 62)
  testthat::expect_setequal(y$commune, c("Commune I", "Commune II"))
})

testthat::test_that("matrix input supports sites in rows and ages in columns", {
  x <- data.frame(site=c("A","B"), `1-9`=c(10,11), `10-19`=c(20,21), check.names=FALSE)
  y <- validate_population_data(x)
  testthat::expect_equal(sum(y$population), 62)
  testthat::expect_setequal(y$commune, c("A", "B"))
})
