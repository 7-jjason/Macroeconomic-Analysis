# Macroeconomic Analysis #

This repository is devoted to the macroeconomic analyses of the Canadian and, 
to a lesser extent, of the United States' economies in R. Analyses are 
partitioned topically into benchmark forecasting models, forecasting models, 
analysis of CPI, analysis of financial markets, analysis of household stress, 
analysis of international economics and trade, and analysis of labour markets. 
A file hierarchy is given below, with occasional annotation.

Generally:
- Markdown (.md) files contain annotated scripts.
- RMarkdown (.Rmd) files contain the unrendered code. 
- unnamed-chunk-##-#.png files are the individual plots 
  printed in the .md file.

Benchmark Forecasting Models
- benchmark_models.md
  - Collects Statistics Canada data;
  - Imputes and transform the frequency of data;
  - Splices short data series';
  - Applies seasonal differences where applicable;
  - Formats data sets for cross-validation;
  - Fits naive, simple AR, and intuitive VAR models;
  - Checks each model for stability;
  - Forecasts each model at each cross-validation subset;
  - Computes error metrics for each model, and;
  - Visualizes these benchmark forecasts.

CPI Analysis
- cpi_granular_analysis.html
  - Unfortunately the use of the R package plotly to create an interactive plot
    does not allow the file to render.
- cpi_granular_analysis.Rmd
  - Collect inflation data from Statistics Canada;
  - Partitions CPI data into relevant data hierarchies;
  - Filters out irrelevant data;
  - Maps historical CPI weights and rates to each other at various hierarchical 
    levels, and;
  - Visualizes the contribution to CPI by product group and the variation within
    each product group.
- cpi_granular_analysis_files/
  - Contains graphs printed in cpi_granular_analysis.html.
- inflation_by_income.md
  - Collects Statistics Canada data from the "Distribution of household economic 
    accounts, income, consumption and savings" and the "Consumer Price Index" 
    tables;
  - Filters out irrelevant data from data sets;
  - Transforms and joins data sets that use different schemas;
  - Calculates and visualizes the effective year-over-year percent change in CPI 
    relative to income by income quintile and across a variety of consumer 
    product groups.
  - Calculates and visualizes the same metric as above, except for adjusted
    levels of income and spending per income quintile, which accounts for 
    government subsidization.
- inflation_by_income.Rmd
  - Unrendered file.
- inflation_by_income_files/
  - Contains graphs printed in inflation_by_income.md.

Financial Markets Analysis
- bond_auctions.md
  - Collects, transforms, and visualizes bond auction data to provide a 
    time-series outlook on a variety of government securities.
- net_flows_analysis.md
  - Collects and visualizes net capital flows into/out of Canada.
- yield_curve.md
  - Visualizes the Canadian yield curve at a variety of time horizons, indicating how it moves.
- yield_curve_continuous.md
  - Visualizes the Canadian yield curve at the long term, indicating how it moves.
- yield_curve_last_30_days.md
 - Visualizes the Canadian yield curve at at the short term, indicating how it moves.
- yield_curve_united_states.md
  - Visualizes the United States yield curve over time, indicating how it moves.

Household Stress Analysis - unfinished and to be merged with CPI Analysis
- credit.R
- lorenz_gini.R

International Economics Analysis
- international_trade.md
  - Collects, transforms, and visualizes Canadian principal trading partner data
    to analyze trade relationships by region and trade in aggreagate.
- trade_by_province.Rmd
  - Collects, transforms, and visualizes international trade by Canadian province
    data using geospatial data to map a those trade values to Canadian provinces visually.

Labour Analysis
- beveridge_plus.R
- beveridge_short_yoy.R

Forecasting Models
- Data
  - Contains a dated monthly US GDP CSV.
- Direct VAR
  - Uses a quarterly VAR model to forecast Canadian CPI and GDP growth, among 
    other macroeconomic variables.
    - initialize_1.R
    - data_collection_2.R
    - data_cleaning_3a.R
    - var_model_4a.R
    - cross_validation_4b.R
    - var_forecast_5.R
    - data_visualization_6.R
- Indirect VAR
  - Monthly_CPI_GDP_Forecasts.Rmd
    - Uses a monthly VARX model to forecast Canadian CPI and GDP growth, among 
      other macroeconomic variables.
- Indirect FAVAR
  - initialization_1.R
  - data_collection_2.R
  - clean_data_3.R
  - pca_4.R (only need standardization from this script, that is, step 1. PCA 
             truly occurs in favar_indirect.R.)
  - favar_indirect.R

Other Files
gdp_splice.R
- A file to properly splice old and new Canadian GDP data sets, used in various files.
