Aircraft_Properties

g = 9.8065;
gamma = 1.4;
Wmean = ac.W_mtow*g;

Henv = (0:10:15000);
nh = length(Henv);

VstallTO = zeros(nh,1);
VstallLD = zeros(nh,1);
VmaxMach = zeros(nh,1);
VmaxStuct = zeros(nh,1);

[~,pSL,~,aSL]=get_AtmosProperties(0);
Mref = ac.VNECAS/aSL;
qcMax = pSL*((1+(gamma-1)/2*Mref^2)^(gamma/(gamma-1))-1);

for i = 1:nh
    [~,pLocal,rhoLocal,aLocal] = get_AtmosProperties(Henv(i));
    %Stall speed from L= W
    VstallTO(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxTO));
    VstallLD(i) = sqrt(2*Wmean/(rhoLocal*ac.S*ac.CLMaxLD));

    VmaxMach(i) = aLocal*ac.Mmax;

    pressureRatio = 1 + (qcMax/pLocal);
    Mstruct = sqrt(2/(gamma-1)*(pressureRatio^((gamma-1)/gamma)-1));

    VmaxStuct(i) = aLocal*Mstruct;
end