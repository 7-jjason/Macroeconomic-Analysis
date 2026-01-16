inflation_by_income
================

# Initialization

``` r
rm(list = ls())

# Packages
library(tidyverse)
```

    ## ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ## ✔ dplyr     1.1.4     ✔ readr     2.1.5
    ## ✔ forcats   1.0.0     ✔ stringr   1.5.2
    ## ✔ ggplot2   4.0.0     ✔ tibble    3.3.0
    ## ✔ lubridate 1.9.4     ✔ tidyr     1.3.1
    ## ✔ purrr     1.1.0     
    ## ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ## ✖ dplyr::filter() masks stats::filter()
    ## ✖ dplyr::lag()    masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
library(tsibble)
```

    ## Registered S3 method overwritten by 'tsibble':
    ##   method               from 
    ##   as_tibble.grouped_df dplyr
    ## 
    ## Attaching package: 'tsibble'
    ## 
    ## The following object is masked from 'package:lubridate':
    ## 
    ##     interval
    ## 
    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, union

``` r
library(cansim)
library(stringr)

# Functions
source("../functions/tsibble_cansim.R")
source("../functions/tsibble_fred.R")
source("../functions/calculate_mode.R")
source("../functions/max_multi_join.R")
source("../functions/max_multi_plot.R")
```

# Collect Data

``` r
# Household Spending by Income Quintile (Statistics Canada)
spend_wt <- get_cansim("36-10-0663-01")
```

    ## Accessing CANSIM NDM product 36-10-0663 from Statistics Canada

    ## Parsing data

``` r
# Inflation Rates (Statistics Canada)
cpi <- get_cansim("18-10-0004-01")
```

    ## Accessing CANSIM NDM product 18-10-0004 from Statistics Canada
    ## Parsing data

# Clean Data

``` r
# Set filter date equal to earliest date in household spending by income quintile data.
filtDate <- as.Date("2020-01-01")

# Clean household spending by income quintile into income and savings data.
hh_income <- spend_wt |>
  filter(Date >= filtDate,
    GEO == "Canada",
    Statistics == "Value",
    Characteristics %in% c(
      "All households",         
      "Lowest income quintile", 
      "Second income quintile", 
      "Third income quintile",  
      "Fourth income quintile",  
      "Highest income quintile"
      ),
    `Income, consumption and savings` %in% c("Household disposable income",
                                             "Adjusted household disposable income",
                                             "Change in pension entitlements",
                                             "Household net saving",
                                             "Household final consumption expenditure (HFCE)") 
    ) |>
  select(
    date = Date,
    Statistics,
    Characteristics,
    `Income, consumption and savings`,
    VALUE
  )

# Pull household savings, expenditure, and income individually
hh_savings <- hh_income |>
  filter(`Income, consumption and savings` == "Household net saving")

hh_expend <- hh_income |>
  filter(`Income, consumption and savings` == "Household final consumption expenditure (HFCE)")

hh_income <- hh_income |>
  filter(`Income, consumption and savings` %in% c("Household disposable income",
                                                  "Adjusted household disposable income"))
  
# Clean household spending by income quintile and to match format of CPI weights by income quintile
spend_wt <- spend_wt |>
  filter(
    Date >= filtDate,
    GEO == "Canada",
    Statistics == "Value",
    Characteristics %in% c(
      "All households",         
      "Lowest income quintile", 
      "Second income quintile", 
      "Third income quintile",  
      "Fourth income quintile",  
      "Highest income quintile"
    ),
    `Income, consumption and savings` %in% c(
      "Food and non-alcoholic beverages",
      "Alcoholic beverages and tobacco",
      "Clothing and footwear",
      "Housing, water, electricity, gas and other fuels",
      "Furnishings, household equipment and other goods and services related to the dwelling and property",
      "Health",
      "Transport",
      "Communications",
      "Recreation and Culture",
      "Education",
      "Food, beverage and accommodation services",
      "Insurance and financial services",
      "Miscellaneous goods and services"
      )
    ) |>
  select(
    Date,
    Statistics,
    Characteristics,
    `Income, consumption and savings`,
    VALUE
  ) |>
  group_by(Date, Characteristics) |>
  mutate(
    Weight = VALUE / sum(VALUE),
    `Products and product groups` = case_when(
      `Income, consumption and savings` == "Food and non-alcoholic beverages" ~
        "Food",
      `Income, consumption and savings` == "Alcoholic beverages and tobacco" ~
        "Alcoholic beverages, tobacco products and recreational cannabis",
      `Income, consumption and savings` == "Clothing and footwear" ~ 
        "Clothing and footwear",
      `Income, consumption and savings` %in% c(
        "Furnishings, household equipment and other goods and services related to the dwelling and property",
        "Housing, water, electricity, gas and other fuels"
        ) ~ "Household operations, furnishings and equipment",
      `Income, consumption and savings` == "Health" ~ "Health care",
      `Income, consumption and savings` == "Transport" ~ "Transportation",
      `Income, consumption and savings` == "Communications" ~ "Communications",
      `Income, consumption and savings` == "Education" ~ "Education",
      `Income, consumption and savings` == "Food, beverage and accommodation services" ~ "Traveller accomodation",
      `Income, consumption and savings` == "Insurance and financial services" ~ "Financial services",
      `Income, consumption and savings` == "Miscellaneous goods and services" ~ "All-items"
    )
  ) |>
  ungroup()

# Clean Inflation Rates
cpi <- cpi |>
  filter(
    Date >= filtDate,
    GEO == "Canada",
    UOM_ID == 17,
    `Products and product groups` %in% c(
      "Food",
      "Alcoholic beverages, tobacco products and recreational cannabis",
      "Clothing and footwear",
      "Household operations, furnishings and equipment",
      "Health care",
      "Transportation",
      "Communications",
      "Education", 
      "Traveller accomodation",
      "Financial services",
      "All-items"
    )
  ) |>
  select(
    date = Date,
    `Products and product groups`,
    CPI = VALUE
  ) |>
  group_by(`Products and product groups`) |>
  mutate(CPI_g = log(CPI) - lag(log(CPI), 12)) |>
  ungroup()
```

# Map Data

``` r
# Map weight data to CPI data.
cpi_cont <- inner_join(spend_wt, cpi, by = c("Date" = "date",
                                             "Products and product groups")) |>
  mutate(YoY_CPI = Weight * CPI_g) |>
  select(
    Date,
    Statistics, 
    Characteristics,
    `Income, consumption and savings`,
    `Products and product groups`,
    YoY_CPI
  ) |>
  na.omit()

# Total CPI by income quintile.
tot_cpi <- cpi_cont |>
  group_by(Date, Characteristics) |>
  reframe(TOT_CPI = sum(YoY_CPI))
```

# Total CPI Value Relative to Income by Group

``` r
cpi_income <- inner_join(tot_cpi, 
                         hh_income, 
                         by = c("Date" = "date",
                                "Characteristics")) |>
  rename(Income = VALUE) |>
  pivot_wider(
    names_from = `Income, consumption and savings`,
    values_from = Income
  ) |>
  inner_join(hh_expend,
             by = c("Date" = "date",
                    "Statistics",
                    "Characteristics")) |>
  rename(Consumption = VALUE) |>
  mutate(
    `CPI Cost / Income` = TOT_CPI * Consumption / `Household disposable income`,
    `CPI Cost / Adjusted Income` = TOT_CPI * Consumption / `Adjusted household disposable income`,
  ) |>
  select(-c(`Household disposable income`, `Adjusted household disposable income`)) |>
  pivot_longer(
    cols = c(`CPI Cost / Income`,
             `CPI Cost / Adjusted Income`),
    names_to = "CPI Cost Type",
    values_to = "CPI Cost"
  )
```

# Map Savings, Income, and CPI Cost

``` r
# Get Expenditure as a Percentage of Income, YoY
expend_pc <- full_join(hh_income |> rename(Income = VALUE), 
                       hh_expend |> rename(Expend = VALUE) |> select(!`Income, consumption and savings`),
                       by = c("date",
                              "Statistics",
                              "Characteristics")) |>
  filter(`Income, consumption and savings` == "Adjusted household disposable income") |>
  group_by(Characteristics) |>
  mutate(`Expend / Adjusted Income` = Expend / Income,
         `YoY Expenditure / Adjusted Income, (%)` = log(`Expend / Adjusted Income`) - log(lag(`Expend / Adjusted Income`, 4))) |>
  ungroup() |>
  select(date, 
         Characteristics,
         `Income, consumption and savings`,
         `YoY Expenditure / Adjusted Income, (%)`)

# Get Savings as a Percentage of Income, YoY
cpi_inc_sav <- full_join(
  hh_savings |> 
    filter(`Income, consumption and savings` == "Household net saving",
           # Characteristics != "All households"
           ) |>
    rename(Savings = VALUE) |>
    select(-`Income, consumption and savings`) |>
    group_by(Characteristics) |>
    mutate(`YoY Savings` = Savings - lag(Savings, 4)),
  cpi_income |> 
    filter(`CPI Cost Type` == "CPI Cost / Adjusted Income") |>
    select(-`Income, consumption and savings`),
  by = c("date" = "Date",
         "Characteristics",
         "Statistics")
  ) |>
  full_join(hh_income |> 
               filter(`Income, consumption and savings` == "Adjusted household disposable income") |>
               group_by(Characteristics) |>
               mutate(`YoY Income` = log(VALUE) - log(lag(VALUE, 4))) |>
               ungroup() |>
               rename(`Adjusted Income` = VALUE),
            by = c("date", "Statistics", "Characteristics")) |>
  rename(`YoY Income, (%)` = `YoY Income`,
         `YoY Savings, ($)` = `YoY Savings`,
         # Below: (cpi rate * spending by income quintile) / (income + transfers).
         `Dollar CPI Change / Adjusted Income, (%)` = `CPI Cost`) |>
  group_by(Characteristics) |>
  mutate(`Savings / Adjusted Income` = Savings / `Adjusted Income`,
         `YoY Savings / Adjusted Income Ratio, (%)` = `Savings / Adjusted Income` - lag(`Savings / Adjusted Income`, 4)) |>
  ungroup() |>
  full_join(expend_pc, by = c("date", "Characteristics", "Income, consumption and savings")) |>
  pivot_longer(cols = c("YoY Income, (%)",
                        "Dollar CPI Change / Adjusted Income, (%)",
                        "YoY Savings / Adjusted Income Ratio, (%)",
                        "YoY Expenditure / Adjusted Income, (%)"),
               names_to = "Variable",
               values_to = "Value") |>
  select(
    date,
    Statistics,
    Characteristics,
    `Income, consumption and savings`,
    `CPI Cost Type`,
    Variable,
    Value,
    `YoY Savings, ($)`,
    Savings, 
    `Adjusted Income`,
    Consumption,
    TOT_CPI)
```

# Plot Data

``` r
# Plot CPI by Income Quintile and Product Group
p1 <- ggplot() +
  geom_path(
    data = cpi_cont,
    aes(
      x = Date,
      y = YoY_CPI * 100,
      colour = Characteristics,
      group = Characteristics
    ),
    linewidth = 1
  ) +
  labs(
    title = "Inflation by Income Quintile and Product Group",
    x = "",
    y = "YoY Percent Change",
    caption = "Statistics Canada.\n36-10-0663-01; Distributions of household economic accounts, income, consumption and saving, quarterly.\n18-10-0004-01; Consumer price index monthly, non-seasonally adjusted)."
  ) +
  scale_x_date(date_breaks = "6 months", date_labels = "%Y\n%b", expand = c(0, 0)) +
  scale_colour_brewer(type = "qual", palette = "Set1") +
  facet_wrap(~`Products and product groups`, scales = "free_y") +
  theme_minimal() +
  theme(
    axis.text.x = element_text(vjust = 0.5),
    axis.title.y = element_text(margin = margin(t = 0, r = 15, b = 0, l = 0)),
    axis.line = element_line(colour = "darkgrey", linewidth = 0.5),
    plot.caption = element_text(hjust = 0),
    plot.margin = unit(c(1, 1, 2, 1), "cm"),
    legend.position = "top",
    legend.title = element_blank()
  ) +
  guides(colour = guide_legend(nrow = 1))

p1
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-1.png)<!-- -->

``` r
p12 <- p1 + 
  scale_x_date(date_breaks = "2 months",
               date_labels = "%Y\n%b",
               limits = c(as.Date("2024-01-01"), as.Date("2025-04-01")),
               expand = c(0, 0)) 
p12
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-2.png)<!-- -->

``` r
# Plot Total CPI by Income Quintile
p2 <- ggplot() +
  geom_line(
    data = tot_cpi,
    aes(
      x = Date,
      y = TOT_CPI * 100,
      colour = Characteristics,
      group = Characteristics
    ),
    linewidth = 1
  ) +
  labs(
    title = "Total CPI by Income Quintile",
    x = "",
    y = "YoY Percent Change",
    caption = "Statistics Canada.\n36-10-0663-01; Distributions of household economic accounts, income, consumption and saving, quarterly.\n18-10-0004-01; Consumer price index monthly, non-seasonally adjusted)."
  ) +
  scale_x_date(date_breaks = "3 months", date_labels = "%Y\n%b", expand = c(0, 0)) +
  scale_colour_brewer(type = "qual", palette = "Set1") +
  theme_minimal() +
  theme(axis.text.x = element_text(vjust = 0.5),
        axis.title.y = element_text(margin = margin(t = 0, r = 15, b = 0, l = 0)),
        axis.line = element_line(colour = "darkgrey", linewidth = 0.5),
        plot.caption = element_text(hjust = 0),
        plot.margin = unit(c(1, 1, 2, 1), "cm"),
        legend.position = "top",
        legend.title = element_blank()) +
  guides(colour = guide_legend(nrow = 1))

p2
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-3.png)<!-- -->

``` r
# missing some early data points
p22 <- p2 + 
  scale_x_date(date_breaks = "2 months",
               date_labels = "%Y\n%b",
               limits = c(as.Date("2024-01-01"), as.Date("2025-04-01")), 
               expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(-0.5, 1, 0.5), limits = c(-0.5,1))
p22
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-4.png)<!-- -->

``` r
# Plot Cost of CPI / Income by Income Quintile
p3 <- ggplot(data = cpi_income, aes(x = Date)) +
  geom_line(aes(y = `CPI Cost` * 100, 
                colour = Characteristics,
                group = Characteristics),
            linewidth = 1) +
  facet_wrap(~fct_rev(`CPI Cost Type`)) +
  labs(
    title = "Cost of CPI / Income and Cost of CPI / Adjusted Income\nby Income Quintiles in Canada",
    subtitle = "The effective cost of inflation as a percent of income across income quantiles.\nAdjusted income is income plus social transfers in kind (STiK).",
    x = "",
    y = "Pertentage of (Adjusted) Income",
    caption = "Statistics Canada.\n36-10-0663-01; Distributions of household economic accounts, income, consumption and saving, quarterly.\n18-10-0004-01; Consumer price index monthly, non-seasonally adjusted)."
  ) +
  scale_x_date(
    date_breaks = "6 months",
    date_labels = "%Y\n%b",
    expand = c(0, 0)
  ) +
  scale_colour_brewer(type = "qual", palette = "Set1") +
  theme_minimal() +
  theme(axis.text.x = element_text(vjust = 0.5),
        axis.title.y = element_text(margin = margin(t = 0, r = 15, b = 0, l = 0)),
        axis.line = element_line(colour = "darkgrey", linewidth = 0.5),
        plot.caption = element_text(hjust = 0),
        plot.margin = unit(c(1, 1, 2, 1), "cm"),
        legend.position = "top",
        legend.title = element_blank()) +
  guides(colour = guide_legend(nrow = 1))

p3
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-5.png)<!-- -->

``` r
p32 <- p3 + 
  scale_x_date(date_breaks = "2 months",
               date_labels = "%Y\n%b",
               limits = c(as.Date("2024-01-01"), as.Date("2025-04-01")),
               expand = c(0, 0)) +
  scale_y_continuous(limits = c(-0.5, 2.5))
p32
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-6.png)<!-- -->

``` r
# Plot CPI Cost as a Percentage of Income, Income and Savings
p4 <- ggplot() +
  geom_path(
    data = cpi_inc_sav,
    aes(
      x = date,
      y = Value,
      colour = Characteristics,
      group = Characteristics
    ),
    linewidth = 1
  ) +
  facet_wrap(~ Variable, scales = "free") +
  labs(
    title = "Household Financial Stresses",
    x = "",
    y = "YoY Difference, (%)",
    caption = "Statistics Canada.\n36-10-0663-01; Distributions of household economic accounts, income, consumption and saving, quarterly.\n18-10-0004-01; Consumer price index monthly, non-seasonally adjusted)."
  ) + 
  scale_x_date(
    date_breaks = "6 months",
    date_labels = "%Y\n%b",
    expand = c(0, 0),
    limits = c(as.Date("2021-01-01"), as.Date("2025-04-01"))
  ) +
  scale_colour_brewer(type = "qual", palette = "Set1") +
  theme_minimal() +
  theme(axis.text.x = element_text(vjust = 0.5),
        axis.title.y = element_text(margin = margin(t = 0, r = 15, b = 0, l = 0)),
        axis.line = element_line(colour = "darkgrey", linewidth = 0.5),
        plot.caption = element_text(hjust = 0),
        plot.margin = unit(c(1, 1, 2, 1), "cm"),
        legend.position = "top",
        legend.title = element_blank()) +
  guides(colour = guide_legend(nrow = 1))

p4
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-7.png)<!-- -->

``` r
p42 <- p4 + 
  scale_x_date(date_breaks = "2 months",
               date_labels = "%Y\n%b",
               limits = c(as.Date("2024-01-01"), as.Date("2025-04-01")),
               expand = c(0, 0)) 
p42
```

![](inflation_by_income_files/figure-gfm/unnamed-chunk-7-8.png)<!-- -->
Please note the different y-axis scales in the above plots, and that
each set of plots has two versions, one with the complete series, and
one zoomed into recent data.

The first set of faceted plots, “Inflation by Income Quintile and
Product Group”, shows the the year-over-year growth of contribution of
inflation of each product group to overall inflation, or the effective
inflation rate, for each income quintile. That is, inflation rates for
each product group are multiplied against the respective weights for
each product and income quintile, where the weight is calculated as the
proportion of consumption allocated to that specific product group. As
each income quintile experiences the same inflation rate for each
product group, it is the weight / proportion of consumption allocated to
that specific product group that sets it above/below other quintiles at
period `t`. As the rates increase or decrease for each quintile over
time, this can be indicated by either the weight or a change in rate. If
in unison with other groups, it is rate (and possibly weight), but if it
is independent then it is a change in weight. For example, the lowest
income quintile spends a larger proportion of their income on education
relative to each other quintile. As the spread between the lowest income
quintile and the other quintiles grows and tightens, this indicates the
year-over-year percent change in education growing faster and slower
than the year-over-year percent change in income. Other graphs can be
interpreted in a similar manner. We also see that for household
operations, furnishings and equipment, each income quintile lays almost
perfectly atop each other, indicating that these costs scale with
income. Zooming in on this set of plots, we find that recent
contributory inflation across income quintiles has tightened in some
product groups, while remaining close in others. This suggests that the
onset of US tariffs in early 2025 urged more similar allocations in
consumption across quintiles.

The second set of faceted plots, “Total CPI by Income Quintile”,
indicates the aggregate of the above contributory inflation rates.
Although relatively tight across quintiles, their behaviour since the
beginning of 2025 has seen total effective inflation rise for the lowest
income quintile and fall for the highest, with each other quintile
following sequentially in order.

The third set of faceted plots, “Cost of CPI / ((Adjusted) Income)”,
shows the dollar value of inflation, weighted by each quintiles
purchases, as a proportion of each quintiles adjusted and unadjusted
incomes. This indicates the proportion of one’s income that is allocated
to paying the cost of the growth of inflation. Although the lowest
income quintile is disporportionately affected using unadjusted income,
the government transfers in kind strongly reduce that differential.
Looking at the zoomed in plot, the cost of inflation as a percentage of
income has risen more for lower income than higher income quintiles
recently.

The fourth and last set of faceted plots, “Household Financial
Stresses”, shows the plot just mentioned, as well as year-over-year
savings and expenditure as proportions of adjusted income, and
year-over-year income growth. This shows us that the dollar cost of CPI
relative to adjusted income has risen for the lowest income quintile
because they increased their expenditure as a proportion of their income
at the beginning of 2025. The lowest income quintile also received the
largest income growth and savings growth relative to income in 2025.

# Save Plots

``` r
# ggsave("../output/hh_financial_stress_st.pdf", p42, width = 22, height = 15, units = "in")
```
