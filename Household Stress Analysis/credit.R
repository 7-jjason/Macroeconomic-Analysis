###############################################################################
### Initialize ###
###############################################################################

rm(list = ls())

setwd('/Users/josephjason/Documents/Academic/Economics/Economics 485/R/Macro')

# Load Packages
library(tidyverse)
library(tsibble)
library(tsibbledata)
library(fable)
library(fabletools)
library(caret)
library(viridis)
library(plotly)
library(fpp3)
library(cansim)
library(fredr)
library(gridExtra)
library(stringr)
library(tidymodels)

# Load Functions
source("Functions/tsibble_cansim.R")
source("Functions/tsibble_fred.R")
source("Functions/calculate_mode.R")
source("Functions/max_multi_join.R")
source("Functions/max_multi_plot.R")
source("Functions/nin.R")

###############################################################################
### Notes ###
###############################################################################


###############################################################################
### Load and Clean Data ###
###############################################################################

# Load Credit liabilities of private non-financial corporations (x $1,000,000) 
# data; monthly; STATCAN
nonfin_credit_liab <- get_cansim("36-10-0640-01") |>
  filter(
    Seasonality == "Seasonally adjusted data"
  ) |>
  select(
    Date,
    `Credit liabilities of private non-financial corporations`,
    VECTOR,
    VALUE,
    val_norm,
    `Hierarchy for Credit liabilities of private non-financial corporations`
  ) 
nonfin_credit_liab <- nonfin_credit_liab |>
  mutate(
    Group = rep(seq(1, 42, 1), nrow(nonfin_credit_liab)/42)
  )

# Load Credit assets of the financial corporations sector (x $1,000,000) data;
# monthly; STATCAN
financial_credit_assets <- get_cansim("36-10-0641-01") |>
  filter(
    Seasonality == "Seasonally adjusted data"
  ) |>
  select(
    Date,
    `Credit assets of the financial corporations sector`,
    VALUE,
    val_norm,
    VECTOR,
    `Hierarchy for Credit assets of the financial corporations sector`
  )
financial_credit_assets <- financial_credit_assets |>
  mutate(
    Group = rep(seq(1, 9, 1), nrow(financial_credit_assets)/9)
  )

# Load Credit liabilities of households (x $1,000,000) data; monthly; STATCAN
household_credit_liab <- get_cansim("36-10-0639-01") |>
  filter(
    Seasonality == "Seasonally adjusted data",
    `Credit liabilities of households` %in% c(
      "Credit cards",
      "Of which: Auto loans",
      "Lines of credit",
      "Mortgage loans",
      "Total credit liabilities of households",
      "Of which: real estate secured lending"
    )
  ) |>
  select(
    Date,
    `Credit liabilities of households`,
    VALUE,
    val_norm,
    VECTOR,
    `Hierarchy for Credit liabilities of households`
  ) 

# Load Wages, salaries and employers' social contributions (x $1,000) data;
# monthly; STATCAN
earnings <- get_cansim("36-10-0205-01") |>
  filter(
    `Seasonal adjustment` == "Seasonally adjusted",
    GEO == "Canada"
  ) |>
  select(
    Date,
    Sector,
    VECTOR,
    VALUE,
    val_norm, 
    `Hierarchy for Sector`
  ) 

###############################################################################
### Plot Data ###
###############################################################################

ggplot(household_credit_liab |>
         filter(Date > as.Date("1990-01-01")),
       aes(
         x = Date,
         y = val_norm,
         colour = `Credit liabilities of households`,
         group = `Credit liabilities of households`
       )) +
  geom_path() 
  #facet_wrap(~Sector)


###############################################################################
### Earnings ###
###############################################################################

# Unremarkable

###############################################################################
### Financial Credit Assets ###
###############################################################################

# Unremarkable

###############################################################################
### Household credit liabilities findings ###
###############################################################################

# lines of credit and non-mortgage loans are both increasing after post-covid
#   dips.

# chartered banks residential mortgage loans increased at the beginning of 2025

# non-banks mortgage loans dropped at the beginning of 2025 heavily before
#    slow growth - trust and mortgage loan companies are still below previous levels

# mortgage loans and non-residential mortgages have decreased across all channels
#    since 2022 --> filter(Group %in% 31:35)

# in 2025, home equity lines of credit had da small spike

###############################################################################
### Non-financial corporation credit liabilities findings ###
###############################################################################

# bankers acceptances dropped to 0 across the first 6 months of 2024

# government ==> non-bankks ==> non-mortgage loans increased in covid and
#   decreasaed by half at the beginning of 2024

# non-banks ==> non-mortgage loans took a small decrease at the same time

# non-mortgage loans and chartered banks ==> non-mortgage loan growth has 
#   decelerated since mid 2023 from steeper growth since covid. it is now below
#   pre-covid path

# non-bank financial corporations ==> non-banks ==> non-mortgage loans and
#   other financial corporations n.e.i ==> non-bank financial corporations ==> 
#   non-banks both have had significant growth post 2008 gfc, at the same rate 
#   as before.

# financial vehicle corporations engaged in securitization ==> non-bank 
#   financial corporations ==> non-banks decreased heavily post gfc, but has
#   slowly risen since then

# residential loans, chartered banks ==> residential, other lenders ==> non-banks 
#   ==> non-mortgage loans, of which: non-residents all trend similarly upward,
#   but residential variables are much smoother - all trend steadily upward

# mortgage loans trend steadily upwward - steeper slope than previous point

# trust companies and mortgage loan companies are providing fewer
#    mortgage loans since mid 2024, this has flattened in 2025

# residential loans and mortgage loans steadily increase

# debt securities had more than normal steady growth into 2025
#   that is, it was less volatile in 2024 than previous (at least until 2015)

# total credit liabilities of private non-financial corporations 
#   took a decline before growing again in 2025
















