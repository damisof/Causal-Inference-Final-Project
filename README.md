Causal Inference Final Project: by Sophia Damian

Overview:
This project studies the causal effect of education on total utility expenditures using ACS data. I instrument years of education with compulsory schooling laws (CSLs), comparing OLS and IV regression estimates (both including demographic controls and birth state/year fixed effects). Robustness checks include splitting the sample by sex and including survey year fixed effects. 

Data:
I used an IPUMS USA ACS extract (usa_00002.dta) from the years 2001 - 2009, including the following variables: year, age, sex, race, hispan, bpl, birthyr, educd, costelec, costgas, costwatr, costfuel.
A dataset of state FIPS codes and postal codes (stlookup.dta), as well as one of compulsory schooling laws (comp schooling laws.dta), was provided by Professor Nesson in class. 

Packages required (in Stata):
reghdfe, ftools, ivreg2, ivreghdfe
These can be installed using the following commands:
ssc install ftools
ssc install reghdfe
ssc install ivreg2
ssc install ivreghdfe


Run instructions:
- Set the global path to your project folder in each do file. Rename your ACS data extract to usa_00002.dta  and place it in a folder called “IPUMS” within your project folder. Save stlookup.dta and compulsory schooling laws.dta in your main project folder. Leave all other lines as is.
- Run the first do file (1. import_clean_ACS.do) to merge in postal codes and CSLs and clean the data. This produces cleaned_data.dta and datacleaning.log
- Run the second do file (2. summary_stats_regressions.do) to output the summary statistics and regressions. This produces regression.txt

I manually created and filled in the tables in LaTeX using the outputs from the second do file: each command in the do file is labelled with its respective table.
