library(targets)

tar_option_set(seed = 20261209)
tar_source("R")

list(
  tar_target(years, 2023:2025),
  # Raw REM lives outside the repo (SERIES REM). Extraction runs only where it exists;
  # elsewhere the committed extracts are used.
  tar_target(rem_sources,
    if (dir.exists(rem_dir())) rem_manifest(file.path(rem_dir(), "manifest.csv"), years)
    else read.csv("data-raw/rem_sources.csv", colClasses = "character"),
    cue = tar_cue(mode = "always")),
  tar_target(extracts,
    if (dir.exists(rem_dir())) extract_year(rem_sources, years)
    else sprintf("data-raw/rem_extract/%s_%d.txt", c("a29", "expl", "p4"), years),
    pattern = map(years), format = "file"),
  tar_target(a29_file, extracts[1], pattern = map(extracts), format = "file"),
  tar_target(expl_file, extracts[2], pattern = map(extracts), format = "file"),
  tar_target(p4_file, extracts[3], pattern = map(extracts), format = "file"),
  tar_target(service_year,
    section_f_by_service(read_rem_extract(a29_file), read_rem_extract(expl_file), read_rem_extract(p4_file), years),
    pattern = map(a29_file, expl_file, p4_file, years)),
  tar_target(suspicion, suspicion_share(read_rem_extract(a29_file), years), pattern = map(a29_file, years)),
  tar_target(facility_pattern, facility_patterns(read_a29_cols(a29_file), years), pattern = map(a29_file, years)),
  tar_target(pattern_summary, summarise_patterns(facility_pattern)),
  tar_target(platform, platform_summary(read_a29_cols(a29_file), years), pattern = map(a29_file, years)),
  tar_target(decomposition_csv, {
    dir.create("output", showWarnings = FALSE)
    write.csv(pattern_summary, "output/missing_by_facility_pattern.csv", row.names = FALSE)
    write.csv(platform, "output/reports_by_platform.csv", row.names = FALSE)
    c("output/missing_by_facility_pattern.csv", "output/reports_by_platform.csv")
  }, format = "file"),
  tar_target(rem_bounds, bounds_by_definition(service_year), pattern = map(service_year)),
  tar_target(rem_bounds_csv, {
    path <- "output/rem_person_bounds.csv"
    dir.create(dirname(path), showWarnings = FALSE)
    write.csv(rem_bounds, path, row.names = FALSE)
    write.csv(rem_sources, "output/rem_sources.csv", row.names = FALSE)
    path
  }, format = "file"),
  tar_target(verified_file, "data-raw/verified_national.csv", format = "file"),
  tar_target(verified_national, read.csv(verified_file)),
  tar_target(
    national_person_bounds,
    {
      v <- verified_national[!is.na(verified_national$excess_low), ]
      grid <- merge(v[, c("year", "report_fraction")],
                    data.frame(k = seq(0.35, 0.45, by = 0.05)))
      cbind(year = grid$year, national_person_fraction(grid$report_fraction, grid$k))
    }
  ),
  tar_target(
    national_person_bounds_csv,
    {
      path <- "output/national_person_bounds.csv"
      dir.create(dirname(path), showWarnings = FALSE)
      write.csv(national_person_bounds, path, row.names = FALSE)
      path
    },
    format = "file"
  )
)
