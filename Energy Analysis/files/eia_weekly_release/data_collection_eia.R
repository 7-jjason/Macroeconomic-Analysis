# Collect Energy Information Association (EIA) Data

nat_gas_storage_wkly <- read.csv("https://ir.eia.gov/ngs/wngsr.csv",
                                 sep = ",",
                                 header = FALSE,
                                 skip = 4) %>%
  select(!where(anyNA)) %>%
  filter(row_number() <= 11)

nat_gas_storage_wkly |>
  summarize(across(everything(), ~coalesce(na_if(.x[2], ""), na_if(.x[1], ""))))
  
nat_gas_storage_wkly_df <- data.frame(
  `Report Date` = nat_gas_storage_wkly[3,2:3],
  Region = nat_gas_storage_wkly[,1],
  
)
  