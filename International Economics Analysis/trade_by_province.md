trade_by_province
================

# Initialize

``` r
rm(list = ls())

#Load Packages
library(tidyverse)
library(cancensus)
library(sf)
library(cansim)
library(viridisLite)
```

# Collect and Clean Data

``` r
trade <- get_cansim("12-10-0175-01") 

trade_cl <- trade |>
  filter(
    Date >= as.Date("2025-01-01"),
    GeoUID %in% c("10", "11", "12", "13", "24", "35",
                  "46", "47", "48", "59", "60", "61", "62")
  ) |>
  dplyr::select(Date,
                GEO,
                GeoUID,
                Trade,
                Value = val_norm,
                NAPCS = `North American Product Classification System (NAPCS)`) |>
  mutate(
    NAPCS = case_when(
      NAPCS == "Total of all merchandise" ~ "Total Trade",
      NAPCS == "Energy products" ~ "Trade of Energy Products",
      TRUE ~ "Other Trade"
      )
    ) |>
  group_by(GEO, 
           Trade, 
           NAPCS) |>
  mutate(Value = sum(Value)) |>
  slice_head() |>
  pivot_wider(
    names_from = Trade,
    values_from = Value
  ) |>
  mutate(`Trade Balance` = `Domestic export` - Import,) |>
  dplyr::select(GEO,
                GeoUID,
                `Trade Balance`)
```

# Get Canadian Geography Data

``` r
options(cancensus.api_key='CensusMapper_133cc0037fc8a8593d2d76d8a2e0560b')

canada_map <- get_census(
  dataset = "CA21",
  regions = list("PR" = c("62","61","60","59","48","47",
                   "46","35","24","10","13","12","11")),
  labels = "detailed",
  level = "PR",
  geo_format = "sf",
  use_cache = TRUE
)
```

    ## Downloading: 7.6 kB     Downloading: 7.6 kB     Downloading: 32 kB     Downloading: 32 kB     Downloading: 72 kB     Downloading: 72 kB     Downloading: 80 kB     Downloading: 80 kB     Downloading: 85 kB     Downloading: 85 kB     Downloading: 85 kB     Downloading: 85 kB     Downloading: 120 kB     Downloading: 120 kB     Downloading: 170 kB     Downloading: 170 kB     Downloading: 170 kB     Downloading: 170 kB     Downloading: 270 kB     Downloading: 270 kB     Downloading: 290 kB     Downloading: 290 kB     Downloading: 290 kB     Downloading: 290 kB

``` r
canada_map <- canada_map |>
  dplyr::select(`Shape Area`,
                GeoUID,
                name,
                geometry)
```

# Join Trade Data to Geography Data

``` r
mapping <- canada_map |>
  left_join(trade_cl,
            by = "GeoUID") 
```

# Plot

``` r
# trade_by_province <- 
ggplot(mapping) +
  geom_sf(aes(
    fill = `Trade Balance`
  )) +
  scale_fill_viridis_c(
    option = "D",
    name = "",
    limits = c(-3.6e+11, 2.5e+11),
    breaks = c(-3e+11, -2e+11, -1e+11, 0e+00, 1e+11, 2e+11),
    labels = c("-300B", "-200B", "-100B", " 0", " 100B", " 200B")
  ) +
  facet_wrap(
    ~ NAPCS
    ) +
  labs(
    title = "Canadian Trade Balance in Billions of CAD\nby Province/Territory, Jan. - Oct. 2025",
    caption = "Statistics Canada. Table 12-10-0175-01.\nInternational merchandise trade by province,\ncommodity, and principal trading partners (x 1,000)."
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_blank(),
    axis.text.y = element_blank(),
    axis.ticks = element_blank(),
    plot.title = element_text(
      size = 16
    ),
    strip.text = element_text(
      size = 11,
     # face = "bold",
      lineheight = 1
    ),
    plot.caption = element_text(
      colour = "darkgrey",
      hjust = 0
    ),
    legend.position = "right",
    legend.key.height = unit(0.75, "cm"),
    legend.title = element_text(
      size = 11
    ),
    legend.text = element_text(
      size = 11,
      vjust = 0.1
    ),
    plot.caption.position = "plot",
    plot.margin = unit(c(0.25, 0.25, 0.25, 0.25), "cm"),
    panel.spacing = unit(0.25, "cm")
  ) 
```

![](trade_by_province_files/figure-gfm/unnamed-chunk-5-1.png)<!-- -->

``` r
# trade_by_province
# 
# ggsave("trade_by_province.pdf", plot = trade_by_province, width = 14, height = 5.5, units = "in")
```
