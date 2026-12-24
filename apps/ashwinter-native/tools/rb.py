import numpy as np, struct, sys, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.collections import PolyCollection
fr=np.load('frame.npy'); lf,up,fw=fr
COL=[(0.82,0.62,0.5),(0.35,0.5,0.35),(0.22,0.24,0.3),(0.3,0.2,0.12),(0.95,0.95,0.92),(0.2,0.3,0.4),(0.62,0.33,0.3),(0.15,0.1,0.08),(0.12,0.1,0.09),(0.02,0.02,0.02)]
def load(fn):
    d=open(fn,'rb').read(); o=4; nV,nM=struct.unpack_from('<II',d,o); o+=8; lens=struct.unpack_from('<%dI'%nM,d,o); o+=4*nM; o+=20+(12 if d[:4]==b'MHB2' else 0)
    P=np.frombuffer(d,'<f4',nV*3,o).reshape(-1,3); o+=nV*12; o+=nV*12; o+=nV*8; o+=nV*16+(nV*4 if d[:4]==b'MHB2' else 0)
    mats=[]
    for l in lens: mats.append(np.frombuffer(d,'<u4',l,o).reshape(-1,3)); o+=l*4
    return P,mats
def view(ax,P,mats,right,depth,crop=None):
    polys=[];cols=[];zs=[]; L=np.array([0.3,0.5,0.8]); L/=np.linalg.norm(L)
    for mi,T in enumerate(mats):
        for t in T:
            pts=P[t]; n=np.cross(pts[1]-pts[0],pts[2]-pts[0]); nn=np.linalg.norm(n)
            if nn<1e-9: continue
            n/=nn; nv=np.array([n@right,n@up,n@depth])
            if nv[2]<0: continue
            sh=0.3+0.7*max(0,nv@L); polys.append(np.stack([pts@right,pts@up],1)); cols.append(tuple(c*sh for c in COL[mi])); zs.append((pts@depth).mean())
    o=np.argsort(zs); ax.add_collection(PolyCollection([polys[i] for i in o],facecolors=[cols[i] for i in o],edgecolors='none'))
    ax.set_aspect('equal'); ax.autoscale(); ax.axis('off')
    if crop: 
        yl=ax.get_ylim(); ax.set_ylim(yl[0]+(yl[1]-yl[0])*crop[0], yl[0]+(yl[1]-yl[0])*crop[1])
if __name__=='__main__':
    fns=sys.argv[2].split(','); crop=eval(sys.argv[3]) if len(sys.argv)>3 else None
    fig,axs=plt.subplots(1,2*len(fns),figsize=(4.2*2*len(fns),8 if not crop else 5))
    for k,fn in enumerate(fns):
        P,mats=load(fn); view(axs[2*k],P,mats,-lf,fw,crop); view(axs[2*k+1],P,mats,fw,lf,crop)
    plt.subplots_adjust(0,0,1,1,0,0); plt.savefig(sys.argv[1],dpi=70,facecolor='#444')
