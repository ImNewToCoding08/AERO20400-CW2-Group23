% ##################### NO CHANGES IN THIS WHOLE THING

Aircraft_Properties

SAR = zeros(n-1 , 1);

% Calculating specific air range at each flight interval (m/kg).
for i = 1:n-1
    SAR(i) = getSAR(TAS_ISA(i), mdot_f_var(i));
end

kg_per_gallon = (ac.Fuel_Density/1000) * (ac.Liters_Per_Gallon);
Aircraft_MPG = SAR * (ac.Miles_Per_km/1000) * (kg_per_gallon);% Converting SAR from m/kg to aircraft miles per gallon.
Passenger_MPG = Aircraft_MPG * ac.Passengers;

%C3 : Task 3
CL_best_SAR = sqrt(ac.C_D0 / (3*ac.K));% Calculating optimum CL for best SAR under the simplified jet model.
Traj.C_L_trim = [C_L_trim_var; NaN];



figure
hold on
plot(Time_min(1:end-1),SAR)
plot(Time_min(1:end-1), Passenger_MPG)
hold off

%ylim([0,200])
xlabel('Time (Min)')
ylabel('Specific Air Range(m/kg) and Passenger MPG')
legend('SAR','Passenger MPG','Location','north')
grid on 

figure
hold on
plot(Time_min(1:end-1) , C_L_trim_var)
yline(CL_best_SAR);
hold off

xlabel('Time (Min)')
ylabel('Lift Coefficient, (C_L)')
title('Trim Lift Coefficent with Best SAR Refrence')
legend ('Actual trim C_L' ,'Best SAR C_L: Constant TSFC')
grid on