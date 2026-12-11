# Bellabeat Fitbit Analysis in R

This portfolio case study uses public Fitbit data to explore when users record activity, how daily steps relate to other wearable metrics, and what Bellabeat could test in its wellness products and marketing.

## Data

The analysis uses the March–April 2016 Fitbit Fitness Tracker Data shared by Mobius on Kaggle. The input archive contains 11 CSV files. This project uses daily activity, hourly steps, minute-level MET records, minute-level sleep logs, and timestamped heart-rate readings. The daily activity table contains 457 records from 35 users.

## Activity Patterns

Tuesday had the lowest mean step count (4,915) and Wednesday had the highest (7,511). The ranking of all seven days stayed the same after excluding 27 zero-step days without matching hourly records.

![Mean steps by day of week with a sensitivity comparison](figures/weekday_steps_comparison.png)

The highest hourly means occurred at 19:00 (529 steps), 12:00 (521), and 18:00 (506). Across 1,021 user-days with MET data, the share with at least one MET record in a given hour ranged from 96.8% to 100%. This measures record availability.

![Mean steps by hour](figures/hourly_steps_profile.png)

![MET record coverage by hour](figures/hourly_met_record_coverage.png)

## Relationships Between Wearable Measures

| Comparison | Matched user-days | Users | Pooled Pearson r | Within-user Pearson r |
| --- | ---: | ---: | ---: | ---: |
| Recorded sleep hours and daily steps | 187 | 20 | −0.316 | −0.201 |
| Daily steps and Fitbit-estimated energy expenditure | 457 | 35 | 0.581 | 0.752 |
| Daily steps and mean recorded heart rate | 143 | 14 | 0.410 | 0.559 |

The sleep analysis removed 525 exact duplicate rows and assigned each sleep session to the date of its last record. Of 556 sessions, 263 crossed midnight. Sleep hours were matched to the step total on the session end date.

Within-user correlations use deviations from each user's own mean and require at least two matched days. The within-user samples included 186 days from 19 users for sleep and 142 days from 13 users for heart rate.

The heart-rate sensitivity analysis retained days at or above the sample's first quartile for reading count (5,518 readings). The pooled correlation remained positive (r = 0.461 across 107 days from 12 users).

![Recorded sleep and daily steps](figures/sleep_steps_relationship.png)

![Daily steps and Fitbit-estimated energy expenditure](figures/steps_calories_relationship.png)

![Daily steps and mean recorded heart rate](figures/steps_heart_rate_relationship.png)

## Product and Marketing Implications

- Test an optional Tuesday movement reminder and measure engagement and subsequent step counts.
- Compare midday and early-evening delivery windows for activity-related content.
- Present sleep and movement as separate trends in wellness summaries. Evaluate whether users find both trends helpful for understanding their routines.

## Limitations

The study uses a small 2016 Fitbit sample. Bellabeat would need to validate these patterns with its own users. MET record availability provides limited evidence about actual wear time. Sleep and heart-rate comparisons use subsets with matched data, and heart-rate sampling varies by day. The correlations are descriptive and cannot establish causation. The archive does not contain direct measures of stress or hydration.

## Reproduce the Analysis

Run the commands from the project root in VS Code. Place the original CSV files directly in `data/raw/FitBit_Data/`. Raw files are excluded through `.gitignore`.

Install the R packages once:

```r
install.packages(c("dplyr", "ggplot2", "scales"))
```

Run the quality checks and generate all six figures:

```powershell
Rscript .\scripts\02_daily_activity_qc.R
Rscript .\scripts\05_plot_weekday_steps.R
Rscript .\scripts\07_plot_hourly_coverage.R
Rscript .\scripts\09_plot_hourly_steps.R
Rscript .\scripts\12_sleep_steps_relationship.R
Rscript .\scripts\13_steps_calories_relationship.R
Rscript .\scripts\15_steps_heart_rate_relationship.R
```

Each entry point loads its supporting scripts as needed. Figures are saved in `figures/`.