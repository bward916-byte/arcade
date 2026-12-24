import json, math, numpy as np, sys
MH='/home/claude/mh/src/makehuman/data/'
RIG='/home/claude/arcade/apps/ashwinter-native/Art/hero_rig.json'
# --- base mesh
V=[];VT=[];F=[];grp=None
for ln in open(MH+'3dobjs/base.obj'):
    if ln.startswith('v '): V.append([float(x) for x in ln.split()[1:4]])
    elif ln.startswith('vt '): VT.append([float(x) for x in ln.split()[1:3]])
    elif ln.startswith('g '): grp=ln.split()[1]
    elif ln.startswith('f ') and grp=='body':
        F.append([tuple(int(t)-1 if t else -1 for t in (p.split('/')+[''])[:2]) for p in ln.split()[1:]])
V=np.array(V); VT=np.array(VT)
_S0=json.load(open(MH+'rigs/default.mhskel')); _J0={k:V[v].mean(axis=0) for k,v in _S0['joints'].items()}
_yN=_J0[_S0['bones']['neck01']['head']][1]; _yH=_J0[_S0['bones']['head']['head']][1]
BODYMASK=np.clip((_yH-V[:,1])/max(1e-6,_yH-_yN),0,1)   # 1 below the neck, 0 for the head
_W0=json.load(open(MH+'rigs/default_weights.mhw'))['weights']; _bw=np.zeros(len(V))
for _b in ['breast.L','breast.R']:
    for _vi,_w in _W0.get(_b,[]): _bw[_vi]=max(_bw[_vi],_w)
CHESTMASK=BODYMASK*np.clip(1-_bw*1.6,0,1)   # and the man's own flat chest
def target(name, w, mask=None):
    for ln in open(MH+'targets/'+name):
        if ln[0]=='#' or not ln.strip(): continue
        p=ln.split(); i=int(p[0]); V[i]+=w*(1 if mask is None else mask[i])*np.array([float(p[1]),float(p[2]),float(p[3])])
SPEC=json.loads(sys.argv[1]) if len(sys.argv)>1 else {"g":"male","w":{"averageweight":1},"m":"averagemuscle","a":"young"}
for wn,ww in SPEC['w'].items(): target('macrodetails/universal-%s-%s-%s-%s.target'%(SPEC['g'],SPEC['a'],SPEC['m'],wn),ww)
if SPEC.get('body')=='female':   # a man built on the woman's body, his own head, the chest flat and a little broader across the chest and shoulders
    for wn,ww in SPEC['w'].items(): target('macrodetails/universal-female-%s-%s-%s.target'%(SPEC['a'],SPEC['m'],wn),ww,CHESTMASK)
    for wn,ww in SPEC['w'].items():
        if wn!='averageweight': target('macrodetails/universal-male-%s-%s-%s.target'%(SPEC['a'],SPEC['m'],wn),ww,BODYMASK-CHESTMASK)   # his chest carries the weight too
for tn,tw in SPEC.get('extra',{}).items(): target(tn,tw,BODYMASK if SPEC.get('body') else None)
for r in ['african','asian','caucasian']: target('macrodetails/%s-%s-%s.target'%(r,SPEC['g'],SPEC['a']),1/3)
# --- skeleton joints
S=json.load(open(MH+'rigs/default.mhskel')); B=S['bones']
J={k:V[v].mean(axis=0) for k,v in S['joints'].items()}
def hd(b): return J[B[b]['head']]
def tl(b): return J[B[b]['tail']]
W=json.load(open(MH+'rigs/default_weights.mhw'))['weights']
EX={'root':'Hips','pelvis.L':'Hips','pelvis.R':'Hips','spine05':'Hips','spine04':'Spine','spine03':'Spine1','spine02':'Spine2','spine01':'Spine2','neck01':'Neck','neck02':'Neck','neck03':'Neck','head':'Head'}
for s,o in [('L','Left'),('R','Right')]:
    EX.update({'clavicle.'+s:o+'Shoulder','shoulder01.'+s:o+'Shoulder','upperarm01.'+s:o+'Arm','upperarm02.'+s:o+'Arm','lowerarm01.'+s:o+'ForeArm','lowerarm02.'+s:o+'ForeArm','wrist.'+s:o+'Hand',
      'upperleg01.'+s:o+'UpLeg','upperleg02.'+s:o+'UpLeg','lowerleg01.'+s:o+'Leg','lowerleg02.'+s:o+'Leg','foot.'+s:o+'Foot'})
def ours(b):
    c=b
    while c not in EX:
        if 'toe' in c: return ('Left' if c.endswith('.L') else 'Right')+'ToeBase'
        c=B[c]['parent']
    return EX[c]
# --- our rig, file space (same as FigBody bind)
R=json.load(open(RIG)); RB=R['bones']; names=[b['n'] for b in RB]; idx={n:i for i,n in enumerate(names)}
def qm(q):
    x,y,z,w=q; n=math.sqrt(x*x+y*y+z*z+w*w); x,y,z,w=x/n,y/n,z/n,w/n
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
bind=[]
for i,b in enumerate(RB):
    m=np.eye(4); m[:3,:3]=qm(R['rest'].get(b['n'],b['r'])); m[:3,3]=R['restHips'] if i==0 else b['t']
    bind.append(m if b['p']<0 else bind[b['p']]@m)
Q={n:bind[idx[n]][:3,3] for n in names}
# global frame
upF=Q['Head']-Q['Hips']; upF/=np.linalg.norm(upF); lf=Q['LeftArm']-Q['RightArm']; lf-=upF*lf.dot(upF); lf/=np.linalg.norm(lf); fwF=np.cross(lf,upF)
# MH: check left is +X
mleft=hd('upperarm01.L')-hd('upperarm01.R'); assert mleft[0]>0, mleft
Rg=np.stack([lf,upF,fwF],1)   # columns: where MH X,Y,Z go
# scale: foot (ankle) to head top
mh_h=tl('head')[1]-hd('foot.L')[1]; our_h=(Q['HeadTop_End']-Q['LeftFoot']).dot(upF)
sg=our_h/mh_h
def G(p): return Rg@(p*sg)
V2=np.array([G(p) for p in V]); JG={k:G(p) for k,p in J.items()}
def ghd(b): return JG[B[b]['head']]
def gtl(b): return JG[B[b]['tail']]
# segments: our bone -> (MH start, MH end, our start, our end)
CH=['Hips','Spine','Spine1','Spine2','Neck','Head']
cq=[Q[n] for n in CH]; cl=np.cumsum([0]+[np.linalg.norm(cq[i+1]-cq[i]) for i in range(5)]); fr_=cl/cl[-1]
MP=[ghd(b) for b in ['spine05','spine04','spine03','spine02','spine01','neck01','neck02','neck03','head']]
ml=np.cumsum([0]+[np.linalg.norm(MP[i+1]-MP[i]) for i in range(len(MP)-1)]); mt=ml/ml[-1]
def along(f):
    k=max(0,min(len(MP)-2,np.searchsorted(mt,f)-1)); a=(f-mt[k])/max(1e-9,mt[k+1]-mt[k]); return MP[k]+(MP[k+1]-MP[k])*a
MPH=MP+[gtl('head')]   # each joint of this rig's spine goes to the point of the made body's spine at the same height: no squashing, and the neck stays a neck
def at_h(h):
    ys=[p@upF for p in MPH]
    for k in range(len(MPH)-1):
        if ys[k]<=h<=ys[k+1]: t=(h-ys[k])/max(1e-9,ys[k+1]-ys[k]); return MPH[k]+(MPH[k+1]-MPH[k])*t
    return MPH[0] if h<ys[0] else MPH[-1]
foot_off=(hd('foot.L')*sg)@np.array([0,1,0])
CP=[at_h(Q[n]@upF - Q['LeftFoot']@upF + (Rg@(hd('foot.L')*sg))@upF) for n in CH]
SEG={CH[k]:(CP[k],CP[k+1],CH[k],CH[k+1]) for k in range(5)}
SEG['Head']=(ghd('head'),gtl('head'),'Head','HeadTop_End')
for s,o in [('L','Left'),('R','Right')]:
    SEG.update({o+'Shoulder':(ghd('clavicle.'+s),ghd('upperarm01.'+s),o+'Shoulder',o+'Arm'),o+'Arm':(ghd('upperarm01.'+s),ghd('lowerarm01.'+s),o+'Arm',o+'ForeArm'),
      o+'ForeArm':(ghd('lowerarm01.'+s),ghd('wrist.'+s),o+'ForeArm',o+'Hand'),o+'Hand':(ghd('wrist.'+s),gtl('finger3-3.'+s),o+'Hand',None),
      o+'UpLeg':(ghd('upperleg01.'+s),ghd('lowerleg01.'+s),o+'UpLeg',o+'Leg'),o+'Leg':(ghd('lowerleg01.'+s),ghd('foot.'+s),o+'Leg',o+'Foot'),
      o+'Foot':(ghd('foot.'+s),gtl('foot.'+s),o+'Foot',o+'ToeBase'),o+'ToeBase':(gtl('foot.'+s),gtl('toe3-3.'+s),o+'ToeBase',o+'Toe_End')})
def rotbetween(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a.dot(b)
    if np.linalg.norm(v)<1e-8: return np.eye(3)
    vx=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+vx+vx@vx*(1/(1+c))
XF={}
def mkxf(ob):
    p0,p1,q0n,q1n=SEG[ob]; q0=Q[q0n]
    if q1n is None: q1=q0+(Q[q0n]-Q[ob.replace('Hand','ForeArm')])*0.75
    else: q1=Q[q1n]
    rm=rotbetween(p1-p0,q1-q0) if ob!='Head' else rotbetween(gtl('head')-ghd('head'),q1-q0); u=(p1-p0)/np.linalg.norm(p1-p0); s=np.linalg.norm(q1-q0)/np.linalg.norm(p1-p0)
    if ob in ('Head','LeftFoot','RightFoot','LeftToeBase','RightToeBase'): s=1.0
    XF[ob]=(p0,q0,rm,u,s)
def xfp(p,o):
    p0,q0,rm,u,s=XF[o]; dd=p-p0; al=dd.dot(u)*u; dd=al*s+(dd-al); return q0+rm@dd
for ob in CH: mkxf(ob)
# neck and head stay upright as made, carried on from the chest: this rig's neck leans forward and is short
p0,q0,rm,u,s_=XF['Neck']; XF['Neck']=(p0,q0,np.eye(3),u,1.0)
XF['Head']=(CP[5],xfp(CP[5],'Neck'),np.eye(3),XF['Head'][3],1.0)
# arms and legs start where the made body's own shoulders and hips end up, not at this rig's: a woman keeps her narrower shoulders, and nobody shrugs
for s_,o in [('L','Left'),('R','Right')]:
    for top,par_,chain in [('upperarm01.'+s_,'Spine2',['Arm','ForeArm','Hand']),('upperleg01.'+s_,'Hips',['UpLeg','Leg','Foot','ToeBase','Toe_End'])]:
        d=xfp(ghd(top),par_)-Q[o+chain[0]]
        for c in chain: Q[o+c]=Q[o+c]+d
    Q[o+'Shoulder']=xfp(ghd('clavicle.'+s_),'Spine2')
for ob,(p0,p1,q0n,q1n) in SEG.items():
    if ob in CH: continue
    q0=Q[q0n]; 
    if q1n is None: q1=q0+(Q[q0n]-Q[ob.replace('Hand','ForeArm')])*0.75
    else: q1=Q[q1n]
    rm=rotbetween(p1-p0,q1-q0) if ob!='Head' else rotbetween(gtl('head')-ghd('head'),q1-q0); u=(p1-p0)/np.linalg.norm(p1-p0); s=np.linalg.norm(q1-q0)/np.linalg.norm(p1-p0)
    if ob in ('Head','LeftFoot','RightFoot','LeftToeBase','RightToeBase'): s=1.0
    XF[ob]=(p0,q0,rm,u,s)
# vertex weights in our bones
nV=len(V); acc=[dict() for _ in range(nV)]
for b,lst in W.items():
    o=ours(b)
    for vi,w in lst:
        if vi<nV: acc[vi][o]=acc[vi].get(o,0)+w
used=sorted({v for f in F for v,_ in f})
CHS=set(CH[:5])
def chainparam(p):
    best=(1e18,0)
    for k in range(5):
        a=CP[k]; b=CP[k+1]; d=b-a; t=max(0,min(1,(p-a).dot(d)/d.dot(d))); dist=np.linalg.norm(p-(a+d*t))
        if dist<best[0]: best=(dist,k+t)
    if (p-CP[0]).dot(CP[1]-CP[0])<0: return 0.0
    return best[1]
for vi in used:
    d=acc[vi]; ws=sum(w for o,w in d.items() if o in CHS)
    if ws<=0: continue
    for o in list(d):
        if o in CHS: del d[o]
    s_=chainparam(V2[vi]); k=int(min(4,max(0,np.floor(s_)))); fpart=s_-k
    # blend into the next bone near the joint at the top of this one, and the one below near its foot
    wk=1.0; up_=0; dn=0
    if fpart>0.7 and k<4: up_=(fpart-0.7)/0.6
    if fpart<0.3 and k>0: dn=(0.3-fpart)/0.6
    wk=1-up_-dn
    d[CH[k]]=d.get(CH[k],0)+ws*wk
    if up_: d[CH[k+1]]=d.get(CH[k+1],0)+ws*up_
    if dn: d[CH[k-1]]=d.get(CH[k-1],0)+ws*dn
def place():
    o_=np.zeros((nV,3))
    for vi in used:
        d=acc[vi]; tot=sum(d.values()) or 1; p=V2[vi]; acc_p=np.zeros(3)
        if not d: d={'Hips':1}; tot=1
        for o,w in d.items():
            p0,q0,rm,u,s=XF[o]; dd=p-p0; al=dd.dot(u)*u; dd=al*s+(dd-al)
            acc_p+=w/tot*(q0+rm@dd)
        o_[vi]=acc_p
    return o_
out=place()
# the feet stand flat as MakeHuman made them (this rig's foot bone slopes from the ankle to the ball, which had them on tiptoe),
# lifted the thickness of a sole off where the toes touched the ground before
for S in ('Left','Right'):
    fv=[vi for vi in used if acc[vi].get(S+'Foot',0)+acc[vi].get(S+'ToeBase',0)>0.5]; g0=min(out[vi]@upF for vi in fv)
    p0,q0,rm,u,s_=XF[S+'Foot']; XF[S+'Foot']=(p0,q0,np.eye(3),u,1.0)
    pt=SEG[S+'ToeBase'][0]; XF[S+'ToeBase']=(pt,q0+(pt-p0),np.eye(3),XF[S+'ToeBase'][3],1.0)
    o2=place(); lift=g0+1.0-min(o2[vi]@upF for vi in fv)
    XF[S+'Foot']=(p0,q0+upF*lift,np.eye(3),u,1.0); XF[S+'ToeBase']=(pt,q0+(pt-p0)+upF*lift,np.eye(3),XF[S+'ToeBase'][3],1.0)
out=place()
import os
np.save(os.environ.get('POS_OUT','/home/claude/mh/work/pos.npy'),out)
json.dump({'faces':F,'acc':[acc[i] for i in range(nV)]},open('/home/claude/mh/work/mesh.json','w'))
np.save('/home/claude/mh/work/vt.npy',VT)
np.save('/home/claude/mh/work/frame.npy',np.stack([lf,upF,fwF]))
print('verts used',len(used),'faces',len(F),'scale',sg, 'our height',our_h)
for ob,(p0,q0,rm,u,s) in XF.items(): print(ob, round(s,2))
Hb=bind[idx['Head']]; Rh=Hb[:3,:3]; print('head local axes in file: x',np.round(Rh.T@lf,2),' up',np.round(Rh.T@upF,2),' fwd',np.round(Rh.T@fwF,2))
hv=[vi for vi in used if acc[vi].get('Head',0)>0.9]
loc=np.array([Rh.T@(out[vi]-Hb[:3,3]) for vi in hv]); print('head local min',np.round(loc.min(0),2),'max',np.round(loc.max(0),2))
