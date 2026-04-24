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

# append last historical row to beginning of actual tsibble
hist_act_match <- slice_tail(historical, n = 1) |>
  mutate(group = "actual")
actual <- bind_rows(hist_act_match, actual)

# get forecasted values 
fc.var <- forecast(mod.var, master.fc) 

fc.var.date <- fc.var$date
fc.var.mean <- fc.var$.mean
fc.var.names <- colnames(fc.var.mean)

forecasted <- bind_cols(date = fc.var.date, fc.var.mean) |>
  mutate(group = "forecast",
         id = row_number() + nrow(historical) + nrow(actual)) |>
  as_tsibble(key = c("date", "group"), index = id)

# append last historical row to beginning of forecasted tsibble
hist_fc_match <- historical[,names(historical) %in% names(forecasted)] |>
  slice_tail(n = 1) |>
  mutate(group = "forecast")
forecasted <- bind_rows(hist_fc_match, forecasted)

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
