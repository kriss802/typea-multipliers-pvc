import sys,os,json,time,numpy as np
R=sys.argv[1]; ds=sys.argv[2]; out=sys.argv[3]
sys.path.insert(0,R)
from rtpvc import data
from rtpvc.pipeline import run_record
from rtpvc.metrics import match
from rtpvc.model import IntEngine,load_params
P=load_params(R+'/artifacts/pvcnet_int8.npz'); THR=json.load(open(R+'/artifacts/thresholds.json'))
D=['AA','X1','X2','X3','VK','PAC1','PAC2']; eng={d:IntEngine(P,d) for d in D}
recs=data.DS2 if ds=='mitdb' else data.INCART
S=[];L=[];RE=[];NV={};B=[];RR=[]
for r in recs:
    sig,s,l=(data.load_record(data.DEFAULT_MITDB,r) if ds=='mitdb' else data.load_incart(data.DEFAULT_INCART,r))
    dec,p=run_record(sig,eng,{d:THR[d]['F1'] for d in D}); m=match([x.r for x in dec],s)
    S.append(np.array([[x.scores[d] for d in D] for x in dec])); L+=[l[k] if k>=0 else '-' for k in m]; RE+=[str(r)]*len(dec); NV[str(r)]=[int((l=='V').sum()),len(s)]
    B+=[f[1] for f in p.features]; RR+=[f[2] for f in p.features]
    print(r,len(dec),NV[str(r)],flush=True)
np.savez(out,S=np.concatenate(S),L=np.array(L),R=np.array(RE),D=np.array(D),beat=np.array(B),rr=np.array(RR)); json.dump(NV,open(out+'.json','w'))
