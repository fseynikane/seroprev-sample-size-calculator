testthat::test_that("allocations are exact and bounded", {
  for (n in c(42,1500,4000)) {
    x <- allocate_proportional(example_population,n)
    testthat::expect_equal(sum(x$allocation_final),n)
    testthat::expect_true(all(x$allocation_final>=0 & x$allocation_final<=x$population))
  }
})
testthat::test_that("minimum allocation works or fails clearly", {
  x <- allocate_minimum(example_population,1500,30)
  testthat::expect_equal(sum(x$allocation_final),1500)
  testthat::expect_true(all(x$allocation_final>=30))
  testthat::expect_error(allocate_minimum(example_population,100,30),"impossible")
})
testthat::test_that("direct and hierarchical totals are exact", {
  testthat::expect_equal(sum(allocate_hierarchical(example_population,1500)$allocation_final),1500)
  x <- example_population; x$expected_prevalence <- seq(.05,.45,length.out=nrow(x))
  testthat::expect_equal(sum(allocate_neyman(x,1500)$allocation_final),1500)
})
