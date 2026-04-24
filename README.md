# Macroeconomic Analysis

A collection of macroeconomic analyses of the **Canadian economy** (and, to a lesser extent, the **United States economy**) written in R. The repository covers benchmark and structural forecasting models, inflation, financial markets, household financial stress, international trade, and labour markets.

---
  
  Repository Structure
  
  ```
.
├── Benchmark Forecasting Models/
    └── benchmark_models.md
├── CPI Analysis/
    ├── cpi_granular_analysis.Rmd
    ├── cpi_granular_analysis_files/
    ├── inflation_by_income.md
    ├── inflation_by_income.Rmd
    └── inflation_by_income_files/
  ├── Financial Markets Analysis/
    ├── bond_auctions.md
    ├── net_flows_analysis.md
    ├── yield_curve.md
    ├── yield_curve_continuous.md
    ├── yield_curve_last_30_days.md
    └── yield_curve_united_states.md
├── Household Stress Analysis/
    ├── credit.R
    └── lorenz_gini.R
├── International Economics Analysis/
    ├── international_trade.md
    └── trade_by_province.Rmd
├── Labour Analysis/
    ├── beveridge_plus.R
    └── beveridge_short_yoy.R
├── Forecasting Models/
    ├── Data/
    ├── Direct VAR/
    |   ├── initialize_1.R
    |   ├── data_collection_2.R
    |   ├── data_cleaning_3a.R
    |   ├── variable_selection_3b.R - unfinished
    |   ├── var_model_4a.R
    |   ├── cross_validation_4b.R
    │   ├── var_forecast_5.R
    │   └── data_visualization_6.R
    ├── Indirect VAR/
    │   └── Monthly_CPI_GDP_Forecasts.Rmd
    └── Indirect FAVAR/
        ├── initialization_1.R
        ├── data_collection_2.R
        ├── clean_data_3.R
        ├── pca_4.R
        └── favar_indirect.R

```

> **File conventions**
  > - `.md` — Rendered, annotated analysis scripts
> - `.Rmd` — Unrendered R Markdown source
> - `unnamed-chunk-##-#.png` — Individual plots printed within `.md` files

---
  
  Analyses
  
  Benchmark Forecasting Models
  `benchmark_models.md`

Establishes a forecasting baseline for the Canadian economy. The script collects Statistics Canada data, imputes missing values, adjusts data frequency, splices short series, applies seasonal differencing where appropriate, and formats data for cross-validation. Naive, simple AR, and intuitive VAR models are fit, checked for stability, and evaluated against cross-validation subsets using standard error metrics.

---
  
  CPI Analysis
  
  **`cpi_granular_analysis.Rmd`** — Collects Statistics Canada inflation data and partitions it into hierarchical product groups. Maps historical CPI weights and rates across hierarchy levels, and visualizes contributions to headline CPI by product group as well as within-group variation.

> Note: This file renders an interactive Plotly chart, which prevents the `.html` output from displaying correctly in GitHub's viewer. Use the `.Rmd` source directly.

**`inflation_by_income.md`** — Joins CPI data with Statistics Canada's *Distribution of Household Economic Accounts* table to calculate effective year-over-year CPI changes by income quintile across a range of product groups. A second set of estimates adjusts for government subsidization using modified income and spending levels.

---
  
  Financial Markets Analysis
  
  | File | Description |
  |---|---|
  | `bond_auctions.md` | Time-series analysis of Canadian government bond auction data across a range of securities |
  | `net_flows_analysis.md` | Visualization of net capital flows into and out of Canada |
  | `yield_curve.md` | Canadian yield curve across multiple time horizons |
  | `yield_curve_continuous.md` | Long-run evolution of the Canadian yield curve |
  | `yield_curve_last_30_days.md` | Short-run (30-day) movements of the Canadian yield curve |
  | `yield_curve_united_states.md` | Historical evolution of the U.S. yield curve |
  
  ---
  
  Household Stress Analysis *(in progress — to be merged with CPI Analysis)*
  
  | File | Description |
  |---|---|
  | `credit.R` | Credit stress indicators |
  | `lorenz_gini.R` | Lorenz curve and Gini coefficient estimation |
  
  ---
  
  International Economics Analysis
  
  **`international_trade.md`** — Collects and transforms Statistics Canada trade data to analyze Canadian export and import relationships by principal trading partner and region, in aggregate and over time.

**`trade_by_province.Rmd`** — Maps international trade values to Canadian provinces using geospatial data, providing a visual breakdown of trade activity at the sub-national level.

---
  
  Labour Analysis
  
  | File | Description |
  |---|---|
  | `beveridge_plus.R` | Extended Beveridge curve estimation |
  | `beveridge_short_yoy.R` | Short-run, year-over-year Beveridge curve analysis |
  
  ---
  
  Forecasting Models
  
  Three model families are implemented, each progressively more complex.

**Direct VAR** (`Direct VAR/`)
Uses a quarterly VAR to directly forecast Canadian CPI and GDP growth.

**Indirect VAR** (`Indirect VAR/`)
Uses a monthly VARX to forecast Canadian CPI, GDP growth, and related macroeconomic variables. The pipeline is modular:
  
  | Script | Role |
  |---|---|
  | `initialize_1.R` | Environment setup |
  | `data_collection_2.R` | Data retrieval |
  | `data_cleaning_3a.R` | Cleaning and transformation |
  | `var_model_4a.R` | Model specification and estimation |
  | `cross_validation_4b.R` | Cross-validation |
  | `var_forecast_5.R` | Forecasting |
  | `data_visualization_6.R` | Output visualization |
  
  **Indirect FAVAR** (`Indirect FAVAR/`)
Extends the VAR framework by incorporating latent factors extracted via PCA, following the Factor-Augmented VAR (FAVAR) approach. `pca_4.R` is only required for standardization; factor extraction and model estimation occur in `favar_indirect.R`.

---
  
  Utilities
  
  **`gdp_splice.R`** — Splices legacy and current Statistics Canada GDP data series to construct a consistent long-run series. Used across multiple analyses.

---
  
  ## Data Sources
  
  - Statistics Canada (CANSIM)
  - Federal Reserve Economic Database (FRED)
  - Capital IQ

---
  
  ## Requirements
  
  - **R** (≥ 4.x recommended)
- Key packages: `tidyverse`, `vars`, `forecast`, `cansim`, `plotly`, `sf` *(see individual scripts for full dependency lists)*