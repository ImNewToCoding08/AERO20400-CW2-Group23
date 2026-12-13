# TSFC derivation: selected A320-200 lecture model

Source: W03_L3.2 - Engines - Engine Performance NOTES.pdf, PDF p.23, “TSFC Estimation of A320-200”; also W04_L3.2 - Engines - Engine Performance LECTURE.pdf, PDF p.20. The lecture attributes the fit to Jenkinson et al. The lecture explicitly gives ct2 = 0.76725 h^-1 and n2 = 0.515. The intermediate fit is not supplied. The following uses approximate graph readings; it is a reconstruction, not the original fitting record.

| Point | Altitude (ft) | Mach | Approx. ct (1/h) | ISA theta |
|---|---:|---:|---:|---:|
| Take-off | 0 | 0.2 | 0.335 | 1 |
| Cruise | 35000 | 0.8 | 0.596 | 0.759354502863 |

ISA at 35000 ft: H=10668 m; T=288.15-0.0065*10668=218.808 K; theta=T/288.15.

Weight-based TSFC: ct = ct2 sqrt(theta) M^n2.

Divide cruise by take-off to eliminate ct2:

n2 = ln[(ct_b/ct_a)*sqrt(theta_a/theta_b)] / ln(M_b/M_a)
   = 0.5148642509, rounded to 0.515.

ct2 = ct_b / (sqrt(theta_b) M_b^n2).
Using the unrounded reconstructed exponent gives 0.7672192212 h^-1; using the rounded 0.515 gives 0.7672424618 h^-1. Both are close to the published 0.76725. The graph readings have limited precision, so adopt the explicitly published pair rather than refitting it.

Selected equation: ct = 0.76725 sqrt(theta) M^0.515 [1/h].
At FL350/M0.8: ct = 0.5960058558 h^-1. At sea level/M0.2: ct = 0.3349402536 h^-1.

SI conversion (lecture c_tp): c_tp = ct/(3600*g) [kg/(N*s)]. With g=9.8065 m/s^2, cruise c_tp=1.688239251e-5 kg/(N*s). For illustrative total required thrust TR=40000 N, fuel flow=c_tp*TR=0.6752957004 kg/s. Do not multiply by engine count if TR already denotes total thrust.

Limitations: family-level approximation, engine suffix not identified in lecture, no independent /3 TSFC measurement; graph readings are not independent validation. Existing thrust coefficients unchanged; Model 1 remains selected. Course AI Minimal: independently reproduce and verify permitted use before submission.
