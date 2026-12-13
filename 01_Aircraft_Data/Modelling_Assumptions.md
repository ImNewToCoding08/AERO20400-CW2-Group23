# Engineering Modelling Assumptions

## 1. Aircraft Representation

The assigned aircraft are:

- Airbus A320-214 (B-1685), operated by Shenzhen Airlines.
- Airbus A330-343 (B-1063), operated by China Southern Airlines.

Both flights occurred on 5 November 2021.

The A320 is represented using OpenAP aircraft properties and the CFM56-5B4/3 engine model.

The A330 is represented using the D-AIKO performance parameters supplied in coursework worksheets C.2, C.3 and C.4. This assumes that the reference aircraft is sufficiently representative of B-1063.

## 2. Aerodynamic Model

A parabolic subsonic drag polar is adopted for both aircraft.

| Parameter | A320-214 | A330-343 |
|---|---:|---:|
| Wing reference area (m²) | 124 | 361.6 |
| Zero-lift drag coefficient | 0.018 | 0.026 |
| Induced drag factor | 0.039 | 0.0344 |

The A320 parameters are obtained from OpenAP, while the A330 parameters are adopted from the coursework reference model.

These coefficients are representative estimates rather than flight-specific aerodynamic measurements. Configuration changes and compressibility effects are not explicitly represented by the constant clean drag polar.

## 3. Propulsion Model

### 3.1 A320 Available Thrust

The CFM56-5B4/3 engine is represented using OpenAP.

The reference static thrust is 120100 N per engine.

Since cruise reference thrust is unavailable for this engine variant, the OpenAP fallback relationship is used:

Fc = 0.2 × TA0 + 890

This produces an estimated reference cruise thrust of 24910 N per engine.

The six thrust lapse coefficients are obtained through least-squares regression of synthetic OpenAP operating points.

The regression reproduces the source model with:

- Validation R²: 0.978342
- Mean absolute percentage error: 4.052%
- Maximum absolute percentage error: 19.24%

These statistics quantify agreement with OpenAP predictions, not independently measured engine performance.

### 3.2 A320 Fuel Consumption

The Jenkinson-derived A320-200 TSFC model presented in Lecture 3.2 is adopted.

- ct2 = 0.76725 h^-1
- n2 = 0.515

This approach is selected because complete airborne TSFC reference data for the CFM56-5B4/3 are unavailable in OpenAP.

The A320-200 coefficients are treated as representative of the A320-214. This introduces uncertainty into calculated fuel consumption, specific air range and passenger fuel efficiency.

### 3.3 A330 Propulsion

The available thrust and TSFC coefficients supplied for D-AIKO are adopted as representative parameters for B-1063.

The complete propulsion coefficients are recorded in Engine_Parameters.csv.

## 4. Aircraft Mass

The initial aircraft mass is assumed to be 80% of MTOW.

| Parameter | A320-214 | A330-343 |
|---|---:|---:|
| MTOW (kg) | 78000 | 242000 |
| Initial mass fraction | 0.8 | 0.8 |
| Initial mass (kg) | 62400 | 193600 |

The coursework worksheets recommend 80% MTOW as a representative mean mass.

Applying this fraction to the initial mass is an additional modelling assumption because actual departure masses are unavailable.

Aircraft mass is subsequently reduced according to calculated fuel consumption.

## 5. Passenger Occupancy

Passenger occupancy is estimated using November 2021 domestic passenger load factors.

| Parameter | A320-214 | A330-343 |
|---|---:|---:|
| Seating capacity | 158 | 286 |
| Passenger load factor | 60.50% | 64.02% |
| Unrounded passenger estimate | 95.59 | 183.0972 |
| Selected passenger count | 96 | 184 |

The passenger count is calculated using:

NPAX = ceil(LF × Nseats)

The Air China Group domestic load factor is used as a proxy for Shenzhen Airlines. The China Southern Group domestic load factor is used for the A330.

These statistics reflect pandemic-era passenger demand but do not establish actual flight occupancy.

Rounding upwards to the nearest integer introduces a small positive bias in passenger fuel efficiency.

## 6. Fuel Properties

Identical fuel properties and conversion factors are adopted for both aircraft:

- Fuel density: 840 kg/m³
- Litres per imperial gallon: 4.55
- Miles per kilometre: 0.621

These are common modelling assumptions adopted from the coursework.

Fuel flow and cumulative fuel consumption are calculated independently for each aircraft.

## 7. Flight Envelope

| Parameter | A320-214 | A330-343 |
|---|---:|---:|
| Maximum operating CAS (kt) | 350 | 330 |
| Maximum operating Mach | 0.82 | 0.86 |
| Design dive CAS (kt) | 381 | 365 |
| Design dive Mach | 0.89 | 0.93 |
| Maximum lift coefficient, take-off | 2.08 | 2.51 |
| Maximum lift coefficient, landing | 2.57 | 2.73 |

The A320 maximum lift coefficients assume CONF 1+F for take-off and FULL for landing. Actual flap configurations are unavailable.

Design dive limits are distinguished from normal operating limits.

The A320 thrust regression is calibrated within Mach 0.20–0.82, altitudes of 0–41000 ft and CAS not exceeding 350 kt.

Predictions beyond this domain constitute extrapolation and must be interpreted accordingly.

The design dive limits are included for consistency with
the C.4 worksheet and do not represent permissible normal
operating speeds. The operational envelope is restricted
by VMO and MMO.

## 8. Geometric and Fuel Capacity Data

| Parameter | A320-214 | A330-343 |
|---|---:|---:|
| Wingspan (m) | 35.8 | 60.3 |
| Published maximum fuel volume (L) | 27200 | 139090 |

The fuel volumes represent published aircraft-family maximum capacities, not confirmed tank configurations or initial fuel loads for the assigned flights.

## 9. Model Limitations

The principal sources of uncertainty are:

- Unknown actual aircraft masses.
- Unknown flight-specific passenger occupancy.
- Representative rather than aircraft-specific aerodynamic coefficients.
- Estimated A320 cruise reference thrust.
- Transfer of A320-200 TSFC coefficients to the A320-214.
- Transfer of D-AIKO performance parameters to B-1063.
- Thrust regression residuals and extrapolation.
- Unknown flap configurations.
- Simplification of engine operation during idle and descent.

These limitations must be considered when interpreting the comparative performance results.

## 10. Supporting Documentation

Detailed mathematical derivations, source references, computational programs and validation results are maintained separately within this repository.

All adopted parameters must remain consistent with the final MATLAB implementation.
