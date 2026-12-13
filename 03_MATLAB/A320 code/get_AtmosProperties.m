
% C1 : Task 1 - ISA Atmospheric Model
% AERO20400 - CW.2 - Group 23

function [T,p,rho,a] = get_AtmosProperties(H)

g = 9.8065;
R = 287.05287;
gamma = 1.4;

L_0 = -0.0065;

T_0 = 288.15;
T_11 = 216.65;

p_0 = 101325;
p_11 = 22632.559;

% Treat negative recorded altitudes as sea-level
% conditions for atmospheric calculations only.
H = max(H,0);

% Check upper altitude limit
if H > 20000
    error('Altitude exceeds ISA model range.');

elseif H <= 11000

    % Troposphere
    T = T_0 + L_0*H;
    p = p_0*(T/T_0)^(-g/(R*L_0));

else

    % Lower stratosphere
    T = T_11;
    p = p_11*exp(-g*(H-11000)/(R*T_11));

end

% Air density
rho = p/(R*T);

% Speed of sound
a = sqrt(gamma*R*T);

end
