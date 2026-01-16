# ############################################################################
# # Benchmark Models to Forecast GDP #
# ############################################################################

# Forecast the most recent 36 months

#######################
# # Data Preparation ##
#######################

h = 36

# AR data
gdpAR <- gdp |>
  stationarity(date_col = "date",
               lags = 12) |>
  filter(date >= startDate,
         date <= end_date - h) |>
  as_tsibble()

# Actual values for later
gdpActual <- gdp |>
  stationarity(date_col = "date",
               lags = 12) |>
  filter(date >= end_date - h) |> 
  rename(gdpActual = gdp) |>
  as_tsibble()

gdpHistorical <- gdp |>
  stationarity(date_col = "date",
               lags = 12) |>
  filter(date <= end_date - h) |> 
  rename(gdpHistorical = gdp) |>
  as_tsibble()

# Time-series data
gdpTS <- gdpAR |>
  stationarity(date_col = "date",
               lags = 12) |>
  pull(gdp) |>
  ts(frequency = 12, 
     start = c(2003, 1),
     end = c(2022, 9))
gdpBm <- window(gdpTS)

# VAR data
gdpVAR <- multi_join(cpi, 
                     exchangeRate,
                     exportUS,
                     ommf,
                     tbill,
                     tenyear) |>
  mutate(yieldSpread = tenyear - tbill) |>
  select(-c(tbill, tenyear)) |>
  stationarity(date_col = "date",
               lags = 12) |>
  filter(date >= startDate - 12,
         date <= end_date) 
gdpVAR.Old <- gdpVAR |>
  full_join(gdpAR) |>
  clean_beginning() |>
  clean_end() |>
  as_tsibble()

# ##################
# # Mean Forecast ##
# ##################
gdpFit.Mean <- meanf(gdpBm, h = h)
meanForecast <- gdpFit.Mean$mean |>
  as_tsibble() |>
  rename(date = index,
         meanValue = value)

# ####################
# # Naive Forecasts ##
# ####################

# these should be ran many times

# Random walk forecast 
gdpFit.RandomWalk <- rwf(gdpBm, drift = TRUE, h = h)
randomWalkForecast <- gdpFit.RandomWalk$mean |>
  as_tsibble() |>
  rename(date = index,
         rwValue = value)

# Naive forecast
gdpFit.Naive <- naive(gdpBm, h = h) 
naiveForecast <- gdpFit.Naive$mean |>
  as_tsibble() |>
  rename(date = index,
         snaiveValue = value)

# #########################
# # Indirect AR Forecast ##
# #########################

# AR1
gdpFit.AR1 <- model(gdpAR, AR(gdp ~ order(1)))
gdpFC.AR1 <- forecast(gdpFit.AR1, h = h)
ar1Forecast <- bind_cols(date = gdpFC.AR1$date,
                         AR1gdp = gdpFC.AR1$.mean) |>
  as_tsibble()

# AR2
gdpFit.AR2 <- model(gdpAR, AR(gdp ~ order(2)))
gdpFC.AR2 <- forecast(gdpFit.AR2, h = h)
ar2Forecast <- bind_cols(date = gdpFC.AR2$date,
                         AR2gdp = gdpFC.AR2$.mean) |>
  as_tsibble()

# AR14 (BIC)
gdpFit.AR.bic <- model(gdpAR, AR(gdp, ic = "bic"))
gdpFC.AR.bic <- forecast(gdpFit.AR.bic, h = h)
arForecast.bic <- bind_cols(date = gdpFC.AR.bic$date,
                         ARbicgdp = gdpFC.AR.bic$.mean) |>
  as_tsibble()

gdpFit.AR.bic |>
  report()

# AR15 (AIC)
gdpFit.AR.aic <- model(gdpAR, AR(gdp, ic = "aic"))
gdpFC.AR.aic <- forecast(gdpFit.AR.aic, h = h)
arForecast.aic <- bind_cols(date = gdpFC.AR.aic$date,
                            ARaicgdp = gdpFC.AR.aic$.mean) |>
  as_tsibble()

gdpFit.AR.aic |>
  report()

# ########################
# # Direct VAR Forecast ##
# ########################
gdpFit.VAR <- model(gdpVAR.Old, VAR(vars(gdp,
                                         cpi,
                                         exportUS,
                                         ommf,
                                         yieldSpread) ~ 
                                      AR(2)))
gdpFC.VAR <- forecast(gdpFit.VAR, h = h) 
directVarForecast <- bind_cols(date = gdpFC.VAR$date,
                               gdpFC.VAR$.mean) |>
  rename(gdpDirectVar = gdp) |>
  as_tsibble() 

# ##########################
# # Indirect VAR Forecast ##
# ##########################



# ###################
# # Plot Forecasts ##
# ###################

ggplot() +
  # geom_path(
  #   data = gdpHistorical |> tail(36),
  #   aes(
  #     x = date,
  #     y = gdpHistorical,
  #     colour = "Actual"
  #   )
  # ) +
  geom_path(
    data = gdpActual |> 
      filter(date >= yearmonth("2022-10-01")),
    aes(
      x = date,
      y = gdpActual,
      colour = "Actual"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = meanForecast,
    aes(
      x = date,
      y = meanValue,
      colour = "Mean"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = randomWalkForecast,
    aes(
      x = date,
      y = rwValue,
      colour = "Random Walk"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = naiveForecast,
    aes(
      x = date,
      y = snaiveValue,
      colour = "Naive"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = ar1Forecast,
    aes(
      x = date,
      y = AR1gdp,
      colour = "AR1"
    ),
    linewidth = 1
  ) + 
  geom_path(
    data = ar2Forecast,
    aes(
      x = date,
      y = AR2gdp,
      colour = "AR2"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = arForecast.bic,
    aes(
      x = date,
      y = ARbicgdp,
      colour = "ARbic"
    ),
    linewidth = 1
  ) +
  geom_path(
    data = arForecast.aic,
    aes(
      x = date,
      y = ARaicgdp,
      colour = "ARaic"
    ),
    linewidth = 1
  ) + 
  geom_path(
    data = directVarForecast,
    aes(
      x = date,
      y = gdpDirectVar,
      colour = "Direct VAR"
    ),
    linewidth = 1
  ) + 
  geom_path(
    data = sw1,
    aes(
      x = date,
      y = GDP,
      colour = "Nowcast DFM"
    ),
    linewidth = 1
  ) + 
  geom_path(
    data = sw2[[238]],
    aes(
      x = date,
      y = GDP,
      colour = "Direct FAVAR"
    ),
    linewidth = 1
  ) + 
  geom_path(
    data = sw3[[202]],
    aes(
      x = date,
      y = gdp,
      colour = "DFM(1)" # lags = 1
    ),
    linewidth = 1
  ) +
  geom_path(
    data = sw4[[202]],
    aes(
      x = date,
      y = gdp,
      colour = "DFM(2)" # lags = 2
    ),
    linewidth = 1
  ) +
  geom_path(
    data = sw5[[202]],
    aes(
      x = date,
      y = gdp,
      colour = "DFM(3)" # lags = 3
    ),
    linewidth = 1
  ) +
  scale_colour_manual(
    name = "Model",
    values = c(
      "Actual" = "black",
      "Mean" = "orange",
      "Random Walk" = "blue",
      "Naive" = "red",
      "AR1" = "green",
      "AR2" = "darkgreen",
      "ARbic" = "yellow",
      "ARaic" = "skyblue",
      "Direct VAR" = "brown",
      "Nowcast DFM" = "purple",
      "Direct FAVAR" = "hotpink",
      "DFM(1)" = "grey",
      "DFM(2)" = "deepskyblue",
      "DFM(3)" = "wheat"
    )
  ) + 
  scale_x_yearmonth(
    date_breaks = "6 months",
    date_labels = "%Y\n%b"
  ) + 
  labs(title = "GDP at Basic Prices",
       x = "",
       y = "YoY % Change") + 
  theme_minimal() +
  theme(
    panel.border = element_rect(
      colour = "black",
      fill = NA,
      linewidth = 0.25
    )
  )

#######################
# # Cross-Validation ##
#######################

# Mean forecast CV
e1 <- tsCV(gdpBm, meanf, h = h)
meanfRMSE.CV <- sqrt(mean(e1^2, na.rm = TRUE))

# Random-walk forecast CV
e2 <- tsCV(gdpBm, rwf, drift = TRUE, h = h)
rwffRMSE.CV <- sqrt(mean(e2^2, na.rm = TRUE))

# Naive forecast CV
e3 <- tsCV(gdpBm, naive, h = h)
naiveRMSE.CV <- sqrt(mean(e3^2, na.rm = TRUE))

# Transform data for AR forecast CVs
gdpAR.stretched <- gdpAR |>
  select(gdp) |>
  stretch_tsibble(.init = 48, .step = 1)

# AR(1) forecast CV
gdpAR1.fc <- gdpAR.stretched |>
  model(AR(gdp ~ order(1))) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  as_fable(response = "gdp", distribution = gdp) |>
  rename(gdpAR1.fc = .mean)
ar1RMSE.CV <- sqrt(mean(gdpAR1.fc$gdpAR1.fc^2, na.rm = TRUE))

# AR(2) forecast CV
gdpAR2.fc <- gdpAR.stretched |>
  model(AR(gdp ~ order(2))) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  as_fable(response = "gdp", distribution = gdp) |>
  rename(gdpAR2.fc = .mean)
ar2RMSE.CV <- sqrt(mean(gdpAR2.fc$gdpAR2.fc^2, na.rm = TRUE))

# AR(3) forecast CV
gdpAR3.fc <- gdpAR.stretched |>
  model(AR(gdp ~ order(3))) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  as_fable(response = "gdp", distribution = gdp) |>
  rename(gdpAR3.fc = .mean)
ar3RMSE.CV <- sqrt(mean(gdpAR3.fc$gdpAR3.fc^2, na.rm = TRUE))

# ARbic forecast CV
gdpARbic.fc <- gdpAR.stretched |>
  model(AR(gdp, ic = "bic")) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  as_fable(response = "gdp", distribution = gdp) |>
  rename(gdpARbic.fc = .mean)
arbicRMSE.CV <- sqrt(mean(gdpARbic.fc$gdpARbic.fc^2, na.rm = TRUE))

# ARaic forecast CV
gdpARaic.fc <- gdpAR.stretched |>
  model(AR(gdp, ic = "aic")) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  as_fable(response = "gdp", distribution = gdp) |>
  rename(gdpARaic.fc = .mean)
araicRMSE.CV <- sqrt(mean(gdpARaic.fc$gdpARaic.fc^2, na.rm = TRUE))

# Transform data for direct VAR forecast CV
gdpVAR.stretched <- gdp |>
  stationarity(date_col = "date",
               lags = 12) |>
  full_join(gdpVAR, by = "date") |>
  filter(date >= startDate - 12) |>
  as_tsibble() |>
  stretch_tsibble(.init = 48, .step = 1)

# Direct forecast CV
gdpVAR2.fc <- gdpVAR.stretched |>
  model(VAR(vars(gdp,
                 cpi,
                 exportUS,
                 ommf,
                 yieldSpread) ~ 
              AR(2))) |>
  forecast(h = h) |>
  group_by(.id) |>
  mutate(h = row_number()) |>
  ungroup() |>
  mutate(gdpVAR2.fc = as.numeric(.mean[, 1])) |>
  select(date, .id, h, gdpVAR2.fc) |>
  as_tsibble(index = date, key = .id)
var2RMSE.CV <- sqrt(mean(gdpVAR2.fc$gdpVAR2.fc^2, na.rm = TRUE))

# Direct FAVAR - not good yet

# cv_errors <- function(forecast_list, actuals, start_date, h) {
#   # Create empty matrix
#   errors <- matrix(NA, nrow = length(forecast_list), ncol = h) 
#   # Calculate errors
#   for (i in seq_along(forecast_list)) {
#     fc <- forecast_list[[i]]
#     fc_dates <- fc$date
#     
#     actual_subset <- actuals |>
#       filter(date %in% fc_dates) |>
#       pull(gdp)
#     
#     errors[i, 1:length(actual_subset)] <- fc$gdp - actual_subset
#   }
#   
#   # Calculate RMSE by horizon
#   sqrt(colMeans(errors^2, na.rm = TRUE))
# }
# 
# cv_errors(sw2, gdpVAR.stretched, startDate, h)
# 
# sw2 |>
#   lapply(function(x) {
#     
#   })


# Join errors into dataframe
GDP.RMSE.CV <- data.frame(meanf = meanfRMSE.CV,
                          rwf = rwffRMSE.CV,
                          naive = naiveRMSE.CV,
                          ar1 = ar1RMSE.CV,
                          ar2 = ar2RMSE.CV,
                          ar3 = ar3RMSE.CV,
                          arbic = arbicRMSE.CV,
                          araic = araicRMSE.CV,
                          var2 = var2RMSE.CV)

# need to add dfm and favar models to CV

















