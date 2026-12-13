
% AERO20400 - CW.2 - Group 23
% Aircraft 1: Airbus A320-214 (B-1685)

ac = struct();

% Aircraft properties
ac.Name = 'Airbus A320-214 (B-1685)';

ac.S = 124;             % Wing reference area (m^2)
ac.C_D0 = 0.018;        % Zero-lift drag coefficient
ac.K = 0.039;           % Lift-dependent drag factor
ac.W_mtow = 78000;      % Maximum take-off mass (kg)

% Mass assumptions
ac.initial_mass = 0.8*ac.W_mtow;
ac.mean_mass = 0.8*ac.W_mtow;

% Engine TSFC coefficients
ac.n_2 = 0.515;
ac.c_t2 = 0.76725;      % TSFC reference constant (1/hr)

% Passenger estimation
ac.Nseats = 158;
ac.LF = 0.605;
ac.Passengers = ceil(ac.Nseats*ac.LF);

% Fuel properties and unit conversions
ac.Fuel_Density = 840;  % kg/m^3
ac.Liters_Per_Gallon = 4.55;
ac.Miles_Per_km = 0.621;

% Cruise and operating limits
ac.Mcruise = 0.78;
ac.MMO = 0.82;
ac.VMO = 350*1852/3600;

% Critical Mach number - not established
ac.Mach_Crit = NaN;

% C4 - Flight envelope parameters
ac.CLMaxTO = 2.08;
ac.CLMaxLD = 2.57;

% Design dive limits
ac.VNECAS = 381*1852/3600;
ac.Mmax = 0.89;

% Derived thrust lapse coefficients
ac.A1 = 1.33332809;
ac.A2 = -0.39532424;
ac.B1 = -1.77964623;
ac.B2 = 0.45265079;
ac.C1 = 0.84470844;
ac.C2 = 0.01637981;

% Engine thrust parameters
ac.TstaticEngine_N = 120100;
ac.nEngines = 2;
