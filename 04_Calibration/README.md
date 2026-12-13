# A320-214 (B-1685): selected propulsion model

Run `A320_propulsion_calibration.m` in MATLAB from this folder (MATLAB execution not tested here). Alternatively run `python reproduce.py` with NumPy and Matplotlib. Python was executed to generate the supplied CSV files and plots. MATLAB regenerates thrust and TSFC predictions and writes its own coefficient summary CSVs. The supplied source_inputs.csv is a traceability table, not a file read by the scripts; the programs define their inputs explicitly. The original OpenAP package was not run; both scripts reproduce the relevant source equations.

## Source provenance
- OpenAP aircraft and engine data: https://github.com/junzis/openap/blob/master/openap/data/aircraft/a320.yml and https://github.com/junzis/openap/blob/master/openap/data/engine/engines.csv (2CM014 and 8CM055).
- OpenAP thrust source: https://github.com/junzis/openap/blob/master/openap/thrust.py (retrieved blob c7d5a273103cc7e73a8ba04222bef7bb19e55259).
- C.4 Flight Envelope worksheet, p.1: six-coefficient polynomial.
- W03_L3.2 Engine Performance NOTES, p.23: Jenkinson-derived A320-200 TSFC fit, n2=0.515, ct2=0.76725. Engine suffix not identified. Jenkinson's CFMI table provided earlier concerns 5A1, not 5B4/3; no direct Jenkinson engine data used as a 5B4/3 measurement.
- Sun et al. OpenAP: https://doi.org/10.3390/aerospace7080104.

## Thrust math
ISA gives T, p and sigma=rho/rho0. Airborne model uses the piecewise pressure/Mach/CAS equations in the scripts at zero rate of climb. Source tau=Fc*f/TA0, with Fc per engine. Primary case uses OpenAP fallback Fc=0.2*120100+890=24910 N, Mc=0.78. Secondary uses the related 5B4 reference Fc=22241 N, Mc=0.80. Both use OpenAP aircraft reference height 11000 m (not the TSFC reference FL350). Model 1 is selected; Model 2 is retained for comparison only. The transfer case is an assumption, not a /3 measurement. Neither is certified maximum continuous thrust.

Fit tau = (A1*sigma+A2)*M^2+(B1*sigma+B2)*M+(C1*sigma+C2). Each X row is [sigma*M^2,M^2,sigma*M,M,sigma,1]. Least squares on training rows, c=Xtrain\tau_train; rank must be six. Grid: 0:500:41000 ft, 83 Mach samples from 0.20 to 0.82; CAS <=350 kt. 5815 retained, 4335 training, 1480 held out (mod(alt_ft,2000)==1000). Not a complete physical envelope screen. Validation assesses fit to source model, not real engine measurements. Do not extrapolate to Mach zero or beyond domain.

## Selected TSFC math
Adopt the published lecture constants ct2=0.76725 1/h and n2=0.515 together. No OpenAP 5B4 cruise TSFC reference is used in the selected calculation. See TSFC_derivation.md for a reconstruction from the two approximate graph readings. Weight-based ct [1/h] = ct2*sqrt(theta)*Mach^n2. SI mass-based TSFC = ct/(3600*g) [kg/(N*s)]. Fuel flow = ct*total required thrust/(3600*g), not available thrust. Existing zero-flow descent treatment is a limitation. These are A320-family estimates, not verified /3-specific TSFC. At FL350 M0.8, predicted ct=0.59600586 1/h. No measured TSFC validation is claimed.

Apply A320_selected_propulsion.m after defining the aircraft structure ac, or manually transfer its fields into the existing Aircraft.m. Check field naming in your flight-envelope code. Existing getFuelFlowRate.m implements the same TSFC equation and needs no equation change. No mass/passenger assumptions were modified. The supplied MATLAB calibration code calculates both thrust cases for comparison but sets ac using Model 1 only. MATLAB execution is not tested here.

## Files
- source_inputs.csv: sourced inputs and explicit missing values.
- OpenAP_5B4_3_fallback.csv and 5B4_reference_transfer.csv: generated operating points, source tau, fitted tau and training flag.
- thrust_coefficients.csv: fitted constants, sample counts, held-out diagnostics, FL350 M0.8 predicted thrust.
- tsfc_coefficients.csv: selected lecture coefficients only.
- tsfc_lecture_reference_points.csv: approximate graph readings and model predictions.
- TSFC_derivation.md: mathematical reconstruction and unit conversion.
- A320_selected_propulsion.m: selected constants for integration.
- tsfc_predictions.csv: model predictions, not empirical samples.
- Four PNG plots: two held-out parity plots, FL350 thrust comparison, selected lecture TSFC plot.

The flight trajectory was not used to generate propulsion calibration targets; it has no engine thrust/fuel flow measurements. Exact engine installation on the flight remains unverified. Do not describe this as experimental validation. Verify permitted AI use in the coursework brief, and reproduce the work independently.
