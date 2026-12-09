# REM extraction for section F (A29) and P4 fundus, 2023-2025.
# Extracts are pre-filtered rows of SerieA/SerieP (see data-raw/README.md).
# Col01 is the total in A29 section F (TOTAL, licitado, HD) and in P4 section C
# (checked in the 2023, 2024 and 2025 column dictionaries).

rem_codes <- function() {
  data.frame(
    year = rep(2023:2025, each = 1),
    captured = c("29101695", "29101695", "29201016"),
    stringsAsFactors = FALSE
  )
}
reported_codes <- c("29101696", "29101697", "29101698", "29101699")
fundus_exam_codes <- c("29101693", "29101694", "29201014", "29201015")
p4_fundus_current <- "P4190950"

read_rem_extract <- function(path) {
  x <- read.table(path, sep = ";", header = FALSE, fill = TRUE, quote = "",
                  colClasses = "character", col.names = paste0("V", 1:60))[, 1:8]
  names(x) <- c("month", "service", "year", "facility", "code", "region", "commune", "col01")
  x$month <- as.integer(x$month)
  x$year <- as.integer(x$year)
  x$col01 <- suppressWarnings(as.numeric(x$col01))
  x$col01[is.na(x$col01)] <- 0
  x
}

#' Service-year table of E (retinographies captured), R (reports received),
#' X (fundus examinations by ophthalmologist) and P (persons with current fundus
#' exam, December cut-off).
section_f_by_service <- function(a29, expl, p4, year) {
  cap <- rem_codes()$captured[rem_codes()$year == year]
  agg <- function(d, codes, name) {
    d <- d[d$code %in% codes, ]
    out <- aggregate(d$col01, by = list(service = d$service), FUN = sum)
    names(out)[2] <- name
    out
  }
  p4_dec <- p4[p4$month == 12, ]
  tabs <- list(agg(a29, cap, "E"), agg(a29, reported_codes, "R"),
               agg(expl, fundus_exam_codes, "X"), agg(p4_dec, p4_fundus_current, "P"))
  out <- Reduce(function(a, b) merge(a, b, by = "service", all = TRUE), tabs)
  out[is.na(out)] <- 0
  out$year <- year
  out
}

#' National and service-summed bounds on P_R / P for two exam definitions:
#' A = retinography only; B = retinography + ophthalmologist fundus exam
#' (the latter counted as reported by construction).
bounds_by_definition <- function(svc) {
  defs <- list(A_retinography = list(E = svc$E, R = svc$R),
               B_retinography_plus_exam = list(E = svc$E + svc$X, R = svc$R + svc$X))
  do.call(rbind, lapply(names(defs), function(nm) {
    E <- defs[[nm]]$E; R <- defs[[nm]]$R; P <- svc$P
    nat <- person_reported_bounds(sum(E), sum(R), sum(P))
    ss <- aggregate_bounds(person_reported_bounds(E, R, P))
    data.frame(year = svc$year[1], definition = nm,
               report_fraction = sum(R) / sum(E), excess = sum(E) / sum(P) - 1,
               national_lower = nat$lower / sum(P), national_upper = nat$upper / sum(P),
               service_lower = ss[["lower"]] / sum(P), service_upper = ss[["upper"]] / sum(P),
               services_exams_below_persons = sum(E < P),
               services_reports_above_exams = sum(R > E))
  }))
}

#' Share of reports with suspected alteration, by service and source (HD / local).
suspicion_share <- function(a29, year) {
  r <- a29[a29$code %in% reported_codes, ]
  r$suspected <- r$code %in% c("29101697", "29101699")
  r$source <- ifelse(r$code %in% c("29101696", "29101697"), "HD", "local")
  out <- aggregate(col01 ~ service + source + suspected, r, sum)
  out$year <- year
  out
}
