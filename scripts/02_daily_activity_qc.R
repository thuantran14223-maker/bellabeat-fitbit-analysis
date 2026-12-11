library(dplyr)

source("scripts/01_data_inventory.R")

cat("\nMissing values by column\n")
print(colSums(is.na(activity)))

cat("\nExact duplicate rows:", sum(duplicated(activity)), "\n")

duplicate_keys <- activity |>
  count(Id, ActivityDate, name = "rows") |>
  filter(rows > 1)

cat("\nRepeated user-date keys:", nrow(duplicate_keys), "\n")
print(duplicate_keys)

coverage <- activity |>
  filter(!is.na(Id), !is.na(ActivityDate)) |>
  group_by(Id) |>
  summarise(days_recorded = n_distinct(ActivityDate), .groups = "drop")

cat("\nRecorded days per user\n")
print(summary(coverage$days_recorded))