yield_curve_last_30days
================

# Initialization

``` r
rm(list = ls())
#dev.off(dev.list()["RStudioGD"])

# Load Packages
library(ggforce)
```

    ## Loading required package: ggplot2

``` r
library(stringr)
library(tidyverse)
```

    ## ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ## ✔ dplyr     1.1.4     ✔ readr     2.1.5
    ## ✔ forcats   1.0.0     ✔ tibble    3.3.0
    ## ✔ lubridate 1.9.4     ✔ tidyr     1.3.1
    ## ✔ purrr     1.1.0

    ## ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ## ✖ dplyr::filter() masks stats::filter()
    ## ✖ dplyr::lag()    masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
# Load Functions
source("../functions/calculate_mode.R")
source("../functions/max_multi_join.R")
source("../functions/max_multi_plot.R")
```

# Collect and Clean Data

``` r
dates <- c(seq.Date(Sys.Date() - 33, Sys.Date(), "1 day"))

maturity <- c(
  1/12,
  1/6,
  1/4, 
  1/2, 
  1,
  2, 
  3, 
  5, 
  7, 
  10,
  15  # long-term, not necessarily 15 years - more than this squishes the graph
)

level_order <- c("thirtydays",
                 "sixtydays",
                 "ninetydays",
                 "sixmonths",
                 "oneyear",
                 "twoyear",
                 "threeyear",
                 "fiveyear",
                 "sevenyear",
                 "tenyear",
                 "longterm")

tbills <- jsonlite::fromJSON("https://www.bankofcanada.ca/valet/observations/group/money_market/json",
                             flatten = TRUE) |>
  as.data.frame() |>
  select("date" = observations.d,
         "thirtydays" = observations.TB.CDN.30D.MID.v,
         "sixtydays" = observations.TB.CDN.60D.MID.v,
         "ninetydays" = observations.TB.CDN.90D.MID.v,
         "sixmonths" = observations.TB.CDN.180D.MID.v,
         "oneyear" = observations.TB.CDN.1Y.MID.v) |>
  filter(date >= Sys.Date() - 35) |>
  mutate(date = as.Date(date),
         across(-date, ~as.numeric(.))) 

yield_table <- jsonlite::fromJSON("https://www.bankofcanada.ca/valet/observations/group/bond_yields_benchmark/json",
                                  flatten = TRUE) |>
  as.data.frame() |>
  select("date" = observations.d,
         "sevenyear" = observations.BD.CDN.7YR.DQ.YLD.v,
         "twoyear" = observations.BD.CDN.2YR.DQ.YLD.v,
         "fiveyear" = observations.BD.CDN.5YR.DQ.YLD.v,
         "longterm" = observations.BD.CDN.LONG.DQ.YLD.v,
         "threeyear" = observations.BD.CDN.3YR.DQ.YLD.v, 
         "tenyear" = observations.BD.CDN.10YR.DQ.YLD.v) |>
  filter(date >= Sys.Date() - 35) |>
  mutate(date = as.Date(date),
         across(-date, ~as.numeric(.))) |>
  full_join(tbills, by = "date") |>
  pivot_longer(cols = -date,
               names_to = "variable",
               values_to = "yield") |>
  mutate(variable = factor(variable, levels = level_order)) |>
  arrange(date, variable) |>
  mutate(maturity = rep(round(maturity, 4), nrow(tbills)))
```

# Plot Yield Curve

``` r
ggplot(
  yield_table,
  aes(
    x = maturity,
    y = yield,
    colour = as.factor(date),
    group = date
  ),
  alpha = 0.5) +
  geom_line(linewidth = 1) +
  geom_point(size = 1) +
  labs (
    title = "Government of Canada Securities Yield Curves in the Last 30 Days",
    x = "Maturity",
    y = "Yield (%)",
    colour = "Date"
  ) +
  scale_x_continuous(
    breaks = maturity,
    labels = c(
       "",
      "",
      "3M",
      "",
      "1Y",
      "2Y",
      "3Y",
      "5Y",
      "7Y",
      "10Y",
      "LT"
    )
  ) +
  scale_y_continuous(
    breaks = seq(
      from = min(yield_table$yield) - 0.5,
      to = max(yield_table$yield) + 0.5,
      by = (max(yield_table$yield) - min(yield_table$yield)) / 10
      ),
    limits = c(
      min(yield_table$yield) - 0.1,
      max(yield_table$yield) + 0.1
      )
    ) +
  scale_colour_viridis_d(option = "D") +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    legend.title = element_blank()
  ) +
  guides(colour = guide_legend(nrow = 3))
```

    ## Warning in fortify(data, ...): Arguments in `...` must be used.
    ## ✖ Problematic argument:
    ## • alpha = 0.5
    ## ℹ Did you misspell an argument name?

![](yield_curve_last_30_days_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->
