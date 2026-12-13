% C2 : Task 3
% #################### NO CHANGES IN THIS WHOLE THING

function [C_L_trim, C_D_trim, LD_trim] =...
    get_CLCD_Trim(W_mtow, Altitude,gamma_fp, Mach, ac)

[~,~,rho,a] = get_AtmosProperties(Altitude);
Velocity = Mach*a;
C_L_trim = 2 * W_mtow * cosd(gamma_fp)/(rho * Velocity^2*ac.S);
C_D_trim = ac.C_D0 + (ac.K * C_L_trim^2);
LD_trim= C_L_trim/C_D_trim;
end

%gamma_fp = flight path angle = sin^-1((change of height)/(TAS*change of time))
