####################################################################
#
# Package HeatStressR
#
# Test for heat stress indices computation
#
###################################################################
library("HeatStressR")

legacy_wbgt_bernard <- function(tas, dewp, tolerance = 1e-4,
                                noNAs = TRUE, swap = FALSE) {
  c1 <- 6.106
  c2 <- 17.27
  c3 <- 237.3
  c4 <- 1556
  c5 <- 1.484
  c6 <- 1010
  Tpwb <- rep(NA_real_, length(tas))
  residual <- function(Tpwb, tasi, edi) {
    abs(c4 * edi - c5 * edi * Tpwb - c4 * c1 * exp((c2 * Tpwb) / (c3 + Tpwb)) +
      c5 * c1 * exp((c2 * Tpwb) / (c3 + Tpwb)) * Tpwb + c6 * (tasi - Tpwb))
  }

  trivial <- abs(tas - dewp) < tolerance
  Tpwb[which(trivial)] <- tas[which(trivial)]
  xmask <- !is.na(tas + dewp) & !trivial
  if (noNAs && swap) {
    tas_tmp <- pmax(tas, dewp)
    dewp <- pmin(tas, dewp)
    tas <- tas_tmp
  } else if (noNAs && !swap) {
    noway <- (dewp - tas) > tolerance
    xmask <- xmask & !noway
    Tpwb[which(noway)] <- tas[which(noway)]
  } else if (!noNAs) {
    xmask <- xmask & tas >= dewp
  }

  ed <- c1 * exp((c2 * dewp) / (c3 + dewp))
  for (i in which(xmask)) {
    Tpwb[i] <- stats::optimize(
      residual, range(tas[i] + 1, dewp[i] - 1), tasi = tas[i], edi = ed[i],
      tol = tolerance
    )$minimum
  }
  list(Tpwb = Tpwb, data = 0.67 * Tpwb + 0.33 * tas)
}

test_that("wbgt.Bernard preserves missing input row positions", {
  result <- wbgt_bernard(
    tas = c(25, NA_real_, 30),
    dewp = c(20, 15, NA_real_), diagnostics = TRUE
  )

  expect_identical(is.na(result$components$tpwb), c(FALSE, TRUE, TRUE))
  expect_identical(is.na(result$values), c(FALSE, TRUE, TRUE))
})

test_that("wbgt.Bernard matches the legacy optimizer on a synthetic grid", {
  grid <- expand.grid(tas = seq(-50, 80, by = 10), depression = c(1, 5, 20))
  dewp <- grid$tas - grid$depression

  legacy <- legacy_wbgt_bernard(grid$tas, dewp)
  vectorized <- wbgt_bernard(grid$tas, dewp, diagnostics = TRUE)
  expect_equal(vectorized$values, legacy$data, tolerance = 1e-4)
  expect_lte(max(abs(legacy$Tpwb - vectorized$components$tpwb)), 1e-4)
})
