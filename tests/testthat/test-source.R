source(file.path("..", "..", "R", "rem.R"))
source(file.path("..", "..", "R", "source.R"))

test_that("extract_codes keeps matching rows and strips CR", {
  src <- tempfile(); out <- tempfile()
  writeBin(charToRaw("Mes;IdServicio;Ano;IdEstablecimiento;CodigoPrestacion\r\n1;5;2025;1;29201016;1\r\n1;5;2025;1;99999999;1\r\n"), src)
  extract_codes(src, "29201016", out)
  expect_equal(readLines(out), "1;5;2025;1;29201016;1")
})

test_that("check_md5 fails on mismatch", {
  f <- tempfile(); writeLines("x", f)
  expect_error(check_md5(f, "0"), "MD5 mismatch")
  expect_true(check_md5(f, unname(tools::md5sum(f))))
})
