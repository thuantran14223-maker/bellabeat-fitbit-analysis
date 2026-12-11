library(ggplot2)

source("scripts/08_hourly_steps.R")

top_hours <- hourly_summary |>
  slice_max(mean_steps, n = 3, with_ties = FALSE)

hourly_steps_plot <- ggplot(
  hourly_summary,
  aes(x = hour, y = mean_steps)
) +
  geom_line(color = "#246A73", linewidth = 1) +
  geom_point(color = "#246A73", size = 2) +
  geom_point(data = top_hours, color = "#B66D32", size = 3.5) +
  scale_x_continuous(
    breaks = c(seq(0, 21, by = 3), 23),
    labels = function(x) sprintf("%02d:00", x)
  ) +
  scale_y_continuous(
    limits = c(0, NA),
    labels = scales::label_comma()
  ) +
  labs(
    title = "Average Fitbit Steps by Hour of Day",
    x = "Start of hourly interval",
    y = "Mean steps per observed user-hour",
    caption = "Orange points mark the three highest hourly means."
  ) +
  theme_minimal(base_size = 12)

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/hourly_steps_profile.png",
  plot = hourly_steps_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/hourly_steps_profile.png\n")