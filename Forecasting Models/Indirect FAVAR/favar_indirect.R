# Takes a cleaned, stationary, and stardardized tsibble with dates.
# This is a favar that updates its pca every period, but the indirect forecasts
# don't get more granular than that - that is, the pca doesn't iterate as it should
# I need to change this to iteratively forecast h steps ahead in real time.
# Start after standardizing in pca_4_v3.R

favar_indirect <- function(variableBlockList, variables, h, n, startForecastDate, p) {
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
      append_row(n = h) |>
      slice_tail(n = h)
      
    # Pull variable names
    inputNames <- names(modelInput)[-1]
    
    # Fit model
    modelFit <- model(modelInput, VAR(vars(!!!syms(inputNames)) ~ AR(!!p)))
    
    # Fit forecast
    forecastFit <- forecast_iteration(modelFit, modelInput, fcData, h)
    
    # Pull forecast data
    forecasted <- forecastFit$.mean |>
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
startDate <- yearmonth("2006-01-01")

fav_ind <- favar_indirect(variableBlockList = stdBlocksMat, 
                          variables = vars1,
                          n = 272,
                          h = 36,
                          startForecastDate = startDate,
                          p = 3)

write.csv(fav_ind, "savedData/fav_ind.csv", row.names = FALSE)

