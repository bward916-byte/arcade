const fs=require('fs');const s=fs.readFileSync('/home/claude/arcade/ashwinter/index.html','utf8');
function grab(start,end){const i=s.indexOf(start);const j=s.indexOf(end,i);return s.slice(i,j+end.length);}
const L=eval('('+grab('const LOCATIONS = [','\n];').replace('const LOCATIONS = ','').replace(/;$/,'')+')');
const N=eval('('+grab('const NEW_AREAS = [','\n];').replace('const NEW_AREAS = ','').replace(/;$/,'')+')');
let rt=grab('const ROADS = [',']];'); const R=eval('('+rt.replace('const ROADS = ','').replace(/;$/,'')+')');
for(const a of N){L.splice(L.length-1,0,a);for(const [to,o] of a.roads)R.push(o?[a.id,to,o]:[a.id,to]);}
let ct=grab('const CAMP_TOWN = {','] } };'); const C=eval('('+ct.replace('const CAMP_TOWN = ','').replace(/;$/,'')+')');
const q=x=>JSON.stringify(x);
const road=r=>`Road(a: ${q(r[0])}, b: ${q(r[1])}, why: ${q((r[2]||{}).why||'')}, need: ${q((r[2]||{}).need||'')}, odd: ${!!(r[2]||{}).odd}, flag: ${q((r[2]||{}).flag||'')})`;
let o='// Generated from the web game: places, roads and each campaign\'s town.\nimport CoreGraphics\n\nlet PLACES: [Place] = [\n';
for(const l of L){ if(!l.loot||l.id[0]==='_')continue; o+=`  Place(id: ${q(l.id)}, name: ${q(l.name)}, x: ${l.x}, y: ${l.y}, danger: ${l.danger}, floors: ${l.floors||1}, loot: ${q(l.loot)}),\n`; }
o+=']\n\nlet ROADS_ASH: [Road] = [\n'+R.map(r=>'  '+road(r)).join(',\n')+'\n]\n\nstruct Town { let name: String; let pos: [String: CGPoint]; let roads: [Road] }\nlet TOWNS: [String: Town] = [\n';
o+=Object.entries(C).map(([k,t])=>`  ${q(k)}: Town(name: ${q(t.town)}, pos: [${Object.entries(t.places).map(([id,p])=>`${q(id)}: CGPoint(x: ${p[0]}, y: ${p[1]})`).join(', ')}], roads: [\n${t.roads.map(r=>'    '+road(r)).join(',\n')}\n  ])`).join(',\n')+'\n]\n';
fs.writeFileSync("Sources/Data.swift",o); console.log(L.length,R.length,Object.keys(C));
