testthat::test_that("invalid population data are rejected", {
  testthat::expect_error(validate_population_data(data.frame(commune="A")),"manquantes")
  x <- data.frame(commune="A",age_group="1-9",population=-1); testthat::expect_error(validate_population_data(x),"négatives")
  y <- rbind(transform(x,population=1),transform(x,population=2)); testthat::expect_error(validate_population_data(y),"Doublons")
  testthat::expect_equal(validate_population_data(y,TRUE)$population,3)
})
