library(testthat)

skip_if_not(fs::dir_exists("data/raw"))

test_that("EKD download placeholder exists", {
  expect_true(file.exists("data/raw/ekd_jahreszahlen.xlsx"))
})
