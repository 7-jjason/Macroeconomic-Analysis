# august 2025 labour force survey public use microdata# 

Initialize
rm(list = ls())
#dev.off(dev.list()["RStudioGD"])

setwd("/Users/josephjason/Documents/Academic/Economics/Economics 485/R")

# Packages
library(tidyverse)         
library(gt)


# Functions
source("functions/calculate_mode.R")
source("functions/max_multi_join.R")
source("functions/max_multi_plot.R")

# Data Collection
# in millions of dollars and percentages
data <- read.csv("Data/income_distribution_can/36100663.csv") |>
  filter(
    GEO == "Canada",
    Characteristics %in% c("All households",
                           "Lowest income quintile",
                           "Second income quintile",
                           "Third income quintile",
                           "Fourth income quintile",
                           "Highest income quintile"),
    Income..consumption.and.savings %in% c("Household disposable income",
                                           "Adjusted household disposable income",
                                           "Household final consumption expenditure (HFCE)",
                                           "Household actual final consumption") 
  ) |>
  select(Quarter = REF_DATE,
         Statistics,
         Characteristics, 
         ics = Income..consumption.and.savings,
         value = VALUE
  ) 

disp_income <- data |>
  filter(ics == "Adjusted household disposable income",
         Statistics == "Distribution of value",
         Characteristics != "All households") |>
  group_by(Quarter) |>
  mutate(pop_share = 0.20,
         cum_pop = cumsum(pop_share),
         inc_share = value/100,
         cum_income = cumsum(inc_share),
         B = sum(cum_income*pop_share / 2),
         Quarter = as.Date(str_glue("{Quarter}-01"))) |>
  filter(Quarter >= as.Date("2023-01-01")) |>
  group_modify(~ add_row(.x, 
                         cum_pop = 0,
                         cum_income = 0,
                         .before = 1
                         ))

disp_income_q2_2025 <- disp_income |>
  ungroup() |>
  tail(6) |>
  mutate(line_colour = "Lorenz Curve\n(Cumulative Income Share)",
         fill_colour = "m",
         fill_colour_2 = "n")


# Aside - table for gini's ------------------------------------------------

# Calculating Gini Coefficient
all_ginis <- disp_income |>
  na.omit() |>
  slice_tail(n = 1) |>
  select(Quarter, B) |>
  mutate(
    A = 0.5,
    Gini = round(A / (A + B), 4),
    Gini_text = str_glue("Gini = {Gini}")
    ) |>
  as.data.frame()
  
all_ginis[, c(1, 4)] |>
  gt() |>
  tab_header(
    title = "Gini Coefficients as a Measure of Wealth Inequality",
    subtitle = "Canada, Q1 2023 - Q2 2025"
  ) |>
  tab_options(
    table.font.size = 15,
    heading.background.color = "lightblue"
  ) |>
  cols_align(
    align = "left",
    columns = everything()
  )

# return from aside -------------------------------------------------------

A = 1*1*1/2
B <- disp_income_q2_2025 |>
  tail(1)
gini <- A / (A + B$B)

# Distributional Consumption

hh_consumption <- data |>
  mutate(Quarter = as.Date(str_glue("{Quarter}-01"))) |>
  filter(
    Quarter >= as.Date("2023-01-01"),
    Statistics == "Distribution of value",
    Characteristics != "All households",
    ics == "Household actual final consumption"
  ) |>
  group_by(Quarter) |>
  mutate(pop_share = 0.20,
         cum_pop = cumsum(pop_share),
         exp_share = value/100,
         cum_exp = cumsum(exp_share)) |>
  group_modify(~ add_row(.x,
                         cum_pop = 0,
                         cum_exp = 0,
                         .before = 1)) |>
  ungroup() |>
  tail(6) |>
  mutate(line_colour = "Cumulative Consumption Share")

# try to merge disp_income and hh_consumption - calculate stats for ALL
# then pivot_longer and plot by group

# Plot Graph

ggplot(disp_income_q2_2025,
       aes(x = cum_pop,
           y = cum_income,
           colour = line_colour)) + 
  geom_ribbon(
    aes(
      ymin = cum_income,
      ymax = cum_pop,
      fill = fill_colour
    ),
    alpha = 0.5
  ) + 
  geom_ribbon(
    aes(
      ymin = 0,
      ymax = cum_income,
      fill = fill_colour_2
    ),
    alpha = 0.5
  ) +
  geom_line(linewidth = 1,
            aes(colour = line_colour)) +
  geom_point() +
  geom_text(aes(label = cum_income,
                hjust = -0.3),
            colour = "black") +
  geom_abline(slope = 1, 
              intercept = 0,
              linetype = "dashed",
              colour = "blue",
              linewidth = 1.5
              ) +
  geom_text(
    aes(
      x = 0.7,
      y = 0.2,
      label = paste("Gini = ", (round(gini, 3)))
    ),
    colour = "black"
  ) +
  geom_line(
    data = hh_consumption,
    aes(x = cum_pop,
        y = cum_exp,
        colour = line_colour),
    linetype = "dashed",
    linewidth = 1.5
  ) +
  scale_x_continuous(
    breaks = seq(0,1,0.2),
    labels = as.character(seq(0,1,0.2)),
    expand = c(0,0)
  ) +
  scale_y_continuous(
    breaks = seq(0,1,0.1),
    labels = as.character(seq(0,1,0.1)),
    expand = c(0,0)
  ) +
  scale_colour_manual(
    name = "line_colour",
    values = c("Lorenz Curve\n(Cumulative Income Share)" = "brown",
               "Cumulative Consumption Share" = "red")
  ) +
  # scale_fill_manual(
  #   name = "fill_colour",
  #   values = c("m" = "yellow")
  # ) +
  scale_fill_manual(
    name = "fill_colour_2",
    values = c("n" = "lightblue")
  ) +
  labs(
    title = "Lorenz Curve with Gini Coefficient, 2025 Q2",
    x = "Cumulative Population Share",
    y = "Cumulative Income Share / Cumulative Expenditure Share"
  ) +
  theme_minimal() +
  theme(
    legend.title = element_blank()
  )

# have arrows as a legend




















