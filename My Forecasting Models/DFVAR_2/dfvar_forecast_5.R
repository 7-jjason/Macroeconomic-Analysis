# #############################################################################
# # Forecast Model # 
# #############################################################################

# get historical values
historical <- master.est |>
  mutate(group = "historical",
         id = row_number()) |>
  as_tsibble(key = c("date", "group"), index = id)

# get actual values
actual <- master.act |>
  mutate(group = "actual",
         id = row_number() + nrow(historical)) |>
  as_tsibble(key = c("date", "group"), index = id)

# get forecasted values 
fc.var <- forecast(mod.var, master.fc) 

fc.var.date <- fc.var$date
fc.var.mean <- fc.var$.mean
fc.var.names <- colnames(fc.var.mean)

forecasted <- bind_cols(date = fc.var.date, fc.var.mean) |>
  mutate(group = "forecast",
         id = row_number() + nrow(historical) + nrow(actual)) |>
  as_tsibble(key = c("date", "group"), index = id)

# join all values
total <- multi_join(historical, actual, forecasted) |>
  arrange(id) |>
  select(all_of(fc.var.names)) |>
  pivot_longer(
    cols = -c(date, group, id),
    names_to = "variable",
    values_to = "value"
  )

###############################################################################