
% AERO20400 - CW.2 - Group 23
% Aircraft 2: Airbus A330-343 (B-1063)

ac = struct();

% Aircraft properties
ac.Name = 'Airbus A330-343 (B-1063)';

ac.S = 361.6;
ac.C_D0 = 0.0260;
ac.K = 0.0344;
ac.W_mtow = 242000;

% Mass assumptions
ac.initial_mass = 0.8*ac.W_mtow;
ac.mean_mass = 0.8*ac.W_mtow;

% Engine TSFC coefficients
ac.n_2 = 0.432;
ac.c_t2 = 0.611;

% Passenger estimation
ac.Nseats = 286;
ac.LF = 0.6402;
ac.Passengers = ceil(ac.Nseats*ac.LF);

% Fuel properties and unit conversions
ac.Fuel_Density = 840;
ac.Liters_Per_Gallon = 4.55;
ac.Miles_Per_km = 0.621;

% Maximum operating limits
ac.MMO = 0.86;
ac.VMO = 330*1852/3600;

% Unverified Mach parameters
ac.Mcruise = NaN;
ac.Mach_Crit = NaN;

% C4 - Flight envelope parameters
ac.CLMaxTO = 2.51;
ac.CLMaxLD = 2.73;

% Design dive limits
ac.VNECAS = 365*1852/3600;
ac.Mmax = 0.93;

% Thrust lapse coefficients - C4 worksheet
ac.A1 = 0.886;
ac.A2 = -0.071;
ac.B1 = -0.947;
ac.B2 = 0.134;
ac.C1 = 0.989;
ac.C2 = -0.062;

% Engine thrust parameters
ac.TstaticEngine_N = 320271.96;
ac.nEngines = 2;
