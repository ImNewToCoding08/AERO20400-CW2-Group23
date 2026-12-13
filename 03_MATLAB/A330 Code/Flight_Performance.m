
% AERO20400 - CW.2 - Group 23
% Aircraft 2: Airbus A330-343 (B-1063)

% Load assigned trajectory CSV
Traj = readtable('2021_11_05_0835_781363_CSN6295_A333_B-1063.csv');

% Extract flight trajectory data
flight_time = Traj.TimeElapseds;
Altitude = Traj.Geoaltitudem;
Impact_pressure = Traj.ImpactPressurePa;
Static_Temperature = Traj.MeasStaticTempK;

% Geographic coordinates
Latitude = Traj.Latdeg;
Longitude = Traj.Londeg;
