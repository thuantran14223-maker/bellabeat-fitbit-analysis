library(dplyr)

data_dir <- file.path("data", "raw", "FitBit_Data")
met_file <- file.path(data_dir, "minuteMETsNarrow_merged.csv")

met <- read.csv(
  met_file,
  colClasses = c(Id = "character", ActivityMinute = "character", METs = "NULL")
)

timestamp <- as.POSIXlt(
  met$ActivityMinute,
  format = "%m/%d/%Y %I:%M:%S %p",
  tz = "UTC"
)

if (anyNA(timestamp)) {
  stop("Could not parse every MET timestamp.")
}

recorded_hours <- tibble(
  Id = met$Id,
  date = as.Date(timestamp),
  hour = timestamp$hour
) |>
  distinct(Id, date, hour)

met_user_days <- recorded_hours |>
  distinct(Id, date) |>
  nrow()

hourly_coverage <- tibble(hour = 0:23) |>
  left_join(
    count(recorded_hours, hour, name = "user_days_with_records"),
    by = "hour"
  ) |>
  mutate(
    user_days_with_records = coalesce(user_days_with_records, 0L),
    coverage_pct = round(100 * user_days_with_records / met_user_days, 1)
  )

cat("\nMET users:", n_distinct(recorded_hours$Id), "\n")
cat("MET user-days:", met_user_days, "\n\n")
print(hourly_coverage, n = 24)