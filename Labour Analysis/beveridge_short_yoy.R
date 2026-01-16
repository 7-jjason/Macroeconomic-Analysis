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
         date >= yearmonth("2021 Apr")) |>
  rename(Months_1 = date, u_rate = series)

# https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1410043201
job_vacancy_rate <- tsibble_cansim("v1481212147") |>
  filter(date <= yearmonth("2025 Jul"),
         date >= yearmonth("2021 Apr")) |>
  rename(Month = date, jv_rate = series)
  
unemployment_rate_short <- unemployment_rate |>
  filter(Months_1 >= yearmonth("2024 Jan")) 

job_vacancy_rate_short <- job_vacancy_rate |>
  filter(Month >= yearmonth("2024 Jan")) 

beveridge_curve_data_short <- bind_cols(unemployment_rate_short, job_vacancy_rate_short) |>
  dplyr::select(Months_1, u_rate, jv_rate) |>
  mutate(num_months = as.numeric(Months_1))

beveridge_curve_data <- bind_cols(unemployment_rate, job_vacancy_rate) |>
  dplyr::select(Months_1, u_rate, jv_rate) |>
  mutate(num_months = as.numeric(Months_1))

beveridge_curve_data_yoy <- beveridge_curve_data |>
  mutate(
    across(
      c(u_rate, jv_rate),  
      ~ .x - lag(.x, 12),
      .names = "{.col}_yoy"
    )
  ) |>
  dplyr::select(Months_1, u_rate_yoy, jv_rate_yoy) |>
  na.omit()

# can switch out short for yoy

# beveridge_curve <- 
ggplot(beveridge_curve_data_short, aes(x = u_rate, 
                                       y = jv_rate,
                                       colour = as.Date(Months_1))) +
  geom_path(linewidth = 1) +
  geom_point() +
  geom_label(aes(label = Months_1,
                 vjust = -0.3)) +
  scale_colour_viridis_c(trans = "date",
                         direction = 1) +
  scale_x_continuous(
    breaks = seq(5.8, 7.2, 0.2),
    labels = as.character(seq(5.8, 7.2, 0.2))
  ) +
  scale_y_continuous(
    breaks = seq(2.5, 3.9, 0.2),
    labels = as.character(seq(2.5, 3.9, 0.2))
  ) +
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
  

ggsave("beveridge_curve.pdf", plot = beveridge_curve, width = 14, height = 7, units = "in")
  
  
  
  
  
  
