library(ggplot2)

source("scripts/04_weekday_steps.R")

plot_data <- bind_rows(
  "All recorded days (n = 457)" = weekday_all,
  "Sensitivity analysis (n = 430)" = weekday_sensitivity,
  .id = "analysis"
)

weekday_plot <- ggplot(
  plot_data,
  aes(x = weekday, y = mean_steps, fill = analysis)
) +
  geom_col(position = "dodge", width = 0.75) +
  scale_fill_manual(values = c("#246A73", "#D88B53")) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Average Fitbit Steps by Day of Week",
    x = NULL,
    y = "Mean steps per user-day",
    fill = NULL,
    caption = "Sensitivity analysis excludes 27 zero-step days without hourly records."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/weekday_steps_comparison.png",
  plot = weekday_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/weekday_steps_comparison.png\n")