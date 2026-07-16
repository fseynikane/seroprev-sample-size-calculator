testthat::test_that("precision rules are monotonic", {
  a <- sample_size_precision(.2,.05,deff=1,dropout=0)
  b <- sample_size_precision(.2,.025,deff=1,dropout=0)
  testthat::expect_gt(b$n_recruit,a$n_recruit)
  testthat::expect_gt(sample_size_precision(.2,.05,deff=2,dropout=0)$n_recruit,a$n_recruit)
  testthat::expect_gt(sample_size_precision(.2,.05,deff=1,dropout=.2)$n_recruit,a$n_recruit)
  testthat::expect_gt(sample_size_precision(.5,.05,deff=1,dropout=0)$n_srs,a$n_srs)
  z <- stats::qnorm(.975); testthat::expect_equal(a$n_srs,z^2*.2*.8/.05^2)
})
testthat::test_that("FPC is correct", {
  testthat::expect_equal(apply_fpc(100,1000),100/(1+99/1000))
  testthat::expect_lt(sample_size_precision(.2,.05,population=1000,fpc=TRUE)$n_after_fpc,
                      sample_size_precision(.2,.05,population=1000,fpc=FALSE)$n_after_fpc)
})
