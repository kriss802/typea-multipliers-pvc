import os
import json,numpy as np
R=os.environ.get('RTPVC','../../02_RealTime_PVC_Framework')
THR=json.load(open(R+'/artifacts/thresholds.json')); THR.update(json.load(open('evo_thresholds.json')))
def rates(c): tp,fp,nv=c[...,0],c[...,1],c[...,2]; se=tp/nv; pp=tp/(tp+fp); return 100*se,100*pp
out={}
import sys
for ds in sys.argv[1:]:
    z=np.load(f'../results/{ds}.npz'); NV=json.load(open(f'../results/{ds}.json')); recs=list(NV); L=z['L']; RE=z['R']
    ev=np.load(f'evo_{ds}_scores.npz'); S=np.concatenate([z['S'],ev['S']],1); D=list(z['D'])+list(ev['D'])
    cnt={d:np.array([[((L=='V')&(S[:,j]>THR[d]['Se80'])&(RE==r)).sum(),((L!='V')&(S[:,j]>THR[d]['Se80'])&(RE==r)).sum(),NV[r][0]] for r in recs],float) for j,d in enumerate(D) if THR[d]['Se80'] is not None}
    idx=np.random.default_rng(42).integers(0,len(recs),(10000,len(recs)))
    bs={d:rates(cnt[d][idx].sum(1)) for d in cnt}; pt={d:rates(cnt[d].sum(0)) for d in cnt}
    e=S[:,0]; sd=e.std(); out[ds]={}
    for j,d in enumerate(D):
        x=e-S[:,j]; chg=int(((S[:,j]>THR['AA']['F1'])!=(e>THR['AA']['F1'])).sum())
        if d not in cnt:
            out[ds][d]=dict(Se=None,score_err_mean=x.mean()/sd,score_err_sd=x.std()/sd,corr=float(np.corrcoef(e,S[:,j])[0,1]),changed=chg); print(ds,d,'no Se80 threshold; err %.2f sd %.2f r %.3f chg %d'%(x.mean()/sd,x.std()/sd,out[ds][d]['corr'],chg)); continue
        out[ds][d]=dict(Se=pt[d][0],PP=pt[d][1],dSe=pt[d][0]-pt['AA'][0],dPP=pt[d][1]-pt['AA'][1],
            dSe_ci=np.nanpercentile(bs[d][0]-bs['AA'][0],[2.5,97.5]).tolist(),dPP_ci=np.nanpercentile(bs[d][1]-bs['AA'][1],[2.5,97.5]).tolist(),
            score_err_mean=x.mean()/sd,score_err_sd=x.std()/sd,corr=float(np.corrcoef(e,S[:,j])[0,1]),changed=chg)
        o=out[ds][d]; print(ds,f"{d:6s} Se {o['Se']:5.1f} +P {o['PP']:5.1f} dSe {o['dSe']:+6.2f} [{o['dSe_ci'][0]:+.2f},{o['dSe_ci'][1]:+.2f}] d+P {o['dPP']:+6.2f} [{o['dPP_ci'][0]:+.2f},{o['dPP_ci'][1]:+.2f}] err {o['score_err_mean']:+.2f}±{o['score_err_sd']:.2f} r {o['corr']:.3f} chg {chg}")
json.dump(out,open('evo_app_'+'_'.join(sys.argv[1:])+'.json','w'),indent=1,default=float)
