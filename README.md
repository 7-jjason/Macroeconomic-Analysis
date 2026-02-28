# Macroeconomic Analysis #

Collects, Analyzes, Transforms, and Forecasts Canadian and, to a Lesser Extent, the United States' Macroeconomic Data. 

ANALYSES
CPI Analysis
- cpi_granular_analysis.Rmd
  - Heatmap.
  - By CANSIM hierarchy.
- inflation_by_income.Rmd
  - Maps inflation to income quintiles and their respective spending habits. 
  - Shows the dollar value of the effect of inflation on each quintile, and in relation to their respective incomes.

Financial Markets Analysis
- bond_auctions.Rmd
  - Collects, transforms, and visualizes bond auction data to provide a time series outlook on a variety of government securities.
- net_flows_analysis.Rmd
  - Collects and visualizes net capital flows into/out of Canada.
- yield_curve.Rmd
  - Visualizes the Canadian yield curve at a variety of time horizons, indicating how it moves.
- yield_curve_continuous.Rmd
  - Visualizes the Canadian yield curve at the long term, indicating how it moves.
- yield_curve_last_30_days.Rmd
 - Visualizes the Canadian yield curve at at the short term, indicating how it moves.
- yield_curve_united_states.Rmd
  - Visualizes the United States yield curve over time, indicating how it moves.

Household Stress Analysis
- credit.R
- lorenz_gini.R

International Economics Analysis
- international_trade.Rmd
- trade_by_province.Rmd

Labour Analysis
- beveridge_plus.R
- beveridge_short_yoy.R

FORECASTING 
Benchmark Forecasting Models 
- Uses cross-validation on a variety of benchmark models (Naive, AR, Intuitive VAR's) to get benchmark forecast errors.

My Forecasting Models
- Monthly and quarterly GDP and CPI VARX models.
- Monthly GDP and CPI FAVAR models.
- Incomplete - nowcasting GDP and CPI DFVAR models.

Replicated Forecasting Models
- Incomplete.


OTHER FILES
gdp_splice.R
- A file to properly splice old and new Canadian GDP data sets.


