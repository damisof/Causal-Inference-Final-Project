/*******************************************
Compulsory Schooling Laws and Human Capital
Import ACS Dta and merge on CSLs
2026-10-15
*******************************************/

clear all
set more off

global path "/Users/sophiadamian/Desktop/Causal Inference/Compulsory Schooling"

log using "${path}/datacleaning.log", replace

/******************************************************************************
> 1. Import ACS Data
> *******************************************************************************/

use "${path}/IPUMS/usa_00002.dta", clear

drop sample serial cbserial cluster 

/******************************************************************************
> 2. Merge in Postal Codes
> *******************************************************************************/

ren bpl stfips

merge m:1 stfips using "${path}/stlookup.dta"

keep if _merge == 3

drop _merge


/******************************************************************************
> 3. Merge in CSLs
> *******************************************************************************/

gen yearat14 = birthyr + 14

ren state state_orig

ren postal state

merge m:1 state yearat14 using "${path}/comp schooling laws.dta"


keep if _merge==3
drop _merge

* Keep ages 25+ 
keep if age >= 25

/******************************************************************************
> 4. Variable construction
> *******************************************************************************/
*Education (independent variable)

gen educ_years = .

replace educ_years = 0    if educd == 2

replace educ_years = 0    if educd == 11 | educd == 12
replace educ_years = 2.5  if educd == 13
replace educ_years = 1    if educd == 14
replace educ_years = 2    if educd == 10 | educd == 15
replace educ_years = 3    if educd == 16
replace educ_years = 4    if educd == 17

replace educ_years = 6.5  if educd == 20
replace educ_years = 5.5  if educd == 21
replace educ_years = 5    if educd == 22
replace educ_years = 6    if educd == 23
replace educ_years = 7.5  if educd == 24
replace educ_years = 7    if educd == 25
replace educ_years = 8    if educd == 26

replace educ_years = 9    if educd == 30
replace educ_years = 10   if educd == 40
replace educ_years = 11   if educd == 50
replace educ_years = 12   if inlist(educd, 60, 61, 62, 63, 64)

replace educ_years = 12.5 if educd == 65
replace educ_years = 13   if educd == 70
replace educ_years = 14.5 if educd == 71
replace educ_years = 14   if inlist(educd, 80, 81, 82, 83)
replace educ_years = 15   if educd == 90
replace educ_years = 16   if inlist(educd, 100, 101)
replace educ_years = 17   if educd == 110
replace educ_years = 18   if educd == 111
replace educ_years = 19   if educd == 112
replace educ_years = 20   if educd == 113
replace educ_years = 18   if educd == 114
replace educ_years = 19   if educd == 115
replace educ_years = 20   if educd == 116

*Gender (control)

gen female = sex-1

*Race (control)

gen race_black = (race == 2) if race!=.

gen race_other = (race !=2 & race !=1) if race !=.

*Ethnicity (control)
gen ethn = (hispan!=0) if hispan!=.

*CSLs (Instrumental Variable)
* Here, drop is the binding minimum dropout age
gen csl_16 = (drop==16) if drop!=.
gen csl_g17 = (drop>=17) if drop!=.



*Total Utility costs (dependent variable)

* Set sentinel values (above 8000)/0 (coded as N/As) to missing
replace costelec = . if costelec > 8000 | costelec == 0
replace costgas = . if costgas > 8000 | costgas == 0
replace costwatr = . if costwatr > 5000 | costwatr == 0
replace costfuel = . if costfuel > 8000 | costfuel == 0

* Create variable for total cost of utilities; set 0s as missing 
egen total_utility_cost = rowtotal(costelec costgas costwatr costfuel)

replace total_utility_cost = . if total_utility == 0


save "${path}/IPUMS/cleaned_data", replace 

log close

