yield_curve_united_states
================

# Initialization

``` r
rm(list = ls())
#dev.off(dev.list()["RStudioGD"])

# Load Packages      
library(fredr)    
library(tsibble)
```

    ## Registered S3 method overwritten by 'tsibble':
    ##   method               from 
    ##   as_tibble.grouped_df dplyr

    ## 
    ## Attaching package: 'tsibble'

    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, union

``` r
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
    ## ✖ dplyr::filter()       masks stats::filter()
    ## ✖ lubridate::interval() masks tsibble::interval()
    ## ✖ dplyr::lag()          masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
# Load Functions
source("../functions/tsibble_fred.R")
source("../functions/calculate_mode.R")
source("../functions/max_multi_join.R")

# Set API Key
source("../Other Files/fred_api_key.R")
```

# Collect and Clean Data

``` r
start_date <- as.Date(Sys.Date() - 33)

dates <- c(seq.Date(Sys.Date() - 33, Sys.Date(), "1 day"))

us_maturity <- c(
  1/12,
  1/4, 
  1/2, 
  1,
  2, 
  3, 
  5, 
  7, 
  10,
  30  # long-term, not necessarily 15 years - more than this squishes the graph
)

level_order <- c("onemonth",
                 "threemonth",
                 "sixmonth",
                 "oneyear",
                 "twoyear",
                 "threeyear",
                 "fiveyear",
                 "sevenyear",
                 "tenyear",
                 "thirtyyear")

onemonth <- tsibble_fred("DGS1MO", 
                         observation_start = start_date,
                         name = "onemonth")
threemonth <- tsibble_fred("DGS3MO", 
                           observation_start = start_date,
                           name = "threemonth")
sixmonth <- tsibble_fred("DGS6MO",
                         observation_start = start_date,
                         name = "sixmonth")
oneyear <- tsibble_fred("DGS1", 
                        observation_start = start_date,
                        name = "oneyear")
twoyear <- tsibble_fred("DGS2", 
                        observation_start = start_date,
                        name = "twoyear")
threeyear <- tsibble_fred("DGS3", 
                          observation_start = start_date,
                          name = "threeyear")
fiveyear <- tsibble_fred("DGS5", 
                         observation_start = start_date,
                         name = "fiveyear")
sevenyear <- tsibble_fred("DGS7", 
                          observation_start = start_date,
                          name = "sevenyear")
tenyear <- tsibble_fred("DGS10", 
                        observation_start = start_date,
                        name = "tenyear")
thirtyyear <- tsibble_fred("DGS30", 
                           observation_start = start_date,
                           name = "thirtyyear")

us_yield_table <- multi_join(onemonth,
                             threemonth,
                             sixmonth,
                             oneyear,
                             twoyear,
                             threeyear,
                             fiveyear,
                             sevenyear,
                             tenyear,
                             thirtyyear) |>
  filter(!if_any(everything(), ~is.na(.))) |>
  mutate(date = as.Date(date),
         across(-date, ~as.numeric(.))) |>
  as.data.frame() |>
  pivot_longer(cols = -date,
               names_to = "variable",
               values_to = "yield") |>
  mutate(variable = factor(variable, levels = level_order)) |>
  arrange(date, variable) |>
  mutate(us_maturity = rep(round(us_maturity, 4), nrow(na.omit(oneyear))))
```

    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`

# Plot Yield Curve

``` r
ggplot(
  us_yield_table,
  aes(
    x = us_maturity,
    y = yield,
    colour = as.factor(date),
    group = date
  )) +
  geom_line(linewidth = 1) +
  geom_point(size = 1) +
  labs (
    title = "Government of Canada Securities Yield Curves in the Last 30 Days",
    x = "Maturity",
    y = "Yield (%)",
    colour = "Date"
  ) +
  scale_x_continuous(
    breaks = us_maturity,
    labels = c(
       "",
      "3M",
      "",
      "1Y",
      "2Y",
      "3Y",
      "5Y",
      "7Y",
      "10Y",
      "30Y"
    )
  ) +
  scale_y_continuous(
    breaks = seq(
      from = min(us_yield_table$yield) - 0.5,
      to = max(us_yield_table$yield) + 0.5,
      by = (max(us_yield_table$yield) - min(us_yield_table$yield)) / 10
      ),
    limits = c(
      min(us_yield_table$yield) - 0.1,
      max(us_yield_table$yield) + 0.1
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

![](yield_curve_united_states_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->
