import os
import sys,json,numpy as np
R=os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'); sys.path.insert(0,R)
THR=json.load(open(R+'/artifacts/thresholds.json')); out={}
def rates(c): tp,fp,nv=c[...,0],c[...,1],c[...,2]; se=tp/nv; pp=tp/(tp+fp); return 100*se,100*pp,100*2*se*pp/(se+pp)
for ds in sys.argv[1:]:
    z=np.load(ds+'.npz'); NV=json.load(open(ds+'.npz.json' if 0 else ds+'.json')); S=z['S']; L=z['L']; RE=z['R']; D=list(z['D']); recs=list(NV)
    print('\n==',ds,len(S),'decisions; V',sum(v[0] for v in NV.values()),'beats',sum(v[1] for v in NV.values()))
    out[ds]={}; cnt={}
    for j,d in enumerate(D):
        pv=S[:,j]>THR[d]['Se80']; cnt[d]=np.array([[((L=='V')&pv&(RE==r)).sum(),((L!='V')&pv&(RE==r)).sum(),NV[r][0]] for r in recs],float)
    rng=np.random.default_rng(42); idx=rng.integers(0,len(recs),(10000,len(recs)))
    bs={d:rates(cnt[d][idx].sum(1)) for d in D}; pt={d:rates(cnt[d].sum(0)) for d in D}
    e=S[:,0]; sd=e.std(); print('exact score sd %.0f mean %.0f thr F1 %d Se80 %d'%(sd,e.mean(),THR['AA']['F1'],THR['AA']['Se80']))
    for j,d in enumerate(D):
        o=dict(pt=pt[d],ci=[np.nanpercentile(b,[2.5,97.5]).tolist() for b in bs[d]])
        if j:
            o['dpt']=[a-b for a,b in zip(pt[d],pt['AA'])]; o['dci']=[np.nanpercentile(b-a,[2.5,97.5]).tolist() for b,a in zip(bs[d],bs['AA'])]
            x=e-S[:,j]; chg=int(((S[:,j]>THR['AA']['F1'])!=(e>THR['AA']['F1'])).sum())
            lost=int(((S[:,j]<=THR['AA']['F1'])&(e>THR['AA']['F1'])).sum())
            r=dict(mean=x.mean()/sd,sd=x.std()/sd,p5=np.percentile(x,5)/sd,p95=np.percentile(x,95)/sd,pos=100*(x>0).mean(),neg=100*(x<0).mean(),zero=100*(x==0).mean(),corr=np.corrcoef(e,S[:,j])[0,1],chg=chg,vlost=lost,thrshift=(THR['AA']['Se80']-THR[d]['Se80'])/sd)
            for c in 'NV': r['mean_'+c]=x[L==c].mean()/sd
            # residual after best constant shift
            o['err']={k:float(v) for k,v in r.items()}
        out[ds][d]=o
        print(d,'Se %.1f [%.1f,%.1f] +P %.1f [%.1f,%.1f] F1 %.1f [%.1f,%.1f]'%(sum([[p]+c for p,c in zip(o['pt'],o['ci'])],[]) and tuple(v for p,c in zip(o['pt'],o['ci']) for v in [p]+c)))
        if j: print('    d: '+' | '.join('%+.2f [%+.2f,%+.2f]'%(p,*c) for p,c in zip(o['dpt'],o['dci']))); print('    err',{k:round(v,4) for k,v in o['err'].items()})
json.dump(out,open('ana.json','w'),default=float)
