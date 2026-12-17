import os
import json,sys,numpy as np,liberty,sta_power as sp
sys.path.insert(0,os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'))
from rtpvc.multipliers import product_table
sp.UNC=0.5
lib=liberty.load('ng45.lib'); P=10.0
M={'Star':'EXACT','Exact_LUT':'EXACT','Exact_compressor':'AA','X1':'X1','X2':'X2','X3':'X3','VK':'VK','PAC1':'PAC1','PAC2':'PAC2'}
A=np.repeat(np.arange(256),256); B=np.tile(np.arange(256),256); r=np.random.default_rng(1).permutation(65536)
z=np.load('ops.npz')
ops=[('counting',np.append(A,0),np.append(B,0)),('swapped',np.append(B,0),np.append(A,0)),
     ('random',np.append(A[r],0),np.append(B[r],0)),('cnn',z['w'],z['a'])]
res={}
for d,m in M.items():
    js=json.load(open(d+'.plain.json')); top=[k for k in js['modules'] if 'Multiplier' in k][0]
    pt=js['modules'][top]['ports']
    for n in 'ab': pt[n]=pt.pop('d_'+n if 'd_'+n in pt else 'data_'+n)
    q=[k for k in pt if k.startswith('product')][0]; pt['p']=pt.pop(q)
    nl=sp.Netlist(js,top,lib); t=nl.timing(P); res[d]=dict(area=nl.area,path=t['data_path'],cells=len(nl.cells))
    T=product_table(m).astype(int)
    for nm,a,b in ops:
        nl.simulate(a,b); assert (nl.output_word('p')[1:]==T[a,b][:-1]).all(),(d,nm)
        res[d][nm]=nl.power(P)['total']*1e6
    print(d,{k:round(v,3) for k,v in res[d].items()},flush=True)
json.dump(res,open('power_ab.json','w'),indent=1)
