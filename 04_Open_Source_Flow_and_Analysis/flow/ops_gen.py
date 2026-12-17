import os
import sys,numpy as np
R=os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'); sys.path.insert(0,R)
from rtpvc.model import *
P=load_params(R+'/artifacts/pvcnet_int8.npz'); eng=IntEngine(P,'AA')
z=np.load('../results/ds2.npz'); RE=z['R']; rng=np.random.default_rng(1); W=[];A=[]
for r in dict.fromkeys(RE):
    k=rng.choice(np.flatnonzero(RE==r)); b,rr=z['beat'][k],z['rr'][k]; rec=[]
    def mul(w,a,_T=eng.T):
        w,a=np.broadcast_arrays(w,a); rec.append((np.abs(w).ravel(),np.abs(a).ravel())); p=_T[np.abs(w),np.abs(a)]; return np.where((w<0)^(a<0),-p,p)
    eng._mul=mul; assert eng.score(b,rr)==z['S'][k,0]
    w=np.concatenate([q[0] for q in rec]); a=np.concatenate([q[1] for q in rec]); assert len(w)==17064; W.append(w);A.append(a)
W=np.concatenate(W+[[0]]);A=np.concatenate(A+[[0]]); np.savez('ops.npz',w=W,a=A); print(len(W))
