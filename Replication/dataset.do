frames reset
local input_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\IO Datasets\OECD\NATIOTTL"
local output_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\code"




**# Stacked IO tables
frame create stacked_tables
frame change stacked_tables 
// Define input and output folder paths

// Ensure output folder exists
capture mkdir "`output_folder'"

// Get the list of .csv files in the input folder
cd "`input_folder'"
local filelist : dir . files "*.csv"

// Check if files exist
if `: word count `filelist'' == 0 {
    display as error "No CSV files found in: `input_folder'"
    exit 601
}

// Initialize master dataset using tempfile
tempfile master
save `master', emptyok replace

// Loop through each file
foreach file of local filelist {
    clear
    display "Processing file: `file'"
    
    // Import the .csv file
    import delimited using "`input_folder'\\`file'", case(preserve) varnames(1) 
    
    // Extract country code and year from file name
    local filestub = subinstr("`file'", ".csv", "", 1)
    local country = substr("`filestub'", 1, 3)
    local year = substr("`filestub'", 4, 4)
    
    // Create new variables for country and year
    gen str3 country = "`country'"
    replace country = strupper(country)

    gen int year = real("`year'")
    
    // Preserve data and append to master
    tempfile current
    save `current'
    use `master', clear
    append using `current'
    save `master', replace
}

// Save final master dataset
use `master', clear




label data "Combined OECD Input-Output Tables"

save "`output_folder'\stacked_io.dta", replace
display _n "Successfully processed `: word count `filelist'' files."
display "Master dataset saved to: `output_folder'\stacked_io.dta"



**## Harmonisation of the industry classifications
* Collapse Rows for industries not in the stocks dataset 
local output_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\code"
use "`output_folder'\stacked_io.dta", replace
gen byte to_collapse = inlist(v1, "TTL_B05_06", "TTL_B07_08", "TTL_B09")

preserve
    keep if to_collapse
    replace v1 = "TTL_B"
    
    * Collapse all value columns (except identifiers)
    ds v1 country year, not
    collapse (sum) `r(varlist)', by(country year v1)
    
    tempfile ttl_b_rows
    save `ttl_b_rows'
restore

* Step 3: Remove original subindustry rows (TTL_B0X)
drop if to_collapse

* Step 4: Append collapsed TTL_B row
append using `ttl_b_rows'

* Save final result
gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
sort country year row_order v1
drop row_order

* Collapse Columns for industries not in the stocks dataset 
gen B = B05_06 + B07_08 + B09

* Place it where B05_06 used to be
order B, before(B05_06)

* Now drop the originals
drop B05_06 B07_08 B09


save "`output_folder'\nob_io.dta", replace
display "Master dataset saved to: `output_folder'\nob_io.dta"



local output_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\code"
cd "`output_folder'"


**# Employment Stock
* Step 1: Set up frames for working with both datasets

clear all
frame create employment
frame create io_template

* Load the employment data into the employment frame
frame employment {
    import delimited "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\Dissetration Main\estat_nama_10_a64_e_filtered_en.csv", clear
    
    * Create a new variable to store the new categorization
    gen industry = ""
    
    * Map the original categories to the new condensed categories
    replace industry = "A01_02" if inlist(nace_r2, "A01", "A02")
    replace industry = "A03" if nace_r2 == "A03"
    replace industry = "B" if nace_r2 == "B" 
    replace industry = "C10T12" if nace_r2 == "C10-C12"
    replace industry = "C13T15" if nace_r2 == "C13-C15"
    replace industry = "C16" if nace_r2 == "C16"
    replace industry = "C17_18" if inlist(nace_r2, "C17", "C18")
    replace industry = "C19" if nace_r2 == "C19"
    replace industry = "C20" if nace_r2 == "C20"
    replace industry = "C21" if nace_r2 == "C21"
    replace industry = "C22" if nace_r2 == "C22"
    replace industry = "C23" if nace_r2 == "C23"
    replace industry = "C24" if nace_r2 == "C24"
    replace industry = "C25" if nace_r2 == "C25"
    replace industry = "C26" if nace_r2 == "C26"
    replace industry = "C27" if nace_r2 == "C27"
    replace industry = "C28" if nace_r2 == "C28"
    replace industry = "C29" if nace_r2 == "C29"
    replace industry = "C30" if nace_r2 == "C30"
    replace industry = "C31T33" if nace_r2 == "C31-C33"
    replace industry = "D" if nace_r2 == "D"
    replace industry = "E" if nace_r2 == "E"
    replace industry = "F" if nace_r2 == "F"
    replace industry = "G" if nace_r2 == "G"
    replace industry = "H49" if nace_r2 == "H49"
    replace industry = "H50" if nace_r2 == "H50"
    replace industry = "H51" if nace_r2 == "H51"
    replace industry = "H52" if nace_r2 == "H52"
    replace industry = "H53" if nace_r2 == "H53"
    replace industry = "I" if nace_r2 == "I"
    replace industry = "J58T60" if nace_r2 == "J58-J60" 
	replace industry = "J61" if nace_r2 == "J61" 
    replace industry = "J62_63" if nace_r2 == "J62_J63"
    replace industry = "K" if nace_r2 == "K"
    replace industry = "L" if nace_r2 == "L"
    replace industry = "M" if nace_r2 == "M"
    replace industry = "N" if nace_r2 == "N"
    replace industry = "O" if nace_r2 == "O"
    replace industry = "P" if nace_r2 == "P"
    replace industry = "Q" if nace_r2 == "Q"
    replace industry = "R" if nace_r2 == "R"
    replace industry = "S" if nace_r2 == "S"
    replace industry = "T" if nace_r2 == "T"
    
    * Convert geo codes and rename variables for consistency
    
    * Convert geo codes and rename variables for consistency
	replace geo = "GB" if geo == "UK", nopromote    
	replace geo = "GR" if geo == "EL", nopromote
	
	kountry geo, from(iso2c) to(iso3c)
	
    rename _ISO3C_ country
    rename time_period year

    rename obs_value employment
    rename industry v1

	
    * Collapse the data by industry, country, and year
    collapse (sum) employment, by(v1 country year)
    drop if missing(country)
    drop if missing(v1)
    
    * Save the processed employment data
    save "emp_data.dta", replace
}

* Load and standardize country names
use nob_io, clear
replace country = strupper(country)

* Create list of valid country-year combinations from IO data
preserve
contract country year
save "io_country_years.dta", replace
restore

* Create IO template frame
frame io_template {
    use nob_io, clear

    * Keep only VALU rows to make template
    keep if v1 == "VALU"
    replace v1 = "EMPL"

    * Set all numeric columns (except keys) to missing
    ds v1 country year, not
    foreach var of varlist `r(varlist)' {
        replace `var' = .
    }

    * Save the template
    save "empl_template.dta", replace
}

frame create empl_io_structure
frame empl_io_structure {
    * 1) Load and restrict emp_data to valid country–years
    use "emp_data.dta", clear
    replace country = strupper(country)
    merge m:1 country year using "io_country_years.dta"
    drop if _merge == 2
    drop _merge

    * 2) Reshape employment into wide form: one obs per country–year,
    *    vars are the industry codes themselves.
    reshape wide employment, i(country year) j(v1) string
    tempfile wide_emp
    save `wide_emp', replace

    * 3) Load the empty EMPL template (same structure as VALU rows but no data)
    use "empl_template.dta", clear
    keep if 0

    * 4) Merge the wide employment onto it by country+year.
    merge m:1 country year using `wide_emp'

    *    After this merge, every column whose name matches an industry
    *    will have that industry's employment in the right cell,
    *    and all other columns remain missing.

    * 5) Label the row.
    replace v1 = "EMPL"
	ds employment* v1 year country, not
	foreach var of varlist `r(varlist)' {
    drop `var'
}

	
	
	ds employment*, has(type numeric)  // or just: ds employment*
	foreach var of varlist `r(varlist)' {
    local newname = subinstr("`var'", "employment", "", .)
    rename `var' `newname'
}

    * 6) Save your completed EMPL‑IO rows.
    save "empl_io_rows.dta", replace
}

* Combine into final master
use nob_io, clear
replace country = strupper(country)

merge m:1 country year using "io_country_years.dta", keep(match) nogen

* Create sort order

gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"

* Append EMPL rows
append using "empl_io_rows.dta"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order

save "master_with_employment.dta", replace

* Cleanup
erase "empl_template.dta"
erase "empl_io_rows.dta"
erase "io_country_years.dta"
frame drop io_template


use master_with_employment, clear



/*

egen OUTPUT_I = rowtotal(A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T) 

egen OUTPUT_C = rowtotal(HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO)



foreach var of varlist HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO OUTPUT_I OUTPUT_C {
    gen prop_`var' = `var' / OUTPUT
}

*/




egen OUTPUT = rowtotal(A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T)



* 1) Preserve full data
preserve

    * 2) Keep only the three accounts
    keep if inlist(v1, "VALU")

    * 3) Reshape those flows wide
    local flows A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 ///
                C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 ///
                D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 ///
                K L M N O P Q R S T OUTPUT

    reshape wide `flows', i(country year) j(v1) string

    * 4) (Optional) rename for clarity
    tempfile wide_v_e_o
    save `wide_v_e_o', replace

* 5) Restore the full dataset (with ALL v1 rows)
restore
* 6) Merge back on country+year
merge m:1 country year using `wide_v_e_o'


*    - _merge==3 means rows that had a match (should be all, if every country‐year has V/E/O)
*    - now every row, whether v1 was VALU, EMPL, OUTPUT, or something else, has the new vars:
*        VALU_A01_02  EMPL_A01_02  OUTPUT_A01_02  …  VALU_OUTPUT  EMPL_OUTPUT  OUTPUT_OUTPUT

drop _merge





* 1) Create a helper that strips off the "TTL_" prefix (leaving X)
gen strL suffix = cond(substr(v1,1,4)=="TTL_", substr(v1,5,.), v1)

* 2) Initialize your new VALU var
gen  VALU = .

* 3) Loop over each possible suffix, and copy in the matching VALU_X
local industries A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 ///
                 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 ///
                 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 ///
                 K L M N O P Q R S T OUTPUT

foreach ind of local industries {
    replace VALU = `ind'VALU if suffix == "`ind'"
	rename `ind'VALU `ind'_VALU
}

* 4) Clean up
// drop suffix
drop *_VALU




* 7) Save














* 1) Preserve full data
preserve

    * 2) Keep only the three accounts
    keep if inlist(v1, "EMPL")

    * 3) Reshape those flows wide
    local flows A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 ///
                C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 ///
                D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 ///
                K L M N O P Q R S T OUTPUT

    reshape wide `flows', i(country year) j(v1) string

    tempfile wide_v_e_o
    save `wide_v_e_o', replace

* 5) Restore the full dataset (with ALL v1 rows)
restore
* 6) Merge back on country+year
merge m:1 country year using `wide_v_e_o'

*    - _merge==3 means rows that had a match (should be all, if every country‐year has V/E/O)
*    - now every row, whether v1 was EMPL, EMPL, OUTPUT, or something else, has the new vars:
*        EMPL_A01_02  EMPL_A01_02  OUTPUT_A01_02  …  EMPL_OUTPUT  EMPL_OUTPUT  OUTPUT_OUTPUT

drop _merge





* 1) Create a helper that strips off the "TTL_" prefix (leaving X)
// gen strL suffix = cond(substr(v1,1,4)=="TTL_", substr(v1,5,.), v1)

* 2) Initialize your new EMPL var
gen EMPL = .

* 3) Loop over each possible suffix, and copy in the matching EMPL_X
local industries A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 ///
                 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 ///
                 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 ///
                 K L M N O P Q R S T OUTPUT


foreach ind of local industries {
    replace EMPL = `ind'EMPL if suffix == "`ind'"
	rename `ind'EMPL `ind'_EMPL
}

* 4) Clean up
drop suffix
drop *_EMPL
drop to_collapse
drop _freq




save master_employment, replace
use master_employment, clear


preserve
clear
input str8 industry
"A01_02"
"A03"
"B"
"C10T12"
"C13T15"
"C16"
"C17_18"
"C19"
"C20"
"C21"
"C22"
"C23"
"C24"
"C25"
"C26"
"C27"
"C28"
"C29"
"C30"
"C31T33"
"D"
"E"
"F"
"G"
"H49"
"H50"
"H51"
"H52"
"H53"
"I"
"J58T60"
"J61"
"J62_63"
"K"
"L"
"M"
"N"
"O"
"P"
"Q"
"R"
"S"
"T"
"TOTAL"
end
save "industries.dta", replace
restore







frame create deflators
frame deflators {
	use "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\Dissetration Main\national accounts.dta", replace
	replace geo_code = "GB" if geo_code == "UK", nopromote    
	replace geo_code = "GR" if geo_code == "EL", nopromote
	
	kountry geo_code, from(iso2c) to(iso3c)
	
    rename _ISO3C_ country
	* First, preserve the 2015 base values
	preserve

	* Keep only the 2015 observations
	keep if year == 2015

	* Store the base values in local macros
	su GO_PI, meanonly
	local base_GO = r(mean)

	su II_PI, meanonly
	local base_II = r(mean)

	su VA_PI, meanonly
	local base_VA = r(mean)

	restore

	* Create new rebased index variables (base year 2015 = 100)
	gen GO_PI_2015 = (GO_PI / `base_GO') * 100
	gen II_PI_2015 = (II_PI / `base_II') * 100
	gen VA_PI_2015 = (VA_PI / `base_VA') * 100
	
	save deflators, replace

	
* First, create a backup of the original dataset
preserve

* Generate the industry variable that we'll populate

* Create a blank dataset to hold all our expanded observations
clear
tempfile expanded_data
save `expanded_data', emptyok

* APPROACH: For each industry, create a copy of matching observations with the proper industry value
restore
preserve

* A01_02 - Agriculture, forestry
gen industry = "A01_02" if nace_r2_code == "A"
keep if industry == "A01_02"
tempfile A01_02
save `A01_02'

restore
preserve
* A03 - Fishing and aquaculture
gen industry = "A03" if nace_r2_code == "A" | nace_r2_code == "A03"
keep if industry == "A03"
tempfile A03
save `A03'

restore
preserve
* B - Mining and quarrying
gen industry = "B" if nace_r2_code == "B"
keep if industry == "B"
tempfile B
save `B'

restore
preserve
* C10T12 - Food products, beverages and tobacco
gen industry = "C10T12" if nace_r2_code == "C" | nace_r2_code == "C10-C12"
keep if industry == "C10T12"
tempfile C10T12
save `C10T12'

restore
preserve
* C13T15 - Textiles, wearing apparel, leather
gen industry = "C13T15" if nace_r2_code == "C" | nace_r2_code == "C13-C15"
keep if industry == "C13T15"
tempfile C13T15
save `C13T15'

restore
preserve
* C16 - Wood and wood products
gen industry = "C16" if nace_r2_code == "C" | nace_r2_code == "C16-C18"
keep if industry == "C16"
tempfile C16
save `C16'

restore
preserve
* C17_18 - Paper, printing and publishing
gen industry = "C17_18" if nace_r2_code == "C" | nace_r2_code == "C16-C18"
keep if industry == "C17_18"
tempfile C17_18
save `C17_18'

restore
preserve
* C19 - Coke and refined petroleum products
gen industry = "C19" if nace_r2_code == "C" | nace_r2_code == "C19"
keep if industry == "C19"
tempfile C19
save `C19'

restore
preserve
* C20 - Chemical products
gen industry = "C20" if nace_r2_code == "C" | nace_r2_code == "C20" | nace_r2_code == "C20-C21"
keep if industry == "C20"
tempfile C20
save `C20'

restore
preserve
* C21 - Pharmaceutical products
gen industry = "C21" if nace_r2_code == "C" | nace_r2_code == "C21" | nace_r2_code == "C20-C21"
keep if industry == "C21"
tempfile C21
save `C21'

restore
preserve
* C22 - Rubber and plastic products
gen industry = "C22" if nace_r2_code == "C" | nace_r2_code == "C22-C23"
keep if industry == "C22"
tempfile C22
save `C22'

restore
preserve
* C23 - Other non-metallic mineral products
gen industry = "C23" if nace_r2_code == "C" | nace_r2_code == "C22-C23"
keep if industry == "C23"
tempfile C23
save `C23'

restore
preserve
* C24 - Basic metals
gen industry = "C24" if nace_r2_code == "C" | nace_r2_code == "C24-C25"
keep if industry == "C24"
tempfile C24
save `C24'

restore
preserve
* C25 - Fabricated metal products
gen industry = "C25" if nace_r2_code == "C" | nace_r2_code == "C24-C25"
keep if industry == "C25"
tempfile C25
save `C25'

restore
preserve
* C26 - Computer, electronic and optical products
gen industry = "C26" if nace_r2_code == "C" | nace_r2_code == "C26" | nace_r2_code == "C26-C27"
keep if industry == "C26"
tempfile C26
save `C26'

restore
preserve
* C27 - Electrical equipment
gen industry = "C27" if nace_r2_code == "C" | nace_r2_code == "C27" | nace_r2_code == "C26-C27"
keep if industry == "C27"
tempfile C27
save `C27'

restore
preserve
* C28 - Machinery and equipment n.e.c.
gen industry = "C28" if nace_r2_code == "C" | nace_r2_code == "C28"
keep if industry == "C28"
tempfile C28
save `C28'

restore
preserve
* C29 - Motor vehicles
gen industry = "C29" if nace_r2_code == "C" | nace_r2_code == "C29-C30"
keep if industry == "C29"
tempfile C29
save `C29'

restore
preserve
* C30 - Other transport equipment
gen industry = "C30" if nace_r2_code == "C" | nace_r2_code == "C29-C30"
keep if industry == "C30"
tempfile C30
save `C30'

restore
preserve
* C31T33 - Furniture, other manufacturing, repair
gen industry = "C31T33" if nace_r2_code == "C" | nace_r2_code == "C31-C33"
keep if industry == "C31T33"
tempfile C31T33
save `C31T33'

restore
preserve
* D - Electricity, gas, steam and air conditioning
gen industry = "D" if nace_r2_code == "D" | nace_r2_code == "D-E"
keep if industry == "D"
tempfile D
save `D'

restore
preserve
* E - Water supply, sewerage, waste management
gen industry = "E" if nace_r2_code == "E" | nace_r2_code == "D-E"
keep if industry == "E"
tempfile E
save `E'

restore
preserve
* F - Construction
gen industry = "F" if nace_r2_code == "F"
keep if industry == "F"
tempfile F
save `F'

restore
preserve
* G - Wholesale and retail trade
gen industry = "G" if nace_r2_code == "G" | nace_r2_code == "G45" | nace_r2_code == "G46" | nace_r2_code == "G47"
keep if industry == "G"
tempfile G
save `G'

restore
preserve
* H49 - Land transport and transport via pipelines
gen industry = "H49" if nace_r2_code == "H" | nace_r2_code == "H49"
keep if industry == "H49"
tempfile H49
save `H49'

restore
preserve
* H50 - Water transport
gen industry = "H50" if nace_r2_code == "H" | nace_r2_code == "H50"
keep if industry == "H50"
tempfile H50
save `H50'

restore
preserve
* H51 - Air transport
gen industry = "H51" if nace_r2_code == "H" | nace_r2_code == "H51"
keep if industry == "H51"
tempfile H51
save `H51'

restore
preserve
* H52 - Warehousing and support activities for transportation
gen industry = "H52" if nace_r2_code == "H" | nace_r2_code == "H52"
keep if industry == "H52"
tempfile H52
save `H52'

restore
preserve
* H53 - Postal and courier activities
gen industry = "H53" if nace_r2_code == "H" | nace_r2_code == "H53"
keep if industry == "H53"
tempfile H53
save `H53'

restore
preserve
* I - Accommodation and food service activities
gen industry = "I" if nace_r2_code == "I"
keep if industry == "I"
tempfile I
save `I'

restore
preserve
* J58T60 - Publishing, audiovisual and broadcasting
gen industry = "J58T60" if nace_r2_code == "J" | nace_r2_code == "J58-J60"
keep if industry == "J58T60"
tempfile J58T60
save `J58T60'

restore
preserve
* J61 - Telecommunications
gen industry = "J61" if nace_r2_code == "J" | nace_r2_code == "J61"
keep if industry == "J61"
tempfile J61
save `J61'

restore
preserve
* J62_63 - IT and other information services
gen industry = "J62_63" if nace_r2_code == "J" | nace_r2_code == "J62-J63"
keep if industry == "J62_63"
tempfile J62_63
save `J62_63'

restore
preserve
* K - Financial and insurance activities
gen industry = "K" if nace_r2_code == "K"
keep if industry == "K"
tempfile K
save `K'

restore
preserve
* L - Real estate activities
gen industry = "L" if nace_r2_code == "L" | nace_r2_code == "L68A"
keep if industry == "L"
tempfile L
save `L'

restore
preserve
* M - Professional, scientific and technical activities
gen industry = "M" if nace_r2_code == "M" | nace_r2_code == "M-N"
keep if industry == "M"
tempfile M
save `M'

restore
preserve
* N - Administrative and support service activities
gen industry = "N" if nace_r2_code == "N" | nace_r2_code == "M-N"
keep if industry == "N"
tempfile N
save `N'

restore
preserve
* O - Public administration and defence
gen industry = "O" if nace_r2_code == "O" | nace_r2_code == "O-Q"
keep if industry == "O"
tempfile O
save `O'

restore
preserve
* P - Education
gen industry = "P" if nace_r2_code == "P" | nace_r2_code == "O-Q"
keep if industry == "P"
tempfile P
save `P'

restore
preserve
* Q - Human health and social work activities
gen industry = "Q" if nace_r2_code == "Q" | nace_r2_code == "Q86" | nace_r2_code == "Q87-Q88" | nace_r2_code == "O-Q"
keep if industry == "Q"
tempfile Q
save `Q'

restore
preserve
* R - Arts, entertainment and recreation
gen industry = "R" if nace_r2_code == "R" | nace_r2_code == "R-S"
keep if industry == "R"
tempfile R
save `R'

restore
preserve
* S - Other service activities
gen industry = "S" if nace_r2_code == "S" | nace_r2_code == "R-S"
keep if industry == "S"
tempfile S
save `S'

restore
preserve
* T - Activities of households as employers
gen industry = "T" if nace_r2_code == "T"
keep if industry == "T"
tempfile T
save `T'

* Now append all the datasets to create expanded dataset
use `A01_02', clear
append using `A03'
append using `B'
append using `C10T12'
append using `C13T15'
append using `C16'
append using `C17_18'
append using `C19'
append using `C20'
append using `C21'
append using `C22'
append using `C23'
append using `C24'
append using `C25'
append using `C26'
append using `C27'
append using `C28'
append using `C29'
append using `C30'
append using `C31T33'
append using `D'
append using `E'
append using `F'
append using `G'
append using `H49'
append using `H50'
append using `H51'
append using `H52'
append using `H53'
append using `I'
append using `J58T60'
append using `J61'
append using `J62_63'
append using `K'
append using `L'
append using `M'
append using `N'
append using `O'
append using `P'
append using `Q'
append using `R'
append using `S'
append using `T'

* Add TTL_ prefix to match your output categories
gen industry_code = "TTL_" + industry

* Sort by original variables and new industry
sort nace_r2_code industry

* Verify that our expansion worked correctly
tab industry nace_r2_code, missing

* Optional: Display frequencies of the new industry variable
tab industry_code	


* After all the append operations and creating the industry_code variable

* Save the expanded dataset
rename industry_code v1
duplicates drop v1 year country, force
save "expanded_deflators.dta", replace
use expanded_deflators, clear
* Optionally display a confirmation message
di "Expanded dataset with all industry mappings has been successfully saved."
use deflators.dta, clear
gen industry_code = "TTL_" + nace_r2_code
rename industry_code v1
duplicates drop v1 year country, force

save deflators.dta, replace
}



frame create emp_only
frame create emp_inv

 
frame change emp_only 
use master_employment, clear
merge 1:1 v1 country year using "expanded_deflators.dta"
drop if _merge == 2
drop _merge

gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order










save master_emp_only, replace 



frame change emp_inv
* Load the dataset
use master_employment, clear

* Define industry letters
local letters A B C D E F G H I J K L M N O P Q R S T
cap drop to_collapse
* Loop over each letter to collapse rows and columns
local letters A B C D E F G H I J K L M N O P Q R S T

foreach L of local letters {
    
    *--------------------------------------------------
    * 1) ROW‑collapse TTL_ rows for this letter
    *--------------------------------------------------
    tempvar to_collapse
    gen byte `to_collapse' = substr(v1,1,5) == "TTL_`L'"
    
    count if `to_collapse'
    if r(N) {
        preserve
            keep if `to_collapse'
            replace v1 = "TTL_`L'"
            ds v1 country year , not
            collapse (sum) `r(varlist)', by(country year v1)
            tempfile ttl_`L'
            save `ttl_`L''
        restore
        
        drop if `to_collapse'
        append using `ttl_`L''
    }
    drop `to_collapse'
    
    }




* --- Step 1: Define groups by first letter ---
local A_vars A01_02 A03
local B_vars B
local C_vars C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33
local D_vars D
local E_vars E
local F_vars F
local G_vars G
local H_vars H49 H50 H51 H52 H53
local I_vars I
local J_vars J58T60 J61 J62_63
local K_vars K
local L_vars L
local M_vars M
local N_vars N
local O_vars O
local P_vars P
local Q_vars Q
local R_vars R
local S_vars S
local T_vars T

* --- Step 2: Loop through each group and collapse ---
foreach letter in A B C D E F G H I J K L M N O P Q R S T {
    local group_vars : word 1 of ``letter'_vars'
    local varlist ``letter'_vars'
    
    * Check if more than one variable in group
    local count : word count `varlist'
    
    if `count' > 1 {
        egen `letter' = rowtotal(`varlist')
        order `letter', before(`group_vars')
        drop `varlist'
    }
    else if `count' == 1 {
        rename `varlist' `letter'
    }
}

* --- Step 3: Save result ---


* reorder
gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order


save master_emp_lvl1, replace 







merge 1:1 v1 country year using "deflators.dta"
drop if _merge == 2
drop _merge

gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order









// drop COMP EMP EMPE GO_CP GO_PI GO_PYP GO_Q H_EMP H_EMPE II_CP II_PI II_PYP II_Q VA_CP VA_PI VA_PYP VA_Q

frame create xrate

frame xrate {
	import delimited "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\Dissetration Main\estat_ert_bil_eur_a_filtered_en.csv", clear
	keep time_period currency statinfo obs_value
	rename time_period year 
	rename obs_value USDxrate
	save xrates, replace
	summarize USDxrate if statinfo == "END" & currency == "USD" & year == 2015, meanonly
	scalar USDEUR15 = r(sum)
	preserve 
		keep if statinfo == "END"
		drop statinfo
		drop currency
		save ENDxrate, replace
	restore 
	
	preserve 
		keep if statinfo == "AVG"
		drop statinfo
		drop currency
		save AVGxrate, replace
	restore 
	
	}




cap frame drop io_template
frame create io_template
**## Capital Stocks 
frame create capital


frame capital {
	
	import delimited "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\Dissetration Main\estat_nama_10_nfa_st_filtered_en.csv", clear
	    * Create a new variable to store the new categorization
    
    
    * Convert geo codes and rename variables for consistency
	replace geo = "GB" if geo == "UK", nopromote    
	replace geo = "GR" if geo == "EL", nopromote
	
	kountry geo, from(iso2c) to(iso3c)
	
    rename _ISO3C_ country
    rename time_period year
    rename obs_value capital_stock_EUR
	gen capital_stock = capital_stock_EUR * USDEUR15
	gen v1 = "TTL_" + nace_r2 


	
    * Collapse the data by industry, country, and year
	keep v1 country capital_stock capital_stock_EUR year    
    * Save the processed employment data
    save "capital_data.dta", replace

}




frame emp_only{
gen valueEUR = VALU / (VA_PI_2015/100)
gen value = valueEUR * USDEUR15

merge m:1 year using "ENDxrate"
drop if _merge == 2 
drop _merge

merge m:1 year using "AVGxrate"
drop if _merge == 2 
drop _merge



egen OUTPUT_I = rowtotal(A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T) 

egen OUTPUT_C = rowtotal(HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO)


foreach l of varlist A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T {
	cap generate intra_ind = `l' if v1 == "TTL_`l'"
	replace intra_ind = `l' if v1 == "TTL_`l'"
}



foreach var of varlist A01_02 A03 B C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T  HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO OUTPUT_I OUTPUT_C VALU intra_ind {
	
    gen prop_`var' = `var' / OUTPUT
}


gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order



gen RLPR_PER = ((value*1000000)/(EMPL*1000)) 
label variable RLPR_PER "Real labour productivity per person employed"

save precore_emp, replace 
}

//--------------------------------------------------------///

frame emp_inv {
gen valueEUR = VALU / (VA_PI_2015/100)
gen value = valueEUR * USDEUR15

merge 1:1 v1 country year using "capital_data.dta"
drop if _merge == 2 
drop _merge

merge m:1 year using "ENDxrate"
drop if _merge == 2 
drop _merge

merge m:1 year using "AVGxrate"
drop if _merge == 2 
drop _merge


egen OUTPUT_I = rowtotal(A B C D E F G H I J K L M N O P Q R S T) 

egen OUTPUT_C = rowtotal(HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO)


foreach l of varlist A B C D E F G H I J K L M N O P Q R S T {
	cap generate intra_ind = `l' if v1 == "TTL_`l'"
	replace intra_ind = `l' if v1 == "TTL_`l'"
}



foreach var of varlist A B C D E F G H I J K L M N O P Q R S T HFCE NPISH GGFC GFCF INVNT DPABR CONS_NONRES EXPO IMPO OUTPUT_I OUTPUT_C VALU intra_ind {
	
    gen prop_`var' = `var' / OUTPUT
}



gen RLPR_PER = ((value*1000000)/(EMPL*1000)) 
label variable RLPR_PER "Real labour productivity per person employed"

gen GVA_NCS = (value / capital_stock)
label variable GVA_NCS "Gross value added per net unit of net fixed assets"




gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order


save precore_inv, replace 
}


frame create gmd
frame gmd {
	use GMD, replace
	gen country = ISO3
	save gmd_m, replace
}

**# WGI

frame create wgi 
frame wgi{
	use wgidataset.dta, replace
	// use wgidataset_with_sourcedata.dta
	rename code country
	replace country = "ROU" if country == "ROM"
	drop codeindyr
	reshape wide @estimate @stddev @nsource @pctrank @pctranklower @pctrankupper, i(year country) j(indicator) string
	
//	reshape wide estimate  codeindyr stddev nsource pctrank pctranklower pctrankupper adb afr asd bps bti ccr ebr eiu eqi frh gcb gcs gii gwp her hum hrm ifd ijt ipd irp lbo msi obi pia prc prs rsf tpr vab vdm wbs wcy wjp wmo scalemean scalesd, i(year code) j(indicator) string

	
	save wgi, replace 
}

frame emp_only {
	use precore_emp, replace 
	merge m:1 year country using "wgi.dta"
	drop if _merge == 2
	drop _merge 
	
	merge m:1 year country using "gmd_m.dta"
	drop if _merge == 2
	drop _merge 

	
	
kountry country, from(iso3c) geo(undet)
rename NAMES_STD country_names
rename GEO region
replace region = "Southern Europe" if country == "CYP"
gen post_socialist = ///
    inlist(country, "BGR", "CZE", "HUN", "POL", "ROU", "SVK")  | /// 
	inlist(country, "EST", "LVA", "LTU")  | ///
    inlist(country, "SLV", "HRV")
	
	
gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order


save emp_ready, replace

}

frame emp_inv {
	use precore_inv, replace 
	merge m:1 year country using "wgi.dta"
	drop if _merge == 2
	drop _merge 
	
	
	merge m:1 year country using "gmd_m.dta"
	drop if _merge == 2
	drop _merge 

	
kountry country, from(iso3c) geo(undet)
rename NAMES_STD country_names
rename GEO region
replace region = "Southern Europe" if country == "CYP"

gen post_socialist = ///
    inlist(country, "BGR", "CZE", "HUN", "POL", "ROU", "SVK")  | /// 
	inlist(country, "EST", "LVA", "LTU")  | ///
    inlist(country, "SLV", "HRV")
	
	
gen row_order = 1
replace row_order = 47 if v1 == "TXS_IMP_FNL"
replace row_order = 48 if v1 == "TXS_INT_FNL"
replace row_order = 49 if v1 == "TTL_INT_FNL"
replace row_order = 50 if v1 == "VALU"
replace row_order = 99 if v1 == "OUTPUT"
replace row_order = 60 if v1 == "EMPL"

sort country year row_order v1
drop row_order

save emp_cap_ready, replace 

}


frames save "final", frames(_all) orphans emptyok
end










/*

///// Wide dataset
frame create wide_table 
frame change wide_table

// Define input and output folder paths
local input_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\IO Datasets\OECD\NATIOTTL"
local output_folder "C:\Users\Kunch\OneDrive - University of Warwick\Uni 24-25\Dissertation\code"

// Ensure output folder exists
capture mkdir "`output_folder'"

// Get the list of .csv files in the input folder
cd "`input_folder'"
local filelist : dir . files "*.csv"

// Check if files exist
if `: word count `filelist'' == 0 {
    display as error "No CSV files found in: `input_folder'"
    exit 601
}

// Initialize master dataset using tempfile
tempfile master
save `master', emptyok replace

// Loop through each file
foreach file of local filelist {
    clear
    display "Processing file: `file'"
    
    // Import the .csv file
    import delimited using "`input_folder'\\`file'", case(preserve) varnames(1) 
    
    // Extract country code and year from file name
    local filestub = subinstr("`file'", ".csv", "", 1)
    local country = substr("`filestub'", 1, 3)
    local year = substr("`filestub'", 4, 4)
    
    // Create new variables for country and year
    gen str3 country = "`country'"
    gen int year = real("`year'")
    
    // Store row names for later labeling
    rename v1 row_name
    
    // Generate a unique identifier for each table
    gen tableid = country + string(year)
    
    // Reshape the data to wide format
    reshape wide A01_02 A03 B05_06 B07_08 B09 C10T12 C13T15 C16 C17_18 C19 C20 C21 C22 ///
                C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 H52 H53 I ///
                J58T60 J61 J62_63 K L M N O P Q R S T HFCE NPISH GGFC GFCF INVNT ///
                DPABR CONS_NONRES EXPO IMPO, i(tableid) j(row_name) string
    
    // Apply variable labels based on source-destination pairs
    foreach source in TTL_A01_02 TTL_A03 TTL_B05_06 TTL_B07_08 TTL_B09 TTL_C10T12 TTL_C13T15 ///
                       TTL_C16 TTL_C17_18 TTL_C19 TTL_C20 TTL_C21 TTL_C22 TTL_C23 TTL_C24 ///
                       TTL_C25 TTL_C26 TTL_C27 TTL_C28 TTL_C29 TTL_C30 TTL_C31T33 TTL_D ///
                       TTL_E TTL_F TTL_G TTL_H49 TTL_H50 TTL_H51 TTL_H52 TTL_H53 TTL_I ///
                       TTL_J58T60 TTL_J61 TTL_J62_63 TTL_K TTL_L TTL_M TTL_N TTL_O TTL_P ///
                       TTL_Q TTL_R TTL_S TTL_T TXS_IMP_FNL TXS_INT_FNL TTL_INT_FNL VALU OUTPUT {
        
        foreach dest in A01_02 A03 B05_06 B07_08 B09 C10T12 C13T15 C16 C17_18 C19 C20 C21 ///
                         C22 C23 C24 C25 C26 C27 C28 C29 C30 C31T33 D E F G H49 H50 H51 ///
                         H52 H53 I J58T60 J61 J62_63 K L M N O P Q R S T HFCE NPISH GGFC ///
                         GFCF INVNT DPABR CONS_NONRES EXPO IMPO {
            
            capture confirm variable `dest'`source'
            if !_rc {
                label variable `dest'`source' "Flow from `source' to `dest'"
            }
        }
    }
    
    // Add country and year back as separate variables
    gen str3 iso = substr(tableid, 1, 3)
    gen int table_year = real(substr(tableid, 4, 4))
    
    // Preserve data and append to master
    tempfile current
    save `current'
    use `master', clear
    append using `current'
    save `master', replace
}

// Save final master dataset
use `master', clear
label data "Combined OECD Input-Output Tables (Wide Format)"
compress
save "`output_folder'\master_wide.dta", replace
display _n "Successfully processed `: word count `filelist'' files."
display "Master wide-format dataset saved to: `output_folder'\master_wide.dta"