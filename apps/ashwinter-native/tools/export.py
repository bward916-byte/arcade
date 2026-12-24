import numpy as np, json, struct, sys, os, subprocess
import scipy.sparse as sp
exec(open('build.py').read().split("for ob,(p0,q0,rm,u,s) in XF.items(): print")[0])
OUTF = sys.argv[2] if len(sys.argv) > 2 else 'mh_body.bin'
CLS = {'Spine': 1, 'Spine1': 1, 'Spine2': 1, 'LeftShoulder': 1, 'RightShoulder': 1, 'LeftArm': 1, 'RightArm': 1, 'LeftForeArm': 1, 'RightForeArm': 1, 'Hips': 2, 'LeftUpLeg': 2, 'RightUpLeg': 2, 'LeftLeg': 2, 'RightLeg': 2, 'LeftFoot': 3, 'RightFoot': 3, 'LeftToeBase': 3, 'RightToeBase': 3}
def dom(d): return max(d.items(), key=lambda t: t[1])[0] if d else 'Hips'
ON = set((os.environ.get('LAYERS', 'shoes,trousers,top,rim,face,eyes,folds,drape,pupil')).split(','))   # which parts of the clothing are made
def xf(p, o):
    p0, q0, rm, u, s = XF[o]; dd = p - p0; al = dd.dot(u) * u; dd = al * s + (dd - al); return q0 + rm @ dd

# ---------- the body as made: vertices, weights, triangles
nb = len(used); remap = {v: i for i, v in enumerate(used)}
Pb = np.array([out[v] for v in used]); BWb = [acc[v] for v in used]
TR = []
for f in F:
    ids = [remap[v] for v, _ in f]; TR.append((ids[0], ids[1], ids[2]))
    if len(ids) == 4: TR.append((ids[0], ids[2], ids[3]))
def wsum(names): return np.array([sum(d.get(n, 0) for n in names) for d in BWb])
Y = Pb @ upF
arm = {s: wsum([s + 'Arm', s + 'ForeArm', s + 'Hand']) for s in ('Left', 'Right')}
leg = {s: wsum([s + 'UpLeg', s + 'Leg', s + 'Foot', s + 'ToeBase']) for s in ('Left', 'Right')}
armish = np.maximum(arm['Left'], arm['Right']) > 0.5; legside = {s: leg[s] > 0.5 for s in leg}
def along(a, b): u = Q[b] - Q[a]; L = np.linalg.norm(u); return ((Pb - Q[a]) @ u) / L, L   # distance along a limb from its first joint, and its length
BIG = 1e3
# where each piece of clothing is: more than zero inside it, in the rig's own units (about a centimetre)
CUFF, ANKLE, SHOE = 0.88, 0.985, 0.80
waistY = Q['Spine'] @ upF + 1.0; hemY = Q['Hips'] @ upF - 4.0; neckY = Q['Neck'] @ upF + 1.2
sTop = np.minimum(np.where(wsum(['Neck', 'Head']) > 0.2, neckY - Y, BIG), np.where(armish, BIG, Y - hemY))   # the collar is a line round the neck only: a heavy shoulder may stand higher than it
sBot = np.where(armish, -BIG, waistY - Y); sShoe = np.full(nb, -BIG); tLeg = np.zeros(nb); tFore = np.zeros(nb)
for s in ('Left', 'Right'):
    d, L = along(s + 'ForeArm', s + 'Hand'); m = arm[s] > 0.5; sTop = np.where(m, np.minimum(sTop, CUFF * L - d), sTop); tFore = np.where(m, np.clip(d / L, 0, 1), tFore)
    d, L = along(s + 'Leg', s + 'Foot'); m = legside[s]; sBot = np.where(m, np.minimum(sBot, ANKLE * L - d), sBot); sShoe = np.where(m, d - SHOE * L, sShoe); tLeg = np.where(m, np.clip(d / L, 0, 1), tLeg)
toe = wsum(['LeftToeBase', 'RightToeBase'])
if 'top' not in ON: sTop[:] = -BIG
if 'trousers' not in ON: sBot[:] = -BIG
if 'shoes' not in ON: sShoe[:] = -BIG
sSkin = 2.5 - np.maximum(np.maximum(sTop, sBot), sShoe)   # skin is kept to a little way in under the edge of the clothes, and not made under the rest
if 'shoes' in ON: sSkin = np.minimum(sSkin, np.where(sShoe > -1.0, -1.0, BIG))   # no bare foot inside a shoe
FLD = np.stack([sTop, sBot, sShoe, sSkin, tFore, tLeg, Y, armish.astype(float), toe], 1)

# ---------- cutting the triangles along those lines, so a collar, a cuff or a hem is a clean line and not the edge of the mesh
REC = [{i: 1.0} for i in range(nb)]; FV_ = [FLD[i] for i in range(nb)]; cache = {}
def cut(a, b, k):
    key = (min(a, b), max(a, b), k)
    if key in cache: return cache[key]
    fa, fb = FV_[a][k], FV_[b][k]; t = fa / (fa - fb); r = {}
    for i, w in REC[a].items(): r[i] = r.get(i, 0) + w * (1 - t)
    for i, w in REC[b].items(): r[i] = r.get(i, 0) + w * t
    REC.append(r); FV_.append(FV_[a] * (1 - t) + FV_[b] * t); FV_[-1][k] = 0.0; cache[key] = len(REC) - 1; return cache[key]
def clip(tris, k):
    res = []
    for t in tris:
        ins = [FV_[v][k] > 0 for v in t]; n = sum(ins)
        if n == 3: res.append(t)
        elif n == 1:
            i = ins.index(True); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; res.append((a, cut(a, b, k), cut(a, c, k)))
        elif n == 2:
            i = ins.index(False); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; ab, ac = cut(a, b, k), cut(a, c, k); res.append((ab, b, c)); res.append((ab, c, ac))
    return res
LAY = [('skin', 3, 0), ('top', 0, 1), ('bot', 1, 2), ('shoe', 2, 3)]
layers = {}
for name, k, mat in LAY:
    tr = clip(TR, k)
    if name == 'shoe': tr = [t for t in tr if max(FV_[v][8] for v in t) < 0.5]   # the toes go inside a toe cap, made below
    layers[name] = tr
FVA = np.array(FV_); nrec = len(REC)
rows, cols, vals = [], [], []
for r, d in enumerate(REC):
    for i, w in d.items(): rows.append(r); cols.append(i); vals.append(w)
RM = sp.csr_matrix((vals, (rows, cols)), shape=(nrec, nb))

# ---------- each layer gets vertices of its own, pushed out from the skin: loose where cloth hangs loose
fin_rec = []; fin_layer = []; fin_th = []; tris_by_mat = [[] for _ in range(10)]; LT = {}; rim_of = {}
def thick(name, f):
    tF, tL, y, ar = f[4], f[5], f[6], f[7]
    if name == 'top': return (0.8 + 0.5 * tF) if ar > 0.5 else 0.9 + 2.3 * np.clip((neckY - 14 - y) / max(1, neckY - 14 - hemY), 0, 1)   # close on the shoulders, hanging free by the hem
    if name == 'bot': return 1.15 + 1.9 * tL ** 1.3 + 0.5 * np.clip((waistY - 14 - y) / 20, 0, 1)   # a straight leg: clear of the calf and the ankle
    if name == 'shoe': return 0.9
    return 0.0
for name, k, mat in LAY:
    tr = layers[name]; ids = sorted({v for t in tr for v in t}); loc = {v: len(fin_rec) + j for j, v in enumerate(ids)}
    for v in ids: fin_rec.append(v); fin_layer.append(name); fin_th.append(thick(name, FVA[v]))
    T = np.array([[loc[v] for v in t] for t in tr]).reshape(-1, 3); LT[name] = T
    if name == 'skin':   # anything not yet made as clothing is still the colour of the cloth, painted on
        OFF = {1: 'top' not in ON, 2: 'trousers' not in ON, 3: 'shoes' not in ON}
        for t, tl in zip(tr, T):
            votes = {}
            for v in t: b = max(REC[v].items(), key=lambda q: q[1])[0]; c = CLS.get(dom(BWb[b]), 0); votes[c] = votes.get(c, 0) + 1
            c = max(votes.items(), key=lambda q: q[1])[0]; tris_by_mat[c if OFF.get(c, False) else 0].extend(tl.tolist())
    else: tris_by_mat[mat].extend(T.flatten().tolist())
    if name != 'skin' and 'rim' in ON and len(T):   # the cut edge gets a rim back to the skin, so a cuff or a hem has thickness
        E = {}
        for t in T:
            for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): E[(min(a, b), max(a, b))] = E.get((min(a, b), max(a, b)), 0) + 1
        for (a, b), n in E.items():
            if n != 1: continue
            if name == 'shoe' and max(FVA[fin_rec[a]][8], FVA[fin_rec[b]][8]) > 0.15: continue   # the open front of the shoe is closed by its toe cap
            for v in (a, b):
                if v not in rim_of: rim_of[v] = len(fin_rec); fin_rec.append(fin_rec[v]); fin_layer.append('rim'); fin_th.append(0.05)
            a2, b2 = rim_of[a], rim_of[b]; tris_by_mat[mat].extend([a, b, b2, a, b2, a2, b, a, b2, b2, a, a2])
fin_rec = np.array(fin_rec); fin_th = np.array(fin_th); nfin = len(fin_rec)
if 'belt' in ON and 'trousers' in ON:   # a belt: the top band of the trousers in the dark leather of the shoes
    T = LT['bot']; yv = FVA[fin_rec[T]][:, :, 6]; ar = FVA[fin_rec[T]][:, :, 7].max(1); isb = (yv.min(1) > waistY - 2.6) & (ar < 0.5)
    keep = T[~isb].flatten().tolist(); belt = T[isb].flatten().tolist(); cur = tris_by_mat[2]; n0 = len(LT['bot']) * 3
    tris_by_mat[2] = keep + cur[n0:]; tris_by_mat[8].extend(belt)
    for v in set(belt): fin_th[v] += 0.35
def adjacency(T, n):
    r = np.concatenate([T[:, 0], T[:, 1], T[:, 1], T[:, 2], T[:, 2], T[:, 0]]); c = np.concatenate([T[:, 1], T[:, 0], T[:, 2], T[:, 1], T[:, 0], T[:, 2]])
    A = sp.csr_matrix((np.ones(len(r)), (r, c)), shape=(n, n)); A.data[:] = 1; d = np.asarray(A.sum(1)).ravel(); d[d == 0] = 1
    return sp.diags(1 / d) @ A
SM = {name: adjacency(LT[name], nfin) for name in ('top', 'bot', 'shoe') if len(LT[name])}
ITER = {'top': 3, 'bot': 3, 'shoe': 4}
def normals(P, tris):
    N = np.zeros_like(P); t = np.array(tris).reshape(-1, 3); n = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]])
    for k in range(3): np.add.at(N, t[:, k], n)
    return N / np.maximum(1e-9, np.linalg.norm(N, axis=1))[:, None]
lay = np.array(fin_layer)
# cloth creases: long soft folds across the elbow and the knee and down the hanging shirt, the same on every body of this shape
rng = np.random.default_rng(11)
def folds(P0):
    f = FVA[fin_rec]; y = f[:, 6]; w = np.zeros(len(P0))
    if 'folds' not in ON: return w
    top = lay == 'top'; bot = lay == 'bot'
    w += top * (f[:, 7] > 0.5) * 0.35 * np.sin(f[:, 4] * 22 + (P0 @ lf) * 0.4) * np.exp(-((f[:, 4] - 0.1) / 0.25) ** 2)   # round the elbow
    ang = np.arctan2((P0 - Q['Spine']) @ lf, (P0 - Q['Spine']) @ fwF)
    w += top * (f[:, 7] < 0.5) * 0.5 * np.sin(ang * 7 + y * 0.05) * np.clip((neckY - 22 - y) / 22, 0, 1)   # hanging in soft folds from the chest to the hem
    w += bot * 0.4 * np.sin(f[:, 5] * 26 + (P0 @ fwF) * 0.5) * np.exp(-((f[:, 5] - 0.05) / 0.2) ** 2)   # behind the knee
    w += bot * 0.45 * np.sin(y * 1.1 + (P0 @ lf) * 0.5) * np.clip((f[:, 5] - 0.6) / 0.4, 0, 1)   # bunched at the ankle
    return w
def geom(basePos):
    P = RM @ basePos; P = P[fin_rec]
    for name, A in SM.items():
        m = lay == name
        for _ in range(ITER[name]): P2 = A @ P; P[m] = 0.5 * P[m] + 0.5 * P2[m]
    alltris = np.concatenate([LT[n] for n in LT if len(LT[n])]); N = normals(P, alltris)
    drape = 0.0
    if 'drape' in ON:   # a shirt hangs from the fullest part of the chest or belly: it does not follow the body back in underneath
        drape = (lay == 'top') * (FVA[fin_rec][:, 7] < 0.5) * 3.8 * np.clip(-(N @ upF) - 0.04, 0, 0.8)
    P = P + N * (fin_th + folds(P) + drape)[:, None]
    for v, r in rim_of.items(): P[r] = (RM @ basePos)[fin_rec[r]] + N[v] * 0.05
    N = normals(P, alltris)
    for v, r in rim_of.items(): N[r] = N[v]
    return P, N
P, N = geom(Pb)
BW = []
for r in fin_rec:
    d = {}
    for i, w in REC[r].items():
        for o, ww in BWb[i].items(): d[o] = d.get(o, 0) + w * ww
    BW.append(d)
P = list(P); N = list(N)

# ---------- pieces made whole: the fronts and soles of the shoes, and the eyes
def add_mesh(V, T, w, mat):
    base = len(P); c = np.mean(V, 0)
    for v in V: P.append(np.array(v)); n = np.array(v) - c; N.append(n / max(1e-9, np.linalg.norm(n))); BW.append(dict(w(np.array(v))) if callable(w) else dict(w))
    for t in T: tris_by_mat[mat].extend([base + t[0], base + t[1], base + t[2]])
def ellipsoid(c, ax, n1=8, n2=14, floor=None):
    V = []; T = []
    for i in range(n1 + 1):
        th = np.pi * i / n1
        for j in range(n2):
            ph = 2 * np.pi * j / n2; p = c + ax[0] * np.sin(th) * np.cos(ph) + ax[1] * np.cos(th) + ax[2] * np.sin(th) * np.sin(ph)
            if floor is not None and p @ upF < floor: p = p + upF * (floor - p @ upF)
            V.append(p)
    for i in range(n1):
        for j in range(n2): a = i * n2 + j; b = i * n2 + (j + 1) % n2; T.append((a, b, a + n2)); T.append((b, b + n2, a + n2))
    return V, T
if 'shoes' in ON:
    for s in ('Left', 'Right'):
        fm = legside[s] & (sShoe > 0); foot = Pb[fm]; ground = (foot @ upF).min() - 0.2
        ank, tb, te = Q[s + 'Foot'], Q[s + 'ToeBase'], Q[s + 'Toe_End']; fwd = te - ank; fwd = fwd - upF * (fwd @ upF); fwd /= np.linalg.norm(fwd); side = np.cross(upF, fwd)
        f = (foot - ank) @ fwd; sd = (foot - ank) @ side; back, front = f.min() - 0.6, f.max() + 1.0; ft = (tb - ank) @ fwd
        tz = foot[f > ft]; half = (np.abs((tz - ank) @ side).max() if len(tz) else 4.5) + 0.9; cs = (sd[f > ft].max() + sd[f > ft].min()) / 2 if len(tz) else 0
        hgt = ((tz @ upF).max() - ground if len(tz) else 4.0) + 0.6; c0f = ft + 0.25 * (front - ft); cl = (front - c0f) + 0.3
        cc = ank + fwd * c0f + side * cs; cc = cc + upF * (ground + 0.4 - cc @ upF)
        V, T = ellipsoid(cc, [side * (half - 0.3), upF * hgt, fwd * cl], floor=ground + 0.3); add_mesh(V, T, {s + 'ToeBase': 1.0}, 3)   # the toe cap
        heelY = (foot[f < back + 0.35 * (front - back)] @ upF).min() + 0.5   # the foot slopes down to the toes: the sole is a wedge, thick under the heel
        V = []; T = []; M = 18; smid = (sd.max() + sd.min()) / 2; shalf = (sd.max() - sd.min()) / 2 + 1.0   # the sole: a slab the shape of the foot, heel to toe
        for lv in (0, 1):
            for j in range(M):
                a = 2 * np.pi * j / M; ff = (back + front) / 2 + np.cos(a) * (front - back) / 2 * 1.02; u01 = np.clip((ff - back) / (front - back), 0, 1); wd = shalf * (0.78 + 0.22 * np.clip(u01 * 1.6, 0, 1)); pp = ank + fwd * ff + side * (smid + np.sin(a) * wd)
                yy = ground - 1.0 if lv == 0 else ground + 0.5 + (0.9 if u01 < 0.3 else 0); V.append(pp + upF * (yy - pp @ upF))   # under the foot from heel to ball, then flat under the toes
        for j in range(M): a, b = j, (j + 1) % M; T += [(a, b, a + M), (b, b + M, a + M)]
        V.append(np.mean(V[:M], 0)); V.append(np.mean(V[M:], 0))
        for j in range(M): a, b = j, (j + 1) % M; T += [(2 * M, b, a), (2 * M + 1, a + M, b + M)]
        add_mesh(V, T, lambda p, s=s, ft=ft, ank=ank, fwd=fwd: {s + 'ToeBase': 1.0} if (p - ank) @ fwd > ft else {s + 'Foot': 1.0}, 8)
EYE = 1.6 if 'eyes' in ON else 1.25
for s_ in ['L', 'R']:
    c = xf(ghd('eye.' + s_), 'Head') + (fwF * 0.15 if 'eyes' in ON else 0); base = len(P); n1, n2 = (16, 24) if 'pupil' in ON else (10, 14)
    for i in range(n1 + 1):
        th = np.pi * i / n1
        for j in range(n2):
            ph = 2 * np.pi * j / n2; d = np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)]); d = d[0] * lf + d[1] * upF + d[2] * fwF; P.append(c + d * EYE); N.append(d); BW.append({'Head': 1})
    for i in range(n1):
        for j in range(n2):
            a = base + i * n2 + j; b = base + i * n2 + (j + 1) % n2; cc = a + n2; dd = b + n2; mid = (P[a] + P[dd]) / 2 - c; fwdness = (mid / np.linalg.norm(mid)).dot(fwF)
            m = 5 if fwdness > (0.80 if 'eyes' in ON else 0.82) else 4
            if 'pupil' in ON and fwdness > 0.955: m = 9   # the dark of the eye, in the middle of the colour
            tris_by_mat[m].extend((a, cc, b)); tris_by_mat[m].extend((b, cc, dd))
P = np.array(P); N = np.array(N)

# ---------- the face: lips and eyebrows as colours of their own, found from the muscles MakeHuman hangs them on
if 'face' in ON:
    Wm = json.load(open(MH + 'rigs/default_weights.mhw'))['weights']; lipw = np.zeros(nb); brow = np.zeros(nb, bool)
    for b, lst in Wm.items():
        if b.startswith('oris') and b[4:6] in ('01', '02', '03', '04', '05', '06', '07'):
            for vi, w in lst:
                if vi in remap: lipw[remap[vi]] += w
    hl = Q['Head']; eyeL = xf(ghd('eye.L'), 'Head'); eyeR = xf(ghd('eye.R'), 'Head'); ey = (eyeL @ upF + eyeR @ upF) / 2
    X = Pb @ lf; Zf = Pb @ fwF; mouth = Pb[lipw > 0.6]
    if len(mouth):
        my = np.median(mouth @ upF); mx = np.median(mouth @ lf); lip = (lipw > 0.55) & (np.abs(Y - my) < 1.25) & (np.abs(X - mx) < 3.3)
    else: lip = np.zeros(nb, bool)
    for e in (eyeL, eyeR):
        dx = (X - e @ lf) * (1 if e @ lf > hl @ lf else -1) - 0.4; dy = Y - (ey + 2.55 + 0.35 * np.cos(dx / 3.4 * np.pi / 2)); brow |= (np.abs(dx) < 2.5) & (np.abs(dy) < 0.85) & (Zf > e @ fwF - 1.0)
    T = LT['skin']; rr = fin_rec[T]; ok = (rr < nb).all(1); rb = np.where(rr < nb, rr, 0)
    isl = ok & lip[rb].all(1); isb = ok & brow[rb].all(1) & ~isl
    face = {tuple(t) for t in T[isl | isb].tolist()}; old0 = np.array(tris_by_mat[0]).reshape(-1, 3).tolist(); tris_by_mat[0] = [v for t in old0 if tuple(t) not in face for v in t]; tris_by_mat[6] = T[isl].flatten().tolist(); tris_by_mat[7] = T[isb].flatten().tolist()

# ---------- shade kept in the cloth: a little darker in the folds and where two things meet, lighter on what stands proud
SH = np.ones(len(P))
if 'folds' in ON:
    fw_ = folds(P[:nfin]); SH[:nfin] = np.clip(1 + fw_ * 0.28, 0.72, 1.12)
    f = FVA[fin_rec]; SH[:nfin] *= np.where(lay == 'top', 1 - 0.18 * np.exp(-np.abs(f[:, 0]) / 1.2), 1) * np.where(lay == 'bot', 1 - 0.18 * np.exp(-np.abs(f[:, 1]) / 1.2), 1)   # a darker line along a hem
mats = tris_by_mat
bi = np.zeros((len(P), 4), np.uint16); bwt = np.zeros((len(P), 4), np.float32)
for i, d in enumerate(BW):
    e = sorted(d.items(), key=lambda t: -t[1])[:4]; tot = sum(w for _, w in e) or 1
    for k, (o, w) in enumerate(e): bi[i, k] = idx[o]; bwt[i, k] = w / tot
# hair fit: the cranium in the head bone's own space
Hb = bind[idx['Head']]; Rh = Hb[:3, :3]
cr = np.array([Rh.T @ (Pb[i] - Hb[:3, 3]) for i in range(nb) if BWb[i].get('Head', 0) > 0.9])
top = cr[cr[:, 1] > cr[:, 1].max() - 11]
c0 = (top.max(0) + top.min(0)) / 2; hr = (top.max(0) - top.min(0)) / 2
cy = top[:, 1].max() - hr[0] * 1.15; ry = top[:, 1].max() - cy; rx = hr[0]; rz = hr[2]; cz = c0[2]
k = np.max(((top[:, 0]) / rx) ** 2 + ((top[:, 1] - cy) / ry) ** 2 + ((top[:, 2] - cz) / rz) ** 2) ** 0.5 * 1.05
rx *= k; ry *= k; rz *= k
# where the face is, for a close picture of it: the middle of the eyes and the chin, in the head bone's space
eyemid = Rh.T @ ((xf(ghd('eye.L'), 'Head') + xf(ghd('eye.R'), 'Head')) / 2 - Hb[:3, 3])
with open(OUTF, 'wb') as fo:
    fo.write(b'MHB2'); fo.write(struct.pack('<II', len(P), len(mats))); fo.write(struct.pack('<' + 'I' * len(mats), *[len(m) for m in mats]))
    fo.write(struct.pack('<5f', rx, ry, rz, cy, cz)); fo.write(struct.pack('<3f', *eyemid))
    fo.write(P.astype('<f4').tobytes()); fo.write(N.astype('<f4').tobytes()); fo.write(bi.astype('<u2').tobytes()); fo.write(bwt.astype('<f4').tobytes()); fo.write(SH.astype('<f4').tobytes())
    for m in mats: fo.write(np.array(m, '<u4').tobytes())
# breast size, for women: two shape changes each person gets some of; the shirt goes with them
morphs = []
if SPEC['g'] == 'female' and not os.environ.get('POS_OUT'):
    for cup in ['maxcup', 'mincup']:
        spc = dict(SPEC); ex = dict(SPEC.get('extra', {})); ex['breast/female-young-averagemuscle-averageweight-%s-averagefirmness.target' % cup] = 1.0; spc['extra'] = ex
        env = dict(os.environ); env['POS_OUT'] = '/tmp/morph.npy'; subprocess.run(['python3', 'build.py', json.dumps(spc)], env=env, check=True, capture_output=True)
        o2 = np.load('/tmp/morph.npy'); P2, _ = geom(np.array([o2[v] for v in used])); d = P2 - P[:nfin]; ids = np.where(np.linalg.norm(d, axis=1) > 1e-3)[0]
        morphs.append((ids, d[ids]))
with open(OUTF, 'ab') as fo:
    fo.write(struct.pack('<I', len(morphs)))
    for ids, d in morphs: fo.write(struct.pack('<I', len(ids))); fo.write(ids.astype('<u4').tobytes()); fo.write(d.astype('<f4').tobytes())
print('verts', len(P), 'tris', [len(m) // 3 for m in mats], 'morphs', [len(m[0]) for m in morphs])
