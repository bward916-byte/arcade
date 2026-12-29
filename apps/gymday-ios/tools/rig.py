import json, struct, re, math, numpy as np
A="../Art/"
j=json.load(open(A+'hero_rig.json'))
names=[b['n'] for b in j['bones']]; parent=[b['p'] for b in j['bones']]
idx={n:i for i,n in enumerate(names)}
pos=[np.array(b['t'],float) for b in j['bones']]; pos[0]=np.array(j['restHips'],float)
def qn(q): q=np.array(q,float); return q/np.linalg.norm(q)
rest=[qn(j['rest'].get(b['n']) or b.get('r') or [0,0,0,1]) if (j['rest'].get(b['n']) or b.get('r')) else np.array([0,0,0,1.]) for b in j['bones']]
def qmul(a,b):
    ax,ay,az,aw=a; bx,by,bz,bw=b
    return np.array([aw*bx+ax*bw+ay*bz-az*by, aw*by-ax*bz+ay*bw+az*bx, aw*bz+ax*by-ay*bx+az*bw, aw*bw-ax*bx-ay*by-az*bz])
def qinv(q): return np.array([-q[0],-q[1],-q[2],q[3]])
def qrot(q,v):
    u=q[:3]; s=q[3]; return 2*np.dot(u,v)*u+(s*s-np.dot(u,u))*v+2*s*np.cross(u,v)
def qmat(q):
    return np.stack([qrot(q,np.array([1.,0,0])),qrot(q,np.array([0,1.,0])),qrot(q,np.array([0,0,1.]))],1)
def mat2q(m):
    t=m[0,0]+m[1,1]+m[2,2]
    if t>0:
        s=math.sqrt(t+1)*2; q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,s/4]
    elif m[0,0]>m[1,1] and m[0,0]>m[2,2]:
        s=math.sqrt(1+m[0,0]-m[1,1]-m[2,2])*2; q=[s/4,(m[0,1]+m[1,0])/s,(m[0,2]+m[2,0])/s,(m[2,1]-m[1,2])/s]
    elif m[1,1]>m[2,2]:
        s=math.sqrt(1+m[1,1]-m[0,0]-m[2,2])*2; q=[(m[0,1]+m[1,0])/s,s/4,(m[1,2]+m[2,1])/s,(m[0,2]-m[2,0])/s]
    else:
        s=math.sqrt(1+m[2,2]-m[0,0]-m[1,1])*2; q=[(m[0,2]+m[2,0])/s,(m[1,2]+m[2,1])/s,s/4,(m[1,0]-m[0,1])/s]
    return qn(q)
def arc(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); d=float(np.dot(a,b))
    if d>0.99999: return np.array([0,0,0,1.])
    if d<-0.99999:
        o=np.cross([1,0,0],a)
        if np.linalg.norm(o)<0.01: o=np.cross([0,0,1],a)
        o=o/np.linalg.norm(o); return np.array([o[0],o[1],o[2],0.])
    c=np.cross(a,b); return qn([c[0],c[1],c[2],1+d])
# rest world
Grest=[None]*len(names); Prest=[None]*len(names)
for i in range(len(names)):
    p=parent[i]
    if p<0: Grest[i]=rest[i]; Prest[i]=pos[i]
    else: Grest[i]=qmul(Grest[p],rest[i]); Prest[i]=Prest[p]+qrot(Grest[p],pos[i])
def rdir(a,b): v=Prest[idx[b]]-Prest[idx[a]]; return v/np.linalg.norm(v)
if __name__=='__main__':
    for n in names: print(n, np.round(Prest[idx[n]],1))
    for a,b in [('Hips','Neck'),('Head','HeadTop_End'),('LeftArm','LeftForeArm'),('LeftForeArm','LeftHand'),('LeftUpLeg','LeftLeg'),('LeftLeg','LeftFoot'),('LeftFoot','LeftToeBase')]: print(a,b,np.round(rdir(a,b),3))
