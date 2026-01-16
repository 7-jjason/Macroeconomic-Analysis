h <- 24
date.est.start <- startDate
date.est.end <- end_date
date.fc.start <- as.character(as.Date(date.est.end) + months(1))
date.fc.end <- as.character(as.Date(date.fc.start) + months(h - 1))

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
                                               
                                               ),
                                               ic = "bic"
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