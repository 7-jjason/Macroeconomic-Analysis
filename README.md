# Macroeconomic Analysis

Collects, Analyzes, Transforms, and Forecasts Canadian Macroeconomic Data. 

ANALYSES

CPI Analysis
- cpi_granular_analysis.Rmd
  - Heatmap.
  - By CANSIM hierarchy.
- cpi_analysis.Rmd
  - Incomplete PCA and modelling of CPI.
- inflation_by_income.Rmd
  - Maps inflation to income quintiles and their respective spending habits. 
  - Shows the dollar value of the effect of inflation on each quintile, and in relation to their respective incomes.

Energy Analysis
- cftc_cot_nat_gas
  - Collects and visualizes the Commodity Futures Trading Commission's natural gas and products Commitment of Traders report.
- cftc_cot_petroleum
  - Collects and visualizes the Commodity Futures Trading Commission's petroleum and products Commitment of Traders report.
- eia_weekly_release
  - Collects and visualizes the Energy Information Association's weekly Petroleum Status Report.
    - U.S. Petroleum Balance Sheet.
    - Stock of Crude Oil by PAD District.
  - Incomplete - collects and visualizes the Energy Information Association's weekly Natural Gas Storage Report.
  - Incomplete - collects and visualizes the Energy Information Association's daily spot rates.
- mapping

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
- Uses cross-validation on a variety of benchmark models (Naive, AR, Intuitive VAR's).

My Forecasting Models
- Monthly and quarterly GDP and CPI VARX models.
- Monthly GDP and CPI FAVAR models.
- Incomplete - nowcasting GDP and CPI DFVAR models.

Replicated Forecasting Models
- Currently empty.


OTHER FILES

gdp_splice.R
- A file to properly splice old and new Canadian GDP data sets.


