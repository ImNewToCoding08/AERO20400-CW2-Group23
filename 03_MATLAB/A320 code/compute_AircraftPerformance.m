function results = compute_AircraftPerformance(ac,TAS_ISA,Altitude)
% C4 - Flight envelope and potential cruise SAR
% TAS_ISA and Altitude are optional trajectory inputs in m/s and m.

g = 9.8065;
gamma = 1.4;
metresPerFL = 30.48;

%% Tasks 2 and 3 - Flight envelope limits

Wmean = ac.mean_mass*g;
Tstatic = ac.nEngines*ac.TstaticEngine_N;

Henv = (0:10:15000)';
nh = length(Henv);

[~,pSL,rhoSL,aSL] = get_AtmosProperties(0);

Mref = ac.VNECAS/aSL;
qcMax = pSL*((1+(gamma-1)/2*Mref^2)^(gamma/(gamma-1))-1);

VstallTO = zeros(nh,1);
VstallLD = zeros(nh,1);
VmaxMach = zeros(nh,1);
VmaxStuct = zeros(nh,1);

VthrustLow = NaN(nh,1);
VthrustHigh = NaN(nh,1);

for i = 1:nh

    [~,pLocal,rhoLocal,aLocal] = get_AtmosProperties(Henv(i));

    % Stall, Mach and structural limits

    VstallTO(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxTO));
    VstallLD(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxLD));

    VmaxMach(i) = ac.Mmax*aLocal;

    pressureRatio = 1+qcMax/pLocal;
    Mstruct = sqrt(2/(gamma-1)*(pressureRatio^((gamma-1)/gamma)-1));
    VmaxStuct(i) = Mstruct*aLocal;

    % Thrust lapse at this altitude

    sigma = rhoLocal/rhoSL;

    A = ac.A1*sigma+ac.A2;
    B = ac.B1*sigma+ac.B2;
    C = ac.C1*sigma+ac.C2;

    data = [A,B,C,rhoLocal,aLocal];

    % Find the speed with the greatest excess thrust

    Vleft = 1;
    Vright = 1.2*aLocal;
    lo = Vleft;
    hi = Vright;

    while hi-lo > 0.001

        V1 = lo+(hi-lo)/3;
        V2 = hi-(hi-lo)/3;

        F1 = excessThrust(V1,data,ac,Wmean,Tstatic);
        F2 = excessThrust(V2,data,ac,Wmean,Tstatic);

        if F1 < F2
            lo = V1;
        else
            hi = V2;
        end

    end

    Vbest = (lo+hi)/2;

    if excessThrust(Vbest,data,ac,Wmean,Tstatic) < 0
        continue
    end

    VthrustLow(i) = thrustRoot(Vleft,Vbest,data,ac,Wmean,Tstatic);
    VthrustHigh(i) = thrustRoot(Vbest,Vright,data,ac,Wmean,Tstatic);

end

%% Task 4 - Plot the flight envelope

FLenv = Henv/metresPerFL;
cabinLimitFL = 391;  % Baseline maximum operating altitude

figure
hold on

plot(VstallTO,FLenv,'-','DisplayName','Stall, take-off')
plot(VstallLD,FLenv,'--','DisplayName','Stall, landing')
plot(VmaxStuct,FLenv,':','LineWidth',1.5,'DisplayName','Structural limit')
plot(VmaxMach,FLenv,'-.','DisplayName','Mach limit')
plot(VthrustLow,FLenv,'-','DisplayName','Thrust limit, low speed (model)')
plot(VthrustHigh,FLenv,'--','DisplayName','Thrust limit, high speed (extrapolated)')

yline(cabinLimitFL,':','DisplayName','Maximum operating altitude')
if nargin == 3

    plot(TAS_ISA,Altitude/metresPerFL,'LineWidth',1.4,'DisplayName','Recorded flight')

end

xlabel('True airspeed (m/s)')
ylabel('Altitude (FL)')
title([ac.Name ' Speed-Altitude Flight Envelope'])
legend('Location','best')
grid on
hold off

%% Task 5 - Potential cruise SAR against Mach

% Use Mach values strictly between 0.1 and the aircraft Mach limit

Mcruise = linspace(0.1,ac.Mmax,202)';
Mcruise = Mcruise(2:end-1);

% Left plot: three masses at FL360

massCases = ac.W_mtow*[0.9,0.8,0.7];
fixedFL = 360;
Hfixed = fixedFL*metresPerFL;

SARmass = zeros(length(Mcruise),length(massCases));

for j = 1:length(massCases)

    Weight = massCases(j)*g;

    SARmass(:,j) = cruiseSAR(Mcruise,Hfixed,Weight,ac);

end

% Right plot: three flight levels at 195,000 kg

FLcases = [0,100,360];
fixedMass = ac.mean_mass;
Wfixed = fixedMass*g;

SARalt = zeros(length(Mcruise),length(FLcases));

for j = 1:length(FLcases)

    H = FLcases(j)*metresPerFL;

    SARalt(:,j) = cruiseSAR(Mcruise,H,Wfixed,ac);

end

%% Plot both SAR comparisons

figure

tiledlayout(1,2,'TileSpacing','compact')

nexttile

plot(Mcruise,SARmass,'LineWidth',1.5)
xlabel('Mach number')
ylabel('Specific air range (m/kg)')
title(sprintf('Varying mass at FL%d',fixedFL))
legend(compose('%d kg',massCases),'Location','best')
grid on

nexttile

plot(Mcruise,SARalt,'LineWidth',1.5)
xlabel('Mach number')
ylabel('Specific air range (m/kg)')
title(sprintf('Varying altitude at %d kg',fixedMass))
legend(compose('FL%d',FLcases),'Location','best')
grid on

%% Return the values to the MATLAB workspace

results.Henv = Henv;
results.VstallTO = VstallTO;
results.VstallLD = VstallLD;
results.VmaxStuct = VmaxStuct;
results.VmaxMach = VmaxMach;
results.VthrustLow = VthrustLow;
results.VthrustHigh = VthrustHigh;

results.Mcruise = Mcruise;
results.massCases_kg = massCases;
results.fixedFL = fixedFL;
results.SARmass = SARmass;
results.FLcases = FLcases;
results.fixedMass_kg = fixedMass;
results.SARalt = SARalt;

end

%% Calculate SAR at one altitude and weight across all Mach values

function SAR = cruiseSAR(Mcruise,Altitude,Weight,ac)

[~,~,rho,a] = get_AtmosProperties(Altitude);

SAR = zeros(length(Mcruise),1);

for i = 1:length(Mcruise)

    Mach = Mcruise(i);

    TAS_ISA = Mach*a;

    % Zero flight-path angle for steady, level cruise

    [~,C_D_trim,~] = get_CLCD_Trim(Weight,Altitude,0,Mach,ac);

    q = 0.5*rho*TAS_ISA^2;

    Thrust_N = q*ac.S*C_D_trim;

    mdot_f = get_Fuel_Flow_Rate(Altitude,Mach,Thrust_N,ac);

    SAR(i) = getSAR(TAS_ISA,mdot_f);

end

end

%% Excess thrust at one trial speed

function F = excessThrust(V,data,ac,W,Tstatic)

A = data(1);
B = data(2);
C = data(3);
rho = data(4);
a = data(5);

M = V/a;

tau = A*M^2+B*M+C;

Tavail = tau*Tstatic;

q = 0.5*rho*V^2;

CL = W/(q*ac.S);

CD = ac.C_D0+ac.K*CL^2;

Treq = q*ac.S*CD;

F = Tavail-Treq;

end

%% Find one thrust-limit speed using bisection

function Vroot = thrustRoot(lo,hi,data,ac,W,Tstatic)

fLo = excessThrust(lo,data,ac,W,Tstatic);
fHi = excessThrust(hi,data,ac,W,Tstatic);

if fLo == 0

    Vroot = lo;
    return

elseif fHi == 0

    Vroot = hi;
    return

elseif sign(fLo) == sign(fHi)

    Vroot = NaN;
    return

end

while hi-lo > 0.001

    mid = (lo+hi)/2;

    fMid = excessThrust(mid,data,ac,W,Tstatic);

    if sign(fMid) == sign(fLo)

        lo = mid;
        fLo = fMid;

    else

        hi = mid;

    end

end

Vroot = (lo+hi)/2;

end