// ---------- the last stand: the gang holds a whole town, and you shoot them out of its windows. Tap a gunman before he fires; leave the townsfolk be
const GALB=[['mansion',3,-360],['saloon',4,-152],['hall',3,40],['store',3,214],['bank',3,384]];
const GWAVE=[{n:8,max:2,aim:2.5,gap:[.7,1.3]},{n:12,max:3,aim:2,gap:[.5,1]},{n:16,max:4,aim:1.6,gap:[.35,.8]}];
function galSlots(){const out=[];for(const [key,lvl,x] of GALB){const sp=sprite(key,lvl);for(const w of sp.wins)if(w.w>=12&&w.h>=14)out.push({x:x+w.x,y:w.y,w:w.w,h:w.h,win:true});
    if(key==='saloon'||key==='store'||key==='bank')for(const dx of [-.28,.28])out.push({x:x+(sp.bx1-sp.bx0)*dx-8,y:-sp.top-21,w:16,h:21,roof:true});}
  for(const bxx of [-262,-50,128,300])out.push({x:bxx-8,y:-33,w:16,h:29,cover:true,bx:bxx});return out;}
function startGallery(){const fit=Math.min(1.06,(W/S)/960);G.mode='gallery';G.gal={slots:galSlots(),tg:[],wave:0,left:GWAVE[0].n,queue:GWAVE[0].n,spawnT:1.6,hearts:5,ammo:6,reload:0,t:0,banner:2.6,broken:[],boss:null,bossHp:6,zoom:fit,hint:7,over:0,kills:0};
  P.x=40;P.vx=0;P.face=1;P.posse=false;G.cam.x=0;G.cam.tz=fit;T.raiders=[];document.body.classList.add('gal');}
function endGallery(){document.body.classList.remove('gal');G.gal=null;G.cam.tz=1;}
function galSpawn(kind){const g=G.gal,free=g.slots.filter(s=>!g.tg.some(t=>t.slot===s));if(!free.length)return null;const sl=kind==='boss'?pick(free.filter(s=>s.win||s.roof)):pick(free),w=GWAVE[Math.min(g.wave,2)];
  const t={slot:sl,kind,t:0,up:0,state:'rise',aim:kind==='boss'?1.25:kind==='inn'?2.2:w.aim*rnd(.85,1.15),seed:Math.random()*99};g.tg.push(t);return t;}
function galleryTap(px,py){const g=G.gal;if(!g||g.over||g.banner>1.2||G.cine)return;const s=S*G.cam.zoom,wx=G.cam.x+(px-W/2)/s,wy=(py-GY)/s;
  if(g.reload>0)return;if(g.ammo<=0){g.reload=1.1;tone(300,.05,'square',.05);return;}g.ammo--;P.face=wx>P.x?1:-1;P.aimDir=P.face;P.aimT=.3;G.cam.shake=Math.max(G.cam.shake,1.4);
  const mx=P.x+P.face*16,my=-58;T.fx.push({k:'tracer',x:mx,y:my,tx:wx,ty:wy,t:0,max:.08});puff(mx,my,'flash');puff(mx,my,'gsmoke',2);T.muz={x:mx,y:my,t:.07};SFX.shot(1);
  let hit=null;for(const t of g.tg){if(t.state!=='rise'&&t.state!=='aim')continue;const sl=t.slot;if(wx>sl.x-9&&wx<sl.x+sl.w+9&&wy>sl.y-9&&wy<sl.y+sl.h+9){hit=t;break;}}
  const sl2=g.slots.find(sl=>sl.win&&wx>sl.x&&wx<sl.x+sl.w&&wy>sl.y&&wy<sl.y+sl.h);if(sl2&&!g.broken.includes(sl2)){g.broken.push(sl2);burst(.22,5200,'highpass',.2,.6);for(let i=0;i<8;i++)T.parts.push({x:wx,y:wy,kind:'chip',t:0,vx:rnd(-50,50),vy:rnd(-60,20),max:rnd(.5,.9),s:rnd(1.2,2.4),g:260,rot:rnd(6),glass:1});}
  if(!hit){puff(wx,wy,'chip',3);puff(wx,wy,'dust',1);if(g.ammo<=0)g.reload=1.1;return;}
  if(hit.kind==='inn'){hit.state='gone';g.hearts--;SFX.hurt();say('That was one of the townsfolk','idle');G.cam.shake=6;}
  else if(hit.kind==='boss'){g.bossHp--;hit.state='hit';hit.t=0;SFX.hurt();puff(wx,wy,'chip',6);if(g.bossHp<=0){g.over=1;G.slow=.25;after(1.6,()=>{G.slow=1;finalWon();});}}
  else{hit.state='hit';hit.t=0;g.left--;g.kills++;puff(wx,wy,'chip',5);tone(220,.12,'square',.08,.5);T.fx.push({k:'hat',x:hit.slot.x+hit.slot.w/2,y:hit.slot.y+2,vx:rnd(-40,40),vy:-rnd(70,120),t:0,max:1.4,col:'#2a2622',rot:rnd(6)});}
  if(g.ammo<=0)g.reload=1.1;if(g.hearts<=0)galFail();}
function galFail(){const g=G.gal;if(g.over)return;g.over=2;SFX.lose();G.fade=1.6;after(1.3,()=>{if(!G.gal)return;const w=g.wave;g.tg=[];g.hearts=5;g.ammo=6;g.reload=0;g.over=0;g.banner=2.6;g.spawnT=1.8;if(w<3){g.left=g.queue=GWAVE[w].n;}else{g.bossHp=6;g.boss=null;}say('Driven back. Go again','raid');});}
function galleryTick(dt){const g=G.gal;if(!g)return;g.t+=dt;if(g.hint>0)g.hint-=dt;if(g.banner>0)g.banner-=dt;if(g.reload>0){g.reload-=dt;if(g.reload<=0){g.ammo=6;SFX.slot();}}
  if(g.over||G.cine)return;
  for(let i=g.tg.length-1;i>=0;i--){const t=g.tg[i];t.t+=dt;
    if(t.state==='rise'){t.up=Math.min(1,t.up+dt*4.5);if(t.up>=1){t.state='aim';t.t=0;}}
    else if(t.state==='aim'){if(t.t>=t.aim){if(t.kind==='inn'){t.state='gone';}else{// he fires
          const sl=t.slot,sxx=sl.x+sl.w/2,syy=sl.y+sl.h*.55;T.fx.push({k:'tracer',x:sxx,y:syy,tx:P.x,ty:-46,t:0,max:.09});puff(sxx,syy,'flash');T.muz={x:sxx,y:syy,t:.08};SFX.shot(.7);g.hearts--;P.hurt=.5;G.cam.shake=7;SFX.hurt();puff(P.x,-40,'dust',5);
          t.state='gone';if(t.kind==='out')g.queue++;if(g.hearts<=0){galFail();return;}}}}
    else if(t.state==='hit'){t.up=Math.max(0,t.up-dt*5);if(t.t>.35){if(t.kind==='boss'&&g.bossHp>0)g.boss=null;g.tg.splice(i,1);}}
    else{t.up=Math.max(0,t.up-dt*5);if(t.up<=0){if(t.kind==='boss')g.boss=null;g.tg.splice(i,1);}}}
  if(g.banner>.6)return;
  if(g.wave<3){const w=GWAVE[g.wave];g.spawnT-=dt;const live=g.tg.filter(t=>t.kind==='out'&&(t.state==='rise'||t.state==='aim')).length;
    if(g.spawnT<=0&&live<w.max&&g.queue>0){g.spawnT=rnd(w.gap[0],w.gap[1]);if(Math.random()<.16&&!g.tg.some(t=>t.kind==='inn'))galSpawn('inn');else if(galSpawn('out'))g.queue--;}
    if(g.left<=0&&!g.tg.some(t=>t.kind==='out')){g.wave++;g.tg=[];g.banner=2.8;g.hearts=Math.min(5,g.hearts+1);SFX.done();if(g.wave<3){g.left=g.queue=GWAVE[g.wave].n;g.spawnT=1.4;}else{g.spawnT=1.6;SFX.bell();}}}
  else{g.spawnT-=dt;if(!g.boss&&g.spawnT<=0){g.boss=galSpawn('boss');g.spawnT=rnd(.5,.9);if(Math.random()<.5&&!g.tg.some(t=>t.kind==='inn'))galSpawn('inn');}}
}
function finalWon(){const tw=TOWNS[T.i];endGallery();T.won=true;for(const t of G.towns)t.won=true;G.mode='play';SFX.win();T.fwT=22;T.tod=.6;save();
  G.cine={steps:[{d:1.2,x:0,z:1},{d:5,x:0,z:1,cap:tw.boss+' is finished.',big:1},{d:5.5,x:0,z:1,cap:'The line is open from end to end. They will say you built it.',card:'story_victory'}],i:0,t:0,done(){showWon(true);}};}
// a figure in a window: a gunman with his kerchief up and a rifle on you, a townsman with his hands in the air, or the Colonel himself
function drawBust(c,t){const sl=t.slot,cx=sl.x+sl.w/2,by=sl.y+sl.h,k=sm(t.up),aimK=t.state==='aim'&&t.kind!=='inn'?clamp(t.t/t.aim,0,1):0,sc=t.kind==='boss'?1.12:1;
  c.save();c.beginPath();c.rect(sl.x-(sl.win?0:4),sl.y-(sl.win?0:6),sl.w+(sl.win?0:8),sl.h+(sl.win?0:6));c.clip();if(sl.win){c.fillStyle='#120c0a';c.fillRect(sl.x,sl.y,sl.w,sl.h);}
  c.translate(cx,by+(1-k)*20+(t.state==='hit'?t.t*30:0));c.scale(sc,sc);if(t.state==='hit')c.rotate(t.t*2.2*(t.seed>50?1:-1));
  if(t.kind==='inn'){const fem=t.seed>45;c.fillStyle=fem?'#8a6a9a':'#d9c9a3';c.fillRect(-5,-9,10,9);c.fillStyle='#e0b088';c.beginPath();c.arc(0,-12.4,3.6,0,TAU);c.fill();for(const sx2 of [-7.4,7.4]){c.strokeStyle=fem?'#8a6a9a':'#d9c9a3';c.lineWidth=2.4;c.lineCap='round';c.beginPath();c.moveTo(sx2*.6,-7);c.lineTo(sx2,-13+Math.sin(G.t*9+t.seed)*.8);c.stroke();c.fillStyle='#e0b088';c.beginPath();c.arc(sx2,-15+Math.sin(G.t*9+t.seed)*.8,1.6,0,TAU);c.fill();}
    if(fem){c.fillStyle='#f1e8d2';c.beginPath();c.arc(0,-13.4,4.2,Math.PI*.95,Math.PI*2.05);c.fill();}else{c.fillStyle='#6a4a30';c.beginPath();c.arc(0,-13.6,3.6,Math.PI,0);c.fill();}c.fillStyle='#1c1410';c.fillRect(-1.8,-12.6,1,1);c.fillRect(.9,-12.6,1,1);}
  else{const boss=t.kind==='boss';c.fillStyle=boss?'#16131a':['#3a2a22','#4a3a2c','#2e2a28'][(t.seed|0)%3];c.beginPath();c.moveTo(-6.4,0);c.lineTo(-5.6,-8);c.quadraticCurveTo(0,-10.6,5.6,-8);c.lineTo(6.4,0);c.fill();if(boss){c.fillStyle='#8a2420';c.fillRect(-5.8,-3,11.6,1.8);c.fillStyle='#c8a040';for(let q=0;q<3;q++)c.fillRect(-.6,-7.6+q*2.2,1.2,1.2);}
    c.fillStyle='#d0a078';c.beginPath();c.arc(0,-12.2,3.7,0,TAU);c.fill();c.fillStyle=boss?'#e8e4dc':'#8a2b22';c.beginPath();c.moveTo(-3.7,-11.6);c.lineTo(3.7,-11.6);c.lineTo(2.6,-7.6);c.lineTo(-2.6,-7.6);c.fill();c.fillStyle='#1c1410';c.fillRect(-2,-13.2,1.1,1);c.fillRect(.9,-13.2,1.1,1);c.fillRect(-2.6,-14.2,2,.6);c.fillRect(.6,-14.2,2,.6);
    c.fillStyle=boss?'#16131a':'#2a2622';c.beginPath();c.ellipse(0,-15.2,boss?8:6.8,1.6,0,0,TAU);c.fill();c.beginPath();c.moveTo(-3.4,-15.2);c.quadraticCurveTo(-3.6,-20.4,0,-20);c.quadraticCurveTo(3.6,-20.4,3.4,-15.2);c.fill();if(boss){c.fillStyle='#c8a040';c.fillRect(-3.4,-16.6,6.8,1);}
    // the rifle, coming round to bear on you
    const ang=lerp(.9,0,sm(aimK*1.6));c.save();c.translate(2.4,-6.4);c.rotate(ang);c.fillStyle='#5a3a22';c.fillRect(-4,-1.2,6,2.6);c.fillStyle='#2e2e34';c.fillRect(1,-1,7-aimK*3,1.8);c.fillStyle='#0c0a0a';c.beginPath();c.arc(8-aimK*3,0,1.2+aimK*.6,0,TAU);c.fill();c.restore();
    if(aimK>.62){const g2=(aimK-.62)/.38;c.fillStyle='rgba(255,250,220,'+g2+')';c.beginPath();for(let q=0;q<8;q++){const a2=q*TAU/8+G.t*4,rr=q%2?1:3+g2*4.5;c.lineTo(7.2+Math.cos(a2)*rr,-6.4+Math.sin(a2)*rr);}c.fill();}}
  c.restore();
  if(sl.win){c.fillStyle='rgba(180,210,240,.10)';c.fillRect(sl.x,sl.y,sl.w,sl.h);}
  if(t.state==='aim'&&t.kind!=='inn'&&aimK>.4){const g3=(aimK-.4)/.6;c.strokeStyle='rgba(255,70,50,'+(.35+.5*g3)+')';c.lineWidth=1.2;c.beginPath();c.arc(cx,sl.y+sl.h*.5,(sl.w*.5+9)*(1.5-g3*.5),0,TAU);c.stroke();}}
function drawGallery(c){setCam(c);const g=G.gal,K=bx(c);
  for(const [key,lvl,x] of GALB)stamp(c,sprite(key,lvl),x);
  for(const sl of (g?g.broken:T.galBroken||[])){c.fillStyle='rgba(10,8,8,.55)';c.fillRect(sl.x,sl.y,sl.w,sl.h);c.strokeStyle='rgba(230,240,250,.7)';c.lineWidth=.6;c.beginPath();const cx=sl.x+sl.w*.5,cy=sl.y+sl.h*.5;for(let q=0;q<7;q++){const a2=q*.9+sl.x;c.moveTo(cx,cy);c.lineTo(cx+Math.cos(a2)*sl.w*.6,cy+Math.sin(a2)*sl.h*.6);}c.stroke();}
  if(g){for(const t of g.tg)if(!t.slot.cover)drawBust(c,t);T.galBroken=g.broken;}
  for(const bxx of [-262,-50,128,300]){if(g)for(const t of g.tg)if(t.slot.cover&&t.slot.bx===bxx)drawBust(c,t);K.barrel(bxx-5);K.barrel(bxx+7,.9);K.crate(bxx-22,12);}
  if(SK.night>.2)for(const [key,lvl,x] of GALB){const sp=sprite(key,lvl);for(const w of sp.wins){if(w.v<.3)continue;c.fillStyle='rgba(255,196,96,'+(SK.night*.8)+')';c.fillRect(x+w.x,w.y,w.w,w.h);if(w.w>12)light(x+w.x+w.w/2,w.y+w.h/2,70,'#ffb45a',.7);}}}
function drawGalHud(c){const g=G.gal;if(!g)return;setScr(c);const u=clamp(W/820,.72,1.15),pad=10*u;c.textBaseline='middle';
  pill(c,pad,pad,5*22*u+14*u,30*u,'rgba(24,16,10,.72)');for(let i=0;i<5;i++){const hx=pad+18*u+i*22*u,hy=pad+15.5*u,r=6*u;c.fillStyle=i<g.hearts?'#e0452e':'rgba(248,236,200,.2)';c.beginPath();c.moveTo(hx,hy+r);c.bezierCurveTo(hx-r*1.9,hy-r*.2,hx-r*.9,hy-r*1.5,hx,hy-r*.5);c.bezierCurveTo(hx+r*.9,hy-r*1.5,hx+r*1.9,hy-r*.2,hx,hy+r);c.fill();}
  const lab=g.wave<3?'Wave '+(g.wave+1)+' of 3':TOWNS[T.i].boss;c.font='700 '+(13*u)+'px system-ui,sans-serif';const lw=c.measureText(lab).width+30*u,n=g.wave<3?g.left:g.bossHp,pw=n*9*u+14*u;pill(c,(W-lw-pw-6*u)/2,pad,lw,30*u,'rgba(24,16,10,.72)');c.fillStyle='#f8ecc8';c.textAlign='center';c.fillText(lab,(W-lw-pw-6*u)/2+lw/2,pad+15.5*u);
  if(n>0){const px0=(W-lw-pw-6*u)/2+lw+6*u;pill(c,px0,pad,pw,30*u,'rgba(24,16,10,.72)');for(let i=0;i<n;i++){c.fillStyle=g.wave<3?'#f8ecc8':'#e0452e';c.beginPath();c.arc(px0+11*u+i*9*u,pad+15*u,3*u,0,TAU);c.fill();}}
  // six in the cylinder, and the wait while you thumb in six more
  const bw2=6*18*u+22*u,bx0=(W-bw2)/2,by=H-44*u;pill(c,bx0,by,bw2,32*u,'rgba(24,16,10,.72)');for(let i=0;i<6;i++){const ax=bx0+20*u+i*18*u,ay=by+16*u;c.fillStyle=i<g.ammo?'#f2c84a':'rgba(248,236,200,.18)';c.beginPath();c.roundRect(ax-3.4*u,ay-8*u,6.8*u,16*u,3*u);c.fill();if(i<g.ammo){c.fillStyle='#b8862a';c.fillRect(ax-3.4*u,ay+3*u,6.8*u,2*u);}}
  if(g.reload>0){c.fillStyle='#ffd27a';c.beginPath();c.roundRect(bx0+8*u,by+27*u,(bw2-16*u)*(1-g.reload/1.1),3*u,1.5*u);c.fill();}
  if(g.banner>0){const a=clamp(g.banner/.4,0,1)*clamp((2.8-g.banner)/.3,0,1),txt=g.wave<3?'WAVE '+(g.wave+1):TOWNS[T.i].boss.toUpperCase();c.globalAlpha=a;c.textAlign='center';c.font=(38*u)+'px '+FONT;c.fillStyle='rgba(0,0,0,.6)';c.fillText(txt,W/2+2,H*.36+3);c.fillStyle='#ffe2a0';c.fillText(txt,W/2,H*.36);c.globalAlpha=1;}
  if(g.hint>0&&g.banner<=0){c.font='700 '+(13*u)+'px system-ui,sans-serif';const ht='Tap the gunmen before they fire. Leave the townsfolk be',hw2=c.measureText(ht).width+28*u;c.globalAlpha=clamp(g.hint,0,1);pill(c,(W-hw2)/2,pad+38*u,hw2,26*u,'rgba(24,16,10,.86)');c.fillStyle='#f8ecc8';c.textAlign='center';c.fillText(ht,W/2,pad+51.5*u);c.globalAlpha=1;}}
