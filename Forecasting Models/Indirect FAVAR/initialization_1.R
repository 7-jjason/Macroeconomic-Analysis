# #############################################################################
# # Principal Component Analysis # 
# #############################################################################
# #############################################################################
# # Notes # 
# #############################################################################

# Developed using: 
# https://www.iro.umontreal.ca/~pift6080/H08/documents/papers/pca_tutorial.pdf
# https://www.princeton.edu/~mwatson/papers/Stock_Watson_JBES_2002.pdf

# #############################################################################
# # Initialization # 
# #############################################################################

rm(list = ls())
setwd("/Users/josephjason/Documents/Forecasting/R/projects/Macroeconomic Analysis/Forecasting Models/DFVAR_1")

# Load Libraries
library(tsibble)
library(cansim)
library(fredr)
library(tidyverse)
library(fpp3)

# Load Functions
source("../../functions/calculate_mode.R")
source("../../functions/change_freq.R")
source("../../functions/clean_beginning_v2.R")
source("../../functions/clean_end.R")
source("../../functions/fillGaps.R")
source("../../functions/granger_causality.R")
source("../../functions/max_forecast_iteration.R")
source("../../functions/max_multi_join.R")
source("../../functions/max_multi_plot.R")
source("../../functions/nin.R")
source("../../functions/portion_date.R")
source("../../functions/tsibble_cansim.R")
source("../../functions/tsibble_fred.R")
source("../../functions/stationarity.R")
source("../../functions/testNtrain.R")
source("fred_api_key.R")

# #############################################################################