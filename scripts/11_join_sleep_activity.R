source("scripts/10_sleep_session_qc.R")
source("scripts/01_data_inventory.R")

if (anyDuplicated(sleep_minutes[c("Id", "timestamp")]) > 0) {
  stop("Multiple sleep records for the same user and timestamp.")
}

sleep_by_session <- sleep_minutes |>
  group_by(Id, logId) |>
  summarise(asleep_minutes = sum(value == 1), .groups = "drop") |>
  left_join(
    select(sleep_sessions, Id, logId, end_date),
    by = c("Id", "logId"),
    relationship = "one-to-one"
  )

sleep_by_day <- sleep_by_session |>
  group_by(Id, ActivityDate = end_date) |>
  summarise(
    sleep_hours = sum(asleep_minutes) / 60,
    sleep_sessions = n(),
    .groups = "drop"
  )

activity_sleep <- sleep_by_day |>
  inner_join(
    select(activity, Id, ActivityDate, TotalSteps),
    by = c("Id", "ActivityDate"),
    relationship = "one-to-one"
  )

cat("\nSleep user-days:", nrow(sleep_by_day), "\n")
cat("Matched sleep and activity user-days:", nrow(activity_sleep), "\n")
cat("Sleep user-days without activity:", nrow(sleep_by_day) - nrow(activity_sleep), "\n")
cat("Matched users:", n_distinct(activity_sleep$Id), "\n")

cat("\nSleep hours among matched user-days\n")
print(summary(activity_sleep$sleep_hours))