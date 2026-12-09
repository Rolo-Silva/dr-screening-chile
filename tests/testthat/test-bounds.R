source(file.path("..", "..", "R", "bounds.R"))

test_that("bounds collapse when exams equal persons", {
  b <- person_reported_bounds(100, 60, 100)
  expect_equal(unlist(b), c(lower = 60, point = 60, upper = 60))
})

test_that("bounds bracket the point estimate", {
  b <- person_reported_bounds(c(140, 50, 10), c(79, 0, 10), c(100, 40, 8))
  expect_true(all(b$lower <= b$point & b$point <= b$upper))
})

test_that("facility aggregation is no wider than pooled bounds", {
  E <- c(140, 50); R <- c(100, 0); P <- c(100, 40)
  agg <- aggregate_bounds(person_reported_bounds(E, R, P))
  pooled <- person_reported_bounds(sum(E), sum(R), sum(P))
  expect_gte(agg[["lower"]], pooled$lower)
  expect_lte(agg[["upper"]], pooled$upper)
})

test_that("national fraction matches hand calculation", {
  n <- national_person_fraction(0.563, 0.40)
  expect_equal(n$lower, 0.563 * 1.4 - 0.4)
  expect_equal(n$upper, 0.563 * 1.4)
})

test_that("registration-gap scenario imputes network fraction", {
  out <- impute_zero_report(c(100, 50), c(60, 0), "registration_gap")
  expect_equal(out, c(60, 30))
})

test_that("conclusive coverage scales by gradable share", {
  expect_equal(conclusive_coverage(0.5, c(0, 0.08)), c(0.5, 0.46))
})
