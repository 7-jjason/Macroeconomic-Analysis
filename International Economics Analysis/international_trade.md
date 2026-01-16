international_trade
================

# Initialization

``` r
rm(list = ls())

# Load Libraries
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
library(viridisLite)
library(ggstream)
library(ggridges)

# Load Functions
source("../functions/tsibble_cansim.R")
source("../functions/tsibble_fred.R")
source("../functions/calculate_mode.R")
```

# Collect and Clean Data

``` r
# Data Collection
start_date <- as.Date("2020-07-01")

# Collect
trade <- get_cansim("12-10-0011-01") |>
  filter(
    Date >= start_date,
    `Seasonal adjustment` == "Seasonally adjusted",
    Basis == "Balance of payments",
    Trade == "Trade Balance"
    ) |>
  dplyr::select(Date,
                Trade,
                `Principal trading partners`,
                `Trade in CAD`  = val_norm
                ) |>
  group_by(`Principal trading partners`) |>
  # Make Data Stationary
  mutate(
    `YoY Trade Growth` = `Trade in CAD` - lag(`Trade in CAD`, n = 12)
         ) |>
  filter(Date > as.Date("2023-12-01")) |>
  ungroup() 
```

    ## Accessing CANSIM NDM product 12-10-0011 from Statistics Canada

    ## Parsing data

``` r
# df_trade_ag 
trade_ag <- trade |>
  mutate(Region = case_when(
    `Principal trading partners` %in% c("Japan", "Singapore", "China",
                                        "South Korea", "Hong Kong",
                                        "India", "Taiwan", 
                                        "Indonesia") ~ "Asia-Pacific",
    `Principal trading partners` %in% c("Brazil", "Peru") ~ "Latin America",
    `Principal trading partners` %in% c("Saudi Arabia", "Algeria", "Iraq",
                                        "Türkiye") ~ "Middle East\nand North Africa",
    TRUE ~ "Other"
  )) 

# df1_singles
trade_principal <- trade |>
  mutate(Region = case_when(
    `Principal trading partners` == "All countries" ~ "All Countries",
    `Principal trading partners` == "United States" ~ "United States",
    `Principal trading partners` == "European Union" ~ "European Union",
    `Principal trading partners` == "United Kingdom" ~ "United Kingdom",
    `Principal trading partners` == "China" ~ "China",
    `Principal trading partners` == "Mexico" ~ "Mexico",
     TRUE ~ "Other")
    )
  
df_heatmap <- rbind(trade_ag, trade_principal) |>
  filter(Region != "Other") |>
  group_by(Region, Date) |>
  mutate(`Trade in CAD` = sum(`Trade in CAD`)) |>
  arrange(Region, Date) |>
  slice(n()) |>
  dplyr::select(Date,
                Region,
                `Trade in CAD`)

trade_us_world <- df_heatmap |>
  mutate(Region_2 = case_when(
    `Region` == "United States" ~ "Trade Balance with United States",
    TRUE ~ "Trade Balance with Non-United States")
  ) |>
  group_by(
    Region_2, 
    Date
    ) |> 
  summarize(`Trade in CAD` = sum(`Trade in CAD`))
```

    ## `summarise()` has grouped output by 'Region_2'. You can override using the
    ## `.groups` argument.

``` r
trade_total <- trade_us_world |>
  group_by(
    Date
    ) |>
  summarize(`Trade in CAD` = sum(`Trade in CAD`)) |>
  mutate(Group = "Total Trade Balance")

# US v. non-US
trade_pullforward <- trade |>
  mutate(Region = case_when(
    `Principal trading partners` == "United Stated" ~ "United States",
    TRUE ~ "Non-US Nations"
  ))
  
# Main Trading Partners
trade_main <- trade_principal |>
  filter(
    Region %in% c(
      "All Countries",
      "United States",
      "European Union",
      "China"
    )
  ) |>
  rename("Trade Balance" = `Trade in CAD`)
```

# Trade with Geographic Region Heatmap

``` r
ggplot(df_heatmap) +
  geom_tile(
    aes(
      x = as.character(Date),
      y = Region,
      fill = `Trade in CAD`
    ),
    colour = "white",
    linewidth = 0.05
  ) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Trade Balances\n(in billions of CAD)",
    breaks = c(-1e10, 0e00, 1e10, 2e10, 3e10),
    labels = c("- 10", "0", "10", "20", "30")
    ) +
  theme(
    panel.background = element_blank(),
    axis
  ) +
  labs(
    x = "",
    y = "",
    title = "Trade with Canada by Region/Nation,\n2024 Jan. - 2025 Sept.",
    caption = "Statistics Canada. Table 12-10-0011-01\nInternational\nmerchandise trade for all countries and by Principal\nTrading Partners, monthly (x 1,000,000)"
  ) +
  scale_y_discrete(limits = c(
    "United States",
    "China",
    "Mexico",
    "United Kingdom",
    "Latin America",
    "European Union",
    "Middle East\nand North Africa",
    "Asia-Pacific",
    "All Countries"
  )) +
  theme(
    # plot.caption = element_text(
    #   colour = "darkgrey", 
    #   hjust = 0
    #   ),
    axis.text.x = element_text(
      angle = 90,
      size = 11,
      vjust = 0.5
    ),
    axis.text.y = element_text(
      size = 11
    ),
    axis.title.y = element_text(
      size = 11
    ),
    plot.subtitle = element_text(
      size = 11
    ),
    plot.title = element_text(
      size = 16
    ),
    plot.margin = unit(c(0.25, 0.25, 0.25, 0.25), "cm"),
    panel.spacing = unit(0.25, "cm"),
    legend.margin = margin(0.25, 0.25, 0.25, 0.25, unit = "cm"),
    legend.text = element_text(
      size = 15
    ),
    legend.title = element_text(
      size = 11
    ),
    legend.position = "right",
    legend.key.height = unit(1, "cm"),
    plot.caption = element_text(hjust = 0),
    axis.ticks = element_blank()
    )
```

![](international_trade_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->
\# US v. Non-US Trade Balance Bar Chart

``` r
# plotted_2 <- 
ggplot() +
  geom_bar(
    data = trade_us_world,
    stat = "identity",
    aes(
      x = Date,
      y = `Trade in CAD`,
      fill = Region_2,
      alpha = 0.3
    )
  ) +
  geom_path(
    data = trade_total,
    linewidth = 1,
    aes(
      x = Date,
      y = `Trade in CAD`,
      colour = Group
    )
  ) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    x = "",
    y = "Trade in CAD",
    title = "Trade with Canada by Region/Nation,\n2024 Jan. - 2025 Sept.",
    caption = "Statistics Canada. Table 12-10-0011-01\nInternational merchandise trade for all countries and by\nPrincipal Trading Partners, monthly (x 1,000,000)"
  ) +
  scale_y_continuous(
    name = "Trade Balances\n(in billions of CAD)",
    breaks = c(-2e10, -1e10, 0e00, 1e10),
    labels = c("- 20",
               "- 10",
               "0",
               "10")
  ) +
  # scale_x_date(
  #   breaks = seq.Date(
  #     from = as.Date("2024-01-01"),
  #     to = as.Date("2025-08-01"),
  #     by = "3 months"
  #   ),
  #   labels = as.character(yearmonth(seq.Date(
  #     from = as.Date("2024-01-01"),
  #     to = as.Date("2025-08-01"),
  #     by = "3 months"
  #   )))
  # ) +
  theme_minimal() +
  # theme(
  #   plot.caption = element_text(colour = "darkgrey", 
  #   hjust = 0
  #   )
  # ) +
  scale_colour_brewer(name = "spectral",
                      type = "qual",
                      direction = 1) +
  theme(
    legend.title = element_blank(),
    legend.position = "top",
    plot.caption = element_text(hjust = 0),
    axis.line = element_line(colour = "darkgrey", linewidth = 0.5)
  ) +
  guides(
    alpha = "none",
    fill = guide_legend(nrow = 1, 
                        byrow = T)) 
```

![](international_trade_files/figure-gfm/unnamed-chunk-4-1.png)<!-- -->

``` r
# ggsave("trade_bar_line_plot.pdf", 
#        plot = plotted_2, 
#        width = 16,
#        height = 9,
#        units = "in")
```

# Principal Trading Partners Trade Balance Line Plot

``` r
# trade_balance <- 
ggplot() +
  geom_line(
    data = trade_main,
    aes(
      x = Date,
      y = `Trade Balance`,
      colour = Region
    ),
    linewidth = 1
  ) +
  scale_colour_viridis_d(option = "D") +
  labs(
    title = "Canada's Principal Trade Balances in CAD",
    caption = "Statistics Canada. Table 12-10-0011-01\nInternational merchandise trade for all countries and by\nPrincipal Trading Partners, monthly (x 1,000,000)",
    x = ""
  ) +
  scale_y_continuous(
    breaks = c(-5.0e+09, 0.0e+00, 5.0e+09, 1.0e+10, 1.5e+10),
    labels = as.character(c("- 5 billion",
                            "0",
                            "5 billion",
                            "10 billion",
                            "15 billion"))
  ) +
  theme_minimal() +
  theme(plot.caption = element_text(hjust = 0),
        axis.line = element_line(colour = "darkgrey", linewidth = 0.5))
```

![](international_trade_files/figure-gfm/unnamed-chunk-5-1.png)<!-- -->

``` r
# ggsave("trade_balance.png", plot = trade_balance, height = 8, width = 10, units = "in")
```
