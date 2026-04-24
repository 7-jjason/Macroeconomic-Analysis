# Dates are set in var_model_41.R

# Stretch Tsibble 
stretched_variables <- master.est |>
  stretch_tsibble(.init = 100, .step = 1) |>
  filter(.id != max(.id))

# Initialize VAR
z <- 1
var_cv_mod <- stretched_variables |>
  model(VAR(vars(!!!syms(myvars)) ~ AR(ar)))
report(var_cv_mod |> filter(`.id` == z))
glance(var_cv_mod)
autoplot(PACF(augment(var_cv_mod |> filter(`.id` == z))))

# Pull diagnostics
est.results.cv <- var_cv_mod[[2]][[1]]
p_cv <- as.numeric(est.results.cv$fit$spec[["p"]]) # if bic or aic
p_cv
A_cv <- as.matrix(est.results.cv$fit$coef[-5,]) 
A_cv
e_cv <- 4
eigen(A_cv[1:e_cv, 1:e_cv]) 

# Cross-Validate
var_cv <- forecast(var_cv_mod, h = h)
colnames(var_cv$.mean) <- myvars

# Get Errors
var_cv_error <- accuracy(var_cv, master)

# Save Errors
var_input <- paste(myvars, collapse = "_")
var_input <- str_replace_all(var_input, " ", "_")
file_name <- paste0("VAR_1/", var_input, ".csv")
write.csv(var_cv_error, file = )