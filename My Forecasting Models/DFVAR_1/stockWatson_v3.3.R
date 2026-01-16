# Takes a cleaned, stationary, and stardardized tsibble with dates.
# This is a dfm that nowcasts
# I need to change this to iteratively forecast h steps ahead in real time.
# Start after standardizing in pca_4_v3.R

# this is a bad model

stockWatson <- function(variableBlockList, variables, n, startForecastDate, p) {
  require(dplyr)
  require(tsibble)
  require(fable)
  
  # Store forecasts
  forecast_results <- list()
  
  for (i in 1:n) {
    # Counter
    if (i %% 12 == 0) message("Iteration: ", i)
    
    # Filter variables
    # - 1 for the index, and - 1 for to start forecast at the current period, 
    # therefore, - 2
    variablesFiltered <- filter(variables, date <= yearmonth(startForecastDate) + i - 2)
    
    # Perform PCA on each block
    blocksFiltered <- lapply(variableBlockList, function(x) {
      x |> 
        # add one period with each iteration
        filter(date <= yearmonth(startForecastDate) + i - 2)
    })
    eigenvectors <- lapply(blocksFiltered, function(x) {
      # x <- x |>
      #   select(-date) |>
      #   cov() |>
      #   eigen()
      # x$vectors[, 1, drop = FALSE]
      eigen(cov(select(x, -date)))$vectors[, 1, drop = FALSE]
    })
    
    # Calculate factor loadings
    factorLoadingsList <- mapply(function(block, eigenvectors) {
      block |>
        select(-date) |>
        as.matrix() %*% eigenvectors
    }, blocksFiltered, eigenvectors, SIMPLIFY = FALSE)
    
    # Combine data
    factorLoadingsData <- mapply(function(mat, name) {
      colnames(mat) <- paste0(name, "_factor")
      mat
    }, factorLoadingsList, names(factorLoadingsList), SIMPLIFY = FALSE)
    
    # Reshape data to wide
    factorLoadingsWide <- do.call(cbind, factorLoadingsData) |>
      as.data.frame() |>
      # Add date back in
      mutate(date = blocksFiltered[[1]]$date) |>
      relocate(date, .before = 1)
    
    # Join with variables and model
    modelInput <- variablesFiltered |>
      inner_join(factorLoadingsWide, by = "date") |>
      as_tsibble(index = date)
    
    # Create empty forecast tsibble
    fcData <- modelInput |>
      append_row(n = 1) |>
      slice_tail(n = 1)
      
    # Pull variable names
    inputNames <- names(modelInput)[-1]
    
    # Fit model
    modelFit <- model(modelInput, VAR(vars(!!!syms(inputNames)) ~ AR(p)))
    
    # Create a one step ahead forecast
    fc.i <- forecast(modelFit, new_data = fcData[i,])
    
    # Turn into list
    ls.fc.i <- as.list(fc.i$.mean)
    names(ls.fc.i) <- inputNames
    
    # Replace missing values in fcData with forecast
    fcData[i,] <- replace_na(fcData[i,], ls.fc.i)
    
    # Append modelInput (estimation sample) with newest data
    modelInput <- full_join(modelInput, fcData[i,])
    # 
    
    # Pull forecast data
    forecasted <- fc.i$.mean |>
      # cbind(forecastFit$date) |>
      # rename(date = `forecastFit$date`) |>
      mutate(date = forecastFit$date) |>
      relocate(date, .before = 1) |>
      as_tsibble()
    
    # Store forecasted values
    forecast_results[[i]] <- forecasted
  }
  forecast_results <- lapply(forecast_results, as_tsibble)
  return(forecast_results)
}

# Test
vars1 <- inner_join(gdp, cpi, by = "date") |>
  stationarity(date_col = "date", 
               lags = 12)

# Set start date
startDate <- yearmonth("2003-01-01")

sw <- stockWatson(variableBlockList = stdBlocksMat, 
                  variables = vars1,
                  n = 272,
                  startForecastDate = startDate,
                  p = 1)

write.csv(sw, "savedData/sw1.csv", row.names = FALSE)


sw2 <- sw
