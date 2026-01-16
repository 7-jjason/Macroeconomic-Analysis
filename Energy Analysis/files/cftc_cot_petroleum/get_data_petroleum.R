# Get Data
updated_data <- readRDS("data/cftc_petroleum_dynamically_updated.rds")

# Get Data by Commodity and Split
usgc_hsfo <- extract_split(updated_data, 
                           "USGC HSFO (PLATTS)", 
                           "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")
wti <- extract_split(updated_data,
                     "WTI FINANCIAL CRUDE OIL - NEW YORK MERCANTILE EXCHANGE",
                     "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")
brent <- extract_split(updated_data,
                       "BRENT LAST DAY - NEW YORK MERCANTILE EXCHANGE",
                       "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")
wti_brent <- extract_split(updated_data,
                           "",
                           "split 1")
wti_brent_time <- extract_split(updated_data,
                                "WTI-BRENT CALENDAR - NEW YORK MERCANTILE EXCHANGE",
                                "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")
wcs_wti <- extract_split(updated_data, 
                         "CRUDE DIFF-WCS HOUSTON/WTI 1ST - ICE FUTURES ENERGY DIV",
                         "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")
rbob <- extract_split(updated_data,
                      "GASOLINE RBOB - NEW YORK MERCANTILE EXCHANGE",
                      "split 1") |>
  pivot_longer(cols = -c(date, Statistic, Recency),
               names_to = "Variables",
               values_to = "Values")

# See All Commodities Across Time
lapply(updated_data, names)
# See Unique Commodities
unique(unlist(lapply(updated_data, names)))

# Prepare Plot Data
plot_data <- wcs_wti_long |> filter(Statistic == "Changes in Commitments from Last Week (100 CUBIC METERS)",
                                    date >= as.Date("2025-10-01"))

plot_data <- multi_join(
  wti |> 
    filter(Statistic == "Changes in Commitments from Last Week (100 CUBIC METERS)",
           date >= as.Date("2025-10-01")) |>
    mutate(Group = "WTI"),
  brent |> 
    filter(Statistic == "Changes in Commitments from Last Week (100 CUBIC METERS)",
           date >= as.Date("2025-10-01")) |>
    mutate(Group = "Brent")
  # wti_brent |> filter(Statistic == "Changes in Commitments from Last Week (100 CUBIC METERS)",
  #                     date >= as.Date("2025-10-01")) |>
  #   mutate(Group = "WTI / Brent")
)


ggplot() +
  geom_area(
    data = plot_data,
    aes(
      x = date,
      y = Values,
      fill = Group,
      group = Group
    )
  ) + 
  labs(
    # need to change the commodity each time - can fix it but first have to 
    # include the commodity name in the df somehow
    title = paste0("Change in Commitments from Last Week, Published ", 
                   format(max(plot_data$date, na.rm = TRUE), "%B %d, %Y"),
                   ".\nWTI; Brent; WTI / Brent"),
    x = "",
    y = "x100 Cubic Meters",
  ) +
  scale_x_yearmonth(breaks = plot_data$date,
                    labels = as.character(plot_data$date)) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90)) + 
  facet_wrap(~Variables, scales = "free_y") 
