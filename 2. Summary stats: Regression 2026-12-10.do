clear all
set more off
cap log close

global path "/Users/sophiadamian/Desktop/Causal Inference/Compulsory Schooling/"

/******************************************************************************
 1. Load and Initial Setup
*******************************************************************************/
use "${path}/IPUMS/cleaned_data.dta", clear

log using "${path}/regression.txt", replace text


/******************************************************************************
 2. Summary statistics (Tables 1 and 2)
 *******************************************************************************/
* Table 1: continuous variables
sum total_utility_cost educ_years

* Table 2: binary variables (frequencies and percents)
tab1 race_black race_other female ethn csl_16 csl_g17

/******************************************************************************
 3. Table 4 Panel A: OLS Regression (with and without demographic controls)
 *******************************************************************************/
areg total_utility_cost educ_years i.birthyr, absorb(stfips) vce(robust)
areg total_utility_cost educ_years female race_black race_other ethn i.birthyr, absorb(stfips) vce(robust)
 
 /******************************************************************************
 4. Table 3: First stage/reduced form
 *******************************************************************************/
*reduced form (with and without controls)
areg total_utility_cost csl_16 csl_g17 female race_black race_other ethn i.birthyr, absorb(state) vce(robust)
areg total_utility_cost csl_16 csl_g17 i.birthyr, absorb(state) vce(robust)

*first stage (with and without controls)
areg educ_years csl_16 csl_g17 female race_black race_other ethn i.birthyr, absorb(state) vce(robust)
test csl_16 csl_g17

areg educ_years csl_16 csl_g17 i.birthyr, absorb(state) vce(robust)
 test csl_16 csl_g17

 /******************************************************************************
 5. Table 4 Panel B: 2sls regression
 *******************************************************************************/
 
* make state numeric for fixed effects
encode state, gen(state_id)


* 2sls without demographic controls
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17), absorb(birthyr state_id) robust first

* 2sls with demographic controls
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) female race_black race_other ethn, absorb(birthyr state_id) robust first


 /******************************************************************************
 6. Table 5: Robustness checks
 *******************************************************************************/
 * Total utility cost summary statistics by gender
 sum total_utility_cost if female == 0
 sum total_utility_cost if female == 1
 
* Regressions by gender without race/ethnicity controls 
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) if female == 0, absorb(state birthyr) robust
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) if female == 1, absorb(state birthyr) robust

* Regressions by gender with race/ethnicity controls
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) race_black race_other ethn if female == 0, absorb(state birthyr) robust
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) race_black race_other ethn if female == 1, absorb(state birthyr) robust


* Regressions with survey year fixed effects (with and without controls)
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17), absorb(birthyr state_id year) robust
ivreghdfe total_utility_cost (educ_years = csl_16 csl_g17) female race_black race_other ethn, absorb(birthyr state_id year) robust


log close
