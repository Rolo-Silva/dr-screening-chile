# dr-screening-chile

Report-adjusted coverage of diabetic retinopathy screening in Chile (REM A29/P4).
Definition: `docs/estimand.md`. Pipeline: `{targets}` (`_targets.R`), seed 20261209.

    Rscript -e 'targets::tar_make()'
    Rscript -e 'testthat::test_dir("tests/testthat")'
