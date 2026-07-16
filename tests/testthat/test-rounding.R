testthat::test_that("Hamilton handles ties and capacities", {
  testthat::expect_equal(sum(hamilton_allocate(7,c(1,1,1))),7)
  testthat::expect_true(all(hamilton_allocate(5,c(100,1),c(2,10))<=c(2,10)))
})
