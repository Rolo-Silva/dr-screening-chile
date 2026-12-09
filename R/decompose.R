# Descriptive decomposition of section F retinographies without a classification result.

#' Read an A29 extract keeping Col01-Col03 (TOTAL, contracted, HD; see dictionaries).
read_a29_cols <- function(path) {
  x <- read.table(path, sep = ";", header = FALSE, fill = TRUE, quote = "",
                  colClasses = "character", col.names = paste0("V", 1:60))[, 1:10]
  names(x) <- c("month", "service", "year", "facility", "code", "region", "commune",
                "col01", "col02", "col03")
  for (v in c("col01", "col02", "col03")) {
    x[[v]] <- suppressWarnings(as.numeric(x[[v]])); x[[v]][is.na(x[[v]])] <- 0
  }
  x
}

#' Facility-year totals: E (captured), R_hd (uploaded to HD and classified),
#' R_local (local platform), and pattern classification.
facility_patterns <- function(a29, year) {
  cap <- rem_codes()$captured[rem_codes()$year == year]
  a29$item <- ifelse(a29$code == cap, "E",
              ifelse(a29$code %in% c("29101696", "29101697"), "R_hd",
              ifelse(a29$code %in% c("29101698", "29101699"), "R_local", NA)))
  a29 <- a29[!is.na(a29$item), ]
  f <- aggregate(col01 ~ service + facility + item, a29, sum)
  w <- reshape(f, idvar = c("service", "facility"), timevar = "item", direction = "wide")
  names(w) <- sub("col01\\.", "", names(w))
  for (v in c("E", "R_hd", "R_local")) if (!v %in% names(w)) w[[v]] <- 0
  w[is.na(w)] <- 0
  w$R <- w$R_hd + w$R_local
  w$pattern <- ifelse(w$E > 0 & w$R == 0, "zero_results",
               ifelse(w$R > w$E, "results_exceed_captures",
               ifelse(w$E == 0, "no_captures", "partial_or_complete")))
  w$year <- year
  w
}

#' Summarise patterns: facilities, captures, results and captures without result.
summarise_patterns <- function(fp) {
  fp$missing <- pmax(fp$E - fp$R, 0)
  s <- aggregate(cbind(n = 1, E, R, missing) ~ year + pattern, fp, sum)
  s$share_E <- s$E / sum(fp$E)
  s$share_missing <- s$missing / sum(fp$missing)
  s
}

#' Reports by platform (rows) and reader column (contracted vs HD ophthalmologist).
platform_summary <- function(a29, year) {
  cap <- rem_codes()$captured[rem_codes()$year == year]
  E <- sum(a29$col01[a29$code == cap])
  r <- a29[a29$code %in% reported_codes, ]
  r$platform <- ifelse(r$code %in% c("29101696", "29101697"), "HD", "local")
  r$suspected <- r$code %in% c("29101697", "29101699")
  out <- aggregate(cbind(col01, col02, col03) ~ platform + suspected, r, sum)
  out$year <- year
  out$share_of_captures <- out$col01 / E
  out
}
