rm(list = ls())

setwd("/Users/josephjason/Documents/Academic/Economics/Economics 485/R")

# Load Libraries
library(tidyverse)
library(fpp3)
library(cansim)
library(fredr)
library(ggtime)
library(vars)
library(lmtest)
library(readxl)
library(viridisLite)

# Load FviridisLite# Load Functions
source("functions/tsibble_cansim.R")
source("functions/tsibble_fred.R")
source("functions/calculate_mode.R")

# https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1410028701
unemployment_rate <- tsibble_cansim("v2062815") |>
  filter(date <= yearmonth("2025 Jul"),
         date >= yearmonth("2024 Jan")) |>
  rename(Months_1 = date, u_rate = series)

# https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1410043201
job_vacancy_rate <- tsibble_cansim("v1481212147") |>
  filter(date <= yearmonth("2025 Jul"),
         date >= yearmonth("2024 Jan")) |>
  rename(Month = date, jv_rate = series)

# https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=3610043401
gdp <- tsibble_cansim("v65201210") |>
  mutate(gdp_growth_rate = (series - lag(series))/lag(series)) |>
  filter(date <= yearmonth("2025 Jul"),
         date >= yearmonth("2024 Jan")) |>
  rename(Month = date, gdp = series)

graph <- bind_cols(unemployment_rate, 
                   job_vacancy_rate,
                   gdp) |>
  dplyr::select(Months_1, u_rate, jv_rate, gdp_growth_rate)

ggplot(graph, aes(
  x = u_rate,
  y = jv_rate,
  colour = as.Date(Months_1)
)) +
  geom_point(aes(size = gdp_growth_rate)) +
  geom_path(linewidth = 1,
            aes(colour = as.Date(Months_1))) +
  geom_label(aes(label = Months_1,
                 vjust = -0.3)) +
  scale_colour_viridis_c(trans = "date",
                         direction = 1) +
  # scale_x_continuous(
  #   breaks = seq(5.8, 7.2, 0.2),
  #   labels = as.character(seq(5.8, 7.2, 0.2))
  # ) +
  # scale_y_continuous(
  #   breaks = seq(2.5, 3.9, 0.2),
  #   labels = as.character(seq(2.5, 3.9, 0.2))
  # ) +
  labs(
    x = "Unemployment Rate (%)",
    y = "Job Vacancy Rate (%)",
    title = "Beveridge Curve Relationship\nSeasonally Adjusted",
    colour = ""
  ) +
  guides(colour = guide_colourbar(reverse = TRUE)) +
  theme_minimal() +
  theme(
    legend.key.height = unit(1, "in"),
    legend.text = element_text(
      size = 15
    ),
    plot.title = element_text(
      size = 15,
      hjust = 0.46
    ),
    axis.title.x = element_text(
      size = 15,
      margin = margin(t = 15)
    ),
    axis.title.y = element_text(
      size = 15,
      margin = margin(r = 15)
    ),
    axis.text.x = element_text(
      size = 15
    ),
    axis.text.y = element_text(
      size = 15
    )
  ) 





