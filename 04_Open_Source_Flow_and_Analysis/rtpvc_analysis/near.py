import os
"""Score error of beats close to the exact-design Se80 threshold, and accuracy at that fixed threshold."""
import numpy as np,json
THR=json.load(open(os.environ.get('RTPVC','../../02_RealTime_PVC_Framework')+'/artifacts/thresholds.json')); out={}
for ds in ('ds2','incart'):
    z=np.load(ds+'.npz');S=z['S'].astype(float);e=S[:,0];sd=e.std();t=THR['AA']['Se80']
    for w in (.1,.25,.5):
        n=abs(e-t)<w*sd; r={'n':int(n.sum())}
        for j,d in enumerate(z['D']):
            x=(e-S[:,j])[n]/sd; r[str(d)]=[round(x.mean(),3),round(x.std(),3)]
        out[f'{ds}_{w}']=r; print(ds,w,r)
json.dump(out,open('near.json','w'))
