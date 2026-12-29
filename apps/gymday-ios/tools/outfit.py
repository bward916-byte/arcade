# Turns the loose sweater and trousers each body comes in into gym wear:
# sleeves pulled in and cut to short sleeves, trouser legs pulled in to leggings.
import struct, sys, numpy as np
from rig import *
def load(path):
    d=open(path,'rb').read(); nV,nM=struct.unpack_from('<II',d,4); lens=struct.unpack_from('<%dI'%nM,d,12); o=12+4*nM
    head=d[:o]; extra=d[o:o+32]; o+=32
    P=np.frombuffer(d,dtype='<f4',count=nV*3,offset=o).reshape(-1,3).copy(); o+=nV*12
    N=d[o:o+nV*12]; o+=nV*12
    bi=np.frombuffer(d,dtype='<u2',count=nV*4,offset=o).reshape(-1,4); bib=d[o:o+nV*8]; o+=nV*8
    bw=np.frombuffer(d,dtype='<f4',count=nV*4,offset=o).reshape(-1,4); bwb=d[o:o+nV*16]; o+=nV*16
    sh=d[o:o+nV*4]; o+=nV*4
    mats=[]
    for l in lens: mats.append(np.frombuffer(d,dtype='<u4',count=l,offset=o).reshape(-1,3).copy()); o+=l*4
    tail=d[o:]; print('tail bytes',len(tail))
    return dict(tail=tail,nV=nV,nM=nM,extra=extra,P=P,N=N,bi=bi,bib=bib,bw=bw,bwb=bwb,sh=sh,mats=mats)
def save(m,path):
    out=b'MHB2'+struct.pack('<II',m['nV'],m['nM'])+struct.pack('<%dI'%m['nM'],*[x.size for x in m['mats']])+m['extra']
    out+=m['P'].astype('<f4').tobytes()+m['N']+m['bib']+m['bwb']+m['sh']
    for x in m['mats']: out+=x.astype('<u4').tobytes()
    out+=m['tail']
    open(path,'wb').write(out)
def weight_on(m,bones):
    ids=[idx[b] for b in bones]; w=np.zeros(m['nV'])
    for k in range(4): w+=np.where(np.isin(m['bi'][:,k],ids),m['bw'][:,k],0)
    return w
def pull(m,verts,a,b,keep_a,keep_b,w):
    """draw the chosen points in toward the line from bone a to bone b; keep_a / keep_b are how much width is kept at each end"""
    A=Prest[idx[a]]; B=Prest[idx[b]]; ax=B-A; L=np.linalg.norm(ax); ax/=L
    P=m['P']; rel=P[verts]-A; t=np.clip(rel@ax/L,0,1.15)
    foot=A+np.outer(t*L,ax); keep=keep_a+(keep_b-keep_a)*np.clip(t,0,1)
    k=1-(1-keep)*np.clip(w[verts],0,1)
    P[verts]=foot+(P[verts]-foot)*k[:,None]
def gym(m):
    top=np.unique(m['mats'][1]); bottom=np.unique(m['mats'][2])
    for side in ('Left','Right'):
        wU=weight_on(m,[side+'Arm']); wF=weight_on(m,[side+'ForeArm',side+'Hand'])
        pull(m,top,side+'Arm',side+'ForeArm',0.9,0.8,wU)
        pull(m,top,side+'ForeArm',side+'Hand',0.8,0.66,wF)
        wT=weight_on(m,[side+'UpLeg']); wS=weight_on(m,[side+'Leg',side+'Foot'])
        pull(m,bottom,side+'UpLeg',side+'Leg',0.93,0.86,wT)
        pull(m,bottom,side+'Leg',side+'Foot',0.86,0.74,wS)
    # short sleeves: the sleeve below the elbow becomes bare arm
    wF=weight_on(m,['LeftForeArm','LeftHand','RightForeArm','RightHand'])
    tri=m['mats'][1]; bare=(wF[tri]>0.5).all(1)
    m['mats'][0]=np.vstack([m['mats'][0],tri[bare]]); m['mats'][1]=tri[~bare]
    # the folds drawn into the sleeve do not belong on a bare arm
    sh=np.frombuffer(m['sh'],dtype='<f4').copy(); sh[np.unique(tri[bare])]=1.06; m['sh']=sh.astype('<f4').tobytes()
    return int(bare.sum())
if __name__=='__main__':
    for n in ['f','f_slim','f_heavy','m','m_slim','m_heavy']:
        src='/tmp/ash/src_%s.bin'%n; m=load(src); k=gym(m); save(m,'/tmp/fit3d/gym_%s.bin'%n); print(n,'sleeve triangles made bare',k)
