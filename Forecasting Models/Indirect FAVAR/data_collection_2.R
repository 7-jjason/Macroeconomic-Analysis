# #############################################################################
# # Data Collection # 
# #############################################################################

# #############################################################################
# # Real Activity (GDP and its Components, Labour Indicators) # 
# #############################################################################

mgdp <- tsibble_cansim("v65201210") |>
  rename(gdp = series)
mgdp_arch <- tsibble_cansim("v2035827") |>
  rename(gdp = series)

# #############################################################################
# # Labour Block # 
# #############################################################################

# Unemployment 
unemployment <- tsibble_cansim("v2062813") |>
  rename(unem = series)
# Labor Force 
labourForce <- tsibble_cansim("v2062810") |>
  rename(lf = series)
# Average Earnings for Hourly Paid Employees
earnHrly <- tsibble_cansim("v54027309") |>
  rename(hrly = series) 
# Average Earnings for Salaried Employees
earnSalary <- tsibble_cansim("v54532238") |>
  rename(salary = series)
# Union Growth
union <- tsibble_cansim("v3311708") |>
  rename(union = series)
# Average Unemployment Duration (weeks)
unemDur <- tsibble_cansim("v1078667526") |>
  rename(unemdur = series)
# Actual Hours Worked at All Jobs
hrsWorked <- tsibble_cansim("v2685140") |>
  rename(hours = series)

Sys.sleep(0.05)

# #############################################################################
# # Consumption and Investment Block # 
# #############################################################################

# Retail Trade
retail <- tsibble_cansim("v1446859483") |>
  rename(retail = series)
retail_archived <- tsibble_cansim("v52367097") |>
  rename(retail = series) 
# Credit Cards Liabilities
cc <- tsibble_cansim("v1231415614") |>
  rename(cc = series)
# Non-Bank Lending Liabilities
nonbank <- tsibble_cansim("v1231415619") |>
  rename(nonbank = series)
# Residential Mortgages Liabilities
resMortgage <- tsibble_cansim("v1231415621") |>
  rename(mortgage = series)
# Net Flows of Canadian Money Market Instruments, Governments
flowsGovt <- tsibble_cansim("v61915658") |>
  rename(flowsGovt = series)
# Net Flows of Canadian Money Market Instruments, Corporations
flowsCorp <- tsibble_cansim("v61915667") |>
  rename(flowsCorp = series)
# Canadian Equity and Investment Fund Shares
equity <- tsibble_cansim("v61915712") |>
  rename(equity = series)

# #############################################################################
# # Government Block # 
# #############################################################################

# Public Administration Employment
govtEmp <- tsibble_cansim("v2066969") |>
  rename(govtEmp = series)

Sys.sleep(0.05)

# #############################################################################
# # Trade Block # 
# #############################################################################

# Imports from US
importUS <- tsibble_cansim("v87008840") |>
  rename(tradeUS = series)
# Imports from China
importChina <- tsibble_cansim("v87008849") |>
  rename(tradeChina = series)
# Exports to US
exportUS <- tsibble_cansim("v87008956") |>
  rename(exportUS = series)
# Exports to China
exportChina <- tsibble_cansim("v87008965") |>
  rename(exportChina = series)

Sys.sleep(0.05)

# #############################################################################
# # Financial Markets Block # 
# #############################################################################

# 3 Month Canadian Treasury Bill
tbill_d <- tsibble_cansim("v39065") |>
  rename(tbill = series)
# 2 Year Canadian Bond
tenyear_d <- tsibble_cansim("v39055") |>
  rename(tenyear =series)
# USD/CAD Exchange Rate
exch_d <- tsibble_cansim("v111666248") |>
  rename(exch = series)
exch_archived <- tsibble_cansim("v37432") |> 
  rename(exch = series)
# Money Supply (M3)
m3 <- tsibble_cansim("v41552785") |>
  rename(m3 = series)
# Inter-Bank Deposits
bankDep <- tsibble_cansim("v37215") |>
  rename(bankDep = series)
# Real Return Bond Index
rrb_raw <- read.csv('../../data/RRB_INDEX_RATIO.csv',
                    sep = ";")

# #############################################################################
# CPI Block #
# #############################################################################

# Consumer Price Index 
cpi <- tsibble_cansim("v41690914") |>
  rename(cpi = series)
# Industrial Product Price Index 
ippi <- tsibble_cansim("v1230995983") |>
  rename(ippi = series)
# Raw Materials Price Index 
rmpi <- tsibble_cansim("v1230998135") |>
  rename(rmpi = series)

Sys.sleep(0.05)

# #############################################################################
# US Block #
# #############################################################################

# Industrial Production
indProd <- tsibble_fred("INDPRO") |>
  rename(prod = series)
# WTI
wti_d <- tsibble_fred("DCOILWTICO") |>
  rename(wti = series)
# Unemployment
usur <- tsibble_fred("UNEMPLOY") |>
  rename(usur = series)
# CPE
uspce <- tsibble_fred("PCEPI") |>
  rename(uspce = series)

# #############################################################################
# # OMMF Rate # 
# #############################################################################

ommf_d <- tsibble_cansim("v39050") |>
  rename(ommf = series)

# #############################################################################

