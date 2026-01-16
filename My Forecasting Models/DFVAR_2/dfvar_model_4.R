h <- 25
date.est.start <- as.character(as.Date(yearquarter(first(master$date))))
# decide est end date by portion of data set 
date.est.end <- portion_date(master, date, 0.80)
date.fc.start <- as.character(as.Date(date.est.end) + months(3))
date.fc.end <- as.character(as.Date(date.fc.start) + months(h * 3))

# define window for training data
master.est <- filter_index(master, date.est.start ~ date.est.end)
tail(master.est)

# define window for testing data (forecasting)
master.fc <- filter_index(master, date.fc.start ~ date.fc.end)
master.act <- master.fc
master.fc <- master.fc |>
  mutate(across(-date, ~NA))
# master.fc <- append_row(master.fc, h - nrow(master.fc)) # shouldn't need anymore
tail(master.fc)

# #############################################################################
# # Fit Model # 
# #############################################################################

mod.var <- model(na.omit(master.est), VAR(vars(
                                               GDP,
                                               # Consumption,
                                               # Investment,
                                               # Government,
                                               # `Net Exports`,
                                               # Exports,
                                               # Imports,
                                               CPI,
                                               # Target,
                                               OMMF,
                                               `Unemployment Rate`
                                               ),
                                               ic = "aic"
                                               )
                 )

# #############################################################################
# # Model Analysis # 
# #############################################################################

report(mod.var)
glance(mod.var)
autoplot(ACF(augment(mod.var)))

# estimation results
est.results <- mod.var[[1]][[1]]

# selected lag length
p <- as.numeric(est.results$fit$spec["p"])
p 

###############################################################################