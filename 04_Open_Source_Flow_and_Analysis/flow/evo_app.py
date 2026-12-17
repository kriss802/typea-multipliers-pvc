import os
import sys,json,numpy as np
R=os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'); sys.path.insert(0,R)
from rtpvc import data
from rtpvc.pipeline import run_record
from rtpvc.metrics import match
from rtpvc.model import IntEngine,load_params
P=load_params(R+'/artifacts/pvcnet_int8.npz'); THR=json.load(open(R+'/artifacts/thresholds.json'))
TB=np.load('evo_tables.npz'); D=['Y48','LM7','150Q','2AC','185Q','FTA','13QR']
def eng(d):
    e=IntEngine(P,'AA'); e.T=TB[d].astype(np.int64); e.design='Evo_'+d; return e
# exact EvoApprox design must give the exact-compressor scores
z=np.load('../results/ds2.npz'); e1=eng('1JFF')
assert all(e1.score(b,r)==s for b,r,s in zip(z['beat'][:300],z['rr'][:300],z['S'][:300,0]))
X,RR,Y=[],[],[]
for rec in data.VALIDATION:
    sig,s,l=data.load_record(data.DEFAULT_MITDB,rec); _,p=run_record(sig); m=match([f[0] for f in p.features],s)
    for (r,beat,rr),k in zip(p.features,m):
        if k>=0: X.append(beat);RR.append(rr);Y.append(1 if l[k]=='V' else 0)
Y=np.array(Y)
def pick(sc,y):
    best=(-1,None);se80=None
    for t in np.unique(sc):
        pv=sc>t;tp=(pv&(y==1)).sum();fp=(pv&(y==0)).sum();fn=((~pv)&(y==1)).sum()
        se=tp/max(tp+fn,1);pp=tp/max(tp+fp,1);f1=2*se*pp/max(se+pp,1e-9)
        if f1>best[0]:best=(f1,int(t))
        if se>=0.80:se80=int(t)
    return {'F1':best[1],'Se80':se80}
assert pick(np.array([IntEngine(P,'AA').score(b,r) for b,r in zip(X,RR)]),Y)==THR['AA']
thr={}
for d in D:
    E=eng(d); thr[d]=pick(np.array([E.score(b,r) for b,r in zip(X,RR)]),Y); print(d,thr[d],flush=True)
json.dump(thr,open('evo_thresholds.json','w'),indent=1)
for ds in ('ds2','incart'):
    z=np.load(f'../results/{ds}.npz'); S=np.zeros((len(z['beat']),len(D)),np.int64)
    for j,d in enumerate(D):
        E=eng(d); S[:,j]=[E.score(b,r) for b,r in zip(z['beat'],z['rr'])]; print(ds,d,'done',flush=True)
    np.savez(f'evo_{ds}_scores.npz',S=S,D=np.array(D))
