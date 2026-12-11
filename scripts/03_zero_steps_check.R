library(dplyr)

source("scripts/01_data_inventory.R")

hourly_file <- file.path(data_dir, "hourlySteps_merged.csv")
hourly_steps <- read.csv(hourly_file, colClasses = c(Id = "character"))

hourly_by_day <- hourly_steps |>
  mutate(
    ActivityDate = as.Date(
      sub(" .*", "", ActivityHour),
      format = "%m/%d/%Y"
    )
  ) |>
  group_by(Id, ActivityDate) |>
  summarise(
    hours_recorded = n_distinct(ActivityHour),
    steps_from_hourly = sum(StepTotal),
    .groups = "drop"
  )

zero_step_check <- activity |>
  filter(TotalSteps == 0) |>
  mutate(
    active_minutes = VeryActiveMinutes + FairlyActiveMinutes +
      LightlyActiveMinutes
  ) |>
  left_join(hourly_by_day, by = c("Id", "ActivityDate")) |>
  mutate(
    hourly_status = case_when(
      is.na(hours_recorded) ~ "No hourly records",
      steps_from_hourly == 0 ~ "Hourly records sum to zero",
      steps_from_hourly > 0 ~ "Hourly records show steps",
      TRUE ~ "Review hourly values"
    )
  )

cat("\nZero-step user-days:", nrow(zero_step_check), "\n")

zero_step_check |>
  count(hourly_status, has_active_minutes = active_minutes > 0) |>
  print()