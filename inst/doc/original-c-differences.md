# Differences from the original Liljegren C implementation

Return to the [package README](https://github.com/zyf0717/HeatStressR#readme).

HeatStressR implements the Liljegren heat-balance model; it is not a
bitwise-compatible port of the
[original C source](https://raw.githubusercontent.com/mdljts/wbgt/master/src/wbgt.c.original).
The differences below describe current HeatStressR behavior and do not claim
it improves on or supersedes the original implementation.

HeatStressR supports instantaneous inputs only. It does not use an
averaging-period argument to shift solar time. For interval data, the caller
must choose a representative instant and align all inputs before calculation.

| Area | HeatStressR | Original C program | Consequence |
| --- | --- | --- | --- |
| Wind-height adjustment | Accepts scalar or row-aligned pressure; supplied wind is assumed to be at the reference height. `wind_at_height()` and `wind_2m_liljegren()` provide explicit external preprocessing. | Can transform wind from another height using stability, temperature gradient, and urban/rural inputs (SRDT). | Adjust non-reference-height wind externally before calling the wrapper. `wind_2m_liljegren()` mirrors the SRDT class table and the 0.13 m/s estimated-speed floor; `wind_at_height()` applies no floor. The original C leaves the estimated-speed output unwritten when the supplied height equals 2 m; HeatStressR returns the supplied wind unchanged in that case instead of reproducing the defect. |
| Solar geometry and time | Uses the supplied instant, timezone-aware timestamps, latitude, longitude, and equation of time. | Uses local standard time, GMT offset, input averaging period, and its own solar-position routine. | Convert local observations to UTC or provide timezone-aware timestamps; align interval data externally before calculation. |
| Irradiance partitioning | Retains supplied daytime radiation and accepts a scalar or row-aligned `direct_fraction` (default `0.8`). | Caps irradiance against top-of-atmosphere solar flux and derives direct fraction from normalized irradiance. | Cloudy, miscalibrated, and near-horizon forcing can produce different `Tg` and `Tnwb`; supply an externally derived fraction when available. |
| Latent heat of evaporation | Decreases by 2.37 kJ/kg per kelvin and is evaluated at the wick temperature. | Increases by 2.37 kJ/kg per kelvin and is evaluated at the mean of air and wick temperatures. | The slope correction changes `Tnwb` and WBGT. HeatStressR 3.1.1 used the positive slope. |
| Root solving and failures | Uses adaptive bracketing, residual validation, `NA` failures, preserved valid components, and optional diagnostics/batch fallback. | Uses damped fixed-point iteration (50-iteration limit, `0.02 K` convergence test) and reports `-9999` when a component fails. | Numerical behavior, failure boundaries, and error outputs deliberately differ. |
| Output surface | Returns numeric WBGT by default; diagnostics expose `tg` and `tnwb` components. | Also returns psychrometric wet-bulb temperature and estimated wind speed. | The wrapper does not expose the full original-program output set. |

The corrected 10–40 °C latent-heat fit gives 2478.4 and 2407.3 kJ/kg at its
endpoints. The corresponding saturation enthalpies of vaporization are 2477.2
and 2406.0 kJ/kg.
[NISTIR 5078, Table 1](https://www.nist.gov/system/files/documents/srd/NISTIR5078-Tab1.pdf) ·
[Issue #19](https://github.com/zyf0717/HeatStressR/issues/19)

For cross-implementation validation, match pressure, wind height, time
convention, and radiation treatment. Agreement on one weather series does not
establish interchangeability.

`wind_2m_liljegren()` is verified against the retained C source at SRDT class
boundaries with a relative tolerance of 1e-6, reflecting C float rounding;
results are not bitwise identical. The original program normalizes supplied
irradiance against top-of-atmosphere solar flux internally when classifying
daytime radiation; the R estimator uses the supplied value directly, so
comparison fixtures must stay below the normalization cap or normalize
identically.
