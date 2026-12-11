library(dplyr)
library(ggplot2)

source("scripts/01_data_inventory.R")

pooled_r <- cor(activity$TotalSteps, activity$Calories)

within_user <- activity |>
  group_by(Id) |>
  filter(n() >= 2) |>
  mutate(
    steps_difference = TotalSteps - mean(TotalSteps),
    calories_difference = Calories - mean(Calories)
  ) |>
  ungroup()

within_r <- cor(within_user$steps_difference, within_user$calories_difference)

cat("\nSteps and estimated calories\n")
cat("Pooled Pearson r:", round(pooled_r, 3), "\n")
cat("Within-user Pearson r:", round(within_r, 3), "\n")
cat("Within-user sample:", nrow(within_user), "user-days from",
    n_distinct(within_user$Id), "users\n")

calories_plot <- ggplot(activity, aes(x = TotalSteps, y = Calories)) +
  geom_point(color = "#246A73", alpha = 0.45, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#B66D32") +
  scale_x_continuous(labels = scales::label_comma()) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Daily Steps and Estimated Energy Expenditure",
    subtitle = sprintf(
      "%d user-days from %d users | Pooled Pearson r = %.2f",
      nrow(activity), n_distinct(activity$Id), pooled_r
    ),
    x = "Total daily steps",
    y = "Fitbit-estimated daily energy expenditure (kcal)"
  ) +
  theme_minimal(base_size = 12)

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/steps_calories_relationship.png",
  plot = calories_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/steps_calories_relationship.png\n")