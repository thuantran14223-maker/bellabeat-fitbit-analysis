library(dplyr)

source("scripts/01_data_inventory.R")

heart_rate <- read.csv(
  file.path(data_dir, "heartrate_seconds_merged.csv"),
  colClasses = c(Id = "character", Time = "character", Value = "numeric")
)

heart_rate_clean <- heart_rate |>
  filter(!is.na(Id), !is.na(Time), !is.na(Value)) |>
  distinct()

heart_rate_dates <- as.Date(
  sub(" .*", "", heart_rate_clean$Time),
  format = "%m/%d/%Y"
)

if (anyNA(heart_rate_dates)) {
  stop("Could not parse every heart-rate date.")
}

heart_rate_daily <- heart_rate_clean |>
  mutate(ActivityDate = heart_rate_dates) |>
  group_by(Id, ActivityDate) |>
  summarise(
    readings = n(),
    mean_recorded_bpm = mean(Value),
    .groups = "drop"
  )

activity_heart_rate <- heart_rate_daily |>
  inner_join(
    select(activity, Id, ActivityDate, TotalSteps),
    by = c("Id", "ActivityDate"),
    relationship = "one-to-one"
  )

cat("\nRaw heart-rate rows:", nrow(heart_rate), "\n")
cat("Rows with missing fields:", sum(!complete.cases(heart_rate)), "\n")
cat("Exact duplicate rows:", sum(duplicated(heart_rate)), "\n")
cat("Heart-rate users:", n_distinct(heart_rate_daily$Id), "\n")
cat("Heart-rate user-days:", nrow(heart_rate_daily), "\n")
cat("Matched activity user-days:", nrow(activity_heart_rate), "\n")
cat("Matched users:", n_distinct(activity_heart_rate$Id), "\n")

cat("\nHeart-rate readings per matched user-day\n")
print(summary(activity_heart_rate$readings))