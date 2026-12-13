% C1 : Task 3 + Task 4
% ############### NO CHANGES IN THIS WHOLE THING

% Column vectors to store atmospheric properties.

n = length(Altitude);         
T = zeros(n,1);               % ISA temperature (K)
p = zeros(n,1);               % ISA static pressure (Pa)
rho = zeros(n,1);             % ISA air density (kg/m^3)
a = zeros(n,1);               % ISA speed of sound (m/s)
gamma = 1.4;
R = 287.05287;

% Arrays for pressure, Mach number and airspeed.

Total_Pressure = zeros(n,1);
Mach = zeros(n,1);
TAS_ISA = zeros(n,1);
TAS_Measure = zeros(n,1);
SpeedOfSound_Measure = zeros(n,1);
SpeedOfSound_ISA=zeros(n,1);

for i=1:n
    [T(i),p(i),rho(i),a(i)]= get_AtmosProperties(Altitude(i));

    Total_Pressure(i) = p(i) +Impact_pressure(i);

    Mach(i) = sqrt((2/(gamma-1))*((Total_Pressure(i)/p(i))^...
        ((gamma-1)/gamma)-1));

    SpeedOfSound_ISA(i)=sqrt(gamma*R*T(i));

    SpeedOfSound_Measure(i)= sqrt(gamma*R*Static_Temperature(i));

    TAS_ISA(i) = Mach(i)*SpeedOfSound_ISA(i);

    TAS_Measure(i) = Mach(i) * SpeedOfSound_Measure(i);

end

[T_0,p_0,rho_0,a_0]=get_AtmosProperties(0);  % Obtain ISA sea-level reference properties at H = 0 m.

% Calculating variable relative to sea-level ISA variable.
Relative_ISA_Tempreture = T/T_0;
Relative_ISA_Pressure = p/p_0;
Relative_ISA_Density = rho/rho_0;
Relative_ISA_SpeedOfSound = a/a_0;
Relative_Measured_Tempreture = Static_Temperature/T_0;

Time_min=flight_time/60;     % Convert elapsed flight time from seconds to minutes.


figure
hold on
plot(Time_min,Relative_ISA_Tempreture)
plot(Time_min, Relative_ISA_Pressure)
plot(Time_min, Relative_ISA_Density)
plot(Time_min, Relative_ISA_SpeedOfSound)
plot(Time_min, Mach)
plot(Time_min, Relative_Measured_Tempreture)
hold off 

legend('ISA Relative Temperature, \theta_{ISA} ',...
    'ISA Relative Pressure, \delta', 'ISA Relative Density, \sigma', ...
'Speed of sound', 'Mach Number, M', ...
'Relative Measured Tempreture, \theta_{meas}' , 'Location','north')
xlabel('Flight Time (min)')
ylabel('Relative Atmospheric Property Or Mach Number( θ , δ , σ , M (−) )')
grid on

figure
 
plot(Time_min, TAS_Measure)
hold on
plot(Time_min, TAS_ISA)
hold off
legend('TAS derived from measured static temperature, TAS_{meas}', ...
    'TAS derived from predicted static temperature, TAS_{ISA}',...
    'Location','southwest');
xlabel('Flight Time Elapsed (min)');
ylabel('True Airspeed , TAS (m/s)')
grid on;