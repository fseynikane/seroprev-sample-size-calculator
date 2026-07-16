testthat::test_that("scenarios are reproducible and precision is not power", {
  a <- scenario_analysis(1500,.2,2); b <- scenario_analysis(1500,.2,2)
  testthat::expect_identical(a,b); testthat::expect_true(all(is.na(a$power)))
})
