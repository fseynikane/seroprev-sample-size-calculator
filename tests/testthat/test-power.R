testthat::test_that("power requires hypotheses and rises with n", {
  testthat::expect_null(power_assessment(1000,.2,2,NULL,NULL))
  testthat::expect_gt(analytic_one_sample_power(1000,.1,.15),analytic_one_sample_power(100,.1,.15))
  p <- power_assessment(3000,0,1,.1,.15,simulations=3000,seed=42)
  testthat::expect_lt(abs(p$analytic_power-p$simulated_power),.05)
})
testthat::test_that("power sizing respects target", {
  x <- sample_size_power(.1,.15,.8,deff=2,dropout=.2)
  testthat::expect_gte(analytic_one_sample_power(x$n_effective,.1,.15),.8)
})
