import numpy as np, json, struct, sys
exec(open('build.py').read().split("for ob,(p0,q0,rm,u,s) in XF.items(): print")[0])
OUTF=sys.argv[2] if len(sys.argv)>2 else 'mh_body.bin'
def xf(p,o):
    p0,q0,rm,u,s=XF[o]; dd=p-p0; al=dd.dot(u)*u; dd=al*s+(dd-al); return q0+rm@dd
# eyes: spheres at the eye bones, white with a dark iris facing forward
eyes=[]
for s_ in ['L','R']:
    c=xf(ghd('eye.'+s_),'Head'); eyes.append(c)
# remap vertices
remap={v:i for i,v in enumerate(used)}; P=[out[v] for v in used]; BW=[acc[v] for v in used]
CLS={'Spine':1,'Spine1':1,'Spine2':1,'LeftShoulder':1,'RightShoulder':1,'LeftArm':1,'RightArm':1,'LeftForeArm':1,'RightForeArm':1,
     'Hips':2,'LeftUpLeg':2,'RightUpLeg':2,'LeftLeg':2,'RightLeg':2,'LeftFoot':3,'RightFoot':3,'LeftToeBase':3,'RightToeBase':3}
def dom(d): return max(d.items(), key=lambda t:t[1])[0] if d else 'Hips'
mats=[[] for _ in range(6)]
COLLAR=1.2
for f in F:
    ids=[remap[v] for v,_ in f]; votes={}
    for v,_ in f: c=CLS.get(dom(acc[v]),0); votes[c]=votes.get(c,0)+1
    c=max(votes.items(), key=lambda t:t[1])[0]
    fc=np.mean([out[v] for v,_ in f],axis=0); dn=dom(acc[f[0][0]])
    if dn in ('Neck','Spine2','LeftShoulder','RightShoulder','Head') and c in (0,1): c=1 if (fc-Q['Neck'])@upF < COLLAR else 0   # the collar follows one line round the neck, not the mesh
    tris=[(ids[0],ids[1],ids[2])]+([(ids[0],ids[2],ids[3])] if len(ids)==4 else [])
    for t in tris: mats[c].extend(t)
# eye spheres
for c in eyes:
    r=1.25; base=len(P); n1,n2=10,14
    for i in range(n1+1):
        th=np.pi*i/n1
        for j in range(n2):
            ph=2*np.pi*j/n2; d=np.array([np.sin(th)*np.cos(ph), np.cos(th), np.sin(th)*np.sin(ph)])
            d=d[0]*lf+d[1]*upF+d[2]*fwF; P.append(c+d*r); BW.append({'Head':1})
    for i in range(n1):
        for j in range(n2):
            a=base+i*n2+j; b=base+i*n2+(j+1)%n2; cc=a+n2; dd=b+n2
            mid=(P[a]+P[dd])/2-c; fwdness=(mid/np.linalg.norm(mid)).dot(fwF)
            m=5 if fwdness>0.82 else 4
            mats[m].extend((a,cc,b)); mats[m].extend((b,cc,dd))
P=np.array(P)
# normals (area weighted)
N=np.zeros_like(P)
for m in mats:
    t=np.array(m).reshape(-1,3); a,b,c=P[t[:,0]],P[t[:,1]],P[t[:,2]]; n=np.cross(b-a,c-a)
    for k in range(3): np.add.at(N,t[:,k],n)
N/=np.maximum(1e-9,np.linalg.norm(N,axis=1))[:,None]
# orientation check: normals should point outward; flip all if most face inward relative to the centre line
cen=np.array([P[:,0].mean(),0,0])
bi=np.zeros((len(P),4),np.uint16); bwt=np.zeros((len(P),4),np.float32)
for i,d in enumerate(BW):
    e=sorted(d.items(), key=lambda t:-t[1])[:4]; tot=sum(w for _,w in e) or 1
    for k,(o,w) in enumerate(e): bi[i,k]=idx[o]; bwt[i,k]=w/tot
# hair fit: the cranium in the head bone's own space
Hb=bind[idx['Head']]; Rh=Hb[:3,:3]
cr=np.array([Rh.T@(P[i]-Hb[:3,3]) for i in range(len(used)) if BW[i].get('Head',0)>0.9])
top=cr[cr[:,1]>cr[:,1].max()-11]   # the crown and sides of the skull, above the ears
c0=(top.max(0)+top.min(0))/2; hr=(top.max(0)-top.min(0))/2; hr[1]=top[:,1].max()-(cr[:,1].max()-11)*0+0.0
cy=top[:,1].max()-hr[0]*1.15; ry=top[:,1].max()-cy; rx=hr[0]; rz=hr[2]; cz=c0[2]
k=np.max(((top[:,0])/rx)**2+((top[:,1]-cy)/ry)**2+((top[:,2]-cz)/rz)**2)**0.5*1.05   # every point of the scalp inside, with a little room for hair
rx*=k; ry*=k; rz*=k
print('hair fit rx ry rz cy cz', [round(float(v),2) for v in (rx,ry,rz,cy,cz)])
with open(OUTF,'wb') as fo:
    fo.write(b'MHB1'); fo.write(struct.pack('<II',len(P),len(mats))); fo.write(struct.pack('<'+'I'*len(mats),*[len(m) for m in mats]))
    fo.write(struct.pack('<5f',rx,ry,rz,cy,cz))
    fo.write(P.astype('<f4').tobytes()); fo.write(N.astype('<f4').tobytes()); fo.write(bi.astype('<u2').tobytes()); fo.write(bwt.astype('<f4').tobytes())
    for m in mats: fo.write(np.array(m,'<u4').tobytes())
# breast size, for women: two shape changes each person gets some of
import subprocess, os
morphs=[]
if SPEC['g']=='female':
    for cup in ['maxcup','mincup']:
        sp=dict(SPEC); ex=dict(SPEC.get('extra',{})); ex['breast/female-young-averagemuscle-averageweight-%s-averagefirmness.target'%cup]=1.0; sp['extra']=ex
        env=dict(os.environ); env['POS_OUT']='/tmp/morph.npy'; subprocess.run(['python3','build.py',json.dumps(sp)],env=env,check=True,capture_output=True)
        o2=np.load('/tmp/morph.npy'); d=np.array([o2[v]-out[v] for v in used]); ids=np.where(np.linalg.norm(d,axis=1)>1e-3)[0]
        morphs.append((ids,d[ids]))
with open(OUTF,'ab') as fo:
    fo.write(struct.pack('<I',len(morphs)))
    for ids,d in morphs: fo.write(struct.pack('<I',len(ids))); fo.write(ids.astype('<u4').tobytes()); fo.write(d.astype('<f4').tobytes())
print('verts',len(P),'tris',[len(m)//3 for m in mats],'morphs',[len(m[0]) for m in morphs])
