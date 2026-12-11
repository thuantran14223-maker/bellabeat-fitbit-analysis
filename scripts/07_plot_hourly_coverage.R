library(ggplot2)

source("scripts/06_hourly_record_coverage.R")

coverage_plot <- ggplot(
  hourly_coverage,
  aes(x = hour, y = coverage_pct)
) +
  geom_line(color = "#246A73", linewidth = 1) +
  geom_point(color = "#246A73", size = 2) +
  scale_x_continuous(
    breaks = c(seq(0, 21, by = 3), 23),
    labels = function(x) sprintf("%02d:00", x)
  ) +
  scale_y_continuous(
    breaks = 96:100,
    labels = scales::label_percent(scale = 1)
  ) +
  coord_cartesian(ylim = c(96, 100)) +
  labs(
    title = "Fitbit MET Record Coverage by Hour",
    subtitle = sprintf("Based on %s user-days with MET data", format(
      met_user_days, big.mark = ","
    )),
    x = "Hour of day",
    y = "User-days with at least one record",
    caption = "Vertical axis shown from 96% to 100%."
  ) +
  theme_minimal(base_size = 12)

dir.create("figures", showWarnings = FALSE)

ggsave(
  filename = "figures/hourly_met_record_coverage.png",
  plot = coverage_plot,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nSaved: figures/hourly_met_record_coverage.png\n")