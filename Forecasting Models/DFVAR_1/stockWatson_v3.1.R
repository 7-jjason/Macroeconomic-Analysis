# Takes a cleaned, stationary, and stardardized tsibble with dates.
# This directly forecasts h steps ahead in real time.
# direct dynamic factor model?
# I need to change this to iteratively forecast h steps ahead in real time.
# Start after standardizing in pca_4_v3.R

stockWatson0 <- function(variableBlockList, variables, h, n, startForecastDate, p) {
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
      
    # Pull variable names
    inputNames <- names(modelInput)[-1]
    
    # Fit model
    modelFit <- model(modelInput, VAR(vars(!!!syms(inputNames)) ~ AR(p)))
    
    # Forecast 1 period ahead
    # h can only be used w/o exogenous variables. w/ requires new_data argument
    fc <- forecast(modelFit, h = h)
    
    # Extract forecasted values and date
    # fc_row <- fc |>
    #   as_tibble() |>
    #   select(date, .mean)
    
    fc_tbl <- fc |> as_tibble()

    fc_row <- data.frame(
      date = fc_tbl$date,
      GDP = fc_tbl$.mean[,1],
      CPI = fc_tbl$.mean[,2],
      CDN_Activity = fc_tbl$.mean[,3],
      CDN_Financial = fc_tbl$.mean[,4],
      US_Factor = fc_tbl$.mean[,5]
    )
    
    # Store forecasted values
    forecast_results[[i]] <- fc_row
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

sw1 <- stockWatson0(variableBlockList = stdBlocksMat, 
                    variables = vars1,
                    n = 272,
                    h = 1,
                    startForecastDate = startDate,
                    p = 1)
sw1 <- sw1 |>
  bind_rows() |>
  filter(row_number() >= 238)

write.csv(sw2, "savedData/sw2.csv", row.names = FALSE)
