# AERO20400 – Aircraft Performance Comparison

**Group 23 | CW.2 | 2026–2027**  
University of Manchester

## About the Project

For this coursework, we compared the flight performance of an Airbus A320-214 and an Airbus A330-343 using the flight trajectory data assigned to our group.

We used the methods covered throughout the AERO20400 lectures and C.1–C.4 worksheets to calculate and compare the performance of both aircraft. We also carried out additional work on the A320 propulsion model and developed Simulink models to demonstrate how the recorded flight parameters relate to aircraft instrumentation.

This repository contains our supporting calculations, MATLAB codes, results, derivations and references.

## Aircraft Used

| Parameter | A320 | A330 |
|---|---|---|
| Variant | A320-214 | A330-343 |
| Registration | B-1685 | B-1063 |
| Airline | Shenzhen Airlines | China Southern Airlines |
| Flight | CSZ9403 | CSN6295 |
| Date | 05/11/2021 | 05/11/2021 |
| Adopted engine | CFM56-5B4/3 | Trent 772B-60 |

## Repository Contents

| Folder | Contents |
|---|---|
| [01_Aircraft_Data](01_Aircraft_Data/) | Aircraft specifications, engine parameters and passenger estimates |
| [02_Mathematical_Derivations](02_Mathematical_Derivations/) | Derivations of the equations used in our calculations |
| [03_MATLAB](03_MATLAB/) | MATLAB codes for both aircraft and supporting algorithm flowcharts |
| [04_Calibration](04_Calibration/) | A320 propulsion calibration and validation |
| [05_Results](05_Results/) | Individual and comparative graphs and numerical results |
| [06_References](06_References/) | References, parameter sources and assumptions |
| [07_Simulink](07_Simulink/) | Simulink models and supporting files |

## MATLAB Calculations

We adapted the MATLAB codes developed throughout the coursework worksheets to work with our assigned A320 and A330 flight data.

The calculations are divided into the following stages:

- **C.1 – Atmosphere and Airspeed:** ISA properties, Mach number and true airspeed.
- **C.2 – Lift and Thrust Requirements:** Flight path angle, lift, drag, thrust, fuel flow and changing aircraft weight.
- **C.3 – Flight Performance:** Specific air range, passenger MPG and trim lift coefficient.
- **C.4 – Flight Envelope:** Stall limits, thrust limits, structural limits and potential cruise SAR at different masses and altitudes.

We kept the calculation methods consistent between both aircraft and changed the aircraft-specific parameters and trajectory inputs accordingly.

### Running the Code

1. Download or clone the repository.
2. Open MATLAB.
3. Navigate to either the A320 or A330 folder within `03_MATLAB`.
4. Make sure the corresponding trajectory CSV is in the same folder.
5. Run `RunAPD_REAL.m`.

This runs the main calculations and generates the individual aircraft performance graphs.

The aircraft-specific values can be found in `Aircraft_Properties.m`.

MATLAB R2025b is recommended. Some of the additional worksheet scripts have been retained for reference but are not required when running the main script.

## A320 Propulsion Calibration

As the coursework provided thrust lapse coefficients for the A330 reference aircraft, we needed to obtain a corresponding set of coefficients for the A320.

We used OpenAP reference-model data and fitted the coefficients to the thrust lapse equation covered in the coursework. We also compared the fitted model against held-out reference data to assess its accuracy.

The calibration codes, input data, selected coefficients, validation graphs and TSFC derivation can all be found in `04_Calibration`.

The A330 coefficients were adopted from the coursework materials. The A320 validation is against OpenAP predictions rather than experimental engine measurements.

## Results

The results folder is divided into three sections:

- `A320_Results`
- `A330_Results`
- `Comparative_Results`

We included both PNG and MATLAB FIG versions of the graphs so that the figures can be viewed directly or opened and edited in MATLAB.

The CSV files contain the calculated trajectory results and numerical summaries. The MAT files contain the saved MATLAB workspaces.

The comparative results include passenger MPG, trim lift coefficient, flight trajectories, altitude, Mach number, true airspeed, fuel flow, lift-to-drag ratio and cumulative fuel consumption.

We have also included both full-range and zoomed fuel efficiency graphs. This is because the simplified fuel flow model produces unusually large SAR and MPG values when the calculated fuel flow approaches zero during descent.

## Simulink

Alongside the MATLAB calculations, we developed two Simulink models to demonstrate how the parameters available in our trajectory files relate to aircraft instrumentation and signal processing.

The models include representations of GNSS, pitot-static measurements, temperature measurements, air data computers and navigation computers.

The two models are:

- `Group_23_Instrumentation_Architecture.slx`
- `Group_23_Aircraft_Comparison.slx`

### Running the Models

Open the `07_Simulink` folder in MATLAB and run `load_trajectory.m` first. This loads both aircraft trajectories and prepares the required input signals.

Either Simulink model can then be opened and run. The Scope blocks can be used to inspect the individual signals and compare both aircraft.

The models use recorded trajectory data as inputs rather than independently simulating physical sensors. This was done as an additional demonstration of the instrumentation architecture and is separate from our main performance calculations.

## Assumptions and Limitations

Since not all flight-specific information was available, several assumptions were required throughout the calculations.

- Both aircraft were assumed to start at 80% of their respective MTOW.
- The flight envelopes were calculated at 80% MTOW.
- Passenger numbers were estimated using seating capacities and historical passenger load factors.
- ISA conditions and a simplified subsonic drag polar were used.
- Wind effects were neglected in the main performance calculations.
- Fuel density was assumed to be 840 kg/m³.
- Fuel flow was set to zero when the required thrust was negative or zero, following the worksheet methodology.
- Cruise SAR was investigated at 70%, 80% and 90% MTOW.
- The constant-TSFC best-SAR lift coefficient was used as a theoretical reference.

For the flight envelopes, we adopted the following maximum operating altitude references:

| Aircraft | Maximum Altitude | Reference |
|---|---|---|
| A320-214 | 39,100 ft | EASA.A.064 |
| A330-343 | 41,450 ft | EASA.A.004 |

These are type-level reference values, rather than confirmed limits from the individual aircraft flight manuals.

The calculated flight envelopes are simplified theoretical representations. Thrust predictions outside the calibration range should be treated as extrapolations. Geometric altitude in hundreds of feet is also used as an approximation to flight level.

The calculated fuel consumption and passenger efficiency values are estimates and should not be treated as actual recorded airline data.

Further details on the assumptions, parameter selection and references can be found in `06_References`.

## References

The main sources used throughout this project include the AERO20400 lecture materials and coursework worksheets, EASA Type Certificate Data Sheets, OpenAP, Airbus technical publications, historical airline operating statistics and published aircraft performance literature.

The supporting references and links are provided in the references folder.

---

**AERO20400 – Group 23**  
**University of Manchester | 2026–2027**
