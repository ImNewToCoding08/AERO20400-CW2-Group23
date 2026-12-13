% C1 : Task 1
% #################  NO CHANGES IN THIS WHOLE THING

function[T,p,rho,a]= get_AtmosProperties(H)

g = 9.8065;        % Gravitational acceleration (m/s^2)
R = 287.05287;     % Specific gas constant (J/(kg*K))
gamma = 1.4;       % Ratio of specific heats

L_0 = -0.0065;      % Troposphere lapse rate (K/m)
L_11 = 0;           % Stratosphere lapse rate (K/m)

T_0 = 288.15;       % Sea-level temperature (K)
T_11 = 216.65;      % Temperature at 11 km (K)

p_0 = 101325;       % Sea-level pressure (Pa)
p_11 = 22632.559;   % Pressure at 11 km (Pa)

% Check whether altitude is outside the valid ISA model range.
if H<0 || H>20000
    fprintf("Altitude must be between 0 meters and 20000 meters.")

elseif H<=11000 % Troposphere (0–11 km): temperature decreases linearly with altitude.
    T = T_0 + L_0*H;
    p = p_0*(T/T_0)^(-g/(R*L_0));        % Calculate pressure using the tropospheric pressure equation.
else                                     
    T=T_11;                              % Lower stratosphere (11–20 km): temperature remains constant.
    p = p_11*exp(-g*(H-11000)/(R*T_11));
end
rho = p/(R*T);
a = sqrt(gamma*R*T);
end
