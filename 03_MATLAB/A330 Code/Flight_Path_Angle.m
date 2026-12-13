%C2 : Task 2
% ############## NO CHANGES IN THIS WHOLE THING

Aircraft_Properties

n=length(Altitude);
gamma_fp = zeros(n-1,1);  % There are n-1 intervals between n trajectory measurements.

% Task 3 extension
C_L_trim= zeros(n-1,1);  
C_D_trim= zeros(n-1,1);  
LD_trim= zeros(n-1,1); 
g= 9.8065;  
Weight = ac.mean_mass*g;  

% Task 4 extension
Drag = zeros(n-1,1);  
Thrust_N = zeros(n-1,1);  
mdot_f = zeros(n-1,1);  

for i= 1:n-1
    delta_Height = Altitude(i+1) - Altitude(i);

    delta_Time =  flight_time(i+1) - flight_time(i);

    Flight_Path = TAS_ISA(i) * delta_Time;

    gamma_fp(i) = asind(delta_Height / Flight_Path);       % Calculate flight path angle from change in altitude and path length.

    [C_L_trim(i),C_D_trim(i),LD_trim(i)]=...
        get_CLCD_Trim(Weight, Altitude(i),gamma_fp(i), Mach(i), ac);  % Task 3 extension
    
    Drag(i) = 0.5 * rho(i) * (Mach(i)*a(i))^2 * C_D_trim(i) * ac.S; % Task 4 extension,  v = M/a

    Thrust_N(i) = Drag(i) + Weight * sind(gamma_fp(i));

    mdot_f(i) = get_Fuel_Flow_Rate(Altitude(i),Mach(i),Thrust_N(i),ac);      % Calculate fuel mass flow rate from engine performance and thrust.

end

figure
plot(Time_min(1:end-1), gamma_fp)
xlabel("Time (Min)")
ylabel("Flight Path Angle (degrees)")
title('Aircraft Flight Angle Plot')
grid on 

% Task 3 extension
figure 
plot(Time_min(1:end-1),LD_trim) 
xlabel("Time (min)") 
ylabel("LD trim ") 
title("Variation of L/D along trajectory") 
grid on 

% Task 4 extension
figure 
plot(Time_min(1:end-1), mdot_f); 
xlabel("Time (min)") 
ylabel("Fuel Flow Rate (kg/s) ") 
title("Fuel Flow Rate Along Trajectory")
grid on

