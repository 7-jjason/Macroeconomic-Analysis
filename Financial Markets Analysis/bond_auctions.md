bond_auctions
================

# Initialization

``` r
# Load Packages
library(tidyverse)
```

    ## ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ## ✔ dplyr     1.1.4     ✔ readr     2.1.5
    ## ✔ forcats   1.0.0     ✔ stringr   1.5.2
    ## ✔ ggplot2   4.0.0     ✔ tibble    3.3.0
    ## ✔ lubridate 1.9.4     ✔ tidyr     1.3.1
    ## ✔ purrr     1.1.0     
    ## ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ## ✖ dplyr::filter() masks stats::filter()
    ## ✖ dplyr::lag()    masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
library(tsibble)
```

    ## Registered S3 method overwritten by 'tsibble':
    ##   method               from 
    ##   as_tibble.grouped_df dplyr
    ## 
    ## Attaching package: 'tsibble'
    ## 
    ## The following object is masked from 'package:lubridate':
    ## 
    ##     interval
    ## 
    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, union

``` r
library(jsonlite)
```

    ## 
    ## Attaching package: 'jsonlite'
    ## 
    ## The following object is masked from 'package:purrr':
    ## 
    ##     flatten

``` r
library(viridis)
```

    ## Loading required package: viridisLite

``` r
library(fredr)
library(cansim)

# Load Functions
source("../Functions/tsibble_fred.R")
source("../Functions/tsibble_cansim.R")
# Set API Key
source("../Other Files/fred_api_key.R")
```

\#Collect Data

``` r
# Bond auctions
bond_auctions <- fromJSON("https://www.bankofcanada.ca/valet/observations/group/AUC_BOND/json")
# TBill auctions
tbill_auctions <- fromJSON("https://www.bankofcanada.ca/valet/observations/group/AUC_TBILL/json")
# Addresses short-term cash-flow needs outside the regular auction schedule
cmb_auctions <- fromJSON("https://www.bankofcanada.ca/valet/observations/group/AUC_TBILL_C/json")
# Uncertainty index
uncert2 <- tsibble_fred("CANEPUINDXM", name = "uncertainty")
# BoC Policy Target Rate
overnight <- tsibble_cansim("v39050", name = "overnight")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

# Clean Data

``` r
# Pull Bond Data
bond <- bond_auctions[[4]] |>
  mutate(across(where(is.data.frame), ~ .x$v)) |>
  group_by(AUC_BOND_AUCTION_DATE, AUC_BOND_TERM_YEARS) |>
  reframe(VOLUME = sum(as.numeric(AUC_BOND_AMOUNT), na.rm = T),
          YIELD = mean(as.numeric(AUC_BOND_AVG_YIELD), na.rm = T),
          PRICE = mean(as.numeric(AUC_BOND_AVG_PRICE), na.rm = T),
          OUTSTANDING = mean(as.numeric(AUC_BOND_OUTSTANDING_AFTER), na.rm = T),
          # 
          TAILS = mean(as.numeric(AUC_BOND_TAIL), na.rm = T)) |> 
  na.omit() |>
  arrange(AUC_BOND_TERM_YEARS) |>
  ungroup() |>
  pivot_longer(
    cols = c(VOLUME, YIELD, PRICE, OUTSTANDING, TAILS),
    names_to = "VARIABLE",
    values_to = "VALUE"
  ) |>
  mutate(AUC_BOND_TERM_YEARS = factor(AUC_BOND_TERM_YEARS, 
                                      levels = c("2", "3", "5", "10", "30")),
         VARIABLE = factor(VARIABLE, 
                           levels = c("VOLUME", "PRICE", "YIELD", "OUTSTANDING", "TAILS")))

# Pull TBill Data
tbill <- tbill_auctions[[4]] |>
  mutate(across(where(is.data.frame), ~ .x$v)) |>
  group_by(AUC_TBILL_AUCTION_DATE, AUC_TBILL_TERM_DAYS) |>
  reframe(VOLUME = sum(as.numeric(AUC_TBILL_AMOUNT), na.rm = T),
          YIELD = mean(as.numeric(AUC_TBILL_AVG_YIELD), na.rm = T),
          PRICE = mean(as.numeric(AUC_TBILL_AVG_PRICE), na.rm = T),
          OUTSTANDING = mean(as.numeric(AUC_TBILL_OUTSTANDING_AFTER), na.rm = T),
          # for multiple‐price auctions, the difference between the highest
          # accepted yield and the average yield of the auction). Tail is 
          # generally below 1 basis point for most products covered in this 
          # report, reflecting the relatively high liquidity of Government of 
          # Canada debt obligations and indicating an overall high level of 
          # effectiveness of these auctions.
          TAILS = mean(as.numeric(AUC_TBILL_TAIL), na.rm = T)) |> 
  na.omit() |>
  arrange(AUC_TBILL_TERM_DAYS) |>
  ungroup() |>
  pivot_longer(
    cols = c(VOLUME, YIELD, PRICE, OUTSTANDING, TAILS),
    names_to = "VARIABLE",
    values_to = "VALUE"
  ) |>
  mutate(VARIABLE = factor(VARIABLE, 
                           levels = c("VOLUME", "PRICE", "YIELD", "OUTSTANDING", "TAILS")),
         AUC_TBILL_TERM_DAYS = factor(AUC_TBILL_TERM_DAYS,
                                      levels = unique(AUC_TBILL_TERM_DAYS) |>
                                        as.numeric() |>
                                        sort() |>
                                        as.character()))
# Pull Money Bill Data
cmb <- cmb_auctions[[4]] |>
  mutate(across(where(is.data.frame), ~ .x$v)) |>
  group_by(AUC_TBILL_C_AUCTION_DATE) |>
  reframe(VOLUME = sum(as.numeric(AUC_TBILL_C_AMOUNT), na.rm = T),
          YIELD = mean(as.numeric(AUC_TBILL_C_AVG_YIELD), na.rm = T),
          PRICE = mean(as.numeric(AUC_TBILL_C_AVG_PRICE), na.rm = T),
          OUTSTANDING = mean(as.numeric(AUC_TBILL_C_OUTSTANDING_AFTER), na.rm = T),
          # for multiple‐price auctions, the difference between the highest
          # accepted yield and the average yield of the auction). Tail is 
          # generally below 1 basis point for most products covered in this 
          # report, reflecting the relatively high liquidity of Government of 
          # Canada debt obligations and indicating an overall high level of 
          # effectiveness of these auctions.
          TAILS = mean(as.numeric(AUC_TBILL_C_TAIL), na.rm = T)) |> 
  na.omit() |>
  ungroup() |>
  pivot_longer(
    cols = c(VOLUME, YIELD, PRICE, OUTSTANDING, TAILS),
    names_to = "VARIABLE",
    values_to = "VALUE"
  ) |>
  mutate(VARIABLE = factor(VARIABLE, 
                           levels = c("VOLUME", "PRICE", "YIELD", "OUTSTANDING", "TAILS")))
```

# Plot Data

``` r
filterDate <- as.Date("2020-01-01")

# Plot Bond Data
ggplot() +
  geom_path(
    data = bond |> filter(AUC_BOND_AUCTION_DATE >= filterDate),
    aes(
      x = as.Date(AUC_BOND_AUCTION_DATE),
      y = VALUE,
      colour = AUC_BOND_TERM_YEARS,
      group = AUC_BOND_TERM_YEARS
    )
  ) +
  labs(
    title = "Canadian Bond Auctions by Maturity (Years)",
    x = "",
    y = ""
  ) +
  facet_wrap(VARIABLE ~ AUC_BOND_TERM_YEARS, 
             scales = "free_y",
             ncol = 5) +
  theme_minimal() +
  scale_colour_viridis_d(option = "D") +
  theme(
    legend.title = element_blank(),
    legend.position = "top",
    axis.line = element_line(colour = "darkgrey",
                             linewidth = 0.5),
    axis.text.x = element_text(angle = 90,
                               vjust = 0.5)
  ) 
```

![](bond_auctions_files/figure-gfm/unnamed-chunk-4-1.png)<!-- -->

``` r
# Plot TBill Data
ggplot() +
  geom_path(
    data = tbill |> filter(AUC_TBILL_AUCTION_DATE >= filterDate),
    aes(
      x = as.Date(AUC_TBILL_AUCTION_DATE),
      y = VALUE,
      colour = AUC_TBILL_TERM_DAYS,
      group = AUC_TBILL_TERM_DAYS
    )
  ) +
  labs(
    title = "Canadian TBill Auctions by Maturity (Days)",
    x = "",
    y = ""
  ) +
  facet_wrap(~VARIABLE, 
             scales = "free_y",
             ncol = 1) +
  scale_colour_viridis_d(option = "D") +
  theme_minimal() +
  theme(
    legend.title = element_blank(),
    legend.position = "top",
    axis.line = element_line(colour = "darkgrey",
                             linewidth = 0.5),
    axis.text.x = element_text(angle = 90,
                               vjust = 0.5)
  ) +
  guides(colour = guide_legend(nrow = 1))
```

![](bond_auctions_files/figure-gfm/unnamed-chunk-4-2.png)<!-- -->

``` r
# Plot CMB Data
ggplot() +
  geom_path(
    data = cmb |> filter(AUC_TBILL_C_AUCTION_DATE >= filterDate),
    aes(
      x = as.Date(AUC_TBILL_C_AUCTION_DATE),
      y = VALUE,
      colour = VARIABLE
    )
  ) +
  labs(
    title = "Canadian CMB Auctions",
    x = "",
    y = ""
  ) +
  facet_wrap(~VARIABLE, 
             scales = "free_y",
             ncol = 1) +
  scale_colour_viridis_d(option = "D", 
                         begin = 0.7, 
                         end = 0.7) +
  theme_minimal() +
  theme(
    legend.title = element_blank(),
    legend.position = "none",
    axis.line = element_line(colour = "darkgrey",
                             linewidth = 0.5),
    axis.text.x = element_text(angle = 90,
                               vjust = 0.5)
  ) 
```

![](bond_auctions_files/figure-gfm/unnamed-chunk-4-3.png)<!-- -->

``` r
# Plot Overnight Rate and Uncertainty Index for Reference
scaling_fct <- 1000

ggplot() +
  geom_path(
    data = uncert2 |> filter(as.Date(date) >= filterDate),
    aes(
      x = as.Date(date),
      y = uncertainty / scaling_fct,
      colour = "uncertainty"
    ) 
  ) +
  geom_point(
    data = overnight |> filter(as.Date(date) >= filterDate),
    aes(
      x = as.Date(date),
      y = overnight,
      colour = "overnight"
    )
  ) +
  labs(
    title = "Uncertainty Index and Overnight Rate",
    x = "",
    y = "Overnight Money Market Rate"
  ) +
  scale_colour_viridis_d(option = "D") +
  scale_y_continuous(
    name = "Overnight Money Markey Rate",
    breaks = seq(0, 5, 0.5),
    sec.axis = sec_axis(~.*scaling_fct, "Uncertainty Index")
  ) +
  theme_minimal() +
  theme(
    legend.title = element_blank(),
    legend.position = "top",
    axis.line = element_line(colour = "darkgrey",
                             linewidth = 0.5),
    axis.text.x = element_text(angle = 90,
                               vjust = 0.5)
  ) 
```

![](bond_auctions_files/figure-gfm/unnamed-chunk-4-4.png)<!-- -->

Note: volume and outstanding are in millions of CAD.

- Volume and price have a positive relationship by construction.

- Price and yield have an inverse relationship.

- Yield and tails have a positive relationship.

- Volume and outstanding have a positive relationship.

- Tails are inversely related with volume and outstanding.

- Why are there segmented lines in volume and outstanding? And why
  aren’t they positively related line the rest of volume and
  outstanding.

- We can see how the overnight rate propagates through these auctions;
  however, the uncertainty index seems to only capture political
  uncertainty, and not the future uncertainty associated with elevated
  inflation. How valid is this uncertainty index?
