testthat::test_that("integrated census database builds selected age strata", {
  x <- build_census_population(c("District de Bamako"), c("1-9", "10-19"), "region")
  testthat::expect_equal(sum(x$population), 2277440)
  testthat::expect_true(all(x$value_type %in% c("official total + official age distribution", "official total + estimated age distribution")))
})

testthat::test_that("commune selection is explicit about estimated denominators", {
  x <- build_census_population(c("Commune I", "Commune II"), c("1-9"), "commune")
  testthat::expect_true(!is.null(attr(x, "warning")))
  testthat::expect_true(all(x$value_type == "estimated planning denominator"))
})
