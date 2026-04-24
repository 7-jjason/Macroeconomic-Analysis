# #############################################################################
# # Collect Endogeous Variable Data #
# #############################################################################

c <- tsibble_cansim("v62305754") |>             # Final Consumption Expenditure
  rename(Consumption = series)                  # Quarterly

i1 <- tsibble_cansim("v62305763")  |>           # Gross Fixed Capital Formation
  rename(Investment_1 = series)                 # Quarterly
i2 <- tsibble_cansim("v62305772") |>            # Investment in Inventories
  rename(Investment_2 = series)                 # Quarterly

g1 <- tsibble_cansim("v62305762") |>            # General Governments Final Consumption Expenditure
  rename(Government_C = series)                 # Quarterly
g2 <- tsibble_cansim("v62305771") |>            # General Governments Gross Fixed Capital Formation
  rename(Government_I = series)                 # Quarterly

ex <- tsibble_cansim("v62305776")  |>           # Exports of Goods and Services
  rename(Exports = series)                      # Quarterly
im <- tsibble_cansim("v62305779")  |>           # Less: Imports of Goods and Services
  rename(Imports = series)                      # Quarterly

gdp <- tsibble_cansim("v62305783") |>           # Canadian real GDP
  rename(GDP = series)                          # Quarterly

ur_m <- tsibble_cansim("v2062815") |>           # Unemployment Rate
  rename(`Unemployment Rate` = series)          # Monthly

cpi_m <- tsibble_cansim("v41690914") |>         # CPI (seasonally adj.)
  rename(CPI = series)                          # Monthly

overnight_d <- tsibble_cansim("v39050") |>      # Overnight Money Market Financing Rate
  rename(OMMF = series)                         # Daily

policy_target_d <- tsibble_cansim("v39079") |>  # Policy Target Interest Rate
  rename(Target = series)                       # Daily

# #############################################################################
# # Collect Exogenous Variable Data #
# #############################################################################






