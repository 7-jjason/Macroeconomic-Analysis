# #############################################################################
# # Dealing with BoC Data # 
# #############################################################################

rrb_d <- data.frame(all = rrb_raw[21:nrow(rrb_raw),]) |>
  separate_wider_delim(all,
                       delim = ",",
                       names_sep = "_",
                       too_few = "align_start") %>%
  setNames(., .[1, ]) |>
  slice(-1) |>
  select(
    date,
    rrb2026 = INDEX_RATIO_2026
  ) |>
  mutate(date = as.Date(date),
         rrb2026 = round(as.numeric(rrb2026), 3)) |>
  as_tsibble(index = date) 

# #############################################################################
# # Fill Gaps in Data # 
# #############################################################################

exch_d <- exch_d |>
  filter(exch != 0) 

exch_d <- fillGaps(exch_d)
tbill_d <- fillGaps(tbill_d)
tenyear_d <- fillGaps(tenyear_d)
ommf_d <- fillGaps(ommf_d)
wti_d <- fillGaps(wti_d)
rrb_d <- fillGaps(rrb_d)

# #############################################################################
# # Transform Frequency # 
# #############################################################################

exch <- change_freq(exch_d, date, exch, 12, "mode")
tbill <- change_freq(tbill_d, date, tbill, 12, "mode")
tenyear <- change_freq(tenyear_d, date, tenyear, 12, "mode")
ommf <- change_freq(ommf_d, date, ommf, 12, "mode")
wti <- change_freq(wti_d, date, wti, 12, "mode")
rrb <- change_freq(rrb_d, date, rrb2026, 12, "mode")

# #############################################################################
# # Splice Data # 
# #############################################################################

# Retail Trade
retail_splice_date <- yearmonth(min(retail$date))
retailTrade <- full_join(retail_archived |>
                           mutate(retail = retail * 1.05) |>
                           filter(date < retail_splice_date), 
                         retail)

# Exchange Rate
exch_d_splice_date <- yearmonth(min(exch$date))
exchangeRate <- full_join(exch_archived |> filter(date < exch_d_splice_date),
                          exch)

# GDP at Basic Prices
mgdp_splice_date <- yearmonth(min(mgdp$date))
gdp <- full_join(mgdp_arch |> filter(date < mgdp_splice_date),
                 mgdp)

# #############################################################################
# # Join Data # 
# #############################################################################

economicActivityBlock <- multi_join(
  mgdp,
  unemployment,
  labourForce,
  earnHrly,
  earnSalary,
  union, 
  unemDur,
  hrsWorked,
  retailTrade,
  cc,
  nonbank,
  resMortgage,
  flowsGovt,
  flowsCorp,
  equity,
  govtEmp,
  importUS,
  importChina,
  exportUS,
  exportChina
)

financialBlock <- multi_join(
  tbill,
  tenyear,
  exchangeRate,
  cpi,
  ippi,
  rmpi,
  m3,
  bankDep,
  rrb
  # ommf
)

usBlock <- multi_join(
  indProd,
  wti,
  usur,
  uspce
)

# #############################################################################
# # Calculate Other Variables # 
# #############################################################################

# Inflation Premium - Spread between Tips and Nominal Government Bonds
financialBlock <- mutate(financialBlock, matPrem = tenyear - tbill)
# Default Premium - Spread between Government and Corporate Bonds

# Liquidity Premium - Spread between Pure Expectations Spot Rates and Actual Rates

# Can Use Real Return Bonds Instead of Tips


# #############################################################################
# # Seasonal Difference / Stationarity # 
# #############################################################################

economicActivityBlock <- stationarity(
  economicActivityBlock,
  date_col = "date",
  lags = 12
)

usBlock <- stationarity(
  usBlock,
  date_col = "date",
  lags = 12
)

# #############################################################################
# # Nest Tsibbles in a List # 
# #############################################################################

blocks <- list(econ = economicActivityBlock, 
               fin = financialBlock, 
               us = usBlock)

# #############################################################################
# # Pre-Processing # 
# ############################################################################

# set dates
# clean beginning and end
# proportion data
# evaluate correlation in another script

# All Start Dates
start_dates <- blocks |>
  lapply(function(x) {
    x <- as.data.frame(x)
    d <- x[["date"]]
    x |>
      summarise(across(-date, ~ d[which(!is.na(.))[1]])) |>
      pivot_longer(everything(), names_to = "variable", values_to = "start_date") 
  })

# Pull Most Recent Start Date
startDate <- start_dates |>
  bind_rows() |>
  pull(start_date) |>
  max() |>
  yearmonth()

# Count End Rows Containing NA
naCount <- blocks |>
  lapply(function(x) {
    x <- as.data.frame(x)
    # count number of NA cells at the end of each columns and find max
    y <- x |>
      summarize(across(-date, ~ {
        last_cell <- last(which(!is.na(.)))
        length(.) - last_cell
      })
      ) |>
      t() |>
      max() 
  }
  ) |>
  as.numeric() |>
  max()

# Store End Rows Containing NA
incompleteEnd <- blocks |>
  lapply(function(data) {
    incomplete <- data |>
      as.data.frame() |>
      tail(naCount) 
    return(incomplete)
  }) |>
  bind_rows() |>
  group_by(date) |>
  summarise(across(everything(), ~ {
    x <- na.omit(.)
    if (length(x) == 0) NA else x[[1]]
  }))

# Select Last Full Row
end_date <- first(incompleteEnd) |>
  pull(date) |>
  yearmonth() - month(1)

# #############################################################################
# # Set Dates # 
# #############################################################################

blocksMat <- blocks |>
  lapply(function(x) {
    x |>
      filter(date >= startDate & date < end_date)
  })

# #############################################################################
# # Correlation and Granger Causality (how much does this matter here?) # 
# #############################################################################

# vars <- lapply(blocksMat, colnames)
# 
# # calculate correlation matrix
# correlations <- lapply(blocksMat, cor)
# 
# # check for multicollinearity
# multicollinearity <- lapply(correlations, function(x) {
#   x <- x |>
#     as.data.frame() |>
#     rownames_to_column("var1") |>
#     pivot_longer(
#       cols = -var1,
#       names_to = "var2",
#       values_to = "correlation"
#     ) |>
#     filter(correlation >= 0.80 & var1 != var2)
#   }) |> 
#   bind_rows() |>
#   distinct(correlation, .keep_all = TRUE)
# 
# # FIX
# # gc_dat <- granger_causality(blocksMat[[1]], order = 2)
#   
# # granger causality
# results <- list()
# # test all pairs
# for (i in 1:(length(vars)-1)) {
#   for (j in (i+1):length(vars)) {
#     x <- vars[i]
#     y <- vars[j]
#     
#     test_xy <- grangertest(dat_nodate[[y]] ~ dat_nodate[[x]], order = 2)
#     
#     test_yx <- grangertest(dat_nodate[[x]] ~ dat_nodate[[y]], order = 2)
#     
#     results[[paste(x, "->", y)]] <- test_xy
#     results[[paste(y, "->", x)]] <- test_yx
#   }
# }
# 
# results_df <- data.frame(
#   test = names(results),
#   p_value = map_dbl(results, ~ .x[2, "Pr(>F)"]),
#   f_stat = map_dbl(results, ~ .x[2, "F"]),
#   df = map_dbl(results, ~ abs(.x[2, "Df"]))
# )
# 
# results_df <- results_df %>%
#   mutate(
#     sig_level = case_when(
#       p_value < 0.001 ~ "***",
#       p_value < 0.01  ~ "**",
#       p_value < 0.05  ~ "*",
#       p_value < 0.10  ~ ".",
#       TRUE            ~ "ns"  # not significant
#     )
#   )
# 
# results_df 
# View(results_df)

# #############################################################################