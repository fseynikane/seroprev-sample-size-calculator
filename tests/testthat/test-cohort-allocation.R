testthat::test_that("cohort totals and proportions are exact", {
  x <- allocate_cohorts(example_population,1500,c(.6,.4))
  testthat::expect_equal(sum(x$allocation),1500)
  testthat::expect_equal(as.numeric(tapply(x$allocation,x$cohort,sum)),c(900,600))
  testthat::expect_error(allocate_cohorts(example_population,1500,c(.7,.4)),"100")
})
