% CW4 Task 4 - A330 flight envelope with D-AIKO trajectory

Aircraft_Properties

%% Aircraft weight and altitude range
g = 9.8065;
gamma = 1.4;
Wmean = ac.W_mtow*g;
Tstatic = ac.nEngines*ac.TstaticEngine_N;

Henv = (0:10:15000)';
nh = length(Henv);

%% Sea-level reference conditions
[~,pSL,rhoSL,aSL] = get_AtmosProperties(0);

Mref = ac.VNECAS/aSL;
qcMax = pSL*((1+(gamma-1)/2*Mref^2)^(gamma/(gamma-1))-1);

%% Arrays for the six speed limits
VstallTO = zeros(nh,1);
VstallLD = zeros(nh,1);
VmaxMach = zeros(nh,1);
VmaxStuct = zeros(nh,1);

VthrustLow = NaN(nh,1);
VthrustHigh = NaN(nh,1);

%% Calculate all speed limits at each altitude
for i = 1:nh

    [~,pLocal,rhoLocal,aLocal] = get_AtmosProperties(Henv(i));

    % Task 2 - Stall, Mach and structural speed limits
    VstallTO(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxTO));
    VstallLD(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxLD));

    VmaxMach(i) = ac.Mmax*aLocal;

    pressureRatio = 1+qcMax/pLocal;
    Mstruct = sqrt(2/(gamma-1)*(pressureRatio^((gamma-1)/gamma)-1));
    VmaxStuct(i) = Mstruct*aLocal;

    % Task 3 - Thrust available at this altitude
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

    % Above the thrust ceiling, both thrust limits stay NaN
    if excessThrust(Vbest,data,ac,Wmean,Tstatic) < 0
        continue
    end

    VthrustLow(i) = thrustRoot(Vleft,Vbest,data,ac,Wmean,Tstatic);
    VthrustHigh(i) = thrustRoot(Vbest,Vright,data,ac,Wmean,Tstatic);

end

%% Task 4 - Plot the flight envelope and the recorded D-AIKO flight
FLenv = Henv/30.48;
FLflight = Altitude/30.48;
cabinLimitFL = 395; % Approximate from Figure 1

figure
hold on

plot(VstallTO,FLenv,'k-','DisplayName','Stall, take-off')
plot(VstallLD,FLenv,'b--','DisplayName','Stall, landing')
plot(VmaxStuct,FLenv,'r:','DisplayName','Structural speed limit')
plot(VmaxMach,FLenv,'k-.','DisplayName','Mach limit')
plot(VthrustLow,FLenv,'b-','DisplayName','Thrust limit, low speed')
plot(VthrustHigh,FLenv,'r--','DisplayName','Thrust limit, high speed')

yline(cabinLimitFL,'k:','DisplayName','Cabin altitude limit')

plot(TAS_ISA,FLflight,'Color',[0.5 0.2 0.6],'LineWidth',1.3,'DisplayName','D-AIKO, Frankfurt to Kuwait')

xlabel('True airspeed (m/s)')
ylabel('Altitude (FL)')
title('A330-300 Speed-Altitude Flight Envelope')
legend('Location','best')
grid on
hold off

%% Local functions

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