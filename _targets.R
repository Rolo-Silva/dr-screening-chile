library(targets)

tar_option_set(seed = 20261209)
tar_source("R")

list(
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
