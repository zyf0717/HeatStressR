#' Latent heat of evaporation of water
#'
#' Linear approximation over 283.15 to 313.15 K (10 to 40 degrees Celsius).
#'
#' @param Tk Wick temperature in kelvin.
#' @return Specific latent heat of evaporation in J/kg.
#'
#' @author Ana Casanueva (original R implementation, 2017).
#'   Yifei Zheng (latent-heat slope correction, 2026).
#' @details The approximation retains the Liljegren fit's 313.15 K anchor
#'   and corrects its slope to -2370 J/(kg K). The original fit cites
#'   Van Wylen and Sonntag, Table A.1.1. See also
#'   [NISTIR 5078, Table 1](https://www.nist.gov/system/files/documents/srd/NISTIR5078-Tab1.pdf).
h_evap <- function(Tk) {
  2407300 + 2370 * (313.15 - Tk)
}
