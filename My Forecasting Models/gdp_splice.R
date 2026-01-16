library(tidyverse)
library(tsibble)
library(cansim)

source("Functions/tsibble_cansim.R")
source("Functions/tsibble_fred.R")
source("Functions/max_multi_join.R")
source("Other Files/fred_api_key.R")

# Collect Data

# Collect GDP using Constant Prices (Table: 36-10-0434-01)
gdp <- tsibble_cansim("v65201483", 
                      name = "gdp")
# Collect GDP Archived using Constant Prices (Table: 36-10-0390-01)
gdp_archived <- tsibble_cansim("v2036138", 
                               name = "gdp archived") 
# Collect GDP Deflator / Price Index
gdp_pindex <- tsibble_fred("NGDPDSAIXCAQ", 
                           name = "gdp deflator", 
                           frequency = "q")

# Transform GDP Deflator Frequency to Monthly, Using Flat Interpolation
GDP_pindex <- gdp_pindex |>
  mutate(date = yearmonth(as.Date(date)), .before = 1) |>
  as_tibble() |>
  complete(date = yearmonth(seq.Date(min(as.Date(date)),
                                     max(as.Date(date)),
                                     by = "month"))) |>
  as_tsibble(index = date) |>
  fill(`gdp deflator`, 
       .direction = "downup")

# Get Old Base Year Value
old_base <- GDP_pindex |> filter(date == yearmonth("1997-12-01")) |> pull(`gdp deflator`)
# Get New Base Year Value
new_base <- GDP_pindex |> filter(date == yearmonth("2017-12-01")) |> pull(`gdp deflator`)
# Join Data Sets
GDP <- multi_join(gdp, gdp_archived, GDP_pindex) |>
  mutate(`gdp archived` = `gdp archived` * old_base / new_base) 








