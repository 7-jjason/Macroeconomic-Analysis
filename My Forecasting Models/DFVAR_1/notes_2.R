# I have forecasted GDP at basic prices and CPI one period ahead. 
# Improvements:
# Change variable inputs.
# Forecast at a variety of longer horizons, store forecasts in lists, calculate
# errors on forecasts and track how errors evolve.

# New Ideas:
# Forecast CPI with WTI as an exogenous variable.
# Forecast quarterly GDP.
# Nowcast using MIDAS.
# Forecast using a Bayesian VAR.


# If I want it to forecast at different horizons in real time, then I need to 
# set forecast(..., h = z), and set z as an argument in my function. Then I 
# need to store the forecasts in a list, then do cross validation and plot each
# forecast in that list. So the list would be the length of the outer forecast
# horizon, and would contain a tsibble of the length of the inner forecast 
# horizon, that is, z.

# stockWatson_v3 - one period ahead forecast in real time
# stockWatson_v3.1 - direct forecast h periods ahead in real time
# stockWatson_v3.2 - iterative/indirect forecast h periods ahead in real time