import json,re,sys,numpy as np,liberty,sta_power as sp
sp.UNC=0.5; lib=liberty.load('ng45.lib'); P=10.0
A=np.repeat(np.arange(256),256); B=np.tile(np.arange(256),256); r=np.random.default_rng(1).permutation(65536)
z=np.load('ops.npz'); W,X=z['w'],z['a']; E=A*B
ops=[('counting',np.append(A,0),np.append(B,0)),('swapped',np.append(B,0),np.append(A,0)),
     ('random',np.append(A[r],0),np.append(B[r],0)),('cnn',W,X)]
res={}; tabs={}
for c in ['1JFF','Y48','LM7','150Q','2AC','185Q','FTA','13QR']:
    d='Evo_'+c; js=json.load(open(d+'.plain.json')); top='Evo_Multiplier'; pt=js['modules'][top]['ports']
    for n in 'ab': pt[n]=pt.pop('data_'+n)
    pt['p']=pt.pop('product_s')
    nl=sp.Netlist(js,top,lib); t=nl.timing(P)
    nl.simulate(np.append(A,0),np.append(B,0)); T=nl.output_word('p')[1:].astype(np.int64).reshape(256,256); tabs[c]=T
    e=T.ravel()-E; hdr=open(f'evoapprox/mul8u_{c}.v').read()
    pub=dict(MAE=float(re.search(r'// MAE = ([\d.e]+)',hdr).group(1)),WCE=float(re.search(r'// WCE = ([\d.e]+)',hdr).group(1)))
    R=dict(area=nl.area,path=t['data_path'],ER=(e!=0).mean()*100,MED=abs(e).mean(),NMED=abs(e).mean()/65025,
           MRED=(abs(e[E>0])/E[E>0]).mean()*100,WCE=int(abs(e).max()),bias=e.mean(),over=(e>0).mean()*100,pub=pub)
    ec=T[W,X]-W*X; R.update(cnn_ER=(ec!=0).mean()*100,cnn_NMED=abs(ec).mean()/65025,cnn_bias=ec.mean())
    for nm,a,b in ops:
        nl.simulate(a,b); assert (nl.output_word('p')[1:]==T[a,b][:-1]).all(),(c,nm)
        R[nm]=nl.power(P)['total']*1e6
    res[c]=R; print(c,{k:(round(v,4) if isinstance(v,float) else v) for k,v in R.items()},flush=True)
json.dump(res,open('evo_power.json','w'),indent=1); np.savez('evo_tables.npz',**tabs)
