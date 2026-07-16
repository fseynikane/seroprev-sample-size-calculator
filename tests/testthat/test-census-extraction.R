testthat::test_that("transcription validation flags differences", {
  x <- data.frame(id=1:2,extracted_value=c(10,20)); y <- data.frame(id=1:2,official_value=c(10,21))
  z <- validate_transcription(x,y); testthat::expect_equal(z$validation_status,c("MATCH","MISMATCH"))
})
