# #############################################################################
# # Plot Historical, Actual and Forecasted Data # 
# #############################################################################

ggplot() +
  geom_path(
    data = total,
    aes(x = yearquarter(date),
        y = value,
        colour = group
    )
  ) +
  # geom_segment not working to connect lines - should already work without tho
  # geom_segment(
  #   data = total,
  #   aes(
  #     x = yearquarter(date.est.end),
  #     y =  total |> filter(date == yearquarter(date.est.end)) |> select(value),
  #     xend = yearquarter(date.fc.start),
  #     yend = total |> filter(date == yearquarter(date.fc.start)) |> select(value),
  #     colour = group
  #   )
  # ) +
  scale_x_yearquarter(
    date_breaks = "1 year",
    date_labels = "%Y\n%b",
    limit = c(as.Date(yearquarter("2015-01-01")),
              as.Date(yearquarter("2025-07-01")))
  ) +
  facet_wrap(~variable)
