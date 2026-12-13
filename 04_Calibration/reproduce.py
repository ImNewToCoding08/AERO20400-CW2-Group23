"""Independent numerical reproduction of A320_propulsion_calibration.m.
Source: OpenAP thrust.py blob c7d5a273103cc7e73a8ba04222bef7bb19e55259.
Synthetic airborne proxy; not a certified engine deck. Run with numpy, matplotlib.
"""
from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
OUT=Path(__file__).resolve().parent
G,R,T0,P0=9.8065,287.05287,288.15,101325.
TA0=120100.; NENG=2

def isa(hft):
    h=np.asarray(hft)*.3048
    t=np.maximum(T0-.0065*h,216.65)
    p=P0*(t/T0)**(G/(R*.0065))*np.exp(-G*np.maximum(h-11000,0)/(R*216.65))
    return t,p,(p/P0)*T0/t

def cas(m,p):
    return np.sqrt(7*R*T0*((1+(p/P0)*((1+.2*m*m)**3.5-1))**(2/7)-1))

def lapse(h,m,p,vcas,mc,fc):
    _,pc,_=isa(11000/.3048); _,p10,_=isa(10000)
    v=vcas/cas(mc,pc); a=v**(-.1); n=.8633; b=-.12043*v+.47379
    f1=b*(p-p10)/pc+a*(p10/pc)**(-.355*v+n)
    f2=a*(p/pc)**(-.355*v+n)
    f3=(-.4204*m/mc+1.0824)*np.log(p/pc)+(m/mc)**(-.11)
    return np.where(h>30000,f3,np.where(h>10000,f2,f1))*fc/TA0

def design(s,m):
    return np.column_stack((s*m*m,m*m,s*m,m,s,np.ones_like(m)))

def write(name,header,rows):
    with (OUT/name).open('w',newline='') as f:
        w=csv.writer(f);w.writerow(header);w.writerows(rows)

H,M=np.meshgrid(np.arange(0,41001,500),np.linspace(.2,.82,83));H=H.ravel();M=M.ravel()
T,P,S=isa(H);V=cas(M,P);mask=V<=350*.514444
H,M,T,P,S,V=[x[mask] for x in (H,M,T,P,S,V)]
train=H%2000!=1000; test=~train;X=design(S,M);assert np.linalg.matrix_rank(X[train])==6
cases=[('OpenAP_5B4_3_fallback',.78,.2*TA0+890),('5B4_reference_transfer',.80,22241.)]
summary=[]; preds=[]
for name,mc,fc in cases:
    tau=lapse(H,M,P,V,mc,fc);assert np.all(tau>0)
    c=np.linalg.lstsq(X[train],tau[train],rcond=None)[0];fit=X@c;e=fit[test]-tau[test];y=tau[test]
    r2=1-np.sum(e**2)/np.sum((y-y.mean())**2);rmse=np.sqrt(np.mean(e**2));mape=100*np.mean(np.abs(e/y));maxerr=100*np.max(np.abs(e/y))
    _,pr,sr=isa(35000);ref=(design(np.array([sr]),np.array([.8]))@c).item()*TA0
    summary.append([name,*c,len(H),sum(train),sum(test),r2,rmse,mape,maxerr,ref]);preds.append((name,c))
    write(name+'.csv',['alt_ft','Mach','sigma','tau','fit','train'],zip(H,M,S,tau,fit,train.astype(int)))
    print(name,c,r2,rmse,mape,maxerr,ref)
    fig,ax=plt.subplots(figsize=(6,5));ax.scatter(y,fit[test],s=7,alpha=.4);lo=min(y.min(),fit[test].min());hi=max(y.max(),fit[test].max());ax.plot([lo,hi],[lo,hi],'k--',label='1:1');ax.set(xlabel='Source thrust lapse (dimensionless)',ylabel='Fitted thrust lapse (dimensionless)',title=name.replace('_',' '));ax.legend();fig.tight_layout();fig.savefig(OUT/(name+'_validation.png'),dpi=180);plt.close(fig)
write('thrust_coefficients.csv',['case','A1','A2','B1','B2','C1','C2','points','train','test','R2','RMSE','MAPE_percent','max_error_percent','fit_thrust_per_engine_N_FL350_M080'],summary)
# Selected TSFC: published lecture constants (no 5B4 cruise calibration).
ct2,n2=.76725,.515
Tref,_,_=isa(35000); thref=Tref/T0
n_recon=np.log(.596/(.335*np.sqrt(thref)))/np.log(.8/.2)
c_recon=.596/(np.sqrt(thref)*.8**n_recon)
c_rounded=.596/(np.sqrt(thref)*.8**n2)
ctref=ct2*np.sqrt(thref)*.8**n2
write('tsfc_coefficients.csv',['case','ct2_per_hr','n2','ct_at_FL350_M080_per_hr'],[('lecture_A320_family',ct2,n2,ctref)])
theta=T/T0; ct=ct2*np.sqrt(theta)*M**n2
write('tsfc_predictions.csv',['alt_ft','Mach','theta','ct_per_hr','ct_SI_kg_per_N_s'],zip(H,M,theta,ct,ct/(3600*G)))
write('tsfc_lecture_reference_points.csv',['condition','alt_ft','Mach','theta','approx_graph_ct_per_hr','selected_model_ct_per_hr'],[('takeoff',0,.2,1,.335,ct2*.2**n2),('cruise',35000,.8,thref,.596,ctref)])
print('TSFC reconstruction',n_recon,c_recon,c_rounded)
print('Selected TSFC',ct2,n2,'reference',ctref,'fuel flow at 40 kN',ctref*40000/(3600*G))
fig,ax=plt.subplots(figsize=(7,4.5));ms=np.linspace(.2,.82,150);_,_,sr=isa(35000)
for name,c in preds: ax.plot(ms,TA0*(design(np.full_like(ms,sr),ms)@c)/1000,label=name.replace('_',' '))
ax.set(xlabel='Mach number',ylabel='Predicted thrust per engine (kN)',title='A320-214 airborne proxy at FL350 (ISA)');ax.legend();fig.tight_layout();fig.savefig(OUT/'thrust_FL350_comparison.png',dpi=180);plt.close(fig)
fig,ax=plt.subplots(figsize=(7,4.5));
for fl in [0,100,200,300,350,400]:
    temp,pres,_=isa(fl*100); valid=cas(ms,pres)<=350*.514444
    ax.plot(ms[valid],ct2*np.sqrt(temp/T0)*ms[valid]**n2,label=f'FL{fl:03d}')
ax.scatter([.2,.8],[.335,.596],marker='o',facecolors='none',edgecolors='black',s=60,zorder=5,label='Approx. lecture reference points')
ax.set(xlabel='Mach number',ylabel='Weight-based TSFC (1/h)',title='Selected A320-200 lecture TSFC model (ISA)');ax.legend(ncol=2,fontsize=8);ax.grid(alpha=.2);fig.tight_layout();fig.savefig(OUT/'TSFC_lecture_model.png',dpi=180);plt.close(fig)
