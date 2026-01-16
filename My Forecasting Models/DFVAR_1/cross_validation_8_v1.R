
swCV <- sw |>
  select(date, GDP_F = GDP, CPI_F = CPI)
vars1CV <- vars1 |>
  as_tsibble() |>
  rename(GDP_H = gdp, CPI_H = cpi)
n <- nrow(sw[[1]])


# write a function that applies tsCV to each variable paired with date in each
# element of the list
cvNames <- c("date",
             "gdp", 
             "cpi")

names(sw) <- paste0("blocks_", seq_along(sw))

swRefined <- lapply(sw, function(x) {
  x |> select(cvNames)
})

errors <- lapply(names(swRefined), function(name) {
  # Pull block names
  x <- swRefined[[name]]
  # Exclude date from variable names
  var_names <- names(x)[-1]
  lapply(var_names, function(var) {
    tsCV(x[, c("date", var)],
         forecastfunction = naive,
         h = 36)
  }) |> setNames(var_names) 
}) |> setNames(names(swRefined))


# CV for stockWatson_v3
# dataCV <- 
MSPE_CV <- inner_join(vars1CV, swCV) |>
  mutate(MSPE_GDP = sum((gdp - GDP_F)^2)/n,
         MSPE_CPI = sum((cpi - CPI_F)^2)/n)


# CV for stockWatson_v3.1
MSPE_CV_v2 <- sw |>
  lapply(function(x) {
    inner_join(x, vars1CV) |>
      select(date,
             GDP_F = GDP, 
             CPI_F = CPI,
             GDP_H,
             CPI_H) |>
      reframe(MSPE_GDP = sum((GDP_H - GDP_F)^2)/n,
              MSPE_CPI = sum((CPI_H - CPI_F)^2)/n)
  }) |>
  bind_rows() |>
  mutate(date = seq.Date(from = yearmonth(startDate),
                         to = yearmonth(startDate) + 271,
                         by = "1 month"),
         .before = 1)

summarize(MSPE_CV_v2,
          MSPE_GDP = mean(MSPE_GDP),
          MSPE_CPI = mean(MSPE_CPI))


# CV for stockWatson_v3.2
MSPE_CV_v3 <- sw |> 
  lapply(function(x) {
    inner_join(x, vars1CV) |>
      select(date,
             GDP_F = gdp,
             CPI_F = cpi,
             GDP_H,
             CPI_H) |>
      reframe(MSPE_GDP = sum((GDP_H - GDP_F)^2)/n,
              MSPE_CPI = sum((CPI_H - CPI_F)^2)/n,
              MAE_GDP = sum(abs(GDP_H - GDP_F))/n,
              MAE_CPI = sum(abs(CPI_H - CPI_F))/n,
              RMSE_GDP = (sum((GDP_H - GDP_F)^2)/n)^(1/2),
              RMSE_CPI = (sum((CPI_H - CPI_F)^2)/n)^(1/2),
              # MAPE can be inaccurate if values are close to zero
              MAPE_GDP = sum(abs(100*(GDP_H - GDP_F)/GDP_H))/n,
              MAPE_CPI = sum(abs(100*(CPI_H - CPI_F)/CPI_H))/n,
              )
  }) |>
  data.table::rbindlist() |>
  # bind_rows() |>
  mutate(date = seq.Date(from = yearmonth(startDate),
                         to = yearmonth(startDate) + 271,
                         by = "1 month"),
         .before = 1)


write.csv(sw, "savedData/sw1.csv", row.names = FALSE)




