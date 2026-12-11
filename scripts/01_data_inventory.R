data_dir <- file.path("data", "raw", "FitBit_Data")
activity_file <- file.path(data_dir, "dailyActivity_merged.csv")

if (!file.exists(activity_file)) {
  stop("Cannot find the daily activity file: ", activity_file)
}

activity <- read.csv(
  activity_file,
  colClasses = c(Id = "character")
)

activity$ActivityDate <- as.Date(activity$ActivityDate, format = "%m/%d/%Y")
date_range <- range(activity$ActivityDate)

cat("CSV files:", length(list.files(data_dir, pattern = "\\.csv$")), "\n")
cat("Daily activity rows:", nrow(activity), "\n")
cat("Unique activity IDs:", length(unique(activity$Id)), "\n")
cat("Activity dates:", format(date_range[1]), "to", format(date_range[2]), "\n")

print(head(activity[c("Id", "ActivityDate", "TotalSteps", "Calories")]))