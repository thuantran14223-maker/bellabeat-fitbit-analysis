source("scripts/03_zero_steps_check.R")

unverified_zero_days <- zero_step_check |>
  filter(hourly_status == "No hourly records") |>
  select(Id, ActivityDate)

activity_weekday <- activity |>
  mutate(
    weekday = factor(
      format(ActivityDate, "%u"),
      levels = as.character(1:7),
      labels = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
    )
  )

summarise_weekday <- function(data) {
  data |>
    group_by(weekday) |>
    summarise(
      user_days = n(),
      mean_steps = mean(TotalSteps),
      .groups = "drop"
    )
}

weekday_all <- summarise_weekday(activity_weekday)

weekday_sensitivity <- activity_weekday |>
  anti_join(unverified_zero_days, by = c("Id", "ActivityDate")) |>
  summarise_weekday()

weekday_comparison <- weekday_all |>
  left_join(
    weekday_sensitivity,
    by = "weekday",
    suffix = c("_all", "_sensitivity")
  ) |>
  mutate(
    change_in_mean = round(mean_steps_sensitivity - mean_steps_all),
    mean_steps_all = round(mean_steps_all),
    mean_steps_sensitivity = round(mean_steps_sensitivity)
  )

cat("\nWeekday steps comparison\n")
print(weekday_comparison, width = Inf)