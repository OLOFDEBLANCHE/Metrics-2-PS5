cd "C:\Users\24693\OneDrive - Handelshögskolan i Stockholm\Documents\Plugg\Metrics 2\PS\5\Metrics-2-PS5"

clear all 

set seed 19

local T = 4
local G = 3
local N_g = 100

local obs = `T'*`G'*`N_g'

set obs `obs'

gen t = floor((_n-1)/(`G'*`N_g')) + 1

bys t: gen i = _n

gen g = 2 if i <= 100
replace g = 3 if i <= 200 & missing(g)
replace g = 4 if i <= 300 & missing(g)

gen D_it = 1 if t >= g

replace D_it = 0 if mi(D_it)

replace D_it = . if t < g - 1

gen alpha_i = runiform(0,1)

gen eps_it = rnormal(0,1)

gen tau = 0

gen u_it = rnormal(0,0.1) 

replace tau = g/2 + u_it if t == g

gen eta_it = rnormal(0,1)

sort i t
by i : replace tau = tau[_n-1]-t/5 + eta_it if _n > g

gen Y_it = alpha_i + 0 + D_it*tau + eps_it

preserve

collapse (mean) Y_it (first) D, by(g t)

panelview Y_it D_it, i(g) t(t) type(treat)

graph export "bilder\structure.png", replace

twoway (line Y_it t if g == 2) (line Y_it t if g == 3)  (line Y_it t if g == 4), legend(label(1 "g = 2") label(2 "g = 3") label(3 "g = 4")) ytitle("Outcome")

graph export "bilder\trends.png", replace
restore

reghdfe Y_it D_it, absorb(i t)

bys g t: gen N_gt = _N

egen N_1 = sum(D_it)


preserve 


collapse (sum) tau D_it

gen test = tau/D_it

list

restore 


preserve 
collapse tau N_gt N_1 (first) D_it, by(g t)
list
gen w_tau = tau*N_gt/N_1 

collapse (sum) w_tau 
list
restore

egen max_g = max(g)
gen l = -g+t + max_g



reghdfe Y_it ib(3).l, absorb(i t)

preserve

egen taumean = mean(tau) if t == g
summarize taumean
restore



