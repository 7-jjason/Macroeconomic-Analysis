yield_curve
================

# Initialization

``` r
rm(list = ls())
#dev.off(dev.list()["RStudioGD"])

# Load Packages      
library(cansim) 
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
source("../functions/tsibble_cansim.R")
source("../functions/calculate_mode.R")
source("../functions/max_multi_join.R")
```

# Collect and Clean Data

``` r
dates <- c(
  "2025-01-01",
  # "2025-02-01",
  # "2025-03-01",
  "2025-04-01",
  # "2025-05-01",
  # "2025-06-01",
  "2025-07-01",
  "2025-08-01",
  "2025-09-01",
  "2025-10-01",
  "2025-11-01")

n <- length(dates)

maturity <- c(
  2, 
  3, 
  5, 
  7, 
  10,
  15, # long-term, not necessarily 15 years - more than this squishes the graph
  1/12,
  1/6,
  1/4, 
  1/2, 
  1
)

yield_table <- get_cansim("10-10-0122-01") |>
  filter(
    Date %in% as.Date(dates),
    VECTOR %in% c(
      "v122529", # 1 month
      "v122554", # 2 months
      "v122531", # 3 months
      "v122532", # 6 months
      "v122533", # 1 year
      "v122538", # 2 years
      "v122539", # 3 years
      "v122540", # 5 years
      "v122542", # 7 years
      "v122543", # 10 years
      "v122544"  # long-term - I can't find 20 / 30 years bond yields
                   # from statcan or boc. capitalIQ might have something but
                   # you have to be on ualberta wifi to pull their data
                   # this vector is an avg of longer term bonds
    )
  ) |>
  dplyr::select(
    Date,
    Rates,
    yield = VALUE
  ) |>
  mutate(
    maturity = round(rep(maturity, n), 2)
  )
```

    ## Accessing CANSIM NDM product 10-10-0122 from Statistics Canada

    ## Parsing data

# Plot Yield Curve

``` r
ggplot(
  yield_table,
  aes(
    x = maturity,
    y = yield,
    colour = as.factor(Date),
    group = Date
  )) +
  geom_line(linewidth = 1) +
  geom_point(size = 1) +
  labs (
    title = "Government of Canada Securities Yield Curves Across 2025",
    x = "Maturity",
    y = "Yield (%)",
    colour = "Date"
  ) +
  scale_x_continuous(
    breaks = maturity,
    labels = c(
      "2Y",
      "3Y",
      "5Y",
      "7Y",
      "10Y",
      "LT",
      "",
      "",
      "3M",
      "",
      "1Y"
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
  theme_minimal() 
```

![](yield_curve_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

Because of the dip during the shortest maturities, it seems that
investors expect the Bank of Canada to soon cut the interest rate. It
occurs again at 3 years, suggesting there’s reason for shorter returns
compounding between 2 years and 3. Investors are locking in rates before
they expect these cuts to occur, and before those higher yields are
arbitraged out.
