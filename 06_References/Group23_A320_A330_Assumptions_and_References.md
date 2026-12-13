# AERO20400 CW.2 — Group 23 technical handover
## A320-214 B-1685 and A330-343 B-1063
Prepared 13 December 2026. Internal evidence and assumptions register, not submission-ready report prose. The briefing labels the assessment AI Minimal: independently verify all evidence and comply with the university's permitted AI use; do not ask a model to generate assessed report text if prohibited. No MATLAB code changes are proposed in this handover.

## 1. Evidence status and flight identification
- A320: Shenzhen Airlines CSZ9403 (ZH9403), Airbus A320-214, B-1685, dated 5 November 2021, file `2021_11_05_0138_780E12_CSZ9403_A320_B-1685.csv`.
- A330: China Southern Airlines CSN6295 (CZ6295), Airbus A330-343, B-1063, dated 5 November 2021, file `2021_11_05_0835_781363_CSN6295_A333_B-1063.csv`.
- Both records begin around 22.65 N, 113.81 E and end around 30.53 N, 103.94 E, consistent with Shenzhen Bao'an (SZX/ZGSZ) to Chengdu Shuangliu (CTU/ZUUU). This inference is based on the CSV coordinates, not an independently obtained historical flight manifest. Filename time tokens 0138 and 0835 are not proof of actual departure times or time zone. Confirm historical records before quoting times.
- Identity sources: https://www.flightradar24.com/data/aircraft/b-1685 and https://www.flightradar24.com/data/aircraft/b-1063 ; registration pages support variant/operator, not specific historical flight loads.
- CFM56-5B4/3 and Trent 772B-60 are adopted representative engine variants; exact installed suffixes on 5 Nov 2021 not established. Do not substitute neo or A330-200 data.
- CSV columns: TimeElapseds (s), Latdeg, Londeg, Geoaltitudem (m), ImpactPressurePa (Pa), MeasStaticTempK (K). No actual mass, thrust, fuel flow, passenger counts, wind or cabin pressure recorded. Both CSVs were directly inspected and contain no missing values; time intervals strictly positive and flight path angle arguments within [-1,1].

## 2. Adopted numerical inputs and source mapping
| Parameter / MATLAB field | A320 | A330 | Source / qualification |
|---|---:|---:|---|
| ac.S (m²) | 124 | 361.6 | OpenAP a320.yml; C.2 p1 Table 1 A330 family |
| ac.C_D0 | .018 | .026 | Same; representative subsonic polar estimates |
| ac.K | .039 | .0344 | Same |
| ac.W_mtow (kg) | 78000 | 242000 | Same; maximum design mass assumption, not actual tail-specific weight variant |
| ac.initial_mass (kg) | 62400 | 193600 | 0.8 MTOW, group assumption; not measured take-off mass |
| ac.mean_mass (kg) | 62400 | 193600 | C.2 Task 5 example and C.4 p2 explicit 80% MTOW envelope condition; representative fixed mass, not arithmetic mean of modelled trajectory |
| ac.n_2 | .515 | .432 | W03 L3.2 notes p23 A320; C.2 Table 1 A330 |
| ac.c_t2 (1/h) | .76725 | .611 | Same |
| ac.TstaticEngine_N (N) | 120100 | 320271.96 | OpenAP engines.csv 8CM055 CFM56-5B4/3; C.4 Table 1 72000 lbf x 4.448221615, representative A330 engine |
| ac.nEngines | 2 | 2 | aircraft configuration |
| ac.Nseats | 158 (8+150) | 286 (28+258) | adopted YAFT registration records per group derivations; historical layout not verified; pages not fully retrievable during this review |
| ac.LF | .605 | .6402 | official Nov 2021 Air China Group domestic and China Southern Group domestic statistics; proxy not actual flight LF |
| ac.Passengers | 96 | 184 | ceil(Nseats*LF); group rounding choice |
| ac.Fuel_Density (kg/m³) | 840 | 840 | C.3 Table 1; constant reference density, not sampled fuel |
| ac.Liters_Per_Gallon | 4.55 | 4.55 | C.3 rounded imperial conversion, NOT US gallon |
| ac.Miles_Per_km | .621 | .621 | C.3 rounded conversion |
| ac.CLMaxTO | 2.08 | 2.51 | A320 adopted representative estimate, exact source/configuration still to confirm; A330 C.4 Table 1 |
| ac.CLMaxLD | 2.57 | 2.73 | A320 adopted representative estimate, exact source/configuration still to confirm; A330 C.4 Table 1 |
| ac.VMO (kt, converted to m/s in code) | 350 | 330 | normal operating references; Airbus Safety First article, confirm applicable AFM |
| ac.MMO | .82 | .86 | same; OpenAP A320 sampling domain |
| ac.VNECAS (kt, converted to m/s) | 381 | 365 | design dive CAS, Airbus Safety First A320; C.4 Table 1 A330 |
| ac.Mmax | .89 | .93 | design dive Mach, same sources; not MMO |
| ac.Mcruise | .78 | NaN | OpenAP A320 representative reference; A330 not established; no effect on trajectory calculations |
| ac.Mach_Crit | NaN | NaN | critical Mach not independently established; unused |
| cabinLimitFL | 391 | 414.5 | adopted maximum aircraft operating altitude, not actual cabin altitude; EASA type certificates below |

The A320 high-lift coefficients remain weakly sourced. A possible research lead is Lucht, Numerical and Analytical Takeoff Field Length Calculations for Jet Aircraft, https://www.fzt.haw-hamburg.de/pers/Scholz/arbeiten/TextLuchtBachelor_PDFA.pdf#page=129 ; search snippets alone cannot establish both selected values or flap configurations. Check full table/underlying Airbus data before citing. Do not present these as manufacturer-certified inputs. C.4 A330 reference parameters are transferred to B-1063 as worksheet estimates, not registration-specific test results.

## 3. Propulsion coefficients and methodology
Thrust lapse: sigma=rho/rho0; tau=(A1*sigma+A2)*M²+(B1*sigma+B2)*M+(C1*sigma+C2); T_available=tau*nEngines*TstaticEngine_N.
| Coefficient | A320 | A330 |
|---|---:|---:|
| A1 | 1.33332809 | .886 |
| A2 | -.39532424 | -.071 |
| B1 | -1.77964623 | -.947 |
| B2 | .45265079 | .134 |
| C1 | .84470844 | .989 |
| C2 | .01637981 | -.062 |
A330: C.4 worksheet Table 1 cites Jenkinson, Civil Aircraft Design (2001 as printed there); original book bibliographic record used in our derivations is Jenkinson, Simpkin & Rhodes (1999), Civil Jet Aircraft Design. Do not assert that the book's specific table was inspected if only worksheet consulted.
A320: selected Model 1, regression of the OpenAP source-equation predictions onto the C.4 polynomial. CFM56-5B4/3 entry 8CM055 supplies 120100 N static thrust and BPR 5.7; missing cruise thrust estimated using OpenAP fallback Fc=0.2*120100+890=24910 N per engine; reference Mach .78 and altitude 11000 m. Zero rate of climb source model. Related 5B4 (2CM014) alternative Fc=22241 N at M=.80 is sensitivity only; not selected.
Fit design rows [sigma*M²,M²,sigma*M,M,sigma,1], least squares. Grid 0:500:41000 ft, 83 Mach samples .20–.82, CAS <=350 kt. 5815 retained; 4335 training, 1480 held out (altitude mod 2000 ft =1000 ft). Held-out R²=.97834173, RMSE=.01310861 dimensionless tau, MAPE=4.05199%, max error=19.24151%. These are fit-to-synthetic-source diagnostics, not independent engine test validation. The source blob SHA c7d5a273103cc7e73a8ba04222bef7bb19e55259 is not a repository commit identifier. Exact revision unverified. See `A320_214_final.zip` including README, source_inputs.csv, thrust_coefficients.csv, reproduce.py, calibration MATLAB, validation figures and TSFC_derivation.md.
TSFC: weight-based c_t=c_t2*M^n2*sqrt(T/T0) [h^-1]; mass-based TSFC=c_t/(3600*g) [kg/(N s)]; fuel flow = mass-based TSFC * total required thrust. Do not multiply total required thrust by engine count again. A320 lecture fit (Jenkinson-derived A320-200 family) uses approximate graph reference sea-level/M=.20/c_t=.335 and FL350/M=.80/c_t=.596; reconstruction supports published constants .76725 and .515; these approximate points are not independent validation or exact /3 engine TSFC. A330 uses C.2 Table 1 .611/.432 (family estimates based on Jenkinson and Sun).

## 4. Passenger model
LF=RPK/ASK; adopt Nov 2021 domestic group statistics to represent historical demand, including pandemic-era context, rather than modern annual averages. Air China Group as proxy for Shenzhen Airlines; China Southern Group for China Southern Airlines. 158*.605=95.59 ->96, 286*.6402=183.0972 ->184. Upward rounding is an explicit modelling choice, not a measured count. No manifests or proof of that day's exact seating layout. Passenger count affects passenger MPG, not initial mass in the present model. Do not conflate passenger load factor with 80% MTOW fraction.
Official sources: Air China Limited, Announcement on Key Operating Data of November 2021, 15 December 2021, p4 domestic passenger load factor 60.5%, https://www1.hkexnews.hk/listedco/listconews/sehk/2021/1215/2021121501311.pdf ; China Southern Airlines Company Limited, Operating Data for November 2021, SEC exhibit, domestic 64.02%, https://www.sec.gov/Archives/edgar/data/1041668/000119312521358382/d258708dex991.htm . Seating leads: https://www.yaft.live/regnr/B-1685 and https://www.yaft.live/regnr/B-1063 (not confirmed historical primary sources; verify separately).

## 5. Common C1–C4 assumptions / limitations
C1: ISA dry perfect gas, g=9.8065 m/s², R=287.05287 J/(kg K), gamma=1.4, T0=288.15 K, p0=101325 Pa, lapse -0.0065 K/m below 11 km, T11=216.65 K, p11=22632.559 Pa, isothermal to 20 km. Geometric altitude used as model altitude (approximation; pressure and geopotential altitude not interchangeable). Mach from isentropic subsonic pitot relation M=sqrt[2/(gamma-1)*((1+qc/p)^((gamma-1)/gamma)-1)]. TAS=M*sqrt(gamma*R*T). Compute both ISA and measured temperature TAS; ISA TAS and ISA density used consistently in C2–C4. No direct pressure measurement supplied. A320 one altitude of -7.62 m: clamp to zero in atmospheric calculation only; keep raw altitude for trajectory/flight path angle. A330 min 30.48 m; original atmosphere function works for supplied data. No alteration of raw CSV.
C2 p2: point mass; quasi-steady equilibrium; trimmed flight; neglect variation of tailplane lift/drag; no winds; ignore acceleration in longitudinal force balance; no separate flap/gear/ground-effect/trim drag model. At interval i, dt=t(i+1)-t(i), gamma_fp=asin(deltaH/(TAS_i*dt)), CL=2W*cos(gamma_fp)/(rho*V²*S), CD=CD0+K*CL², D=.5*rho*V²*S*CD, TR=D+W*sin(gamma_fp). Forward integration: fuel_i=mdot_i*dt, mass_next=mass_i-fuel_i, W=mg. First use constant 80% MTOW for preliminary C2; use variable mass for final C2/C3. Initial mass 80% MTOW is group choice; actual unknown. The model ignores wind correction, taxi/APU/reserves and detailed engine settings; calculated fuel is for the recorded segment. Fuel flow zero if required thrust <=0 per C.2 Task 4; this neglects real idle burn and can inflate descent SAR, so treat peaks cautiously. No drag rise/buffet model near transonic speeds.
C3: SAR=V_ISA/mdot_var (m/kg); undefined SAR stored NaN for nonpositive flow. Passenger MPG=SAR*(.621/1000)*(.84*4.55)*estimated PAX, imperial gallons. Use changing-weight mdot_f_var, not mdot_f. Constant-TSFC best-SAR CL=sqrt(CD0/(3K)) per worksheet simplified benchmark; actual TSFC varies with Mach, so this benchmark is not the exact optimum of full model. Potential SAR uses the variable TSFC law. Aggregate SAR=integrated ISA air distance/total modeled fuel, not arithmetic average of point SAR. Integrated air distance is not measured ground-route distance. Plot all data or clearly label zoom and exclusions.
C4: fixed weight 80% MTOW, level-flight thrust balance, altitude grid 0:10:15000 m; two flap-configuration stall references using sqrt(2W/(rho*S*CLmax)); not clean-cruise stall bounds. Structural CAS converted to sea-level impact pressure then inverted at altitude; Mach limit TAS=Mmax*a. Design dive limits per worksheet are not permitted operating speeds. The plotted max altitude references FL391 and FL414.5 are type-level maximum pressure altitude (not cabin pressure altitude); code converts geometric metres into approximate FL via /30.48. A320 baseline 39100 ft, higher limits require modification status not verified. A330 41450 ft adopted without tail AFM. A320 source EASA.A.064 p46 https://www.easa.europa.eu/en/downloads/16507/en#page=46 ; A330 EASA.A.004 Issue 56 (2020) p45 https://www.easa.europa.eu/sites/default/files/dfu/A330%20EASA%20TCDS%20A.004%20-%20Issue%2056.pdf#page=45 . Search-indexed passages support numbers; PDF screenshot/reopening unavailable on this review, download and verify applicable model section before final citation. Later issue may differ; cite the actual version read. Airbus Safety First, Control your speed… in cruise, https://safetyfirst.airbus.com/control-your-speed-in-cruise/ (design vs normal operating limits).
C4 thrust solver: ternary search for peak excess thrust followed by bisection, 1 m/s to M1.2. Subsonic polar/thrust extrapolations outside valid domains are illustrative only. The A320 fit is bounded by .20–.82 Mach, 0–41000 ft, CAS<=350 kt; low and high roots can be outside domain. A330 high-speed roots can also be transonic/supersonic extrapolations. Do not call these certified or validated operational limits or use them to claim a reliable absolute ceiling. Recorded trajectory overlay is a plausibility comparison, not validation of underlying drag or thrust coefficients. No clean buffet envelope, actual cabin pressure, climb schedule or AFM operational envelope implemented.
C4 sensitivity choices: 90/80/70% MTOW at FL360 = A320 [70200,62400,54600], A330 [217800,193600,169400] kg. FL0, FL100, FL360 at 80% MTOW. Equal mass fractions chosen by group for comparison, not necessarily equal payload fractions or actual masses. Potential SAR over .1<M<design dive Mach per worksheet Task 5; mathematical curves not screened for stall, thrust, buffet or VMO/MMO; peaks must be evaluated against constraints before operational recommendations.
60-minute query: same elapsed time within both flights; only diagnostic interpolation, not a change to trajectory physics and not guaranteed identical flight phase.

## 6. Numerical cross-check (Python reproduction, not MATLAB execution)
| Quantity | A320 | A330 |
|---|---:|---:|
| Samples | 1468 | 1348 |
| Intervals | 1467 | 1347 |
| Duration (min) | 127.102733 | 129.846350 |
| Min raw altitude (m) | -7.62 | 30.48 |
| Max altitude (m) | 9799.32 | 9784.08 |
| Max Mach | .77564748 | .80288520 |
| Max ISA TAS (m/s) | 233.878095 | 243.041785 |
| Max measured-temperature TAS (m/s) | 240.276160 | 250.264569 |
| Initial mass (kg) | 62400 | 193600 |
| Final mass (kg) | 58071.540886 | 179328.933857 |
| Model fuel burn (kg) | 4328.459114 | 14271.066143 |
| Max required thrust (kN) | 139.093568 | 489.717161 |
| Integrated ISA air distance (km) | 1559.458165 | 1609.809310 |
| Aggregate SAR (m/kg) | 360.280212 | 112.802316 |
| Aggregate passenger MPG (UK gal) | 82.090694 | 49.262690 |
| Constant-TSFC best SAR CL | .39223227 | .50193424 |
| Zero-flow intervals | 13 | 11 |
| Missing values / invalid time steps / invalid angle arguments | 0 / 0 / 0 | 0 / 0 / 0 |
These are model predictions using uploaded raw data and intended corrected equations, independently recalculated on 13 Dec 2026. They do not certify execution of locally edited MATLAB files. Last uploaded A330 had MTOW in Fuel_Burn_Weight_Update.m and mdot_f in Range_Along_Flight.m; user subsequently reported corrected. Final local versions not uploaded again. Run RunAPD_REAL in each folder and confirm. No additional functions required. Old run_APD_code.m, FlightSpeedLimits.m and ThrustSpeedLimits.m are not part of active run (contain stale tutorial data); compute_FlightPerformance.m is a separate function not called by RunAPD_REAL.

## 7. References register (original source where possible)
University of Manchester AERO20400 (2026–27): CW.2 Aircraft Performance Comparison Report Briefing p2 (required outputs, key assumptions, AI Minimal); C.1 Atmosphere & Airspeed pp1–2; C.2 Lift & Thrust Requirements pp1–2 Table 1 and Tasks 2–5; C.3 Flight Performance pp1–2 Table 1 and Tasks 1–3; C.4 Flight Envelope pp1–3 Table 1, Tasks 1–5 and Figs 1–2. Use university supplied originals, not a model citation. Relevant notes: W01 L1.1 Atmosphere Model and L1.2 Flight Instruments; W01 L2.1 Lift Coefficient and L2.2 Drag Coefficient; W03 L3.2 Engine Performance NOTES p23 (also W04 L3.2 LECTURE p20); W04 L4.1 Trim; W06 L5.1 Point Performance and L5.2 Optimised Cruise; W07 L6.1 Path Performance; W08 L7.2 Flight Envelope NOTES. Cite actual pages/equations used.
- Sun, J., Hoekstra, J.M., Ellerbroek, J. (2020). OpenAP: An Open-Source Aircraft Performance Model for Air Transportation Studies and Simulations. Aerospace 7(8),104. https://doi.org/10.3390/aerospace7080104 . A320 family parameters and open performance model.
- OpenAP source files: https://github.com/junzis/openap/blob/master/openap/data/aircraft/a320.yml ; https://github.com/junzis/openap/blob/master/openap/data/engine/engines.csv ; https://github.com/junzis/openap/blob/master/openap/thrust.py ; https://github.com/junzis/openap/blob/master/openap/data/wrap/a320.txt . Cite a pinned revision if recovered; project source blob recorded above.
- Battel, M., Young, T.M. (2008). Simplified Thrust and Fuel Consumption Models for Modern Two-Shaft Turbofan Engines. Journal of Aircraft 45(4),1450–1456. https://doi.org/10.2514/1.35589 . Underlying thrust modelling literature.
- Sun, J., Ellerbroek, J., Hoekstra, J.M. (2019). WRAP: An Open-Source Kinematic Aircraft Performance Model. Transportation Research Part C. https://doi.org/10.1016/j.trc.2018.11.009 . Representative flight kinematics, not actual case data.
- Jenkinson, L.R., Simpkin, P., Rhodes, D. (1999). Civil Jet Aircraft Design. https://www.educate.elsevier.com/book/details/9780340741528 . Lectures/worksheets attribute reference estimates to Jenkinson; distinguish direct and indirect citations.
- EASA A.064 and A.004; Airbus Safety First; Air China HKEX; China Southern SEC; Flightradar24 and seating leads: exact links and use in sections above. Verify A320 high-lift source before submission.
- Optional historical wind context: Ventusky https://www.ventusky.com/ was previously selected for 5 Nov 2021 around 12:00 (time zone and pressure level not established); not included in MATLAB physics. Do not claim any wind direction/speed without archived evidence. If used, record exact UTC time, altitude/pressure level, dataset and source; compare both flight times separately. ERA5 is an alternative primary reanalysis source, https://cds.climate.copernicus.eu/ ; not used here.

## 8. What to pass to the report team
Send this handover, both corrected MATLAB folders and CSVs, `A320_214_final.zip`, supplementary technical derivations PDF, original briefing and C1–C4 worksheets. Required report plots per brief: route maps, atmosphere and airspeed, both passenger MPG vs time on one graph, both trim CL vs time on one graph, separate each-aircraft SAR vs Mach at 3 weights and 3 altitudes, separate each-aircraft envelope with trajectory. Do not claim all comparative plots have already been produced. Discuss airframe/engine sizing, mass, estimated passenger occupancy, route mission, optimum SAR and limitations without treating model fuel as measured. Outstanding: confirm historical seating, exact engine installation/weight variant, A320 CLmax provenance and AFM modifications; verify final local MATLAB run and source pages. The university AI Minimal requirement applies to all report writing and analysis assistance; handover is for group verification and independent work, not a request to draft assessed prose.
