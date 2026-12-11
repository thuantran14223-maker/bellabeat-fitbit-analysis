library(dplyr)

hourly_steps <- read.csv(
  file.path("data", "raw", "FitBit_Data", "hourlySteps_merged.csv"),
  colClasses = c(Id = "character")
)

timestamp <- as.POSIXlt(
  hourly_steps$ActivityHour,
  format = "%m/%d/%Y %I:%M:%S %p",
  tz = "UTC"
)

if (anyNA(timestamp)) {
  stop("Could not parse every hourly steps timestamp.")
}

steps_by_user_hour <- hourly_steps |>
  transmute(
    Id,
    date = as.Date(timestamp),
    hour = timestamp$hour,
    steps = StepTotal
  ) |>
  distinct()

if (anyDuplicated(steps_by_user_hour[c("Id", "date", "hour")]) > 0) {
  stop("Conflicting step counts for the same user, date and hour.")
}

hourly_summary <- steps_by_user_hour |>
  filter(!is.na(steps)) |>
  group_by(hour) |>
  summarise(
    user_days = n(),
    users = n_distinct(Id),
    mean_steps = mean(steps),
    .groups = "drop"
  )

cat("\nHourly steps summary\n")
print(hourly_summary, n = 24)

cat("\nTop 3 hours by mean steps\n")
hourly_summary |>
  arrange(desc(mean_steps)) |>
  slice_head(n = 3) |>
  print()