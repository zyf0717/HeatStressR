####################################################################
#
# Package HeatStressR
#
# Test for heat stress indices computation
#
###################################################################
library("HeatStressR")

test_that("wbgt.Liljegren preserves date-noon results for synthetic observations", {
  result <- suppressWarnings(wbgt.Liljegren(
    tas = c(20, 30, 36), dewp = c(10, 20, 24), wind = c(0.2, 1, 3),
    radiation = c(250, 650, 850),
    dates = as.Date(c("2024-03-20", "2024-06-21", "2024-09-22")),
    lon = 0, lat = 40, solar_time = "date_noon"
  ))

  # Reference results generated with HeatStressR at commit 71a0983.
  expect_equal(result$data, c(19.558403, 29.260841, 33.378346), tolerance = 1e-4)
  expect_equal(result$Tnwb, c(17.158323, 25.060823, 28.431539), tolerance = 1e-4)
  expect_equal(result$Tg, c(27.737882, 43.591323, 49.381342), tolerance = 1e-4)
})
