# Raw REM source: the verified single copy in "SERIES REM" (manifest.csv with MD5).
# Set REM_DIR to override the default location.

rem_dir <- function() {
  Sys.getenv("REM_DIR", unset = path.expand("~/Documents/SERIES REM"))
}

#' Read the SERIES REM manifest and keep the A and P files for the given years.
rem_manifest <- function(manifest_path, years) {
  m <- read.csv(manifest_path, colClasses = "character")
  m <- m[m$series %in% c("A", "P") & m$year %in% as.character(years), ]
  m$preliminary <- m$preliminary_lt12m == "True"
  m[, c("series", "year", "path", "bytes", "md5", "deis_member_timestamp",
        "months_after_year_end", "preliminary")]
}

#' Stop if a source file's MD5 differs from the manifest.
check_md5 <- function(path, expected) {
  got <- unname(tools::md5sum(path))
  if (!identical(got, expected)) stop("MD5 mismatch for ", path, ": ", got, " != ", expected)
  invisible(TRUE)
}

#' Keep the lines of a REM file whose CodigoPrestacion is in `codes`.
#' Reads in chunks; output has LF line endings and no header.
extract_codes <- function(path, codes, out, chunk = 5e5) {
  pattern <- paste0(";(", paste(codes, collapse = "|"), ");")
  con <- file(path, open = "r", encoding = "latin1")
  on.exit(close(con))
  dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
  res <- file(out, open = "w")
  on.exit(close(res), add = TRUE)
  repeat {
    x <- readLines(con, n = chunk, warn = FALSE)
    if (!length(x)) break
    writeLines(sub("\r$", "", x[grepl(pattern, x)]), res)
  }
  out
}

#' Extract section F (A29) and P4 rows for one year from SERIES REM after
#' checking MD5. Returns the three extract paths.
extract_year <- function(manifest, year, root = rem_dir(), out_dir = "data-raw/rem_extract") {
  row <- function(s) manifest[manifest$series == s & manifest$year == as.character(year), ]
  a <- row("A"); p <- row("P")
  check_md5(file.path(root, a$path), a$md5)
  check_md5(file.path(root, p$path), p$md5)
  c(
    a29 = extract_codes(file.path(root, a$path),
                        c("29101695", "29201016", reported_codes), file.path(out_dir, sprintf("a29_%d.txt", year))),
    expl = extract_codes(file.path(root, a$path), fundus_exam_codes, file.path(out_dir, sprintf("expl_%d.txt", year))),
    p4 = extract_codes(file.path(root, p$path), c(p4_fundus_current, "P4150602"), file.path(out_dir, sprintf("p4_%d.txt", year)))
  )
}
