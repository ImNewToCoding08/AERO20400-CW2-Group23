%C3 : Task 4

function compute_FlightPerformance(ac,trajectory)

% C1 - LOAD FLIGHT DATA FROM INPUT TABLE

flight_time = trajectory.TimeElapseds;
Altitude = trajectory.Geoaltitudem;
Impact_pressure = trajectory.ImpactPressurePa;
Static_Temperature = trajectory.MeasStaticTempK;

n = length(Altitude);

% Atmospheric constants
g = 9.8065;
R = 287.05287;
gamma = 1.4;


% C1 - PREALLOCATE ARRAYS

T = zeros(n,1);
p = zeros(n,1);
rho = zeros(n,1);
a = zeros(n,1);

Total_Pressure = zeros(n,1);
Mach = zeros(n,1);

SpeedOfSound_ISA = zeros(n,1);
SpeedOfSound_Measure = zeros(n,1);

TAS_ISA = zeros(n,1);
TAS_Measure = zeros(n,1);


% C1 - ATMOSPHERIC PROPERTIES AND AIRSPEED

for i = 1:n

    % Calculate ISA atmospheric properties at each altitude.
    [T(i),p(i),rho(i),a(i)] = get_AtmosProperties(Altitude(i));

    % Calculate total pressure.
    Total_Pressure(i) = p(i) + Impact_pressure(i);

    % Calculate Mach number from pressure ratio.
    Mach(i) = sqrt((2/(gamma-1))*((Total_Pressure(i)/p(i))^...
        ((gamma-1)/gamma)-1));

    % Calculate speed of sound using ISA temperature.
    SpeedOfSound_ISA(i) = sqrt(gamma*R*T(i));

    % Calculate speed of sound using measured temperature.
    SpeedOfSound_Measure(i) = sqrt(gamma*R*Static_Temperature(i));

    % Calculate both true airspeeds.
    TAS_ISA(i) = Mach(i)*SpeedOfSound_ISA(i);
    TAS_Measure(i) = Mach(i)*SpeedOfSound_Measure(i);

end

% C1 - RELATIVE ATMOSPHERIC PROPERTIES

[T_0,p_0,rho_0,a_0] = get_AtmosProperties(0);

Relative_ISA_Tempreture = T/T_0;
Relative_ISA_Pressure = p/p_0;
Relative_ISA_Density = rho/rho_0;
Relative_ISA_SpeedOfSound = a/a_0;

Relative_Measured_Tempreture = Static_Temperature/T_0;

Time_min = flight_time/60;

%====================================================================================

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAX AND MIN MACH NUMBER
fprintf('Maximum Mach Number: %.4f\n', max(Mach));   
fprintf('Minimum Mach Number: %.4f\n', min(Mach)); 

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM ALTITUDE
[max_Altitude, index_Altitude] = max(Altitude);     
[min_Altitude, index_min_Altitude] = min(Altitude);
fprintf('\n============================================================\n');
fprintf('Minimum Altitude: %.2f m\n', min_Altitude);
fprintf('Time of Minimum Altitude: %.2f min\n', Time_min(index_min_Altitude));
fprintf('Maximum Altitude: %.2f m\n', max_Altitude); 
fprintf('Time of Maximum Altitude: %.2f min\n', Time_min(index_Altitude));  

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM TRUE AIRSPEED
[max_TAS, index_TAS] = max(TAS_ISA);    
[min_TAS, index_min_TAS] = min(TAS_ISA);
fprintf('\n============================================================\n');
fprintf('Minimum ISA TAS: %.2f m/s\n', min_TAS);
fprintf('Time of Minimum ISA TAS: %.2f min\n', Time_min(index_min_TAS));
fprintf('Maximum ISA TAS: %.2f m/s\n', max_TAS);      
fprintf('Time of Maximum ISA TAS: %.2f min\n', Time_min(index_TAS));    

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM MEASURED TAS
[max_TAS_Measure, index_TAS_Measure] = max(TAS_Measure);  
[min_TAS_Measure, index_min_TAS_Measure] = min(TAS_Measure);
fprintf('\n============================================================\n');
fprintf('Minimum Measured TAS: %.2f m/s\n', min_TAS_Measure);
fprintf('Time of Minimum Measured TAS: %.2f min\n', Time_min(index_min_TAS_Measure));
fprintf('Maximum Measured TAS: %.2f m/s\n', max_TAS_Measure);     
fprintf('Time of Maximum Measured TAS: %.2f min\n', Time_min(index_TAS_Measure));   

%====================================================================================


% C2 - PREALLOCATE ARRAYS

% Task 2 - Flight path angle
gamma_fp = zeros(n-1,1);

% Task 3 - Lift and drag coefficients
C_L_trim_var = zeros(n-1,1);
C_D_trim_var = zeros(n-1,1);
LD_trim_var = zeros(n-1,1);

% Task 4 - Drag, thrust and fuel flow
Drag_var = zeros(n-1,1);
Thrust_N_var = zeros(n-1,1);
mdot_f_var = zeros(n-1,1);

% Task 5 - Fuel burn and changing aircraft weight
fuel_Interval = zeros(n-1,1);
Mass_var = zeros(n,1);
Weight_var = zeros(n,1);

% Initial aircraft mass: MTOW.
Mass_var(1) = ac.initial_mass;

% Convert initial mass into weight in newtons.
Weight_var(1) = Mass_var(1)*g;


% C3 - PREALLOCATE SAR ARRAY

SAR = zeros(n-1,1);


% C2 AND C3 - MAIN CALCULATION LOOP

for i = 1:n-1

    % Change in altitude between measurements.
    delta_Height = Altitude(i+1) - Altitude(i);

    % Time interval between measurements.
    delta_Time = flight_time(i+1) - flight_time(i);

    % Distance traveled along the flight path.
    Flight_Path = TAS_ISA(i)*delta_Time;

    % Flight path angle in degrees.
    gamma_fp(i) = asind(delta_Height/Flight_Path);

   
% C2 TASK 3 - LIFT AND DRAG COEFFICIENTS

    % Call your existing get_CLCD_Trim function.
    [C_L_trim_var(i),C_D_trim_var(i),LD_trim_var(i)] = get_CLCD_Trim...
        (Weight_var(i),Altitude(i),gamma_fp(i),Mach(i),ac);
    
% C2 TASK 4 - DRAG AND REQUIRED THRUST
    
    % Calculate aerodynamic drag in newtons.
    Drag_var(i) = 0.5*rho(i)*(Mach(i)*a(i))^2*C_D_trim_var(i)*ac.S;

    % Calculate required thrust in newtons.
    Thrust_N_var(i) = Drag_var(i) + Weight_var(i)*sind(gamma_fp(i));

    % Calculate fuel mass flow rate in kg/s.
    mdot_f_var(i) = get_Fuel_Flow_Rate(Altitude(i),Mach(i),...
        Thrust_N_var(i),ac);

% C2 TASK 5 - FUEL BURN AND WEIGHT


    % Calculate fuel mass consumed in this interval.
    fuel_Interval(i) = mdot_f_var(i)*delta_Time;

    % Update aircraft mass after fuel consumption.
    Mass_var(i+1) = Mass_var(i)-fuel_Interval(i);

    % Convert remaining mass into weight.
    Weight_var(i+1) = Mass_var(i+1)*g;


% C3 TASK 1 - SPECIFIC AIR RANGE

    % Calculate SAR using changing-weight fuel flow.
    % getSAR returns NaN for invalid SAR values.
    SAR(i) = getSAR(TAS_ISA(i),mdot_f_var(i));

end


%====================================================================================
[T_0,~,~,~] = get_AtmosProperties(0);
TSFC_var = ac.c_t2.*Mach(1:end-1).^(ac.n_2).*sqrt(T(1:end-1)./T_0);
[max_TSFC, index_max_TSFC] = max(TSFC_var);
[min_TSFC, index_min_TSFC] = min(TSFC_var);
fprintf('\n============================================================\n');
fprintf('Maximum TSFC: %.4f hr^-1\n', max_TSFC);
fprintf('Time of Maximum TSFC: %.2f min\n', Time_min(index_max_TSFC));

fprintf('Minimum TSFC: %.4f hr^-1\n', min_TSFC);
fprintf('Time of Minimum TSFC: %.2f min\n', Time_min(index_min_TSFC));

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM LIFT TO DRAG RATIO
Lift_var = Weight_var(1:end-1).*cosd(gamma_fp);

[max_Lift, index_max_Lift] = max(Lift_var);
[min_Lift, index_min_Lift] = min(Lift_var);
fprintf('\n============================================================\n');
fprintf('Maximum Lift: %.2f kN\n', max_Lift/1000);
fprintf('Time of Maximum Lift: %.2f min\n', Time_min(index_max_Lift));
fprintf('Minimum Lift: %.2f kN\n', min_Lift/1000);
fprintf('Time of Minimum Lift: %.2f min\n', Time_min(index_min_Lift));

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM LIFT TO DRAG RATIO
[max_LD, index_LD] = max(LD_trim_var);        
[min_LD, index_min_LD] = min(LD_trim_var);
fprintf('\n============================================================\n');
fprintf('Minimum L/D Ratio: %.4f\n', min_LD);
fprintf('Time of Minimum L/D: %.2f min\n', Time_min(index_min_LD));
fprintf('Maximum L/D Ratio: %.4f\n', max_LD);   
fprintf('Time of Maximum L/D: %.2f min\n', Time_min(index_LD)); 

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM REQUIRED THRUST
[max_Thrust, index_Thrust] = max(Thrust_N_var);
[min_Thrust, index_min_Thrust] = min(Thrust_N_var);
fprintf('\n============================================================\n');
fprintf('Drag at Maximum Thrust: %.2f kN\n', Drag_var(index_Thrust)/1000);    
fprintf('\n============================================================\n');
fprintf('Weight at Maximum Thrust: %.2f kN\n', Weight_var(index_Thrust)/1000);    
fprintf('\n============================================================\n');
fprintf('Flight Path Angle at Maximum Thrust: %.4f degrees\n', gamma_fp(index_Thrust));    

fprintf('\n============================================================\n');
fprintf('Minimum Required Thrust: %.2f kN\n', min_Thrust/1000);
fprintf('Time of Minimum Thrust: %.2f min\n', Time_min(index_min_Thrust));
fprintf('Maximum Required Thrust: %.2f kN\n', max_Thrust/1000);        
fprintf('Time of Maximum Thrust: %.2f min\n', Time_min(index_Thrust)); 

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM AND MINIMUM FLIGHT PATH ANGLE
[max_gamma, index_max_gamma] = max(gamma_fp);
[min_gamma, index_min_gamma] = min(gamma_fp);

fprintf('\n============================================================\n');
fprintf('Maximum Flight Path Angle: %.4f degrees\n', max_gamma);
fprintf('Time of Maximum Angle: %.2f min\n', Time_min(index_max_gamma));
fprintf('Minimum Flight Path Angle: %.4f degrees\n', min_gamma);
fprintf('Time of Minimum Angle: %.2f min\n', Time_min(index_min_gamma));

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM FUEL FLOW RATE
[max_FuelFlow, index_FuelFlow] = max(mdot_f_var);
[min_FuelFlow, index_min_FuelFlow] = min(mdot_f_var);
fprintf('\n============================================================\n');
fprintf('Minimum Fuel Flow: %.4f kg/s\n', min_FuelFlow);
fprintf('Time of Minimum Fuel Flow: %.2f min\n', Time_min(index_min_FuelFlow));
fprintf('Maximum Fuel Flow: %.4f kg/s\n', max_FuelFlow);              
fprintf('Time of Maximum Fuel Flow: %.2f min\n', Time_min(index_FuelFlow));

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM SPECIFIC AIR RANGE
[max_SAR, index_SAR] = max(SAR, [], 'omitnan');
[min_SAR, index_min_SAR] = min(SAR, [], 'omitnan');
fprintf('\n============================================================\n');
fprintf('Minimum SAR: %.4f m/kg\n', min_SAR);
fprintf('Time of Minimum SAR: %.2f min\n', Time_min(index_min_SAR));
fprintf('Maximum SAR: %.4f m/kg\n', max_SAR);   
fprintf('Time of Maximum SAR: %.2f min\n', Time_min(index_SAR));  

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM DRAG
[max_Drag, index_max_Drag] = max(Drag_var);
[min_Drag, index_min_Drag] = min(Drag_var);
fprintf('\n============================================================\n');
fprintf('Maximum Drag: %.2f kN\n', max_Drag/1000);
fprintf('Time of Maximum Drag: %.2f min\n', Time_min(index_max_Drag));

fprintf('Minimum Drag: %.2f kN\n', min_Drag/1000);
fprintf('Time of Minimum Drag: %.2f min\n', Time_min(index_min_Drag));
%====================================================================================

% C2 TASK 5 - TOTAL FUEL CONSUMPTION

total_Fuel = sum(fuel_Interval);
fprintf('\n============================================================\n');
fprintf('Total Fuel Burned: %.2f kg\n',total_Fuel);
fprintf('\n============================================================\n');
fprintf('Initial Aircraft Mass: %.2f kg\n',Mass_var(1));
fprintf('\n============================================================\n');
fprintf('Final Aircraft Mass: %.2f kg\n',Mass_var(end));

%====================================================================================
[max_Weight, index_max_Weight] = max(Weight_var);
[min_Weight, index_min_Weight] = min(Weight_var);
fprintf('\n============================================================\n');
fprintf('Maximum Aircraft Weight: %.2f kN\n', max_Weight/1000);
fprintf('Time of Maximum Weight: %.2f min\n', Time_min(index_max_Weight));
fprintf('Minimum Aircraft Weight: %.2f kN\n', min_Weight/1000);
fprintf('Time of Minimum Weight: %.2f min\n', Time_min(index_min_Weight));
%====================================================================================


% C3 TASK 2 - PASSENGER MPG

% Fuel mass contained in one imperial gallon.
kg_per_gallon = (ac.Fuel_Density/1000)*ac.Liters_Per_Gallon;

% Calculate aircraft miles per gallon.
Aircraft_MPG = SAR*(ac.Miles_Per_km/1000)*kg_per_gallon;

% Calculate passenger miles per gallon.
Passenger_MPG = Aircraft_MPG*ac.Passengers;


%====================================================================================
% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO C_L_BEST_SAR
CL_best_SAR = sqrt(ac.C_D0/(3*ac.K));
fprintf('Best SAR Lift Coefficient: %.4f\n', CL_best_SAR);
% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO MAXIMUM PASSENGER MPG
[max_MPG, index_MPG] = max(Passenger_MPG, [], 'omitnan'); 
[min_MPG, index_min_MPG] = min(Passenger_MPG, [], 'omitnan');
fprintf('\n============================================================\n');
fprintf('Minimum Passenger MPG: %.4f\n', min_MPG);
fprintf('Time of Minimum Passenger MPG: %.2f min\n', Time_min(index_min_MPG));
fprintf('Maximum Passenger MPG: %.4f\n', max_MPG);
fprintf('Time of Maximum Passenger MPG: %.2f min\n', Time_min(index_MPG)); 
%====================================================================================


% C3 TASK 3 - BEST SAR LIFT COEFFICIENT

% Theoretical best-SAR coefficient for constant TSFC.
CL_best_SAR = sqrt(ac.C_D0/(3*ac.K));

%====================================================================================

% $$$$$$$$$ POSSIBLE QUESTION QUICK ANSWER TO THEORETICAL BEST SAR LIFT COEFFICIENT
fprintf('\n============================================================\n');
fprintf('Best SAR Lift Coefficient: %.4f\n', CL_best_SAR);% $$$$$$$$$ REMOVE CODE AT END

%$$$$$$$$$ POSSIBLE QUESTION QUICK ANSWERS AT A SPECIFIC FLIGHT TIME
query_time_min = 60;         

Mach_at_time = interp1(Time_min, Mach, query_time_min);       
Altitude_at_time = interp1(Time_min, Altitude, query_time_min);    
TAS_at_time = interp1(Time_min, TAS_ISA, query_time_min);     
LD_at_time = interp1(Time_min(1:end-1), LD_trim_var, query_time_min);     
Thrust_at_time = interp1(Time_min(1:end-1), Thrust_N_var, query_time_min); 
FuelFlow_at_time = interp1(Time_min(1:end-1), mdot_f_var, query_time_min);   
SAR_at_time = interp1(Time_min(1:end-1), SAR, query_time_min);
TAS_Measured_at_time = interp1(Time_min, TAS_Measure, query_time_min);
Gamma_at_time = interp1(Time_min(1:end-1), gamma_fp, query_time_min);
CL_at_time = interp1(Time_min(1:end-1), C_L_trim_var, query_time_min);
CD_at_time = interp1(Time_min(1:end-1), C_D_trim_var, query_time_min);
Weight_at_time = interp1(Time_min, Weight_var, query_time_min);
MPG_at_time = interp1(Time_min(1:end-1), Passenger_MPG, query_time_min);
Lift_at_time = interp1(Time_min(1:end-1), Lift_var, query_time_min);
Drag_at_time = interp1(Time_min(1:end-1), Drag_var, query_time_min);
T_at_time = interp1(Time_min, T, query_time_min);
TSFC_at_time = ac.c_t2*Mach_at_time^(ac.n_2)*sqrt(T_at_time/T_0);


fprintf('\n================ RESULTS AT %.2f MINUTES ===============\n', query_time_min);
fprintf('AT-SET-TIME--Drag: %.2f kN\n', Drag_at_time/1000);
fprintf('AT-SET-TIME--Lift: %.2f kN\n', Lift_at_time/1000);
fprintf('AT-SET-TIME--L/D: %.4f\n', LD_at_time);      
fprintf('AT-SET-TIME--Thrust: %.2f kN\n', Thrust_at_time/1000);  
fprintf('AT-SET-TIME--Fuel Flow: %.4f kg/s\n', FuelFlow_at_time);    
fprintf('AT-SET-TIME--SAR: %.4f m/kg\n', SAR_at_time);       
fprintf('AT-SET-TIME-Mach: %.4f\n', Mach_at_time);        
fprintf('AT-SET-TIME-Altitude: %.2f m\n', Altitude_at_time);       
fprintf('AT-SET-TIME-ISA TAS: %.2f m/s\n', TAS_at_time);
fprintf('AT-SET-TIME-Measured TAS: %.2f m/s\n', TAS_Measured_at_time);
fprintf('AT-SET-TIME-Flight Path Angle: %.4f degrees\n', Gamma_at_time);
fprintf('AT-SET-TIME-Lift Coefficient: %.4f\n', CL_at_time);
fprintf('AT-SET-TIME-Drag Coefficient: %.4f\n', CD_at_time);
fprintf('AT-SET-TIME-Aircraft Weight: %.2f kN\n', Weight_at_time/1000);
fprintf('AT-SET-TIME-Passenger MPG: %.4f\n', MPG_at_time);
fprintf('AT-SET-TIME--TSFC: %.4f hr^-1\n', TSFC_at_time);

% ########## FORMULA
% Additional atmospheric properties at selected time.
T_at_time = interp1(Time_min, T, query_time_min);
rho_at_time = interp1(Time_min, rho, query_time_min);
a_at_time = interp1(Time_min, a, query_time_min);

% Calculate pressure and dynamic pressure at selected time.
p_at_time = rho_at_time*R*T_at_time;
q_at_time = 0.5*rho_at_time*TAS_at_time^2;

TSFC_at_time = ac.c_t2*Mach_at_time^(ac.n_2)*sqrt(T_at_time/T_0);
FuelFlow_calculated = max(0, TSFC_at_time*Thrust_at_time/(3600*g));

fprintf('\n================ FORMULAS ===============\n');
fprintf('p = rho*R*T: %.2f Pa\n', p_at_time);
fprintf('a = sqrt(gamma*R*T): %.2f m/s\n', a_at_time);
fprintf('M = V/a: %.4f\n', Mach_at_time);
fprintf('q = 0.5*rho*V^2: %.2f Pa\n', q_at_time);
fprintf('CD = CD0 + K*CL^2: %.4f\n', CD_at_time);
fprintf('L/D = CL/CD: %.4f\n', LD_at_time);
fprintf('TR = D + W*sin(gamma_fp): %.2f kN\n', Thrust_at_time/1000);
fprintf('SAR = V/mdot_f: %.4f m/kg\n', SAR_at_time);
fprintf('CL_best_SAR = sqrt(CD0/(3*K)): %.4f\n', CL_best_SAR);
fprintf('TSFC = ct2*M^n2*sqrt(T/T0): %.4f hr^-1\n', TSFC_at_time);
fprintf('Fuel Flow = (TSFC*T_R)/(3600*g): %.4f kg/s\n', FuelFlow_calculated);
%====================================================================================


% Adding calculated trim lift coefficients to trajectory table.
trajectory.C_L_trim = [C_L_trim_var; NaN];

%Ploting Graphs

figure

hold on
plot(Time_min,Relative_ISA_Tempreture)
plot(Time_min,Relative_ISA_Pressure)
plot(Time_min,Relative_ISA_Density)
plot(Time_min,Relative_ISA_SpeedOfSound)
plot(Time_min,Mach)
plot(Time_min,Relative_Measured_Tempreture)
hold off

xlabel('Time (min)')
ylabel('Relative Property (-)')
title('ISA & Measured Atmospheric Properties + Mach Number')
legend('ISA Temperature','ISA Pressure','ISA Density', ...
    'Speed of Sound','Mach','Measured Temperature')
grid on

figure

hold on
plot(Time_min,TAS_Measure)
plot(Time_min,TAS_ISA)
hold off

xlabel('Time (min)')
ylabel('TAS (m/s)')
title('ISA vs Measured True Airspeed (TAS)')
legend('Measured Temperature','ISA Temperature')
grid on

figure

plot(Time_min(1:end-1),gamma_fp)
xlabel('Time (min)')
ylabel('Flight Path Angle (degrees)')
title('Flight Path Angle — Climb, Cruise & Descent')
grid on

figure

plot(Time_min(1:end-1),LD_trim_var)
xlabel('Time (min)')
ylabel('L/D (-)')
title('Aerodynamic Efficiency — Lift-to-Drag Ratio (L/D)')
grid on

figure

plot(Time_min(1:end-1),mdot_f_var)
xlabel('Time (min)')
ylabel('Fuel Flow Rate (kg/s)')
title('Engine Fuel Consumption Rate (kg/s)')
grid on

figure

hold on
plot(Time_min,Weight_var/1000)
plot(Time_min(1:end-1),Thrust_N_var/1000)
hold off

xlabel('Time (min)')
ylabel('Weight / Required Thrust (kN)')
title('Aircraft Weight vs Required Engine Thrust')
legend('Aircraft Weight','Required Thrust')
grid on

figure

hold on
plot(Time_min(1:end-1),SAR)
plot(Time_min(1:end-1),Passenger_MPG)
hold off

% Code to zoom into the main part of the graph

xlabel('Time (min)')
ylabel('SAR (m/kg) / Passenger MPG')
%ylim([0,400])                      % $$$$$$$$$ CHANGE THIS LIM TO AS VALUES MIGHT BE OUTSIDE REQUIRED
title('Fuel Efficiency — Specific Air Range & Passenger MPG')

legend('SAR','Passenger MPG')
grid on

figure

hold on
plot(Time_min(1:end-1),C_L_trim_var)
yline(CL_best_SAR)
hold off

xlabel('Time (min)')
ylabel('Lift Coefficient (-)')
title('Actual Trim Lift Coefficient vs Theoretical Best-SAR Coefficient')

legend('Actual Trim C_L','Best SAR C_L')
grid on

end
