yield_curve_continuous
================

# Initialization

``` r
rm(list = ls())
#dev.off(dev.list()["RStudioGD"])

# Load Packages
library(fpp3)         
library(cansim)       
library(fredr)         
library(lmtest)
library(ggforce)
library(stringr)
library(tidyverse)
library(scales)

# Load Functions
source("../functions/tsibble_cansim.R")
source("../functions/calculate_mode.R")
source("../functions/max_multi_join.R")
source("../functions/max_multi_plot.R")
```

# Collect and Clean Data

``` r
maturity <- c(
  2, 
  3, 
  5, 
  7, 
  10,
  12, # long-term, not necessarily 15 years - more than this squishes the graph
  1/12,
  1/6,
  1/4, 
  1/2, 
  1
)

yield_table_c <- get_cansim("10-10-0139-01") |>
  filter(
    Date >= as.Date("1980-01-01"),
    VECTOR %in% c(
      "v39063", # 1 month
      "v39064", # 2 months
      "v39065", # 3 months
      "v39066", # 6 months
      "v39067", # 1 year
      "v39051", # 2 years
      "v39052", # 3 years
      "v39053", # 5 years
      "v39054", # 7 years
      "v39055", # 10 years
      "v39056"  # long-term - I can't find 20 / 30 years bond yields
                   # from statcan or boc. capitalIQ might have something but
                   # you have to be on ualberta wifi to pull their data
                   # this vector is an avg of longer term bonds
    )
  ) |>
  dplyr::select(
    Date,
    Rates = `Financial market statistics`,
    yield = VALUE
  ) 
  
n <- nrow(yield_table_c) / length(unique(yield_table_c$Rates))
  
yield_table_c <- yield_table_c |>
  mutate(maturity = round(rep(maturity, n), 2),
         year = year(Date),
         day_of_year = yday(Date))
```

# Plot Yield Curve

``` r
ggplot() +
  geom_line(
    data = yield_table_c |> filter(year %in% c(2000:2025)),
    aes(
      x = maturity,
      y = yield,
      # If creating one plot instead of faceted, this should be Date
      colour = day_of_year,
      group = Date),
    linewidth = 1,
    alpha = 0.2) +
  geom_point(size = 1) +
  labs (
    title = "Government of Canada Securities Yield Curves",
    x = "",
    y = "",
    # If creating one plot instead of faceted, this should be Date
    colour = "Day of Year" 
  ) +
  scale_x_continuous(
    breaks = maturity,
    labels = c(
      "2Y",
      "",   # 3Y
      "5Y",
      "7Y",
      "10Y",
      "LT",
      "",   # 1M
      "",   # 2M
      "3M",
      "",   # 6M
      ""    # 1Y
    )
  ) +
  scale_y_continuous(labels = percent_format(scale = 1)) +
  # If creating one plot instead of faceted, this should be just option = "D"
  scale_colour_viridis_c(option = "D",
                         breaks = c(1, 91, 182, 274, 365),
                         labels = c("Jan", "Apr", "Jul", "Oct", "Dec")) +
  # If creating one plot instead of faceted, this should be removed
  facet_wrap(~year, scales = "free_y", ncol = 3) +
  theme_minimal() +
  theme(
    legend.title = element_blank()
  ) 
```

![](yield_curve_continuous_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->
