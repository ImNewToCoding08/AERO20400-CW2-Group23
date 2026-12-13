% A320-214 B-1685: selected propulsion inputs only.
% Run after defining the aircraft struct ac. Does not change other fields.
% Model 1 /3 OpenAP thrust fit; lecture A320-200 TSFC approximation.
ac.Neng = 2;
ac.TA0 = 120100; % N per engine
ac.BPR = 5.7;
ac.A1 =  1.33332809;
ac.A2 = -0.39532424;
ac.B1 = -1.77964623;
ac.B2 =  0.45265079;
ac.C1 =  0.84470844;
ac.C2 =  0.01637981;
ac.ct2 = 0.76725; % 1/h, lecture A320-200
ac.n2 = 0.515; % dimensionless, lecture A320-200
