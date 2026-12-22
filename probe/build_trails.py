# Turns the pulled trails (probe/trails.py) into one GeoJSON file per part of the country, ready for:
#   tippecanoe -o hike_X.pmtiles -l data -Z8 -z12 -P --drop-smallest-as-needed --simplification=4 --no-tile-size-limit hike_X.geojsonl
# Run in the folder holding trails.*.jsonl.gz. Step 1 keeps what people may walk; step 2 splits it by region.
import gzip,json,glob,collections,re
Y=lambda v: str(v or '')[:1].upper()=='Y'
N=lambda v: str(v or '')[:1].upper()=='N'
short={'U.S. Forest Service':'Forest Service','Bureau of Land Management':'BLM','U.S. Fish and Wildlife Service':'Fish and Wildlife Service'}
nat={'NRT':'National Recreation Trail','NST':'National Scenic Trail','NHT':'National Historic Trail'}
kept=0;drop=collections.Counter();names=0;az=0;desig=collections.Counter();season=collections.Counter()
seen=set()
with open('hike.geojsonl','w') as o:
    for fn in sorted(glob.glob('*.gz')):
        for l in gzip.open(fn,'rt'):
            g=json.loads(l);p=g['properties']
            if p.get('trailtype')!='Terra Trail': drop['snow or water']+=1;continue
            h=p.get('hikerpedestrian'); motor=any(Y(p.get(k)) for k in('motorcycle','ohvover50inches','ohvisorunder50inches'))
            if N(h): drop['no hiking']+=1;continue
            if not Y(h) and motor: drop['motor only']+=1;continue
            geo=json.dumps(g['geometry'],separators=(',',':'))
            if geo in seen: drop['same line twice']+=1;continue
            seen.add(geo)
            name=(p.get('name') or p.get('maplabel') or '').strip()
            num=(p.get('trailnumber') or '').strip()
            if name.isupper(): name=name.title().replace("'S","'s")
            if not name: name='Trail '+num if num else ''
            uses=[]
            if Y(h): uses.append('hiking')
            if Y(p.get('bicycle')): uses.append('bikes')
            if Y(p.get('packsaddle')): uses.append('horses')
            if motor: uses.append('motor vehicles')
            bits=[]
            if uses: s='For '+', '.join(uses); bits.append(s)
            else: bits.append('Allowed uses not listed')
            who=p.get('sourceoriginator'); who=short.get(who,who)
            if who: bits.append(who)
            d=p.get('nationaltraildesignation'); desig[d]+=1; season[p.get('seasonopen')]+=1
            for k,v in nat.items():
                if d and k in d: bits.append(v);break
            q={'info':'. '.join(bits)}
            if name: q['name']=name;names+=1
            c=g['geometry']['coordinates']; c=c[0] if g['geometry']['type']=='LineString' else c[0][0]
            if -114.9<c[0]<-109 and 31.3<c[1]<37: az+=1
            o.write('{"type":"Feature","properties":%s,"geometry":%s}\n'%(json.dumps(q,separators=(',',':')),geo)); kept+=1
print(kept,dict(drop),'named',names,'AZ',az); print(desig.most_common(8)); print(season.most_common(6))

import json
# file: west, south, east, north. A trail goes in the region its first point is in.
R={'hike_southwest':(-126,24,-102,37),'hike_mountain':(-114,37,-102,50),'hike_northwest':(-126,37,-114,50),'hike_central':(-102,24,-83,50),'hike_east':(-83,24,-66,50)}
out={k:open(k+'.geojsonl','w') for k in list(R)+['hike_alaska','hike_hawaii']}
import collections; n=collections.Counter(); lost=0
def first(c):
    while isinstance(c[0],list): c=c[0]
    return c
for l in open('hike.geojsonl'):
    x,y=first(json.loads(l)['geometry']['coordinates'])[:2]
    k=next((k for k,b in R.items() if b[0]<=x<b[2] and b[1]<=y<b[3]),None)
    if not k: k='hike_alaska' if y>50 else 'hike_hawaii' if x<-150 else None
    if not k: lost+=1; continue
    out[k].write(l); n[k]+=1
print(n,'outside (Puerto Rico and so on)',lost)
