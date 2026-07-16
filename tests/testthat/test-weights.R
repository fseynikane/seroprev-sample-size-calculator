testthat::test_that("weights reproduce population totals", {
  x <- allocate_proportional(example_population,1500); w <- calculate_weights(x)
  testthat::expect_equal(sum(w$base_weight*w$allocation_final),sum(w$population),tolerance=1e-8)
  testthat::expect_equal(w$sampling_fraction,w$allocation_final/w$population)
})
