frames use "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\code\final.dtas", replace
*ssc install reghdfe

cap frame change default
cap frame drop analysis
frame copy emp_inv analysis
frame change analysis


gen panel_str = country + " " + v1
encode panel_str, generate(panel_id)




/*
encode v1, generate(industry)
*/
rename country country_str
encode country_str, generate(country) // Where is Romania???




// Industry Level Controls
gen cap_intensity = (capital_stock*1000000) / (EMPL*1000) 
label variable cap_intensity "Capital Intensity"








label variable ccestimate "CCI"
label variable ccpctrank "CCP"

label define industry_lbl_names ///
    1 "Agriculture, forestry and fishing" ///
    2 "Mining and quarrying" ///
    3 "Manufacturing" ///
    4 "Electricity, gas, steam and air conditioning" ///
    5 "Water supply; sewerage, waste management" ///
    6 "Construction" ///
    7 "Wholesale and retail trade" ///
    8 "Transportation and storage" ///
    9 "Accommodation and food service" ///
    10 "Information and communication" ///
    11 "Financial and insurance activities" ///
    12 "Real estate activities" ///
    13 "Professional, scientific and technical activities" ///
    14 "Administrative and support services" ///
    15 "Public administration and defense" ///
    16 "Education" ///
    17 "Human health and social work" ///
    18 "Arts, entertainment and recreation" ///
    19 "Other service activities" ///
    20 "Activities of households as employers"
	
	
	
label define industry_lbl ///
    1 "A" ///
    2 "B" ///
    3 "C" ///
    4 "D" ///
    5 "E" ///
    6 "F" ///
    7 "G" ///
    8 "H" ///
    9 "I" ///
    10 "J" ///
    11 "K" ///
    12 "L" ///
    13 "M" ///
    14 "N" ///
    15 "O" ///
    16 "P" ///
    17 "Q" ///
    18 "R" ///
    19 "S" ///
    20 "T"	

// Create a numeric industry variable
gen industry_num = .
replace industry_num = 1 if v1 == "TTL_A"
replace industry_num = 2 if v1 == "TTL_B"
replace industry_num = 3 if v1 == "TTL_C"
replace industry_num = 4 if v1 == "TTL_D"
replace industry_num = 5 if v1 == "TTL_E"
replace industry_num = 6 if v1 == "TTL_F"
replace industry_num = 7 if v1 == "TTL_G"
replace industry_num = 8 if v1 == "TTL_H"
replace industry_num = 9 if v1 == "TTL_I"
replace industry_num = 10 if v1 == "TTL_J"
replace industry_num = 11 if v1 == "TTL_K"
replace industry_num = 12 if v1 == "TTL_L"
replace industry_num = 13 if v1 == "TTL_M"
replace industry_num = 14 if v1 == "TTL_N"
replace industry_num = 15 if v1 == "TTL_O"
replace industry_num = 16 if v1 == "TTL_P"
replace industry_num = 17 if v1 == "TTL_Q"
replace industry_num = 18 if v1 == "TTL_R"
replace industry_num = 19 if v1 == "TTL_S"
replace industry_num = 20 if v1 == "TTL_T"

// Apply the value label to the numeric industry variable

rename industry_num industry
// Alternative approach if industry is already numeric
// You can directly apply labels to your existing industry variable
// Assuming 'industry' is numeric and coded 1-20:
label values industry industry_lbl

// For running regressions with properly labeled output
// Use the estpost and esttab commands for cleaner output



drop if year >= 2020

drop if v1 == "TTL_T"
drop if missing(RLPR_PER)
drop if missing(GVA_NCS)


encode region, generate(num_region)

xtset panel_id year
order panel_id industry country RLPR_PER GVA_NCS, before(v1)



egen RLPR_base2015 = max(cond(year==2015, RLPR_PER, .)), by(panel_id)
egen GVA_NCS_base2015 = max(cond(year==2015, GVA_NCS, .)), by(panel_id)

* 3. Create the relative‐to‐2015 series
gen RLPR_PERi = RLPR_PER / RLPR_base2015
gen GVA_NCSi = RLPR_PER / RLPR_base2015

gen lRLPR = ln(RLPR_PER)
gen lGVA = ln(GVA_NCS)

gen dlRLPR = d.lRLPR
gen dlGVA = d.lGVA

// drop GVA_NCS RLPR_PER
// gen GVA_NCS = dlGVA
// gen RLPR_PER = dlRLPR



bysort panel_id: gen npanel = _N
tabulate npanel
list panel_id country industry year if npanel == 16 , noobs
drop if npanel < 19

spbalance, balance
xtdescribe


// Seems OK. 
	preserve
	drop if year < 2002 
	xtunitroot ht RLPR_PER if year >= 2002, trend altt
	xtunitroot ht GVA_NCS if year >= 2002, trend altt
	xtunitroot ht ccestimate if year >= 2002, trend altt
	xtunitroot ht ccpctrank if year >= 2002, trend altt
	restore

	
	
	
	
	
label values industry industry_lbl
twoway (scatter RLPR_PER GVA_NCS, msize(vsmall) colorvar(country) colordiscrete coloruseplegend) if year ==2015, by(, clegend(on)) zlabel(#28, labels valuelabel) by(industry, total yrescale xrescale) name(prodscatter15, replace) 
graph export "prodscatter15.eps", replace 

twoway (scatter RLPR_PER GVA_NCS, msize(vsmall) colorvar(country) colordiscrete coloruseplegend) if year ==2000, by(, clegend(on)) zlabel(#28, labels valuelabel) by(industry, total yrescale xrescale) name(prodscatter00, replace) 
graph export "prodscatter00.eps", replace 


// label values industry industry_lbl_names



global controls_indl = "cap_intensity prop_EXPO"
global controls_coul = "unemp inv_GDP"
global controls_wgil = "rqestimate geestimate"


global controls_indc = "cap_intensity prop_EXPO"
global controls_couc = "ltrate"
global controls_wgic = "rqestimate geestimate"

label variable rqestimate "Regulatory Quality"
label variable geestimate "Government Efficiency"
label variable prop_EXPO "Share of Exports in Output"
label variable inv_GDP "Share of investment in GDP"
label variable prop_GGFC "Gov-t consumption share of output"




eststo clear

* --- Baseline Model: Average Effect of Corruption Control ---
* Using reghdfe to absorb country, industry, and year fixed effects.
* Standard errors are clustered by country. [1]
* Model 01. Corruption By itself, Labout Productivity
reghdfe RLPR_PER ccestimate, absorb(country industry year) vce(cluster country )
eststo emp_base


* Model 02. Corruption By itself, Capital Productivity
reghdfe GVA_NCS ccestimate, absorb(country industry year) vce(cluster country)
eststo cap_base

* Model 1: Labor Productivity (RLPR_PER) ~ Corruption Estimate (ccestimate)
reghdfe RLPR_PER ccestimate  $controls_indl $controls_coul, absorb(country industry year) vce(cluster country)
eststo lab_controls

* Model 2: Capital Productivity (GVA_NCS) ~ Corruption Estimate (ccestimate)
reghdfe GVA_NCS ccestimate $controls_indc $controls_couc, absorb(country industry year) vce(cluster country)
eststo emp_controls




* --- Heterogeneous Effects Model 1: Interaction with Industry Dummies ---
* Testing if the effect of corruption control varies across different industries.
* Uses factor variable notation ## for main effects and interactions.







* Model 3: Labor Productivity ~ Corruption Estimate * Industry
reghdfe RLPR_PER ccestimate c.ccestimate#i.industry $controls_indl $controls_coul , absorb(country industry year) vce(cluster country)
eststo emp_iall
margins industry, dydx(ccestimate)
marginsplot, derivlabels recast(scatter) xtitle("Industry")

* Model 4: Capital Productivity ~ Corruption Estimate * Industry
reghdfe GVA_NCS c.ccestimate c.ccestimate#i.industry $controls_indc $controls_couc  , absorb(country industry year) vce(cluster country)
eststo cap_iall
margins industry, dydx(ccestimate)
marginsplot, derivlabels recast(scatter) xtitle("Industry")




	
label variable RLPR_PER "Labour Productivity"
label variable GVA_NCS "Capital Productivity"
esttab, se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") 


esttab  using results.tex , se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared"  "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") ///
     replace


	 
label variable ccpctrank "CCI percentile rank"
* Robustness Check using Percentile Rank (ccpctrank)
* Model 1b: Labor Productivity (RLPR_PER) ~ Corruption Percentile Rank (ccpctrank)
reghdfe RLPR_PER ccpctrank $controls_indl $controls_coul , absorb(country industry year) vce(cluster country)
eststo wgiemp_pct

* Model 2b: Capital Productivity (GVA_NCS) ~ Corruption Percentile Rank (ccpctrank)
reghdfe GVA_NCS ccpctrank $controls_indc $controls_couc , absorb(country industry year) vce(cluster country)
eststo wgicap_pct



* Model 1: Labor Productivity (RLPR_PER) ~ Corruption Estimate (ccestimate)
reghdfe RLPR_PER ccestimate  $controls_indl $controls_coul $controls_wgil, absorb(country industry year) vce(cluster country)
eststo wgilab_controls

* Model 2: Capital Productivity (GVA_NCS) ~ Corruption Estimate (ccestimate)
reghdfe GVA_NCS ccestimate $controls_indc $controls_couc $controls_wgic, absorb(country industry year) vce(cluster country)
eststo wgiemp_controls

	 
	 
* With other WGI controls, as 
* Model 3: Labor Productivity ~ Corruption Estimate * Industry
reghdfe RLPR_PER ccestimate c.ccestimate#i.industry $controls_indl $controls_coul  $controls_wgil , absorb(country industry year) vce(cluster country)
eststo wgiemp_iall
margins industry, dydx(ccestimate)
marginsplot, derivlabels recast(scatter) xtitle("Industry")

* Model 4: Capital Productivity ~ Corruption Estimate * Industry
reghdfe GVA_NCS c.ccestimate c.ccestimate#i.industry $controls_indc $controls_couc  $controls_wgic , absorb(country industry year) vce(cluster country)
eststo wgicap_iall
margins industry, dydx(ccestimate)
marginsplot, derivlabels recast(scatter) xtitle("Industry")
	 
	 esttab wgi*, se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") 


esttab wgi* using resultsalt.tex , se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared"  "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") ///
     replace

	 
	 
	
**# Robustness 
* --- Heterogeneous Effects Model 2: Interaction with Industry Characteristics ---
* Testing if the effect of corruption control varies depending on
* industry characteristics like government procurement share or export share.

* Model 5a: Labor Productivity ~ Corruption Estimate * Gov Procurement Share (prop_GGFC)
* Absorbing country, industry, and year fixed effects
reghdfe RLPR_PER ccestimate c.ccestimate#c.prop_GGFC $controls_indl $controls_coul , absorb(country industry year) vce(cluster country)
eststo robust5a
* Model 5b: Labor Productivity ~ Corruption Estimate * Export Share (prop_EXPO)
reghdfe RLPR_PER ccestimate c.ccestimate#c.prop_EXPO $controls_indl $controls_coul , absorb(country industry year) vce(cluster country)
eststo robust5b

* Model 6a: Capital Productivity ~ Corruption Estimate * Gov Procurement Share (prop_GGFC)
reghdfe GVA_NCS ccestimate c.ccestimate#c.prop_GGFC $controls_indc $controls_couc , absorb(country industry year) vce(cluster country)
eststo robust6a

* Model 6b: Capital Productivity ~ Corruption Estimate * Export Share (prop_EXPO)
reghdfe GVA_NCS ccestimate c.ccestimate#c.prop_EXPO $controls_indc $controls_couc , absorb(country industry year) vce(cluster country)
eststo robust6b




	 esttab robust*, se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") 


esttab robust* using resultsalt.tex , se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2_a r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "Adjusted R-squared"  "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators, Interactions with continuous characteristics") ///
     replace








* Stata Models with Bootstrap Standard Errors
* Resampling clusters defined by 'country'
* Using 400 replications and setting a seed for reproducibility

* --- Preliminaries ---
* Ensure global macros like $controls are defined

* *** ADDED: Clear any existing panel settings and sort data ***
xtset, clear
sort country year industry // Sort by cluster and panel variables

	* --- Base Models ---
	//
	// * Model 01. Corruption By itself, Labor Productivity (RLPR_PER)
	// bootstrap, reps(400) cluster(country) seed(123) nodots: /// // Added nodots to reduce output clutter
	//
	set seed 136
	reghdfe RLPR_PER c.ccestimate $controls_indl $controls_coul i.year i.industry, absorb(country) vce(cluster country)
	boottest ccestimate,  bootcluster (country) svmat 

	reghdfe GVA_NCS c.ccestimate $controls_indl  i.year i.industry, absorb(country) vce(cluster country)
	boottest ccestimate,  bootcluster (country) svmat 


	* --- Main Models with Full Controls ---

	* Model 1: Labor Productivity (RLPR_PER) ~ Corruption Estimate (ccestimate)
	* Wild cluster bootstrap for specific coefficients using boottest
	* (You usually test coefficients one by one or jointly)
	set seed 136
	reghdfe RLPR_PER c.ccestimate#i.industry $controls_indl $controls_coul , absorb(country year industry) vce(cluster country)

	reghdfe RLPR_PER c.ccestimate##i.industry i.year  $controls_indl $controls_coul , absorb(country) vce(cluster country)

	boottest ccestimate,  bootcluster (country) svmat 
	forvalues i = 2/19 {
		boottest c.ccestimate#`i'.industry,  bootcluster (country) svmat 

	}
	* Model 2: Capital Productivity (GVA_NCS) ~ Corruption Estimate (ccestimate)

	reghdfe GVA_NCS c.ccestimate#i.industry $controls_indc $controls_couc , absorb(country year industry) vce(cluster country)


	reghdfe GVA_NCS c.ccestimate##i.industry i.year  $controls_indc $controls_couc , absorb(country) vce(cluster country)

	boottest ccestimate,  bootcluster (country) svmat 
	forvalues i = 2/19 {
		boottest c.ccestimate#`i'.industry,  bootcluster (country) svmat 
	}




label variable RLPR_PER "Labour Productivity"
label variable GVA_NCS "Capital Productivity"
esttab *iall*, se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") 


esttab using results.tex , se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress ///
    stats(N N_clust r2 r2_within, fmt(%9.0fc %9.0fc %9.3f %9.3f) ///
    labels("Observations" "s.e. Clusters" "R-squared" "Within R-squared")) ///
    title("Regression of Corruption Control on Productivity Indicators") ///
     replace


* IV estimation 
xtset panel_id year
xtabond2 RLPR_PER L.RLPR_PER  industry##c.ccestimate  $controls_indl $controls_coul   i.year, ///
    gmmstyle(L.RLPR_PER industry##c.ccestimate, laglimits(2 3) collapse) /// // Treat lag DV, CC, Interactions as endogenous/predetermined
    ivstyle( $controls_indl $controls_coul i.year, equation(level)) /// // Treat others as strictly exogenous (adjust as needed)
    twostep robust small // Use two-step, Windmeijer-corrected SEs

xtabond2 GVA_NCS L.GVA_NCS  industry##c.ccestimate  $controls_indc $controls_couc   i.year, ///
    gmmstyle(L.GVA_NCS industry##c.ccestimate, laglimits(2 3) collapse) /// // Treat lag DV, CC, Interactions as endogenous/predetermined
    ivstyle( $controls_indc $controls_couc i.year, equation(level)) /// // Treat others as strictly exogenous (adjust as needed)
    twostep robust small // Use two-step, Windmeijer-corrected SEs

	
	
	
// Impact of measurement biasBias estimation 
quietly{
*– number of simulations
* Define number of simulations
local nsim = 1000

* Set seed for reproducibility
set seed 12345

* Store simulation results: coefficient and standard error of cc_sim
tempname simpost
postfile `simpost' double b_cc2 se_cc2 using sim_cc_results2, replace

* Start the simulation loop
forvalues i = 1/`nsim' {
    
    * Generate simulated control of corruption index
    gen double cc_sim2 = rnormal(ccestimate, ccstddev)
    
    * Sort the panel correctly (important for time-series or panel ops)
    xtset panel_id year, yearly
    sort panel_id year
    
    * Run the regression
    quietly reghdfe ///
        RLPR_PER cc_sim2 $controls_indl $controls_coul ,  ///
        absorb(country year industry) ///
        vce(cluster country)

    * Post coefficient and standard error
    post `simpost' (_b[cc_sim2]) (_se[cc_sim2])

    * Clean up for next iteration
    drop cc_sim2
}

* Close postfile
postclose `simpost'

* System GMM: adds the level equation, improving efficiency
* Lab
}
preserve 
use sim_cc_results2, clear

* Summary statistics
summarize b_cc2, detail

* Plot distribution with kernel density estimate
kdensity b_cc, normal title("Simulated Distribution of cc Coefficients") ///
    xtitle("Coefficient on Control of Corruption") ///
    ytitle("Density")
	
	* 1. Store your original estimate in a scalar (replace X.XXXX with your actual value)

* 2. Histogram with normal density overlay and a vertical line at the original estimate
histogram b_cc, ///
    normal ///
    bin(50) ///
    xtitle("Simulated Coefficient on Control of Corruption") ///
    ytitle("Density") ///
    title("Distribution of Simulated cc Coefficients") ///

restore







* Model 4: Capital Productivity ~ Corruption Estimate * Industry

reghdfe GVA_NCS c.ccestimate $controls_indc $controls_couc  , absorb(country industry year) vce(cluster country)

*– number of simulations
* Define number of simulations
quietly{
local nsim = 1000

* Set seed for reproducibility
set seed 12345

* Store simulation results: coefficient and standard error of cc_sim
tempname simpost
postfile `simpost' double b_cc se_cc using sim_cc_results, replace

* Start the simulation loop
forvalues i = 1/`nsim' {
    
    * Generate simulated control of corruption index
    gen double cc_sim = rnormal(ccestimate, ccstddev)
    
    * Sort the panel correctly (important for time-series or panel ops)
    xtset panel_id year, yearly
    sort panel_id year
    
    * Run the regression
    quietly reghdfe ///
        GVA_NCS cc_sim $controls_indl $controls_coul, ///
        absorb(country year ib(3).industry) ///
        vce(cluster country)

    * Post coefficient and standard error
    post `simpost' (_b[cc_sim]) (_se[cc_sim])

    * Clean up for next iteration
    drop cc_sim
}

* Close postfile
postclose `simpost'

* System GMM: adds the level equation, improving efficiency
* Lab
}
preserve 
use sim_cc_results, clear

* Summary statistics
summarize b_cc, detail

* Plot distribution with kernel density estimate
kdensity b_cc, normal title("Simulated Distribution of cc Coefficients") ///
    xtitle("Coefficient on Control of Corruption") ///
    ytitle("Density")
restore





















	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	// Regional Regressions
	
	eststo clear	


quietly{
levelsof num_region, local(regionvals)

foreach r of local regionvals {
    * Get the region label
    local region_label : label (num_region) `r'

    * Create a safe name for eststo
    local estname = lower(subinstr("`region_label'", " ", "_", .))
    local estname = subinstr("`estname'", "&", "and", .)
    local estname = subinstr("`estname'", ",", "", .)
    local estname = subinstr("`estname'", "'", "", .)
    local estname = substr("`estname'", 1, 32)

    di "Running regression for region `r' (`region_label') as `estname'"

    * Run regression
    reghdfe RLPR_PER ccestimate c.ccestimate#i.industry  $controls_indl $controls_coul ///  
if num_region == `r', ///
absorb(country year industry) vce(cluster country)

    * Store result
eststo emp_`estname'
	
}

reghdfe RLPR_PER ccestimate c.ccestimate#i.industry $controls_indl $controls_coul if post_socialist, ///
    absorb(country year industry) vce(cluster country)
	eststo emp_post_socialist
}

	

	
quietly{
levelsof num_region, local(regionvals)

foreach r of local regionvals {
    * Get the region label
    local region_label : label (num_region) `r'

    * Create a safe name for eststo
    local estname = lower(subinstr("`region_label'", " ", "_", .))
    local estname = subinstr("`estname'", "&", "and", .)
    local estname = subinstr("`estname'", ",", "", .)
    local estname = subinstr("`estname'", "'", "", .)
    local estname = substr("`estname'", 1, 32)

    di "Running regression for region `r' (`region_label') as `estname'"

    * Run regression
    reghdfe GVA_NCS ccestimate c.ccestimate#i.industry $controls_indc $controls_couc ///  
if num_region == `r', ///
absorb(country year industry) vce(cluster country)

    * Store result
eststo cap_`estname'
	
}

reghdfe GVA_NCS ccestimate c.ccestimate#i.industry $controls_indc $controls_couc if post_socialist, ///
    absorb(country year industry) vce(cluster country)
	eststo cap_post_socialist
}




	esttab emp_*, replace  se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
	label compress ///
    stats(N N_clust r2_a r2 r2_within , fmt(%9.0fc %9.0fc %9.3f %9.3f) labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared" )) ///
    title("Regression of Corruption on Labour Productivity by Region") ///
    mtitles	

	
	esttab cap_*, replace  se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
	label compress ///
    stats(N N_clust r2_a r2 r2_within , fmt(%9.0fc %9.0fc %9.3f %9.3f) labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared" )) ///
    title("Regression of Corruption on Capital Productivity by Region") ///
    mtitles



	esttab emp_* using regional_lab.tex, replace  se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
	label compress ///
    stats(N N_clust r2_a r2 r2_within , fmt(%9.0fc %9.0fc %9.3f %9.3f) labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared" )) ///
    title("Regression of Corruption on Labour Productivity by Region") ///
    mtitles	

	
	esttab cap_* using regional_cap.tex, replace  se b(3) se(3) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
	label compress ///
    stats(N N_clust r2_a r2 r2_within , fmt(%9.0fc %9.0fc %9.3f %9.3f) labels("Observations" "s.e. Clusters" "Adjusted R-squared" "R-squared" "Within R-squared" )) ///
    title("Regression of Corruption on Capital Productivity by Region") ///
    mtitles


	
	
	
	
	
	
**## Forest plots	
// Heterogeneity Calculate Parameters -- Could have used margins and marginsplot
// for this :(


// Run the regression
reghdfe GVA_NCS c.ccestimate##i.industry  $controls_indc $controls_couc, absorb(country year) vce(cluster country)

// LaTeX table file
capture file close mytable
file open mytable using "industry_effects_table.tex", write replace

// LaTeX table header
file write mytable "\begin{table}[htbp]" _n
file write mytable "\centering" _n
file write mytable "\caption{Climate Change Impacts by Industry}" _n
file write mytable "\label{tab:industry_effects}" _n
file write mytable "\begin{tabular}{lcc}" _n
file write mytable "\hline\hline" _n
file write mytable "Industry & Coefficient & Standard Error \\" _n
file write mytable "\hline" _n

// Add baseline industry (industry 1)
local coef = _b[ccestimate]
local se = _se[ccestimate]
local t = `coef'/`se'
local p = 2*ttail(e(df_r),abs(`t'))
local stars = cond(`p'<0.01, "^{***}", cond(`p'<0.05, "^{**}", cond(`p'<0.1, "^{*}", "")))
local line = "Agriculture, forestry and fishing (Baseline)"
local coef_str = string(`coef', "%9.3f") + "`stars'"
local se_str = "(" + string(`se', "%9.3f") + ")"
file write mytable "`line' & `coef_str' & `se_str' \\" _n

// Add other industries (2-19)
forvalues i = 2/19 {
    // Get estimates from lincom
    lincom _b[ccestimate] + _b[`i'.industry#c.ccestimate]
    local coef = r(estimate)
    local se = r(se)
    local p = r(p)
    local stars = cond(`p'<0.01, "^{***}", cond(`p'<0.05, "^{**}", cond(`p'<0.1, "^{*}", "")))
    
    // Get industry name
    if `i' == 2 local line = "Mining and quarrying"
    if `i' == 3 local line = "Manufacturing"
    if `i' == 4 local line = "Electricity, gas, steam and air conditioning supply"
    if `i' == 5 local line = "Water supply; sewerage, waste management"
    if `i' == 6 local line = "Construction"
    if `i' == 7 local line = "Wholesale and retail trade"
    if `i' == 8 local line = "Transportation and storage"
    if `i' == 9 local line = "Accommodation and food service activities"
    if `i' == 10 local line = "Information and communication"
    if `i' == 11 local line = "Financial and insurance activities"
    if `i' == 12 local line = "Real estate activities"
    if `i' == 13 local line = "Professional, scientific and technical activities"
    if `i' == 14 local line = "Administrative and support service activities"
    if `i' == 15 local line = "Public administration and defence"
    if `i' == 16 local line = "Education"
    if `i' == 17 local line = "Human health and social work activities"
    if `i' == 18 local line = "Arts, entertainment and recreation"
    if `i' == 19 local line = "Other service activities"
    
    // Format the values
    local coef_str = string(`coef', "%9.3f") + "`stars'"
    local se_str = "(" + string(`se', "%9.3f") + ")"
    
    // Write the line
    file write mytable "`line' & `coef_str' & `se_str' \\" _n
}

// Add table footer
file write mytable "\hline" _n
file write mytable "\multicolumn{3}{p{0.85\textwidth}}{\footnotesize \textit{Notes:} $^{*}p<0.1$, $^{**}p<0.05$, $^{***}p<0.01$. Results from reghdfe with country and year fixed effects. The coefficients represent the effect of climate change on GVA\_NCS by industry. The baseline industry coefficient shows the direct effect, while other industries show the total effect (base plus interaction).}" _n
file write mytable "\end{tabular}" _n
file write mytable "\end{table}" _n

// Close the file
file close mytable

// Display a message
di "LaTeX table saved to industry_effects_table.tex"

// Optionally also create the forest plot
tempname results
matrix `results' = J(19, 4, .)

// Store base effect
matrix `results'[1, 1] = 1
matrix `results'[1, 2] = _b[ccestimate]
matrix `results'[1, 3] = _se[ccestimate]
matrix `results'[1, 4] = 2*ttail(e(df_r),abs(_b[ccestimate]/_se[ccestimate]))

// Store other effects
forvalues i = 2/19 {
    quietly lincom _b[ccestimate] + _b[`i'.industry#c.ccestimate]
    matrix `results'[`i', 1] = `i'
    matrix `results'[`i', 2] = r(estimate)
    matrix `results'[`i', 3] = r(se)
    matrix `results'[`i', 4] = r(p)
}

// Make a temporary dataset for the graph
preserve
clear
svmat `results', names(col)
rename c1 industry_num
rename c2 coef
rename c3 se
rename c4 pvalue

// Calculate confidence intervals
gen lb = coef - 1.96*se
gen ub = coef + 1.96*se

// Create forest plot of coefficients with CIs
sort industry_num
graph twoway (scatter industry_num coef, msymbol(circle) mcolor(navy)) ///
           (rcap lb ub industry_num, horizontal lcolor(navy)), ///
           ytitle("") xtitle("Marginal Effect of CC on Capital Productivity") ///
           ylab(1(1)19, valuelabel labsize(small) ///
           labcolor(black) grid gmin gmax) ///
           ylab(1 "Agriculture (Baseline)" 2 "Mining & quarrying" 3 "Manufacturing" ///
                4 "Electricity & gas" 5 "Water & waste" 6 "Construction" ///
                7 "Wholesale & retail" 8 "Transportation" 9 "Accommodation & food" ///
                10 "Information & comm." 11 "Financial activities" 12 "Real estate" ///
                13 "Professional activities" 14 "Administrative services" ///
                15 "Public administration" 16 "Education" 17 "Healthcare" ///
                18 "Arts & entertainment" 19 "Other services", angle(0)) ///
           xline(0, lpattern(dash) lcolor(red)) ///
           title("Corruption Control Marginal Effects by Industry") ///
           subtitle("With 95% Confidence Intervals") ///
           legend(off) name(forest_capital, replace)

graph export "forest_capital.png", replace 
restore 

// Labour

// Run the regression
reghdfe RLPR_PER c.ccestimate##i.industry  $controls_indl $controls_coul, absorb(country year) vce(cluster country)

// Create LaTeX table file
capture file close mytable
file open mytable using "industry_effects_table.tex", write replace

// Write LaTeX table header
file write mytable "\begin{table}[htbp]" _n
file write mytable "\centering" _n
file write mytable "\caption{Climate Change Impacts by Industry}" _n
file write mytable "\label{tab:industry_effects}" _n
file write mytable "\begin{tabular}{lcc}" _n
file write mytable "\hline\hline" _n
file write mytable "Industry & Coefficient & Standard Error \\" _n
file write mytable "\hline" _n

// Add baseline industry (industry 1)
local coef = _b[ccestimate]
local se = _se[ccestimate]
local t = `coef'/`se'
local p = 2*ttail(e(df_r),abs(`t'))
local stars = cond(`p'<0.01, "^{***}", cond(`p'<0.05, "^{**}", cond(`p'<0.1, "^{*}", "")))
local line = "Agriculture, forestry and fishing (Baseline)"
local coef_str = string(`coef', "%9.3f") + "`stars'"
local se_str = "(" + string(`se', "%9.3f") + ")"
file write mytable "`line' & `coef_str' & `se_str' \\" _n

// Add other industries (2-19)
forvalues i = 2/19 {
    // Get estimates from lincom
    lincom _b[ccestimate] + _b[`i'.industry#c.ccestimate]
    local coef = r(estimate)
    local se = r(se)
    local p = r(p)
    local stars = cond(`p'<0.01, "^{***}", cond(`p'<0.05, "^{**}", cond(`p'<0.1, "^{*}", "")))
    
    // Get industry name
    if `i' == 2 local line = "Mining and quarrying"
    if `i' == 3 local line = "Manufacturing"
    if `i' == 4 local line = "Electricity, gas, steam and air conditioning supply"
    if `i' == 5 local line = "Water supply; sewerage, waste management"
    if `i' == 6 local line = "Construction"
    if `i' == 7 local line = "Wholesale and retail trade"
    if `i' == 8 local line = "Transportation and storage"
    if `i' == 9 local line = "Accommodation and food service activities"
    if `i' == 10 local line = "Information and communication"
    if `i' == 11 local line = "Financial and insurance activities"
    if `i' == 12 local line = "Real estate activities"
    if `i' == 13 local line = "Professional, scientific and technical activities"
    if `i' == 14 local line = "Administrative and support service activities"
    if `i' == 15 local line = "Public administration and defence"
    if `i' == 16 local line = "Education"
    if `i' == 17 local line = "Human health and social work activities"
    if `i' == 18 local line = "Arts, entertainment and recreation"
    if `i' == 19 local line = "Other service activities"
    
    // Format the values
    local coef_str = string(`coef', "%9.3f") + "`stars'"
    local se_str = "(" + string(`se', "%9.3f") + ")"
    
    // Write the line
    file write mytable "`line' & `coef_str' & `se_str' \\" _n
}

// Add table footer
file write mytable "\hline" _n
file write mytable "\multicolumn{3}{p{0.85\textwidth}}{\footnotesize \textit{Notes:} $^{*}p<0.1$, $^{**}p<0.05$, $^{***}p<0.01$. Results from reghdfe with country and year fixed effects. The coefficients represent the effect of climate change on GVA\_NCS by industry. The baseline industry coefficient shows the direct effect, while other industries show the total effect (base plus interaction).}" _n
file write mytable "\end{tabular}" _n
file write mytable "\end{table}" _n

// Close the file
file close mytable

// Display a message
di "LaTeX table saved to industry_effects_table.tex"

// Optionally also create the forest plot
tempname results
matrix `results' = J(19, 4, .)

// Store base effect
matrix `results'[1, 1] = 1
matrix `results'[1, 2] = _b[ccestimate]
matrix `results'[1, 3] = _se[ccestimate]
matrix `results'[1, 4] = 2*ttail(e(df_r),abs(_b[ccestimate]/_se[ccestimate]))

// Store other effects
forvalues i = 2/19 {
    quietly lincom _b[ccestimate] + _b[`i'.industry#c.ccestimate]
    matrix `results'[`i', 1] = `i'
    matrix `results'[`i', 2] = r(estimate)
    matrix `results'[`i', 3] = r(se)
    matrix `results'[`i', 4] = r(p)
}

// Make a temporary dataset for the graph
preserve
clear
svmat `results', names(col)
rename c1 industry_num
rename c2 coef
rename c3 se
rename c4 pvalue

// Calculate confidence intervals
gen lb = coef - 1.96*se
gen ub = coef + 1.96*se

// Create forest plot of coefficients with CIs
sort industry_num
graph twoway (scatter industry_num coef, msymbol(circle) mcolor(navy)) ///
           (rcap lb ub industry_num, horizontal lcolor(navy)), ///
           ytitle("") xtitle("Marginal Effect of CC on Labour Productivity") ///
           ylab(1(1)19, valuelabel labsize(small) ///
           labcolor(black) grid gmin gmax) ///
           ylab(1 "Agriculture (Baseline)" 2 "Mining & quarrying" 3 "Manufacturing" ///
                4 "Electricity & gas" 5 "Water & waste" 6 "Construction" ///
                7 "Wholesale & retail" 8 "Transportation" 9 "Accommodation & food" ///
                10 "Information & comm." 11 "Financial activities" 12 "Real estate" ///
                13 "Professional activities" 14 "Administrative services" ///
                15 "Public administration" 16 "Education" 17 "Healthcare" ///
                18 "Arts & entertainment" 19 "Other services", angle(0)) ///
           xline(0, lpattern(dash) lcolor(red)) ///
           title("Corruption Control Marginal Effects by Industry") ///
           subtitle("With 95% Confidence Intervals") ///
           legend(off) name(forest_labour, replace)

graph export "forest_labour.png", replace

restore 













//' Clustering selection: 
reghdfe RLPR_PER ccestimate c.ccestimate#ib(3).industry, absorb(country year ib(3).industry) vce(cluster country year) // Most conservative - correlation within a country within a year

reghdfe RLPR_PER ccestimate c.ccestimate#ib(3).industry, absorb(country year ib(3).industry) vce(cluster country) // Less conservative - correlation within a country, shocks are the same across all observations across one year 
/*
"If the within-year clustering is due to shocks that are the same across all observations in a given year, then including year fixed effects as regressors will absorb within-year clustering, and inference then need only control for clustering on state
*/

reghdfe RLPR_PER ccestimate c.ccestimate#ib(3).industry, absorb(country year ib(3).industry) vce(cluster country#year) // Least conservative - correlation within a country, shocks are the same across all observations across one year

reghdfe RLPR_PER ccestimate c.ccestimate#ib(3).industry, absorb(country year ib(3).industry) vce(robust) // Least conservative -- it imposes the restriction that observations are independent if they are in the same state but in different years. Cameron Miller
















