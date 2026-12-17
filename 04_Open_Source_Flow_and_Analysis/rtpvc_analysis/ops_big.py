import os
import sys,json,numpy as np
R=os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'); sys.path.insert(0,R)
from rtpvc.model import *
from rtpvc.multipliers import product_table
P=load_params(R+'/artifacts/pvcnet_int8.npz'); eng=IntEngine(P,'AA'); z=np.load('ds2.npz'); RE=z['R']; rng=np.random.default_rng(7)
H=np.zeros((256,256)); T=eng.T
def mul(w,a):
    w,a=np.broadcast_arrays(w,a); np.add.at(H,(np.abs(w),np.abs(a)),1); p=T[np.abs(w),np.abs(a)]; return np.where((w<0)^(a<0),-p,p)
eng._mul=mul; n=0
for r in dict.fromkeys(RE):
    for k in rng.choice(np.flatnonzero(RE==r),50,replace=False): assert eng.score(z['beat'][k],z['rr'][k])==z['S'][k,0]; n+=1
assert H.sum()==n*17064; W=H/H.sum(); A=np.arange(256); EX=np.outer(A,A); out={'beats':n,'products':int(H.sum()),'zero':float(W[0].sum()+W[:,0].sum()-W[0,0])}
for d in 'X1 X2 X3 VK PAC1 PAC2'.split():
    e=product_table(d).astype(int)-EX; out[d]=dict(ER=float((W*(e!=0)).sum()),bias=float((W*e).sum()),NMED=float((W*abs(e)).sum()/65025),rmse=float((W*e**2).sum()**.5)); 
print(json.dumps(out,indent=1)); json.dump(out,open('ops_big.json','w'))
