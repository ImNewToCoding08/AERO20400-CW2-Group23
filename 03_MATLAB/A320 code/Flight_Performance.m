% AERO20400 - CW.2 - Group 23
% C1: Task 2 - Import flight trajectory
% Aircraft 1: Airbus A320-214 (B-1685)

Traj = readtable('2021_11_05_0138_780E12_CSZ9403_A320_B-1685.csv');

flight_time = Traj.TimeElapseds;
Altitude = Traj.Geoaltitudem;
Impact_pressure = Traj.ImpactPressurePa;
Static_Temperature = Traj.MeasStaticTempK;

Latitude = Traj.Latdeg;
Longitude = Traj.Londeg;
