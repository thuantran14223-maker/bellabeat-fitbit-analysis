library(dplyr)

sleep <- read.csv(
  file.path("data", "raw", "FitBit_Data", "minuteSleep_merged.csv"),
  colClasses = c(Id = "character", logId = "character")
)

cat("\nRaw sleep rows:", nrow(sleep), "\n")
cat("Exact duplicate rows:", sum(duplicated(sleep)), "\n")
cat("\nSleep state counts\n")
print(count(sleep, value, name = "rows"))

sleep_minutes <- sleep |>
  distinct() |>
  mutate(
    timestamp = as.POSIXct(
      date,
      format = "%m/%d/%Y %I:%M:%S %p",
      tz = "UTC"
    )
  )

if (anyNA(sleep_minutes[c("Id", "logId", "timestamp", "value")])) {
  stop("Missing sleep identifiers, states or parsed timestamps.")
}

sleep_sessions <- sleep_minutes |>
  group_by(Id, logId) |>
  summarise(
    first_record = min(timestamp),
    last_record = max(timestamp),
    .groups = "drop"
  ) |>
  mutate(
    start_date = as.Date(first_record, tz = "UTC"),
    end_date = as.Date(last_record, tz = "UTC"),
    crosses_midnight = start_date != end_date
  )

cat("\nSleep users:", n_distinct(sleep_sessions$Id), "\n")
cat("Sleep sessions:", nrow(sleep_sessions), "\n")
cat("\nSessions crossing midnight\n")
print(count(sleep_sessions, crosses_midnight, name = "sessions"))