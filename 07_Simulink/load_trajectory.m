
%% AERO20400 - Group 23
% A320 and A330 trajectory data acquisition
% Both aircraft loaded simultaneously

clear;
clc;
close all;

%% 1. Locate trajectory files

folder = fileparts(mfilename('fullpath'));

file_A320 = fullfile(folder, ...
    '2021_11_05_0138_780E12_CSZ9403_A320_B-1685.csv');

file_A330 = fullfile(folder, ...
    '2021_11_05_0835_781363_CSN6295_A333_B-1063.csv');

%% 2. Import both trajectory files

A320_data = readtable(file_A320);
A330_data = readtable(file_A330);

%% 3. A320 recorded flight properties

A320.registration = 'B-1685';
A320.flight = 'CSZ9403';

A320.time = A320_data.TimeElapseds;
A320.latitude = A320_data.Latdeg;
A320.longitude = A320_data.Londeg;
A320.altitude = A320_data.Geoaltitudem;
A320.impact_pressure = A320_data.ImpactPressurePa;
A320.temperature = A320_data.MeasStaticTempK;

A320.duration = A320.time(end);

%% 4. A330 recorded flight properties

A330.registration = 'B-1063';
A330.flight = 'CSN6295';

A330.time = A330_data.TimeElapseds;
A330.latitude = A330_data.Latdeg;
A330.longitude = A330_data.Londeg;
A330.altitude = A330_data.Geoaltitudem;
A330.impact_pressure = A330_data.ImpactPressurePa;
A330.temperature = A330_data.MeasStaticTempK;

A330.duration = A330.time(end);

%% 5. Validate both datasets

assert(all(diff(A320.time) > 0), ...
    'A320 timestamps are not increasing');

assert(all(diff(A330.time) > 0), ...
    'A330 timestamps are not increasing');

assert(all(isfinite(A320_data{:,:}),'all'), ...
    'Invalid A320 data');

assert(all(isfinite(A330_data{:,:}),'all'), ...
    'Invalid A330 data');

%% 6. A320 Simulink input signals

A320_lat = timeseries(A320.latitude,A320.time);
A320_lon = timeseries(A320.longitude,A320.time);
A320_alt = timeseries(A320.altitude,A320.time);
A320_qc  = timeseries(A320.impact_pressure,A320.time);
A320_T   = timeseries(A320.temperature,A320.time);
A320_t   = timeseries(A320.time,A320.time);

%% 7. A330 Simulink input signals

A330_lat = timeseries(A330.latitude,A330.time);
A330_lon = timeseries(A330.longitude,A330.time);
A330_alt = timeseries(A330.altitude,A330.time);
A330_qc  = timeseries(A330.impact_pressure,A330.time);
A330_T   = timeseries(A330.temperature,A330.time);
A330_t   = timeseries(A330.time,A330.time);

%% 8. Shared simulation duration

simulation_duration = max(A320.duration,A330.duration);

%% 9. Display both aircraft

fprintf('\n====================================\n');
fprintf('GROUP 23 - TRAJECTORY DATA LOADED\n');
fprintf('====================================\n');

fprintf('\nA320 - B-1685\n');
fprintf('Flight: CSZ9403\n');
fprintf('Data points: %d\n',height(A320_data));
fprintf('Duration: %.3f seconds\n',A320.duration);

fprintf('\nA330 - B-1063\n');
fprintf('Flight: CSN6295\n');
fprintf('Data points: %d\n',height(A330_data));
fprintf('Duration: %.3f seconds\n',A330.duration);

fprintf('\nSimulation duration: %.3f seconds\n', ...
    simulation_duration);

fprintf('\nBoth aircraft loaded successfully.\n');

%% 10. Save workspace data

save(fullfile(folder,'Group23_Trajectories.mat'), ...
    'A320','A330','A320_data','A330_data', ...
    'A320_lat','A320_lon','A320_alt', ...
    'A320_qc','A320_T','A320_t', ...
    'A330_lat','A330_lon','A330_alt', ...
    'A330_qc','A330_T','A330_t', ...
    'simulation_duration');
