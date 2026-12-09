library(targets)

tar_option_set(seed = 20261209)
tar_source("R")

list(
  tar_target(years, 2023:2025),
  tar_target(a29_file, sprintf("data-raw/rem_extract/a29_%d.txt", years), format = "file", pattern = map(years)),
  tar_target(expl_file, sprintf("data-raw/rem_extract/expl_%d.txt", years), format = "file", pattern = map(years)),
  tar_target(p4_file, sprintf("data-raw/rem_extract/p4_%d.txt", years), format = "file", pattern = map(years)),
  tar_target(service_year,
    section_f_by_service(read_rem_extract(a29_file), read_rem_extract(expl_file), read_rem_extract(p4_file), years),
    pattern = map(a29_file, expl_file, p4_file, years)),
  tar_target(suspicion, suspicion_share(read_rem_extract(a29_file), years), pattern = map(a29_file, years)),
  tar_target(rem_bounds, bounds_by_definition(service_year), pattern = map(service_year)),
  tar_target(rem_bounds_csv, {
    path <- "output/rem_person_bounds.csv"
    dir.create(dirname(path), showWarnings = FALSE)
    write.csv(rem_bounds, path, row.names = FALSE)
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
