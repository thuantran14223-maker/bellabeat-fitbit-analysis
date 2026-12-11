library(ggplot2)

source("scripts/11_join_sleep_activity.R")

pooled_r <- cor(activity_sleep$sleep_hours, activity_sleep$TotalSteps)

within_user <- activity_sleep |>
  group_by(Id) |>
  filter(n() >= 2) |>
  mutate(
    sleep_difference = sleep_hours - mean(sleep_hours),
    steps_difference = TotalSteps - mean(TotalSteps)
  ) |>
  ungroup()

within_r <- cor(within_user$sleep_difference, within_user$steps_difference)

cat("\nPooled Pearson r:", round(pooled_r, 3), "\n")
cat("Within-user Pearson r:", round(within_r, 3), "\n")
cat("Within-user sample:", nrow(within_user), "user-days from",
    n_distinct(within_user$Id), "users\n")

sleep_steps_plot <- ggplot(
  activity_sleep,
  aes(x = sleep_hours, y = TotalSteps)
) +
  geom_point(color = "#246A73", alpha = 0.55, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#B66D32") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Recorded Sleep and Daily Fitbit Steps",
    subtitle = sprintf(
      "%d matched user-days from %d users | Pooled Pearson r = %.2f",
      nrow(activity_sleep), n_distinct(activity_sleep$Id), pooled_r
    ),
    x = "Recorded sleep hours assigned to the session end date",
    y = "Total steps on that date"
  ) +
  theme_minimal(base_size = 12)

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/sleep_steps_relationship.png",
  plot = sleep_steps_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/sleep_steps_relationship.png\n")