library(ggplot2)

source("scripts/14_join_heart_rate_activity.R")

pooled_r <- cor(
  activity_heart_rate$TotalSteps,
  activity_heart_rate$mean_recorded_bpm
)

within_user <- activity_heart_rate |>
  group_by(Id) |>
  filter(n() >= 2) |>
  mutate(
    steps_difference = TotalSteps - mean(TotalSteps),
    bpm_difference = mean_recorded_bpm - mean(mean_recorded_bpm)
  ) |>
  ungroup()

within_r <- cor(within_user$steps_difference, within_user$bpm_difference)

reading_cutoff <- quantile(activity_heart_rate$readings, probs = 0.25)
sensitivity_sample <- activity_heart_rate |>
  filter(readings >= reading_cutoff)

sensitivity_r <- cor(
  sensitivity_sample$TotalSteps,
  sensitivity_sample$mean_recorded_bpm
)

cat("\nSteps and recorded heart rate\n")
cat("Pooled Pearson r:", round(pooled_r, 3), "\n")
cat("Within-user Pearson r:", round(within_r, 3), "\n")
cat("Within-user sample:", nrow(within_user), "user-days from",
    n_distinct(within_user$Id), "users\n")
cat("Sensitivity analysis cutoff:", reading_cutoff, "readings\n")
cat("Sensitivity sample:", nrow(sensitivity_sample), "user-days from",
    n_distinct(sensitivity_sample$Id), "users\n")
cat("Sensitivity Pearson r:", round(sensitivity_r, 3), "\n")

heart_rate_plot <- ggplot(
  activity_heart_rate,
  aes(x = TotalSteps, y = mean_recorded_bpm)
) +
  geom_point(color = "#246A73", alpha = 0.55, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#B66D32") +
  scale_x_continuous(labels = scales::label_comma()) +
  labs(
    title = "Daily Steps and Recorded Fitbit Heart Rate",
    subtitle = sprintf(
      "%d matched user-days from %d users | Pooled Pearson r = %.2f",
      nrow(activity_heart_rate), n_distinct(activity_heart_rate$Id), pooled_r
    ),
    x = "Total daily steps",
    y = "Mean of recorded heart-rate readings (bpm)"
  ) +
  theme_minimal(base_size = 12)

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/steps_heart_rate_relationship.png",
  plot = heart_rate_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/steps_heart_rate_relationship.png\n")