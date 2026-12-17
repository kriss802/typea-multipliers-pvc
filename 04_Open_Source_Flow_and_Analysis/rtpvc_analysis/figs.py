import os
import sys,json,numpy as np,matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
sys.path.insert(0,os.environ.get('RTPVC','../../02_RealTime_PVC_Framework'))
from rtpvc.multipliers import product_table
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':9,'axes.grid':True,'grid.alpha':.3,'axes.spines.top':False,'axes.spines.right':False,'axes.axisbelow':True})
C={'X1':'#c0392b','X2':'#2e86c1','X3':'#27ae60'}; LS={'X1':'-','X2':'--','X3':'-.'}
E=np.outer(np.arange(256),np.arange(256))
f,(a,b)=plt.subplots(1,2,figsize=(7.2,2.8))
lut={'X1':87,'X2':92,'X3':96}
for d in C:
    ed=np.sort(np.abs(product_table(d).astype(int)-E).ravel()); u,c=np.unique(ed,return_counts=True)
    a.step(np.r_[u,6000],np.r_[c.cumsum(),65536]/65536,where='post',color=C[d],ls=LS[d],lw=1.6,label=d)
    n=ed.mean()/65025; b.plot(lut[d],n,'o',color=C[d],ms=7); b.annotate(f'{d} (ER {100*(ed>0).mean():.1f} %)',(lut[d],n),xytext=(7,5),textcoords='offset points',fontsize=8.5)
a.set_xscale('symlog',linthresh=8); a.set_xticks([0,10,100,1000]); a.set_xticklabels(['0','10','100','1000']); a.set_xlim(0,6000); a.set_ylim(.65,1.005)
a.set_xlabel('Error distance'); a.set_ylabel('Cumulative fraction of pairs'); a.legend(frameon=False,loc='lower right'); a.set_title('(a) Error distance, all 65,536 pairs',fontsize=9)
b.set_yscale('log'); b.set_ylim(1.5e-4,8e-3); b.set_xlim(85,102); b.set_xticks([85,90,95,100]); b.set_yticks([2e-4,5e-4,1e-3,2e-3,5e-3]); b.set_yticklabels(['0.0002','0.0005','0.001','0.002','0.005']); b.minorticks_off(); b.set_xlabel('LUTs (Zynq-7020)'); b.set_ylabel('NMED'); b.set_title('(b) Resource use against error',fontsize=9)
f.tight_layout(); f.savefig('fig2.png',dpi=400); print('fig2',f.get_size_inches()*400)
z=np.load('ds2.npz'); S=z['S']; D=list(z['D']); sd=S[:,0].std()
f,a=plt.subplots(figsize=(7.2,2.9))
col=['#c0392b']*3+['#6c5ca8']*3
for i,d in enumerate(D[1:]):
    x=(S[:,0]-S[:,D.index(d)])/sd; q=np.percentile(x,[5,25,50,75,95]); 
    bp=a.bxp([dict(med=q[2],q1=q[1],q3=q[3],whislo=q[0],whishi=q[4],mean=x.mean())],positions=[i],widths=.5,showfliers=False,showmeans=True,patch_artist=True,
      boxprops=dict(facecolor=col[i],alpha=.35,edgecolor=col[i]),medianprops=dict(color=col[i],lw=2),whiskerprops=dict(color=col[i]),capprops=dict(color=col[i]),meanprops=dict(marker='D',mfc='white',mec='#222',ms=4.5))
a.axhline(0,color='#222',lw=.8); a.set_xticks(range(6)); a.set_xticklabels(D[1:]); a.set_ylabel('Exact − approximate score\n(SD of the exact score)'); a.grid(axis='x',visible=False)
f.tight_layout(); f.savefig('fig7.png',dpi=400)
