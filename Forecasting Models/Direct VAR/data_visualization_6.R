# #############################################################################
# # Plot Historical, Actual and Forecasted Data # 
# #############################################################################

myvars_first <- str_flatten(myvars[1:(length(myvars) - 1)], collapse = ", ") 
myvars_last <- last(myvars)
plot_name <- paste0("Quarterly VAR Forecasts for ", myvars_first, ", and ", myvars_last)

ggplot() +
  geom_path(
    data = total |> filter(date >= yearquarter("2020 Q1")),
    aes(x = yearquarter(date),
        y = value,
        colour = group
    )
  ) +
  scale_x_yearquarter(
    date_breaks = "1 year",
    date_labels = "%Y\n%b"
  ) +
  facet_wrap(~variable) +
  scale_colour_viridis_d(option = "D") +
  theme_minimal() +
  labs(
    title = plot_name,
    x = "",
    y = "Percent (GDP is in Percentage Change)",
    colour = ""
  )

