%C2 : Task 4
% ############### NO CHANGES IN THIS WHOLE THING

function mdot_f = get_Fuel_Flow_Rate(Altitude, Mach, Thrust_N, ac)

g=9.8065;
T_0= 288.15;

T = get_AtmosProperties(Altitude);
c_t = ac.c_t2*Mach^(ac.n_2)*sqrt(T/T_0);     % Calculate thrust-specific fuel consumption (TSFC).


% Set fuel flow to zero when required thrust is zero or negative.
if Thrust_N <=0
    mdot_f = 0;
else
    mdot_f = c_t * Thrust_N / (3600*g);         % Calculate fuel mass flow rate in kg/s.
end