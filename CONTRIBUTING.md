# Contributing to HeatStressR

## Issues and pull requests

- Check existing issues and pull requests before opening a new one. For a bug,
  include a minimal R example, the expected and actual results, and
  `sessionInfo()`. For a numerical discrepancy, include the method, input units,
  and any relevant wind height, timestamp, or averaging assumptions.
- Branch from `main` and target `main` in your pull request. Keep the change
  focused. Explain the behavior change, link related issues, and list the checks
  you ran. Flag changes to public interfaces or numerical results in the PR
  and in `NEWS`.
- Use Conventional Commits such as `fix: preserve missing input rows` or
  `docs: clarify the wind height requirement`.

## Code, documentation, and tests

- Support the minimum R version in `DESCRIPTION`. Reuse existing validation
  and diagnostics, and preserve public and legacy behavior where the change
  does not require altering it.
- For public API changes, edit the roxygen comments in `R/` and regenerate
  `man/` and `NAMESPACE` as applicable. For scientific changes, cite the method
  or reference implementation and explain any change in units, assumptions,
  applicability limits, or tolerances.
- Add focused regression tests when behavior changes. Prefer deterministic,
  synthetic inputs and record the provenance of reference values. Cover missing
  values, boundaries, or row alignment when they matter. [Fixture provenance](tests/testthat/fixtures/PROVENANCE.md)
- Use the isolated-library test setup to reproduce the pinned `heatindex`
  baseline and ensure PSOCK workers load the checkout under test. Check the PR
  results across the supported R versions and platforms. For performance changes,
  include a reproducible before-and-after benchmark. [Local test setup](README.md#migration-and-reproducibility) · [CI workflow](.github/workflows/R-CMD-check.yaml) · [Benchmarks](benchmarks/README.md)

## Publishing to CRAN

1. Review the current CRAN version and check results. Set `DESCRIPTION` and
   `NEWS` for the intended release. The submission version must exceed the
   published version, and CRAN prefers a version bump for each resubmission.
   Check any reverse dependencies affected by the update. [Current release](https://CRAN.R-project.org/package=HeatStressR) · [Check results](https://cran.r-project.org/web/checks/check_results_HeatStressR.html) · [CRAN policy](https://cran.r-project.org/web/packages/policies.html)
2. Build from the intended release revision with the current R release or
   R-patched. Run `R CMD check --as-cran` on the exact tarball you will upload,
   preferably with current R-devel. If R-devel is unavailable, explain which R
   version you used in the submission. The example below uses the `R` on your
   `PATH`. Run it from the repository root in a POSIX shell. The fresh build
   directory keeps same-version tarballs and logs distinct. [CRAN submission checklist](https://cran.r-project.org/web/packages/submission_checklist.html)

   ```sh
   (
     set -e
     source_dir=$PWD
     version=$(Rscript --vanilla -e 'cat(read.dcf("DESCRIPTION", fields = "Version"))')
     build_dir=$(mktemp -d)
     cd "$build_dir"
     printf 'Build directory %s\n' "$build_dir"
     R CMD build "$source_dir"
     tarball="HeatStressR_${version}.tar.gz"
     tar -tzf "$tarball"
     _R_CHECK_CRAN_INCOMING_CHECK_FILE_URIS_=true R CMD check --as-cran "$tarball"
   )
   ```

3. Inspect the archive and `00check.log`. The command explicitly enables
   incoming file-URI checks. README links to local files must resolve within
   the archive. This repo excludes `LICENSE.md` through `.Rbuildignore`, and
   the README names the packaged `LICENSE` and `inst/COPYRIGHTS` files. Confirm
   the MIT metadata and third-party notices are present, and verify redistribution
   rights for any bundled code, data, or fixtures. [R licensing guidance](https://cran.r-project.org/doc/manuals/r-release/R-exts.html#Licensing) · [CRAN URL checks](https://cran.r-project.org/web/packages/URL_checks.html)
4. Resolve errors, warnings, and significant notes. Keep tests and examples
   quick, self-contained, and within CRAN's two-core limit. Use win-builder for
   Windows checks when needed. Explain any justified remaining notes in the
   submission comment. [Win-builder](https://win-builder.r-project.org/) · [CRAN policy](https://cran.r-project.org/web/packages/policies.html)
5. Upload the checked tarball through the CRAN submission form and complete
   the email confirmation. Highlight any license change in the submission.
   For a resubmission, explain how you addressed the feedback in the optional
   comment field. Wait for CRAN's reply before uploading again while a submission
   is pending. [Submission form](https://cran.r-project.org/submit.html) · [CRAN resubmission policy](https://cran.r-project.org/web/packages/policies.html#Re_002dsubmission)
