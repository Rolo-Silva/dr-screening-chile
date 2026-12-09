# Report-adjusted DR screening coverage: point estimate and partial-identification bounds.
#
# Notation (one unit = facility or area, one year):
#   E = diabetes retinographies taken (REM A29 section F, exams)
#   R = diabetes retinographies with a report (REM A29 section F, exams)
#   P = persons with a current fundus exam (REM P4, persons)
#   D = population with diabetes (denominator)
# Estimand: P_R / D, where P_R = persons whose exam was reported. P_R is not observed.

#' Per-exam report fraction r = R / E.
report_fraction <- function(exams_taken, exams_reported) {
  stopifnot(all(exams_reported <= exams_taken, na.rm = TRUE))
  ifelse(exams_taken > 0, exams_reported / exams_taken, NA_real_)
}

#' Bounds on persons with >= 1 reported exam (P_R).
#'
#' Assumes every exam in E belongs to a person in P and every person in P has
#' >= 1 exam in E (same population, same period). Then E - P exams are surplus
#' (repeats or counting-unit artifacts) and:
#'   lower = max(0, R - (E - P))   all surplus exams are among reported ones
#'   upper = min(R, P)             each reported exam is a different person
#'   point = P * R / E             reporting independent of surplus status
person_reported_bounds <- function(exams_taken, exams_reported, persons) {
  stopifnot(
    length(exams_taken) == length(exams_reported),
    length(exams_taken) == length(persons)
  )
  if (any(exams_reported > exams_taken, na.rm = TRUE)) {
    warning("Reports exceed exams in some units (lag or cross-unit reporting): capped at exams.")
    exams_reported <- pmin(exams_reported, exams_taken)
  }
  surplus <- exams_taken - persons
  if (any(surplus < 0, na.rm = TRUE)) {
    warning("Persons exceed exams in some units: alignment assumption fails there.")
  }
  data.frame(
    lower = pmax(0, exams_reported - pmax(surplus, 0)),
    point = ifelse(exams_taken > 0, persons * exams_reported / exams_taken, 0),
    upper = pmin(exams_reported, persons)
  )
}

#' Aggregate unit-level bounds (sum of unit bounds; never wider than national bounds).
aggregate_bounds <- function(bounds) {
  colSums(bounds[, c("lower", "point", "upper")], na.rm = TRUE)
}

#' Sensitivity for facilities with exams taken but zero reports.
#' "as_recorded": zero means unreported. "registration_gap": impute the
#' network-level report fraction, treating zero as a recording failure.
impute_zero_report <- function(exams_taken, exams_reported,
                               scenario = c("as_recorded", "registration_gap")) {
  scenario <- match.arg(scenario)
  if (scenario == "as_recorded") return(exams_reported)
  zero <- exams_taken > 0 & exams_reported == 0
  r_rest <- sum(exams_reported[!zero]) / sum(exams_taken[!zero])
  out <- exams_reported
  out[zero] <- exams_taken[zero] * r_rest
  out
}

#' National bounds on the person-level report fraction P_R / P from r and the
#' exam/person excess k = E / P - 1 (no absolute counts needed).
national_person_fraction <- function(r, k) {
  data.frame(
    r = r, k = k,
    lower = pmax(0, r * (1 + k) - k),
    point = r,
    upper = pmin(1, r * (1 + k))
  )
}

#' Conclusive (gradable) coverage from report-adjusted coverage and an
#' external ungradable share u (vector for sensitivity analysis).
conclusive_coverage <- function(reported_coverage, ungradable_share) {
  stopifnot(all(ungradable_share >= 0 & ungradable_share <= 1))
  reported_coverage * (1 - ungradable_share)
}
