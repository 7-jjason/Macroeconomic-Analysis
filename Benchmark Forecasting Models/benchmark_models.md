benchmark_models
================

# Introduction

# Initialization

``` r
# Prepare Environment
rm(list = ls())

# Load Packages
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
library(fpp3)
```

    ## ── Attaching packages ──────────────────────────────────────────── fpp3 1.0.2 ──
    ## ✔ tsibbledata 0.4.1     ✔ fable       0.4.1
    ## ✔ feasts      0.4.2     
    ## ── Conflicts ───────────────────────────────────────────────── fpp3_conflicts ──
    ## ✖ lubridate::date()    masks base::date()
    ## ✖ dplyr::filter()      masks stats::filter()
    ## ✖ tsibble::intersect() masks base::intersect()
    ## ✖ tsibble::interval()  masks lubridate::interval()
    ## ✖ dplyr::lag()         masks stats::lag()
    ## ✖ tsibble::setdiff()   masks base::setdiff()
    ## ✖ tsibble::union()     masks base::union()

``` r
library(fable)
library(fabletools)
library(cansim)
library(fredr)
library(lmtest)
```

    ## Loading required package: zoo
    ## 
    ## Attaching package: 'zoo'
    ## 
    ## The following object is masked from 'package:tsibble':
    ## 
    ##     index
    ## 
    ## The following objects are masked from 'package:base':
    ## 
    ##     as.Date, as.Date.numeric

``` r
library(stringr)

#  Load Functions
source("../functions/calculate_mode.R")
source("../functions/tsibble_cansim.R")
source("../functions/tsibble_fred.R")
source("../functions/stationarity.v2.R")
source("../functions/nin.R")
source("../functions/max_multi_join.R")
source("../functions/max_multi_plot.R")
source("../functions/forecast_iteration.R")
source("../functions/change_freq.R")
source("../functions/clean_beginning_v2.R")
source("../functions/clean_end_v2.R")
source("../functions/fillGaps.R")
source("../functions/granger_causality.R")
source("../functions/portion_date.R")
source("../functions/remove_incomplete.R")
source("../functions/testNtrain.R")
```

# Data Collection

``` r
# Canada Monthly RGDP at Basic Prices; Seasonally adjusted at annual rates;
# Chained (2017) dollars; x 1,000,000; All industries; Table: 36-10-0434-01.
gdp_m <- tsibble_cansim("v65201210", name = "gdp")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Monthly RGDP at Basic Prices Archived; Seasonally adjusted at annual 
# rates; Chained (1997) dollars; x 1,000,000; All industries; 
# Table: 36-10-0390-01.
gdp_arch_m <- tsibble_cansim("v2036138", name = "gdp_arch") 
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Quarterly RGDP, expenditure-based; Seasonally adjusted at annual rates;
# Chained (2017) dollars; Final consumption expenditure; Table: 36-10-0104-01.
gdp_q <- tsibble_cansim("v62305723", name = "gdp")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Monthly CPI; Seasonally adjusted; All-items; Table: 18-10-0006-01.
cpi_m <- tsibble_cansim("v41690914", name = "cpi")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Overnight Money Market Financing Rate; Table: 10-10-0139-01.
ommf_d <- tsibble_cansim("v39050", name = "ommf")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Policy Target Rate; Table: 10-10-0139-01.
target_d <- tsibble_cansim("v39079", name = "target")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Government of Canada Treasury Bills, 3-month; Table: 10-10-0139-01.
threemonth_d <- tsibble_cansim("v39065", name = "threemonth")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Government of Canada Benchmark Bond yields, 2 Year; Table: 10-10-0139-01.
twoyear_d <- tsibble_cansim("v39051", name = "twoyear")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Government of Canada Benchmark Bond yields, 10 Year; Table: 10-10-0139-01.
tenyear_d <- tsibble_cansim("v39055", name = "tenyear")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Monthly Unemployment Rate; Persons in thousands; Table: 14-10-0287-01.
unemployment_m <- tsibble_cansim("v2062813", name = "unemployment")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Canada Monthly Residential Mortgage Liabilities; x 1,000,000 Dollars; 
# Table: 36-10-0639-01.
mortgage_m <- tsibble_cansim("v1231415621", name = "mortgage")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Daily USD / CAD Exchange Rate; Dollars; Table: 33-10-0036-01.
exch_d <- tsibble_cansim("v111666248", name = "exch")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

``` r
# Daily USD / CAD Exchange Rate; Dollars; Table: 10-10-0009-01.
exch_arch_m <- tsibble_cansim("v37432", name = "exch_arch")
```

    ## Accessing CANSIM NDM vectors from Statistics Canada

# Data Cleaning

## Fill Gaps in Data

Using the “downup” method from the `tsibble` package, missing values of
a variable x at time “t” are filled by the nearest x_t-i value, where
`i = 1, 2, 3, ...`. This gives a variable without implicit missing
values, but assumes all missing values conform to the nearest x_t-i
value. If the missing values are not random, that is, with weekends,
holidays or other scheduled periods or non-reporting, then this
application of “downup” holds because of inactivity over these periods.
This can be extended to short time horizons of random missing values.
However, if missing values are random and longer, then this application
elevates uncertainty in the prediction. With a naive forecast that
begins at time t-i, each forward increment in time to fill missing
values continuous a flat forecast because new data is not being
introduced. This may not seem problematic as some variables are best
forecasted using a flat forecast (ie. the Bank of Canada forecasted the
CAD/USD exchange rate as a flat forecast); yet, it can upon transforming
frequency, as will be expanded upon below.

``` r
exch_d <- exch_d |>
  mutate(exch = ifelse(exch == 0, NA, exch))
exch_d <- fillGaps(exch_d)
threemonth_d <- fillGaps(threemonth_d)
twoyear_d <- fillGaps(twoyear_d)
tenyear_d <- fillGaps(tenyear_d)
ommf_d <- fillGaps(ommf_d)
```

## Transform Frequency

To transform frequency from daily to monthly data, one could take the
mean, median, mode, sum or end of period value to transform the
respective variables. Given that the data is daily being converted to
monthly, I have opted to use the mode to describe the most persistent
value over each period, thus, reflecting an actual value during that
period. On the other hand, mean and sum give values not found in the
initial series. Although this doesn’t occur with median or end of
period, I decide not to use either as they only represent a single point
in the period, whereas the mode will represent a greater extent of the
period, assuming that at least one value repeats.

The reason why transforming frequency becomes problematic after using a
flat “downup” forecast to fill missing values is that the forecast
replicates one value many times, making it more likely to become the
mode of the respective time period. Although the mode can still be a
value within the random variables range, it is not necessarily the mode,
giving a biased representation. However, given that Statistics Canada
daily data is missing values on weekends but not for longer random
periods, the use of “downup” to fill missing values is appropriate.
Additionally, zero values are set to NA in the exchange rate series,
`exch_d`, as zero is not used meaningfully in this series, and removing
them allows us to fill them after.

To improve from the current method values could be predicted with an EM
algorithm, by regression imputation, that is, finding a proxy to regress
and against and then disaggregate according to that proxy (however, this
will be problematic as the proxy likely not to have a correlation of
one), or by multiple imputation, that is, creating several complete data
sets by filling in missing values with a variety of methods
(incorporating trends, seasonality, or neighbours), then analyzing and
pooling results for robust conclusions.

Note that a benefit to change_freq is that it automatically removes
incomplete data. It evaluates the current time and compares it to the
observations, removing any observations that occur at the same time or
forward of the current period. This is helpful when, say, it is two
weeks into the current month, where two weeks of daily data are
incorrectly transformed to monthly data.

``` r
exch_m <- change_freq(exch_d, date, exch, 12, "mode")
threemonth_m <- change_freq(threemonth_d, date, threemonth, 12, "mode")
twoyear_m <- change_freq(twoyear_d, date, twoyear, 12, "mode")
tenyear_m <- change_freq(tenyear_d, date, tenyear, 12, "mode")
ommf_m <- change_freq(ommf_d, date, ommf, 12, "mode")
```

## Splice Data

As seen below, the current and archived series of the CAD/USD exchange
rate can be spliced as is, because they are coherent and join, at least
visually, well, without needing any manipulation.

``` r
# Check Exchange Rate Splice
ggplot() +
  geom_line(data = exch_m, aes(x = date, 
                               y = exch,
                               colour = "new")) +
  geom_line(data = exch_arch_m, aes(x = date, 
                                    y = exch_arch,
                                    colour = "old")) +
  scale_colour_manual(values = c("new" = "blue",
                                 "old" = "red")) +
  labs(x = "") +
  theme_minimal()
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-5-1.png)<!-- -->

``` r
exch_d_splice_date <- yearmonth(min(exch_m$date))
# Splice Data Sets
exch_m <- full_join(exch_m,
                    exch_arch_m |> filter(date < exch_d_splice_date),
                    by = c("date" = "date",
                           "exch" = "exch_arch"))
```

However, the same ease of splicing found with the exchange rate is not
replicated with monthly RGDP at basic prices. Although splicing the
exchange rate was simple, as no transformation was needed, splicing real
gdp at basic prices is more complex. Initially, I intended to use both
current and archived data sets in constant prices, where I could set
them to a shared base year; however, upon inflating and subsequently
deflating, with the new base year’s deflator, the values of the archived
data, they did not seem to be cohesive. The point at which the data sets
connect can be described as the archived data hitting a wall of new
data, where creating a cohesive data set required almost twice the value
of (old GDP deflator / new GPD deflator). As a result, I abandoned the
methodology based on inflation/deflation and coerced the archived data
set to the current data set by taking the mean ratio of new/old in their
overlapping periods and multiplying the archived series.

``` r
# Check RGDP at Basic Prices Splice (1/2)
ggplot() +
  geom_line(data = gdp_m, aes(x = date, 
                              y = gdp,
                              colour = "new")) +
  geom_line(data = gdp_arch_m, aes(x = date, 
                                   y = gdp_arch,
                                   colour = "old")) +
  scale_colour_manual(values = c("new" = "blue",
                                 "old" = "red"))
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-6-1.png)<!-- -->

``` r
# Find RGDP Conversion Ratio
gdp_ratio <- full_join(gdp_m, gdp_arch_m, by = "date") |>
  na.omit() |>
  mutate(ratio = mean(gdp / gdp_arch)) |>
  distinct(ratio) |>
  as.numeric()

# Check RGDP at Basic Prices Splice (2/2)
ggplot() +
  geom_line(data = gdp_m, aes(x = date, 
                              y = gdp,
                              colour = "new")) +
  geom_line(data = gdp_arch_m, aes(x = date, 
                                   y = gdp_arch * gdp_ratio,
                                   colour = "old")) +
  scale_colour_manual(values = c("new" = "blue",
                                 "old" = "red"))
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-6-2.png)<!-- -->

``` r
# Splice Data Sets
gdp_m_splice_date <- yearmonth(min(gdp_m$date))
gdp_m <- full_join(gdp_m,
                   gdp_arch_m |> 
                     filter(date < gdp_m_splice_date) |>
                     mutate(gdp_arch = gdp_arch * gdp_ratio),
                   by = c("date" = "date",
                          "gdp" = "gdp_arch"))
```

``` r
# Join All Data
variables <- multi_join(gdp_m, cpi_m, ommf_m, threemonth_m, twoyear_m, 
                        tenyear_m, unemployment_m, mortgage_m, exch_m)
```

    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`
    ## Joining with `by = join_by(date)`

``` r
multi_plot(variables)
```

    ## Warning: Removed 2972 rows containing missing values or values outside the scale range
    ## (`geom_line()`).

![](benchmark_models_files/figure-gfm/unnamed-chunk-7-1.png)<!-- -->

Here, to make variables stationary the function `stationarity`
differences the data if it contains positive and negative values, and
log differences the data if it contains only positive values. I am now
realizing that this is problematic for rates that are solely positive
values, such as the unemployment rate. - replace this with manual
induction of stationarity.

``` r
# Induce Stationarity - redo
stat_variables <- variables |>
  stationarity(date_col = "date", no_trans = c("exch", "ommf"), lags = 12) |>
  as_tsibble()
```

    ## Using `date` as index variable.

``` r
multi_plot(stat_variables)
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-8-1.png)<!-- -->

``` r
# Clean Beginning and End of Data
stat_variables <- clean_beginning(stat_variables, "cpi") |>
  clean_end("gdp")
```

# Monthly RGDP Models

``` r
# Initialize Models 
# Specify VAR Variables
myvars <- c("gdp", "cpi", "ommf", "unemployment", "mortgage")

# Stretch Tsibble for CV
stretched_variables <- stat_variables |>
  stretch_tsibble(.init = 100, .step = 1) |>
  filter(.id != max(.id))

# Unconditional Mean Forecast
gdp_mean_mod <- stretched_variables |>
  model(avg = MEAN(gdp))

# Naive Forecast
gdp_naive_mod <- stretched_variables |>
  model(NAIVE(gdp))

# Random Walk with Drift Forecast
gdp_rw_mod <- stretched_variables |>
  model(RW(gdp ~ drift()))

# AR(1)
gdp_ar1_mod <- stretched_variables |>
  model(AR(gdp ~ order(1)))

# AR(2)
gdp_ar2_mod <- stretched_variables |>
  model(AR(gdp ~ order(2)))

# AR(aic)
gdp_ar_aic_mod <- stretched_variables |>
  model(AR(gdp, ic = "aic"))

# AR(bic)
gdp_ar_bic_mod <- stretched_variables |>
  model(AR(gdp, ic = "bic"))

# VAR(1)
var1_mod <- stretched_variables |>
  model(fable::VAR(vars(!!!syms(myvars)) ~ AR(1)))
report(var1_mod)
```

    ## Warning in report.mdl_df(var1_mod): Model reporting is only supported for
    ## individual models, so a glance will be shown. To see the report for a specific
    ## model, use `select()` and `filter()` to identify a single model.

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1451. -2803. -2696. -2673.
    ##  2     2 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1467. -2835. -2731. -2704.
    ##  3     3 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1481. -2861. -2759. -2730.
    ##  4     4 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1496. -2891. -2791. -2760.
    ##  5     5 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1508. -2916. -2818. -2784.
    ##  6     6 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1519. -2938. -2841. -2805.
    ##  7     7 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1534. -2968. -2873. -2835.
    ##  8     8 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1545. -2990. -2897. -2857.
    ##  9     9 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1558. -3016. -2925. -2882.
    ## 10    10 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1570. -3041. -2951. -2906.
    ## # ℹ 284 more rows

``` r
glance(var1_mod)
```

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1451. -2803. -2696. -2673.
    ##  2     2 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1467. -2835. -2731. -2704.
    ##  3     3 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1481. -2861. -2759. -2730.
    ##  4     4 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1496. -2891. -2791. -2760.
    ##  5     5 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1508. -2916. -2818. -2784.
    ##  6     6 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1519. -2938. -2841. -2805.
    ##  7     7 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1534. -2968. -2873. -2835.
    ##  8     8 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1545. -2990. -2897. -2857.
    ##  9     9 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1558. -3016. -2925. -2882.
    ## 10    10 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1570. -3041. -2951. -2906.
    ## # ℹ 284 more rows

``` r
# autoplot(ACF(augment(var1_mod)))
est.results.1 <- var1_mod[[2]][[1]]
p1 <- as.numeric(est.results.1$fit$spec[["p"]])
p1
```

    ## [1] 1

``` r
A1 <- as.matrix(est.results.1$fit$coef[-5,]) 
A1
```

    ##                              gdp           cpi        ommf unemployment
    ## lag(gdp,1)           0.938146470  0.0239998506   9.5237344 -0.264865520
    ## lag(cpi,1)          -0.003617591  0.9118744682 -11.3714541  0.533350856
    ## lag(ommf,1)         -0.001171870  0.0006857682   0.9640724 -0.002523198
    ## lag(unemployment,1) -0.038854740 -0.0114192680  -0.4878559  0.520477107
    ##                          mortgage
    ## lag(gdp,1)           0.0793100826
    ## lag(cpi,1)          -0.0403555201
    ## lag(ommf,1)          0.0008753758
    ## lag(unemployment,1)  0.0356529087

``` r
e <- 4
eigen(A1[1:e, 1:e]) 
```

    ## eigen() decomposition
    ## $values
    ## [1] 0.9482826+0.132918i 0.9482826-0.132918i 0.9283627+0.000000i
    ## [4] 0.5096426+0.000000i
    ## 
    ## $vectors
    ##                            [,1]                       [,2]           [,3]
    ## [1,]  0.6310049921+0.077926762i  0.6310049921-0.077926762i -0.50811983+0i
    ## [2,] -0.7708131824+0.000000000i -0.7708131824+0.000000000i -0.85866430+0i
    ## [3,]  0.0004474034+0.008750458i  0.0004474034-0.008750458i  0.00454921+0i
    ## [4,] -0.0387991163-0.005001543i -0.0387991163+0.005001543i  0.06700120+0i
    ##                 [,4]
    ## [1,]  0.316012563+0i
    ## [2,] -0.696924129+0i
    ## [3,]  0.005440976+0i
    ## [4,]  0.643741574+0i

``` r
# VAR(2)
var2_mod <- stretched_variables |>
  model(fable::VAR(vars(!!!syms(myvars)) ~ AR(2)))
report(var2_mod)
```

    ## Warning in report.mdl_df(var2_mod): Model reporting is only supported for
    ## individual models, so a glance will be shown. To see the report for a specific
    ## model, use `select()` and `filter()` to identify a single model.

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1458. -2765. -2247. -2571.
    ##  2     2 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1474. -2797. -2301. -2602.
    ##  3     3 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1487. -2824. -2349. -2628.
    ##  4     4 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1502. -2853. -2397. -2657.
    ##  5     5 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1514. -2878. -2439. -2681.
    ##  6     6 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1525. -2900. -2478. -2702.
    ##  7     7 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1540. -2931. -2523. -2732.
    ##  8     8 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1553. -2956. -2563. -2757.
    ##  9     9 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1567. -2983. -2603. -2783.
    ## 10    10 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1579. -3008. -2641. -2808.
    ## # ℹ 284 more rows

``` r
glance(var2_mod)
```

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1458. -2765. -2247. -2571.
    ##  2     2 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1474. -2797. -2301. -2602.
    ##  3     3 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1487. -2824. -2349. -2628.
    ##  4     4 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1502. -2853. -2397. -2657.
    ##  5     5 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1514. -2878. -2439. -2681.
    ##  6     6 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1525. -2900. -2478. -2702.
    ##  7     7 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1540. -2931. -2523. -2732.
    ##  8     8 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1553. -2956. -2563. -2757.
    ##  9     9 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1567. -2983. -2603. -2783.
    ## 10    10 fable::VAR(vars(gdp, cpi, ommf, … <dbl[…]>   1579. -3008. -2641. -2808.
    ## # ℹ 284 more rows

``` r
# autoplot(ACF(augment(var2_mod)))
est.results.2 <- var2_mod[[2]][[1]]
p2 <- as.numeric(est.results.2$fit$spec["p"])
p2
```

    ## [1] 2

``` r
A2 <- as.matrix(est.results.2$fit$coef[-5,]) 
A2
```

    ##                               gdp           cpi        ommf  unemployment
    ## lag(gdp,1)           0.7203141521 -0.0217729456  -8.2393647  0.3056095047
    ## lag(cpi,1)          -0.1863804222  0.9903424791 -12.8256149  0.3477502603
    ## lag(ommf,1)         -0.0016368786  0.0011078707   1.1368545 -0.0033192556
    ## lag(unemployment,1) -0.0686577627  0.0154664922  -2.9527440  0.5567674019
    ## lag(gdp,2)           0.2491434183  0.0582525940  14.5596777 -0.6628388940
    ## lag(cpi,2)           0.1687171593 -0.0892968519   5.4489404  0.2605324879
    ## lag(ommf,2)          0.0003832655 -0.0003889693  -0.2044209  0.0006244564
    ## lag(unemployment,2)  0.0413437306 -0.0160667296   0.5426134 -0.1475376909
    ## lag(mortgage,2)     -0.0480904689 -0.0763785504  -1.4484617  0.4330854652
    ##                         mortgage
    ## lag(gdp,1)           0.187386001
    ## lag(cpi,1)           0.017877164
    ## lag(ommf,1)         -0.001222009
    ## lag(unemployment,1)  0.095513688
    ## lag(gdp,2)          -0.101575499
    ## lag(cpi,2)          -0.086824744
    ## lag(ommf,2)          0.001988573
    ## lag(unemployment,2) -0.087854968
    ## lag(mortgage,2)      0.185775552

``` r
eigen(A2[1:e, 1:e]) 
```

    ## eigen() decomposition
    ## $values
    ## [1] 1.0864078+0.04090729i 1.0864078-0.04090729i 0.6157314+0.09576891i
    ## [4] 0.6157314-0.09576891i
    ## 
    ## $vectors
    ##                           [,1]                      [,2]
    ## [1,]  0.188704518+0.075735998i  0.188704518-0.075735998i
    ## [2,]  0.977599641+0.000000000i  0.977599641+0.000000000i
    ## [3,] -0.008631552-0.003992078i -0.008631552+0.003992078i
    ## [4,]  0.052852070+0.008356016i  0.052852070-0.008356016i
    ##                           [,3]                      [,4]
    ## [1,] -0.7377559400+0.00000000i -0.7377559400+0.00000000i
    ## [2,] -0.5701625691+0.04965666i -0.5701625691-0.04965666i
    ## [3,]  0.0006780702-0.00172765i  0.0006780702+0.00172765i
    ## [4,]  0.2301278991-0.27423118i  0.2301278991+0.27423118i

``` r
# VAR(aic)
var_aic_mod <- stretched_variables |>
  model(fable::VAR(vars(!!!syms(myvars)), ic = "aic"))
report(var_aic_mod)
```

    ## Warning in report.mdl_df(var_aic_mod): Model reporting is only supported for
    ## individual models, so a glance will be shown. To see the report for a specific
    ## model, use `select()` and `filter()` to identify a single model.

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1460. -2810. -2667. -2667.
    ##  2     2 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1476. -2842. -2702. -2699.
    ##  3     3 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1489. -2869. -2732. -2725.
    ##  4     4 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1505. -2899. -2765. -2755.
    ##  5     5 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1517. -2924. -2793. -2779.
    ##  6     6 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1527. -2945. -2816. -2799.
    ##  7     7 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1543. -2975. -2850. -2829.
    ##  8     8 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1554. -2999. -2876. -2852.
    ##  9     9 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1567. -3025. -2904. -2878.
    ## 10    10 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1580. -3050. -2932. -2903.
    ## # ℹ 284 more rows

``` r
glance(var_aic_mod)
```

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1460. -2810. -2667. -2667.
    ##  2     2 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1476. -2842. -2702. -2699.
    ##  3     3 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1489. -2869. -2732. -2725.
    ##  4     4 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1505. -2899. -2765. -2755.
    ##  5     5 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1517. -2924. -2793. -2779.
    ##  6     6 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1527. -2945. -2816. -2799.
    ##  7     7 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1543. -2975. -2850. -2829.
    ##  8     8 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1554. -2999. -2876. -2852.
    ##  9     9 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1567. -3025. -2904. -2878.
    ## 10    10 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1580. -3050. -2932. -2903.
    ## # ℹ 284 more rows

``` r
# autoplot(ACF(augment(var_aic_mod)))
est.results.aic <- var_aic_mod[[2]][[1]]
paic <- as.numeric(est.results.aic$fit$spec["p"])
paic
```

    ## [1] 1

``` r
Aaic <- as.matrix(est.results.aic$fit$coef[-5,]) 
Aaic
```

    ##                              gdp           cpi        ommf unemployment
    ## lag(gdp,1)           0.887847361  0.0217889611   8.2431179 -0.299150832
    ## lag(cpi,1)          -0.040309211  0.9102616938 -12.3056235  0.508340797
    ## lag(ommf,1)         -0.001838565  0.0006564637   0.9470984 -0.002977637
    ## lag(unemployment,1) -0.065990607 -0.0126120208  -1.1787357  0.501980524
    ## constant             0.009337493  0.0004104281   0.2377328  0.006364703
    ##                          mortgage
    ## lag(gdp,1)           9.406624e-03
    ## lag(cpi,1)          -9.134790e-02
    ## lag(ommf,1)         -5.116659e-05
    ## lag(unemployment,1) -2.059308e-03
    ## constant             1.297683e-02

``` r
eigen(Aaic[1:e, 1:e]) 
```

    ## eigen() decomposition
    ## $values
    ## [1] 0.9369713+0.1525589i 0.9369713-0.1525589i 0.9092225+0.0000000i
    ## [4] 0.4640230+0.0000000i
    ## 
    ## $vectors
    ##                           [,1]                      [,2]            [,3]
    ## [1,] -0.437579832-0.254330180i -0.437579832+0.254330180i -0.366261111+0i
    ## [2,]  0.859829667+0.000000000i  0.859829667+0.000000000i -0.927412642+0i
    ## [3,]  0.001702422-0.008077469i  0.001702422+0.008077469i  0.004251305+0i
    ## [4,]  0.051690822+0.042342758i  0.051690822-0.042342758i  0.075766201+0i
    ##                 [,4]
    ## [1,] -0.398943892+0i
    ## [2,]  0.584735088+0i
    ## [3,] -0.006666657+0i
    ## [4,] -0.706317354+0i

``` r
# VAR(bic)
var_bic_mod <- stretched_variables |>
  model(fable::VAR(vars(!!!syms(myvars)), ic = "bic"))
report(var_bic_mod)
```

    ## Warning in report.mdl_df(var_bic_mod): Model reporting is only supported for
    ## individual models, so a glance will be shown. To see the report for a specific
    ## model, use `select()` and `filter()` to identify a single model.

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1451. -2803. -2696. -2673.
    ##  2     2 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1467. -2835. -2731. -2704.
    ##  3     3 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1481. -2861. -2759. -2730.
    ##  4     4 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1496. -2891. -2791. -2760.
    ##  5     5 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1508. -2916. -2818. -2784.
    ##  6     6 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1519. -2938. -2841. -2805.
    ##  7     7 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1534. -2968. -2873. -2835.
    ##  8     8 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1545. -2990. -2897. -2857.
    ##  9     9 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1558. -3016. -2925. -2882.
    ## 10    10 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1570. -3041. -2951. -2906.
    ## # ℹ 284 more rows

``` r
glance(var_bic_mod)
```

    ## # A tibble: 294 × 7
    ##      .id .model                            sigma2   log_lik    AIC   AICc    BIC
    ##    <int> <chr>                             <list>     <dbl>  <dbl>  <dbl>  <dbl>
    ##  1     1 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1451. -2803. -2696. -2673.
    ##  2     2 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1467. -2835. -2731. -2704.
    ##  3     3 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1481. -2861. -2759. -2730.
    ##  4     4 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1496. -2891. -2791. -2760.
    ##  5     5 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1508. -2916. -2818. -2784.
    ##  6     6 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1519. -2938. -2841. -2805.
    ##  7     7 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1534. -2968. -2873. -2835.
    ##  8     8 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1545. -2990. -2897. -2857.
    ##  9     9 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1558. -3016. -2925. -2882.
    ## 10    10 "fable::VAR(vars(gdp, cpi, ommf,… <dbl[…]>   1570. -3041. -2951. -2906.
    ## # ℹ 284 more rows

``` r
# autoplot(ACF(augment(var_bic_mod)))
est.results.bic <- var_bic_mod[[2]][[1]]
pbic <- as.numeric(est.results.bic$fit$spec["p"])
pbic
```

    ## [1] 1

``` r
Abic <- as.matrix(est.results.bic$fit$coef[-5,]) 
Abic
```

    ##                              gdp           cpi        ommf unemployment
    ## lag(gdp,1)           0.938146470  0.0239998506   9.5237344 -0.264865520
    ## lag(cpi,1)          -0.003617591  0.9118744682 -11.3714541  0.533350856
    ## lag(ommf,1)         -0.001171870  0.0006857682   0.9640724 -0.002523198
    ## lag(unemployment,1) -0.038854740 -0.0114192680  -0.4878559  0.520477107
    ##                          mortgage
    ## lag(gdp,1)           0.0793100826
    ## lag(cpi,1)          -0.0403555201
    ## lag(ommf,1)          0.0008753758
    ## lag(unemployment,1)  0.0356529087

``` r
eigen(Abic[1:e, 1:e])  
```

    ## eigen() decomposition
    ## $values
    ## [1] 0.9482826+0.132918i 0.9482826-0.132918i 0.9283627+0.000000i
    ## [4] 0.5096426+0.000000i
    ## 
    ## $vectors
    ##                            [,1]                       [,2]           [,3]
    ## [1,]  0.6310049921+0.077926762i  0.6310049921-0.077926762i -0.50811983+0i
    ## [2,] -0.7708131824+0.000000000i -0.7708131824+0.000000000i -0.85866430+0i
    ## [3,]  0.0004474034+0.008750458i  0.0004474034-0.008750458i  0.00454921+0i
    ## [4,] -0.0387991163-0.005001543i -0.0387991163+0.005001543i  0.06700120+0i
    ##                 [,4]
    ## [1,]  0.316012563+0i
    ## [2,] -0.696924129+0i
    ## [3,]  0.005440976+0i
    ## [4,]  0.643741574+0i

``` r
# Cross-Validating Monthly RGDP at Basic Prices 
h <- 1

# Unconditional Mean Forecast
gdp_mean_cv <- forecast(gdp_mean_mod, h = h)

# Naive Forecast
gdp_naive_cv <- forecast(gdp_naive_mod, h = h)

# Drift/Random Walk Forecast
gdp_rw_cv <- forecast(gdp_rw_mod, h = h)

# AR(1)
gdp_ar1_cv <- forecast(gdp_ar1_mod, h = h)

# AR(2)
gdp_ar2_cv <- forecast(gdp_ar2_mod, h = h)

# AR(aic)
gdp_ar_aic_cv <- forecast(gdp_ar_aic_mod, h = h)

# AR(bic)
gdp_ar_bic_cv <- forecast(gdp_ar_bic_mod, h = h)

# VAR(1)
var1_cv <- forecast(var1_mod, h = h)
colnames(var1_cv$.mean) <- myvars
  
# VAR(2)
var2_cv <- forecast(var2_mod, h = h) 
colnames(var2_cv$.mean) <- myvars

# VAR(aic)
var_aic_cv <- forecast(var_aic_mod, h = h)
colnames(var_aic_cv$.mean) <- myvars

# VAR(bic)
var_bic_cv <- forecast(var_bic_mod, h = h) 
colnames(var_bic_cv$.mean) <- myvars
```

``` r
# Check Model Errors 
# Unconditional Mean Forecast
gdp_mean_cv_error <- accuracy(gdp_mean_cv, stat_variables) 

# Naive Forecast
gdp_naive_cv_error <- accuracy(gdp_naive_cv, stat_variables)

# Random Walk with Drift Forecast
gdp_rw_cv_error <- accuracy(gdp_rw_cv, stat_variables)

# AR(1)
gdp_ar1_cv_error <- accuracy(gdp_ar1_cv, stat_variables)

# AR(2)
gdp_ar2_cv_error <- accuracy(gdp_ar2_cv, stat_variables)

# AR(aic)
gdp_ar_aic_cv_error <- accuracy(gdp_ar_aic_cv, stat_variables)

# AR(bic)
gdp_ar_bic_cv_error <- accuracy(gdp_ar_bic_cv, stat_variables)

# VAR(1)
var1_cv_error <- accuracy(var1_cv, stat_variables)

# VAR(2)
var2_cv_error <- accuracy(var2_cv, stat_variables)

# VAR(aic)
var_aic_cv_error <- accuracy(var_aic_cv, stat_variables)

# VAR(bic)
var_bic_cv_error <- accuracy(var_bic_cv, stat_variables)
```

I have kept all error metrics, except for MPE and MAPE. As data trends
near zero, MPE and MAPE are pushed towards infinity, giving unreasonably
inflated values.

``` r
# Join Error Tsibbles 
gdp_errors <- rbind(gdp_mean_cv_error,
                    gdp_naive_cv_error,
                    gdp_rw_cv_error,
                    gdp_ar1_cv_error,
                    gdp_ar2_cv_error,
                    gdp_ar_aic_cv_error,
                    gdp_ar_bic_cv_error) |>
  mutate(`.response` = "gdp", .after = 1) |>
  rbind(var1_cv_error,
        var2_cv_error,
        var_aic_cv_error,
        var_bic_cv_error) |>
  select(-c(MPE, MAPE)) |> # drop bc data trends near 0 and / near 0 -> infinity.
  filter(.response == "gdp")
gdp_errors
```

    ## # A tibble: 11 × 9
    ##    .model            .response .type       ME   RMSE     MAE  MASE RMSSE    ACF1
    ##    <chr>             <chr>     <chr>    <dbl>  <dbl>   <dbl> <dbl> <dbl>   <dbl>
    ##  1 "avg"             gdp       Test  -7.80e-3 0.0283 0.0161  0.690 0.717  0.868 
    ##  2 "NAIVE(gdp)"      gdp       Test  -6.12e-5 0.0139 0.00587 0.251 0.352  0.292 
    ##  3 "RW(gdp ~ drift(… gdp       Test  -9.97e-5 0.0139 0.00589 0.252 0.353  0.292 
    ##  4 "AR(gdp ~ order(… gdp       Test  -2.36e-4 0.0138 0.00571 0.244 0.349  0.262 
    ##  5 "AR(gdp ~ order(… gdp       Test  -1.72e-4 0.0148 0.00587 0.251 0.374  0.0120
    ##  6 "AR(gdp, ic = \"… gdp       Test   1.18e-4 0.0150 0.00617 0.264 0.379 -0.0653
    ##  7 "AR(gdp, ic = \"… gdp       Test  -5.09e-5 0.0149 0.00607 0.260 0.377 -0.0183
    ##  8 "fable::VAR(vars… gdp       Test  -1.26e-4 0.0151 0.00608 0.260 0.382  0.181 
    ##  9 "fable::VAR(vars… gdp       Test  -1.34e-4 0.0152 0.00621 0.265 0.386 -0.0228
    ## 10 "fable::VAR(vars… gdp       Test  -7.06e-4 0.0153 0.00634 0.271 0.387 -0.0985
    ## 11 "fable::VAR(vars… gdp       Test   2.48e-4 0.0155 0.00622 0.266 0.391  0.105

``` r
saveRDS(gdp_errors, file = "benchmark_gdp_cv_errors.rds")

# Ensemble 
# Join Forecasts
ensemble_gdp <- bind_cols(
  stat_variables |> as_tsibble() |> 
    filter(date >= first(gdp_mean_cv$date),date <= last(gdp_mean_cv$date)) |>
    select(actual = gdp),
  gdp_mean_cv |> as_tsibble() |> select(Date = date, id = .id, mean = .mean),
  gdp_naive_cv |> as_tsibble() |> select(naive = .mean),
  gdp_rw_cv |> as_tsibble() |> select(rw = .mean),
  gdp_ar1_cv |> as_tsibble() |> select(ar1 = .mean),
  gdp_ar2_cv |> as_tsibble() |> select(ar2 = .mean),
  gdp_ar_aic_cv |> as_tsibble() |> select(ar_aic = .mean),
  gdp_ar_bic_cv |> as_tsibble() |> select(ar_bic = .mean)) 
```

    ## New names:
    ## • `date` -> `date...2`
    ## • `date` -> `date...7`
    ## • `.id` -> `.id...8`
    ## • `.model` -> `.model...9`
    ## • `date` -> `date...11`
    ## • `.id` -> `.id...12`
    ## • `.model` -> `.model...13`
    ## • `date` -> `date...15`
    ## • `.id` -> `.id...16`
    ## • `.model` -> `.model...17`
    ## • `date` -> `date...19`
    ## • `.id` -> `.id...20`
    ## • `.model` -> `.model...21`
    ## • `date` -> `date...23`
    ## • `.id` -> `.id...24`
    ## • `.model` -> `.model...25`
    ## • `date` -> `date...27`
    ## • `.id` -> `.id...28`
    ## • `.model` -> `.model...29`

``` r
ensemble_var <- bind_cols(
  date = var1_cv$date,
  var1 = var1_cv$.mean[, "gdp"],
  var2 = var2_cv$.mean[, "gdp"],
  var_aic = var_aic_cv$.mean[, "gdp"],
  var_bic = var_bic_cv$.mean[, "gdp"])

ensemble_gdp <- full_join(ensemble_gdp, 
                          ensemble_var, by = c("Date" = "date")) |>
  as.data.frame() |>
  select(-contains("..."),
         date = Date)
  

# Format Data Longer
ensemble_gdp_long <- pivot_longer(ensemble_gdp, 
                              cols = -c(date, id),
                              names_to = "variable")
# Plot Forecasts
ggplot() +
  geom_line(
    data = ensemble_gdp_long,
    aes(
      x = date,
      y = value
    )
  ) +
  facet_wrap(~variable, ncol = 1) +
  scale_x_yearmonth(
    date_breaks = "2 year",
    date_labels = "%Y"
    ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 90)
  )
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-13-1.png)<!-- -->

# Monthly CPI Models

Note: VAR(1), VAR(2), VAR(aic) and VAR(bic) are included in the prior
VAR models.

## Initialize Models

``` r
# Specify VAR Variables
myvars <- c("gdp", "cpi", "ommf", "twoyear", 
            "unemployment", "mortgage", "exch")

# Stretch Tsibble for CV
stretched_variables <- stat_variables |>
  stretch_tsibble(.init = 12, .step = 1) |>
  filter(.id != max(.id))

# Unconditional Mean Forecast
cpi_mean_mod <- stretched_variables |>
  model(avg = MEAN(cpi))

# Naive Forecast
cpi_naive_mod <- stretched_variables |>
  model(NAIVE(cpi))

# Random Walk with Drift Forecast
cpi_rw_mod <- stretched_variables |>
  model(RW(cpi ~ drift()))

# AR(1)
cpi_ar1_mod <- stretched_variables |>
  model(AR(cpi ~ order(1)))

# AR(2)
cpi_ar2_mod <- stretched_variables |>
  model(AR(cpi ~ order(2)))

# AR(aic)
cpi_ar_aic_mod <- stretched_variables |>
  model(AR(cpi, ic = "aic"))

# AR(bic)
cpi_ar_bic_mod <- stretched_variables |>
  model(AR(cpi, ic = "bic"))
```

## Cross-Validating Monthly RGDP at Basic Prices

``` r
# Forecast Horizon
h <- 1

# Unconditional Mean Forecast
cpi_mean_cv <- forecast(cpi_mean_mod, h = h)

# Naive Forecast
cpi_naive_cv <- forecast(cpi_naive_mod, h = h)

# Drift/Random Walk Forecast
cpi_rw_cv <- forecast(cpi_rw_mod, h = h)

# AR(1)
cpi_ar1_cv <- forecast(cpi_ar1_mod, h = h)

# AR(2)
cpi_ar2_cv <- forecast(cpi_ar2_mod, h = h)

# AR(aic)
cpi_ar_aic_cv <- forecast(cpi_ar_aic_mod, h = h)

# AR(bic)
cpi_ar_bic_cv <- forecast(cpi_ar_bic_mod, h = h)
```

## Check Model Errors

``` r
# Unconditional Mean Forecast
cpi_mean_cv_error <- accuracy(cpi_mean_cv, stat_variables) 

# Naive Forecast
cpi_naive_cv_error <- accuracy(cpi_naive_cv, stat_variables)

# Random Walk with Drift Forecast
cpi_rw_cv_error <- accuracy(cpi_rw_cv, stat_variables)

# AR(1)
cpi_ar1_cv_error <- accuracy(cpi_ar1_cv, stat_variables)

# AR(2)
cpi_ar2_cv_error <- accuracy(cpi_ar2_cv, stat_variables)

# AR(aic)
cpi_ar_aic_cv_error <- accuracy(cpi_ar_aic_cv, stat_variables)

# AR(bic)
cpi_ar_bic_cv_error <- accuracy(cpi_ar_bic_cv, stat_variables)

# Join Error Tsibbles 
cpi_errors <- rbind(cpi_mean_cv_error,
                    cpi_naive_cv_error,
                    cpi_rw_cv_error,
                    cpi_ar1_cv_error,
                    cpi_ar2_cv_error,
                    cpi_ar_aic_cv_error,
                    cpi_ar_bic_cv_error) |>
  mutate(`.response` = "cpi", .after = 1) |>
  rbind(var1_cv_error,
        var2_cv_error,
        var_aic_cv_error,
        var_bic_cv_error) |>
  select(-c(MPE, MAPE)) |> # drop bc data trends near 0 and / near 0 -> infinity.
  filter(.response == "cpi")
cpi_errors
```

    ## # A tibble: 11 × 9
    ##    .model            .response .type      ME    RMSE     MAE  MASE RMSSE    ACF1
    ##    <chr>             <chr>     <chr>   <dbl>   <dbl>   <dbl> <dbl> <dbl>   <dbl>
    ##  1 "avg"             cpi       Test  3.00e-3 0.0128  0.00874 0.707 0.790  0.942 
    ##  2 "NAIVE(cpi)"      cpi       Test  1.31e-5 0.00423 0.00323 0.261 0.261  0.183 
    ##  3 "RW(cpi ~ drift(… cpi       Test  6.46e-5 0.00425 0.00326 0.263 0.262  0.184 
    ##  4 "AR(cpi ~ order(… cpi       Test  2.32e-4 0.00423 0.00322 0.260 0.260  0.233 
    ##  5 "AR(cpi ~ order(… cpi       Test  3.01e-4 0.00418 0.00321 0.260 0.257  0.0373
    ##  6 "AR(cpi, ic = \"… cpi       Test  1.44e-4 0.0166  0.00486 0.393 1.02  -0.335 
    ##  7 "AR(cpi, ic = \"… cpi       Test  8.11e-5 0.0166  0.00490 0.396 1.02  -0.334 
    ##  8 "fable::VAR(vars… cpi       Test  6.60e-4 0.00443 0.00345 0.279 0.273  0.207 
    ##  9 "fable::VAR(vars… cpi       Test  7.59e-4 0.00441 0.00345 0.279 0.271  0.0242
    ## 10 "fable::VAR(vars… cpi       Test  6.55e-4 0.00444 0.00342 0.277 0.273  0.0873
    ## 11 "fable::VAR(vars… cpi       Test  6.84e-4 0.00443 0.00346 0.280 0.273  0.188

``` r
saveRDS(cpi_errors, file = "benchmark_cpi_cv_errors.rds")
```

``` r
# Ensemble 
# Join Forecasts
ensemble_cpi <- bind_cols(
  stat_variables |> as_tsibble() |> 
    filter(date >= first(cpi_mean_cv$date),date <= last(cpi_mean_cv$date)) |>
    select(actual = cpi),
  cpi_mean_cv |> as_tsibble() |> select(Date = date, id = .id, mean = .mean),
  cpi_naive_cv |> as_tsibble() |> select(naive = .mean),
  cpi_rw_cv |> as_tsibble() |> select(rw = .mean),
  cpi_ar1_cv |> as_tsibble() |> select(ar1 = .mean),
  cpi_ar2_cv |> as_tsibble() |> select(ar2 = .mean),
  cpi_ar_aic_cv |> as_tsibble() |> select(ar_aic = .mean),
  cpi_ar_bic_cv |> as_tsibble() |> select(ar_bic = .mean)) 
```

    ## New names:
    ## • `date` -> `date...2`
    ## • `date` -> `date...7`
    ## • `.id` -> `.id...8`
    ## • `.model` -> `.model...9`
    ## • `date` -> `date...11`
    ## • `.id` -> `.id...12`
    ## • `.model` -> `.model...13`
    ## • `date` -> `date...15`
    ## • `.id` -> `.id...16`
    ## • `.model` -> `.model...17`
    ## • `date` -> `date...19`
    ## • `.id` -> `.id...20`
    ## • `.model` -> `.model...21`
    ## • `date` -> `date...23`
    ## • `.id` -> `.id...24`
    ## • `.model` -> `.model...25`
    ## • `date` -> `date...27`
    ## • `.id` -> `.id...28`
    ## • `.model` -> `.model...29`

``` r
ensemble_cpi <- full_join(ensemble_cpi, 
                          ensemble_var, by = c("Date" = "date")) |>
  as.data.frame() |>
  select(-contains("..."),
         date = Date)
  

# Format Data Longer
ensemble_cpi_long <- pivot_longer(ensemble_cpi, 
                              cols = -c(date, id),
                              names_to = "variable")
# Plot Forecasts
ggplot() +
  geom_line(
    data = ensemble_cpi_long,
    aes(
      x = date,
      y = value
    )
  ) +
  facet_wrap(~variable, ncol = 1) +
    scale_x_yearmonth(
    date_breaks = "2 year",
    date_labels = "%Y"
    ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 90)
  )
```

![](benchmark_models_files/figure-gfm/unnamed-chunk-17-1.png)<!-- -->
