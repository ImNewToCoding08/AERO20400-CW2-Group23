clear
clc
close all

% $$$$$$$$$ CHANGE THIS TO THE NEW TRAJECTORY FILE NAMES ALSO CHANGE IT IN
% THE FLIGHT_PERFORMANCE TAB MUST MAKE CHANGES AT BOTH PLACES
load('DAIKOtrajectory.mat')

% $$$$$$$$$ KEEP THIS LINE, BUT UPDATE VALUES IN Aircraft_Properties.m
Aircraft_Properties

% $$$$$$$$$ New trajectory variable
% [whos('-file','DAIKOtrajectory.mat')] Put this into command window to
% get file name 
trajectory = DAIKOtrajectory;

%====================================================================================
fprintf('AIRCRAFT: %s\n', ac.Name);
fprintf('TRAJECTORY FILE: %s\n', 'DAIKOtrajectory.mat');
fprintf('TRAJECTORY: %d DATA POINTS\n', height(trajectory));
fprintf('====================================\n\n');
%====================================================================================

ac.name = "Generic A330";
ac.S = 361.6;
ac.CD0 = 0.026;
ac.K = 0.0344;
ac.MTOW = 242000;
ac.n2 = 0.432;
ac.ct2 = 0.611;
ac.NPAX = 290;
ac.rho_fuel = 840;

%VARIABLE CONVERSION
ac.Name = char(ac.name);
ac.C_D0 = ac.CD0;
ac.W_mtow = ac.MTOW;
ac.n_2 = ac.n2;
ac.c_t2 = ac.ct2;
ac.Passengers = ac.NPAX;
ac.Fuel_Density = ac.rho_fuel;

% Constants used by your code
ac.Mach_Crit = 0.85;
ac.Liters_Per_Gallon = 4.55;
ac.Miles_Per_km = 0.621;



compute_FlightPerformance(ac,trajectory);
ThrustSpeedLimits

