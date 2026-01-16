# #############################################################################
# # Check for Gaps and Fill # 
# #############################################################################

overnight_d <- fillGaps(overnight_d)
policy_target_d <- fillGaps(policy_target_d)

# #############################################################################
# # Transform Frequency # 
# #############################################################################

overnight <- change_freq(overnight_d, date, OMMF, 4, "mode")
policy_target <- change_freq(policy_target_d, date, Target, 4, "mode")
ur <- change_freq(ur_m, date, `Unemployment Rate`, 4, "mean")
cpi <- change_freq(cpi_m, date, CPI, 4, "mean")

# #############################################################################
# # Aggregate Data into Larger Components #  
# #############################################################################

consumption <- full_join(c, g1) |> 
  mutate(Consumption = Consumption - Government_C) |>
  dplyr::select(date, Consumption)

investment <- multi_join(i1, i2, g2) |>
  mutate(Investment = Investment_1 + Investment_2 - Government_I) |>
  dplyr::select(date, Investment)

government_expend <- full_join(g1, g2) |>
  mutate(Government = Government_C + Government_I) |>
  dplyr::select(date, Government)

net_exports <- full_join(ex, im) |>
  mutate(`Net Exports` = Exports - Imports) |>
  dplyr::select(date, `Net Exports`)

# #############################################################################
# # Join All Data # 
# #############################################################################

master_raw <- multi_join(
  gdp, 
  consumption,
  investment,
  government_expend,
  net_exports,
  ex,
  im,
  cpi,
  policy_target,
  overnight,
  ur
)

# #############################################################################
# # Induce Stationarity # 
# #############################################################################

master <- mutate(master_raw,
                 GDP = 100*difference(log(GDP), 4),
                 Consumption = 100*difference(log(Consumption), 4),
                 Investment = 100*difference(log(Investment), 4),
                 Government = 100*difference(log(Government), 4),
                 `Net Exports` = difference(`Net Exports`, 4),
                 Exports = 100*difference(Exports, 4),
                 Imports = 100*difference(Imports, 4),
                 CPI = 100*difference(log(CPI), 4),
                 Target = Target, 
                 OMMF = OMMF,
                 `Unemployment Rate` = difference(`Unemployment Rate`, 4)
) 

# #############################################################################
# # Remove NA's Before Data # 
# #############################################################################

master <- clean_beginning(master, cols = c("CPI")) 
master <- clean_end(master, cols = c("GDP"))

###############################################################################