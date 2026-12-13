% A320-214 B-1685: selected Model 1 thrust + lecture A320-200 TSFC
% Sources: OpenAP thrust.py, engines.csv (8CM055, 2CM014), a320.yml;
% Jenkinson-derived A320-200 fit in Lecture 3.2 notes p23.
% Airborne proxy, not certified maximum-continuous thrust.
clear; clc;
g=9.8065; R=287.05287; T0=288.15; TA0=120100;
[H,M]=ndgrid(0:500:41000,linspace(.2,.82,83)); H=H(:); M=M(:);
[~,p,s]=isa_model(H,g,R,T0);
[~,pc]=isa_model(11000/.3048,g,R,T0);
[~,p10]=isa_model(10000,g,R,T0);
vcas=cas_model(M,p,R,T0);
ok=vcas<=350*.514444;
H=H(ok); M=M(ok); s=s(ok); p=p(ok); vcas=vcas(ok);
train=mod(H,2000)~=1000; test=~train;
X=[s.*M.^2,M.^2,s.*M,M,s,ones(size(M))];
assert(rank(X(train,:))==6);
% Model 1 (selected): native /3 fallback. Model 2: comparison only.
caseName=["OpenAP_5B4_3_fallback";"5B4_reference_transfer"];
Mc=[.78;.80]; Fc=[.2*TA0+890;22241];
B=zeros(2,6); R2=zeros(2,1); RMSE=R2; MAPE=R2; MaxErr=R2;
for j=1:2
    v=vcas./cas_model(Mc(j),pc,R,T0);
    a=v.^(-.1); n=.8633; b=-.12043*v+.47379;
    seg1=b.*(p-p10)/pc+a.*(p10/pc).^(-.355*v+n);
    seg2=a.*(p/pc).^(-.355*v+n);
    seg3=(-.4204*M/Mc(j)+1.0824).*log(p/pc)+(M/Mc(j)).^(-.11);
    tau=seg1; tau(H>10000)=seg2(H>10000); tau(H>30000)=seg3(H>30000);
    tau=tau*Fc(j)/TA0; assert(all(tau>0));
    c=X(train,:)\tau(train); B(j,:)=c.';
    fit=X*c; e=fit(test)-tau(test); y=tau(test);
    R2(j)=1-sum(e.^2)/sum((y-mean(y)).^2);
    RMSE(j)=sqrt(mean(e.^2)); MAPE(j)=100*mean(abs(e./y));
    MaxErr(j)=100*max(abs(e./y));
    writetable(table(H,M,s,tau,fit,train,'VariableNames', ...
       {'alt_ft','Mach','sigma','tau','fit','train'}),caseName(j)+".csv");
end
result=array2table(B,'VariableNames',{'A1','A2','B1','B2','C1','C2'});
result=addvars(result,caseName,'Before',1); disp(result);
disp(table(caseName,R2,RMSE,MAPE,MaxErr));
result = [result table(R2,RMSE,MAPE,MaxErr)];
writetable(result,"matlab_thrust_coefficients.csv");
% Selected TSFC: directly adopt both published lecture constants.
ct2=0.76725; n2=0.515;
% Reconstruct lecture fit using approximate graph readings, not exact raw data.
[Tref,~,~]=isa_model(35000,g,R,T0); theta_ref=Tref/T0;
ct_to_graph=0.335; ct_cruise_graph=0.596;
n2_reconstructed=log(ct_cruise_graph/(ct_to_graph*sqrt(theta_ref)))/log(0.8/0.2);
ct2_reconstructed=ct_cruise_graph/(sqrt(theta_ref)*0.8^n2_reconstructed);
ct2_using_rounded_n=ct_cruise_graph/(sqrt(theta_ref)*0.8^n2);
ct_ref=ct2*sqrt(theta_ref)*0.8^n2;
fprintf('Reconstruction: n2=%.8f, ct2=%.8f (rounded n2: %.8f)\n',n2_reconstructed,ct2_reconstructed,ct2_using_rounded_n);
fprintf('Selected lecture: ct2=%.5f h^-1; n2=%.3f; cruise ct=%.8f h^-1\n',ct2,n2,ct_ref);
[T,~,~]=isa_model(H,g,R,T0); theta=T/T0;
ct=ct2*sqrt(theta).*M.^n2;
ct_SI=ct/(3600*g);
writetable(table(H,M,theta,ct,ct_SI,'VariableNames', ...
    {'alt_ft','Mach','theta','ct_per_hr','ct_SI_kg_per_N_s'}),'tsfc_predictions.csv');
writetable(table("lecture_A320_family",ct2,n2,ct_ref,'VariableNames', ...
    {'case','ct2_per_hr','n2','ct_at_FL350_M080_per_hr'}),'tsfc_coefficients.csv');
% Apply only selected propulsion inputs. Model 2 is not used here.
A320_selected_propulsion;
assert(max(abs(B(1,:)-[ac.A1 ac.A2 ac.B1 ac.B2 ac.C1 ac.C2]))<1e-7);
% Illustrative required thrust example, not a measured flight condition.
TR=40000; fuel_flow=ct_ref*TR/(3600*g);
fprintf('Example at FL350 M0.8 TR=40 kN: fuel flow=%.8f kg/s\n',fuel_flow);
function [T,p,s]=isa_model(hft,g,R,T0)
    h=hft*.3048; T=max(T0-.0065*h,216.65);
    p=101325*(T/T0).^(g/(R*.0065)).*exp(-g*max(h-11000,0)/(R*216.65));
    s=(p/101325).*T0./T;
end
function V=cas_model(M,p,R,T0)
    V=sqrt(7*R*T0*((1+(p/101325).*((1+.2*M.^2).^3.5-1)).^(2/7)-1));
end
