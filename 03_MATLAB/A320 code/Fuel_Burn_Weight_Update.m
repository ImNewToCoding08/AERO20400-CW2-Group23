% C2 : Task 5
% ################# NO CHANGES IN THIS WHOLE THING


Aircraft_Properties
g=9.8065;

Mass_var = zeros(n,1);
Weight_var = zeros(n,1);

Mass_var(1) = ac.initial_mass;
Weight_var(1) = Mass_var(1) * g;

C_L_trim_var= zeros(n-1,1); 
C_D_trim_var= zeros(n-1,1); 
LD_trim_var= zeros(n-1,1);

Drag_var = zeros(n-1,1);
Thrust_N_var = zeros(n-1,1);
mdot_f_var = zeros(n-1,1);
fuel_Interval = zeros(n-1,1);

for i = 1:n-1
    [C_L_trim_var(i) , C_D_trim_var(i) , LD_trim_var(i)] = get_CLCD_Trim...
        (Weight_var(i) , Altitude(i) , gamma_fp(i) , Mach(i) , ac);

    Drag_var(i) = 0.5 * rho(i) * (Mach(i)*a(i))^2 * C_D_trim_var(i) * ac.S;

    Thrust_N_var(i) = Drag_var(i) + Weight_var(i)*sind(gamma_fp(i));

    mdot_f_var(i) = get_Fuel_Flow_Rate...
        (Altitude(i), Mach(i), Thrust_N_var(i), ac);

    Delta_T_var = flight_time(i+1) - flight_time(i);

    fuel_Interval(i) = mdot_f_var(i) * Delta_T_var;

    Mass_var(i+1)=Mass_var(i)-fuel_Interval(i);
    
    Weight_var(i+1)=Mass_var(i+1)*g;
end

total_Fuel = sum(fuel_Interval);

fprintf('Total Fuel Burned : %.2f kg\n', total_Fuel)
fprintf('Intial Aircraft Mass : %.2f kg\n', Mass_var(1))
fprintf('Final Aircraft Mass : %.2f kg\n',Mass_var(end))

figure
hold on
plot(Time_min, Weight_var/1000);
xlabel('Time (Min)');
ylabel('Aircraft Weight (kN)');

plot(Time_min(1:end-1), Thrust_N_var/1000);
xlabel('Time (Min)');
ylabel('Required Thrust (kN)');
grid on
legend('Aircraft Weight During Flight', 'Required Thrust During Flight' )
hold off

