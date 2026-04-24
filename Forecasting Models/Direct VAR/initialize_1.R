# #############################################################################
# # Initialize #
# #############################################################################

rm(list = ls())

setwd("/Users/josephjason/Documents/Forecasting/R/projects/Macroeconomic Analysis/Forecasting Models/VAR_1")

# Load Packages
library(fpp3)
library(tidyverse)
library(tsibble)
library(cansim)
library(fredr)
library(viridis)

# Load Functions
source("../../functions/tsibble_cansim.R")
source("../../functions/nin.R")
source("../../functions/calculate_mode.R")
source("../../functions/fillGaps.R")
source("../../functions/max_multi_join.R")
source("../../functions/max_multi_plot.R")
source("../../functions/clean_end_v2.R")
source("../../functions/clean_beginning_v2.R")
source("../../functions/portion_date.R")
source("../../functions/remove_incomplete.R")
source("../../functions/change_freq.R")
source("../../functions/clean_end_v2.R")

###############################################################################