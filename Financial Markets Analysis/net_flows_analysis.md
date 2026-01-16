net_flows_analysis
================

# Initialize

``` r
rm(list = ls())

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
library(cansim)
library(ggtime)
```

    ## Registered S3 methods overwritten by 'ggtime':
    ##   method           from      
    ##   autolayer.tbl_ts fabletools
    ##   autoplot.dcmp_ts fabletools
    ##   autoplot.tbl_ts  fabletools

``` r
library(scales)
```

    ## 
    ## Attaching package: 'scales'
    ## 
    ## The following object is masked from 'package:purrr':
    ## 
    ##     discard
    ## 
    ## The following object is masked from 'package:readr':
    ## 
    ##     col_factor

``` r
library(fredr)

# Load Functions
source("../functions/tsibble_cansim.R")
source("../functions/tsibble_fred.R")
source("../functions/calculate_mode.R")
# Load API Key
source("../Other Files/fred_api_key.R")
```

# Data Collection and Cleaning

``` r
startDate <- "2024-01-01"

# Uncertainty Index
uncert <- tsibble_fred("CANEPUINDXM") |>
  filter(date >= yearmonth(startDate)) 

# Financial Net Flows of Canada
all_fin <- get_cansim("36-10-0028-01") |>
  select(
    Date,
    `Type of instrument and issuer`,
    `Summary of transactions`,
    VALUE,
    val_norm
    ) |>
  filter(
    Date >= as.Date(yearmonth(startDate) - 12),
    `Summary of transactions` == "Net flows"
  ) |>
  group_by(`Type of instrument and issuer`) |>
  arrange(`Type of instrument and issuer`, Date) |>
  mutate(VALUE = difference(VALUE, lag = 12)) |>
  dplyr::select(!c(val_norm)) |> 
  ungroup() |>
  na.omit()
```

    ## Accessing CANSIM NDM product 36-10-0028 from Statistics Canada

    ## Parsing data

``` r
# Get Money Market Instruments and Bonds for Gov't and Corp.
mm_bonds <- all_fin |>
  filter(`Type of instrument and issuer` %in% c("Canadian money market instruments, governments",
                                                "Canadian money market instruments, corporations",
                                                "Canadian bonds, governments",
                                                "Canadian bonds, corporations",
                                                "Canadian equity and investment fund shares"),
         Date > as.Date(yearmonth(startDate) - 1)) |>
  mutate(
    Party = case_when(
      `Type of instrument and issuer` %in% c(
        "Canadian money market instruments, governments",
        "Canadian bonds, governments") ~ "Government Debt Securities",
      `Type of instrument and issuer` %in% c(
        "Canadian money market instruments, corporations",
        "Canadian bonds, corporations") ~ "Corporate Debt Securities",
        TRUE ~ "Canadian Equity and Investment\nFund Shares"
      )
    ) |>
  group_by(Date, Party) |>
  mutate(VALUE = sum(VALUE)) |>
  slice_head() |>
  dplyr::select(Date, Party, VALUE)

# Domestic Fund Flows
secur <- all_fin |>
  filter(
    `Type of instrument and issuer` %in% c(
      "Canadian securities",
      "Foreign securities"),
  Date > as.Date(yearmonth(startDate) - 1)) |>
  group_by(Date) |>
  pivot_wider(
    names_from = `Type of instrument and issuer`,
    values_from = VALUE
  ) |>
  mutate(
    `Net Capital Flows` = `Canadian securities` - `Foreign securities`,
    group = "Net Capital Flows"
    ) |>
  dplyr::select(
    Date, 
    `Summary of transactions`, 
    `Net Capital Flows`)

# Foreign Fund Flows
foreign <- all_fin |>
  filter(
    `Type of instrument and issuer` %in% c(
      "Foreign debt securities",
      "Foreign equity and investment fund shares"
    ),
    Date > as.Date(yearmonth(startDate) - 1)
  ) |>
  mutate(VALUE = -VALUE,
         `Type of instrument and issuer` = case_when(
           `Type of instrument and issuer` == "Foreign debt securities" ~
             "Foreign Debt Securities",
           `Type of instrument and issuer` == "Foreign equity and investment fund shares" ~
             "Foreign Equity and Investment\nFund Shares"
         )) |>
  group_by(Date) 
```

# Plot Canadian Financial Net Flows

``` r
ggplot() +
  geom_bar(data = mm_bonds,
           aes(x = Date - 5, y = VALUE, fill = Party),
           position = "stack", stat = "identity", width = 10) +
  geom_bar(data = foreign,
           aes(x = Date + 5, y = VALUE, fill = `Type of instrument and issuer`),
           position = "stack", stat = "identity", width = 10) +
  geom_point(data = secur,
             aes(x = Date, y = `Net Capital Flows`),
             size = 2, colour = "black") +
  geom_line(data = secur,
            aes(x = Date, y = `Net Capital Flows`, linetype = "Net Flows"),
            linewidth = 1, colour = "black") +
  geom_point(data = uncert,
             aes(x = date, y = series * 20),
             size = 2, colour = "#FDAE61") +
  geom_line(data = uncert,
            aes(x = date, y = series * 20,
                linetype = "Economic Uncertainty Index",
                group = "Economic Uncertainty Index"),
            linewidth = 1, colour = "#FDAE61") +
  geom_hline(yintercept = 0, linetype = "dashed") +
  scale_y_continuous(name = "(-) - Outflow | (+) - Inflow\n(YoY Change in millions CAD)",
                     sec.axis = sec_axis(~./20, name = "Economic Uncertainty Index"),
                     labels = scales::label_currency(prefix = "$")) +
  scale_x_yearmonth(date_breaks = "1 month", date_labels = "%Y\n%b",
                    limits = c(as.Date("2024-01-01"), as.Date("2025-12-01")),
                    expand = c(0.01, 0.01)) +
  scale_fill_brewer(type = "div", palette = "Set3") +
  scale_linetype_manual(
    name = NULL,  # remove "linetype" header but keep legend
    values = c("Economic Uncertainty Index" = "dashed",
               "Net Flows" = "solid")
  ) +
  labs(title = "Canadian Net Flows of Securities, as of December 2025",
       x = NULL, 
       caption = "Statistics Canada. FRED.\n(December 2025).") +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    legend.title = element_blank(),
    legend.text = element_text(size = 10),
    axis.title.y.right = element_text(margin = margin(0, 0, 0, 13)),
    axis.text.y.right = element_text(hjust = 0.5),
    axis.text.y.left = element_text(hjust = 0.5),
    axis.text.x = element_text(vjust = 0.5),
    axis.line = element_line(color = "darkgrey", linewidth = 0.5),
    plot.caption = element_text(hjust = 1, colour = "darkgrey"),
    plot.title = element_text(size = 14),
    legend.key.width = unit(1, "cm")
  ) +
  guides(fill = guide_legend(nrow = 2, byrow = TRUE),
         linetype = guide_legend(nrow = 2, byrow = TRUE))
```

![](net_flows_analysis_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

- When uncertainty increases, net flows just barely lag behind and
  increase before decreasing. Explore this further, but on the surface
  level it suggests that when uncertainty increases, investment
  increases to take advantage of increased volatility, but eventually
  investors move away from that uncertainty. Or, is it that investments
  lag behind the uncertainty because of contracts and nominal
  rigidities, where uncertainty has happened to increase as investment
  has also increased, before investors see the heightened uncertainty
  and deviate from it?
- Either way, there is a pattern here that suggests uncertainty is an
  inverse and forward-looking indicator for net flows by 0
  (contemporaneous relationship) - 3 months.
- Domestic and foreign investment into Canadian equity and investment
  fund shares trends negatively with the uncertainty index.
- Domestic investment into Canadian corporate and government debt
  securities trends negatively with the uncertainty index, while foreign
  investment into corporate and government debt securities trends
  positively with the uncertainty index.
- Domestic investment sees less opportunity than foreign investment as
  uncertainty increases.
- Investment into equities and investment fund shares are favored over
  debt securities as uncertainty rises. As uncertainty has increased,
  the Bank of Canada has decreased the policy target rate to decrease
  the opportunity cost of investment, and thus, to increase the amount
  of investment into equities and the amount of economic growth.
