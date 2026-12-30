// ---------- small signs: every icon in the game is drawn here
function icon(c,name,x,y,s,col='#f4e6c0'){
  c.save();c.translate(x,y);c.scale(s/10,s/10);c.fillStyle=col;c.strokeStyle=col;c.lineWidth=1.8;c.lineCap='round';c.lineJoin='round';
  if(name==='coin'){c.fillStyle='#b8862a';c.beginPath();c.arc(0,0,9,0,TAU);c.fill();c.fillStyle='#f2c84a';c.beginPath();c.arc(0,0,7.4,0,TAU);c.fill();c.fillStyle='#fff0a8';c.beginPath();c.arc(-2.4,-2.6,2.6,0,TAU);c.fill();c.fillStyle='#b8862a';c.fillRect(-1,-4,2,8);}
  else if(name==='builder'||name==='hammer'){c.save();c.rotate(-.7);c.fillRect(-1.2,-6,2.4,15);c.fillRect(-6,-9,12,5);c.restore();}
  else if(name==='deputy'){c.beginPath();for(let i=0;i<10;i++){const a=i*Math.PI/5-Math.PI/2,r=i%2?4:9.5;c.lineTo(Math.cos(a)*r,Math.sin(a)*r);}c.fill();}
  else if(name==='rancher'){c.beginPath();c.ellipse(1,-3,7,4.5,-.3,0,TAU);c.stroke();c.beginPath();c.moveTo(-4,0);c.quadraticCurveTo(-8,5,-3,9);c.stroke();}
  else if(name==='idle'){c.beginPath();c.arc(0,-5,3.6,0,TAU);c.fill();c.beginPath();c.moveTo(-6,9);c.quadraticCurveTo(-6,0,0,0);c.quadraticCurveTo(6,0,6,9);c.fill();}
  else if(name==='build'){c.beginPath();c.moveTo(-9,0);c.lineTo(0,-9);c.lineTo(9,0);c.lineTo(6,0);c.lineTo(6,9);c.lineTo(-6,9);c.lineTo(-6,0);c.fill();}
  else if(name==='up'){c.beginPath();c.moveTo(0,-9);c.lineTo(8,0);c.lineTo(3,0);c.lineTo(3,9);c.lineTo(-3,9);c.lineTo(-3,0);c.lineTo(-8,0);c.fill();}
  else if(name==='posse'||name==='horse'){c.lineWidth=3.4;c.beginPath();c.arc(0,-1,6.5,Math.PI*.82,Math.PI*.18,false);c.stroke();}
  else if(name==='raid'){c.beginPath();c.arc(0,-2,7,0,TAU);c.fill();c.fillRect(-4,3,8,5);c.fillStyle='#2a1410';c.beginPath();c.arc(-3,-2,2,0,TAU);c.arc(3,-2,2,0,TAU);c.fill();}
  else if(name==='fire'){c.beginPath();c.moveTo(0,-10);c.quadraticCurveTo(9,-1,5,6);c.quadraticCurveTo(0,11,-5,6);c.quadraticCurveTo(-9,-1,-2,-3);c.quadraticCurveTo(-1,-6,0,-10);c.fill();}
  else if(name==='rail'){c.fillRect(-9,-5,18,2);c.fillRect(-9,3,18,2);for(let i=-7;i<8;i+=5)c.fillRect(i,-7,2,12);}
  else if(name==='moon'){c.beginPath();c.arc(0,0,8,0,TAU);c.fill();c.globalCompositeOperation='destination-out';c.beginPath();c.arc(4,-3,7,0,TAU);c.fill();}
  else if(name==='twister'){for(let i=0;i<4;i++)c.fillRect(-9+i*2.4,-8+i*4.6,18-i*4.8,2.6);}
  else if(name==='dust'){for(let i=0;i<3;i++){c.beginPath();c.moveTo(-9,-5+i*5);c.quadraticCurveTo(0,-9+i*5,9,-5+i*5);c.stroke();}}
  else if(name==='ufo'){c.beginPath();c.ellipse(0,1,9,3.4,0,0,TAU);c.fill();c.beginPath();c.arc(0,-1,4,Math.PI,0);c.fill();}
  else if(name==='church'){c.fillRect(-1.3,-9,2.6,18);c.fillRect(-6,-4,12,2.6);}
  else if(name==='cattle'){c.beginPath();c.ellipse(0,2,5,6,0,0,TAU);c.fill();c.beginPath();c.moveTo(-4,-2);c.quadraticCurveTo(-10,-4,-9,-9);c.moveTo(4,-2);c.quadraticCurveTo(10,-4,9,-9);c.stroke();}
  else if(name==='gun'){c.fillRect(-9,-5,15,4);c.fillRect(3,-5,6,2.4);c.save();c.translate(-6,-1);c.rotate(.25);c.fillRect(-2,0,5,9);c.restore();c.fillRect(-2,-1,3,3);}
  else if(name==='sun'){c.beginPath();c.arc(0,0,5,0,TAU);c.fill();for(let i=0;i<8;i++){const a=i*TAU/8;c.beginPath();c.moveTo(Math.cos(a)*7,Math.sin(a)*7);c.lineTo(Math.cos(a)*9.5,Math.sin(a)*9.5);c.stroke();}}
  c.restore();
}
const pill=(c,x,y,w,h,col)=>{c.fillStyle=col;c.beginPath();c.roundRect(x,y,w,h,h/2);c.fill();};
function coinAt(c,x,y,r,spin=0){const k=Math.abs(Math.cos(spin))*.85+.15;c.fillStyle='#8a6218';c.beginPath();c.ellipse(x,y+.6,r*k,r,0,0,TAU);c.fill();c.fillStyle='#f2c84a';c.beginPath();c.ellipse(x,y,r*k*.88,r*.88,0,0,TAU);c.fill();c.fillStyle='#fff3b0';c.beginPath();c.ellipse(x-r*.25*k,y-r*.3,r*.3*k,r*.3,0,0,TAU);c.fill();}
// ---------- everything that stands or moves on the street
const PLOOK={skin:'#d9a878',shirt:'#c9b68a',pant:'#3a3f52',hatc:'#3b2a1e',vest:'#5a3a22'};
function drawEntities(c){
  setCam(c);const hw=V.w/2/V.s+120,L=[];
  for(const p of T.people){if(Math.abs(p.x-V.cx)>hw)continue;L.push({z:p.perch?-50:p.z,f:()=>{
      if(p.job==='deputy'&&p.posse){drawHorse(c,{x:p.x,z:p.z,face:p.face,ph:p.ph,speed:p.speed||0,coat:p.coat||2,saddle:1,rider:riderOn(p.look,{badge:1,aim:p.pose==='aim'?0:null,long:1})});return;}
      if(p.job==='rancher'&&T.cows.length&&!p.stun&&p.pose!=='tip'){drawHorse(c,{x:p.x,z:p.z,face:p.face,ph:p.ph*.8,speed:p.moving?.3:0,coat:[4,2,5][p.id%3],saddle:1,rider:riderOn(p.look,{arm:p.pose==='lasso'?(G.t*.8)%1:0})});if(p.pose==='lasso'){c.strokeStyle='#d8c090';c.lineWidth=1;c.beginPath();c.ellipse(p.x+p.face*10,-76,11,4,G.t*8,0,TAU);c.stroke();}return;}
      p.z0=p.z;drawPerson(c,{x:p.x,z:p.perch?p.perch:p.z*(p.by<-3?0:1)+(p.by||0),face:p.face,ph:p.ph,moving:p.moving,look:p.look,pose:p.pose,run:p.run,tool:p.tool,badge:p.badge,aim:p.aim,noShadow:!!p.perch||p.by<-3});
      if(p.job==='drifter'&&!p.moving&&G.mode==='play'&&G.coins>0&&Math.abs(p.x-P.x)<260){const bb=Math.sin(G.t*4+p.x)*2;c.globalAlpha=.85;c.fillStyle='rgba(20,14,10,.6)';c.beginPath();c.arc(p.x,-50+bb,6,0,TAU);c.fill();coinAt(c,p.x,-50+bb,3.6);c.globalAlpha=1;}}});}
  for(const r of T.raiders){if(Math.abs(r.x-V.cx)>hw)continue;L.push({z:r.z,f:()=>{
      if(r.sniper&&!r.dead){if(r.hurt>0)c.globalAlpha=.6;drawPerson(c,{x:r.x,z:r.perch,face:r.face,ph:0,look:r.look,pose:r.pose,tool:'rifle',aim:r.aim||0,noShadow:true});c.globalAlpha=1;if(r.sn>1.1){const k=(r.sn-1.1)/1.1;c.strokeStyle='rgba(255,60,40,'+(.25+.5*k)+')';c.lineWidth=.8;c.setLineDash([5,4]);c.beginPath();c.moveTo(r.x+r.face*14,r.perch-26);c.lineTo(P.x,-44);c.stroke();c.setLineDash([]);c.fillStyle='rgba(255,250,220,'+k+')';c.beginPath();for(let q=0;q<8;q++){const a2=q*TAU/8+G.t*3,rr=q%2?1.2:4+k*4;c.lineTo(r.x+r.face*14+Math.cos(a2)*rr,r.perch-26+Math.sin(a2)*rr);}c.fill();}return;}
      if(r.guard&&!r.dead&&r.cv!==undefined){c.save();c.beginPath();c.rect(r.x-50,-100,100,100+r.z+1);c.clip();if(r.hurt>0)c.globalAlpha=.6;drawPerson(c,{x:r.x,z:r.z+(r.hidden?17:0),face:r.face,ph:r.ph,look:r.look,pose:r.hidden?'':r.pose,tool:r.dyn?null:'rifle',aim:0,noShadow:true});c.restore();drawCover(c,r.x+r.face*8,r.z+1,r.cv);return;}
      c.globalAlpha=r.dead?clamp(1-(r.deadT-2)/1.5,0,1):1;if(r.hurt>0&&!r.dead){c.globalAlpha=.6;}
      if(r.mounted&&!r.dead)drawHorse(c,{x:r.x,z:r.z,face:r.face,ph:r.ph,speed:r.moving?(r.state==='flee'?1.2:.8):0,coat:r.coat,saddle:1,scale:r.boss?1.12:1,rider:riderOn(r.look,{duster:r.boss?'#16131a':'#3a2a22',aim:r.pose==='aim'?0:null,long:1})});
      else drawPerson(c,{x:r.x,z:r.z,face:r.face,ph:r.ph,moving:r.moving,look:r.look,pose:r.dead?'down':r.pose,fall:r.dead&&!r.boss&&!r.duel?r.deadT/.4:undefined,tool:r.dead||r.type==='torch'||r.type==='dyn'?null:'rifle',aim:r.aim||0,run:r.type==='dyn'||r.state==='flee',scale:r.boss?1.15:1});
      if(r.type==='torch'&&!r.dead)light(r.x,-34,90,'#ff8a3a',.9);if(r.type==='dyn'&&!r.dead){c.fillStyle='#b8342c';c.fillRect(r.x+r.face*5,-22,3,8);if(Math.sin(G.t*30)>0){c.fillStyle='#ffe08a';c.fillRect(r.x+r.face*5+1,-25,1.5,3);}}
      c.globalAlpha=1;if(r.boss&&!r.dead&&!r.duel){c.fillStyle='rgba(0,0,0,.5)';c.fillRect(r.x-20,-88,40,4);c.fillStyle='#d8452e';c.fillRect(r.x-19.5,-87.5,39*clamp(r.hp/(16*(1+RK()*.22)),0,1),3);}}});}
  for(const cw of T.cows){if(cw.air&&!cw.lift)continue;if(Math.abs(cw.x-V.cx)>hw)continue;L.push({z:cw.z,f:()=>drawCow(c,{x:cw.x,z:cw.z-(cw.lift||0),face:cw.face,ph:cw.ph,moving:cw.moving,v:cw.v,graze:cw.graze,air:!!cw.lift,scale:cw.scale||1})});}
  for(const h of T.wild){if(Math.abs(h.x-V.cx)>hw)continue;L.push({z:h.z,f:()=>{drawHorse(c,{x:h.x,z:h.z,face:h.face,ph:h.ph,speed:h.speed,coat:h.coat});if(h.roped){c.strokeStyle='#d8c090';c.lineWidth=1.2;c.beginPath();c.moveTo(P.x,-52);c.quadraticCurveTo((P.x+h.x)/2,-30,h.x+h.face*24,-44);c.stroke();}}});}
  for(const g of T.ground){if(Math.abs(g.x-V.cx)>hw)continue;L.push({z:11,f:()=>{c.fillStyle='rgba(0,0,0,.25)';c.beginPath();c.ellipse(g.x,4.6,4,1.3,0,0,TAU);c.fill();coinAt(c,g.x,g.y+1,3.6,g.y<0?g.spin:.5);if(g.y>=0&&Math.sin(G.t*3+g.x)>.92){c.fillStyle='#fff';c.fillRect(g.x-3.5,-.6,7,.9);c.fillRect(g.x-.45,-3.2,.9,7);}}});}
  if(!isHide()&&SK.day&&!T.raiders.length&&T.wx.rain<.3){const b=T.b.store;if(b.lvl>0&&!b.build&&Math.abs(DEF.store.x-V.cx)<hw+200){const sp2=sprite('store',b.lvl),kx=DEF.store.x+sp2.bx1-34+Math.sin(G.t*.35)*9;L.push({z:-1,f:()=>drawPerson(c,{x:kx,z:-1,face:Math.cos(G.t*.35)>0?1:-1,ph:G.t*2,moving:false,look:{skin:'#d0a078',shirt:'#e8e0d0',pant:'#4a3a2c',hatc:'#3b2a1e',hat:3,hs:1,g:1.1,stache:true,apron:true,fem:false,vest:'#5a3a22'},pose:'sweep'})});if(Math.random()<.08)puff(kx+8,0,'dust');}
    const sb=T.b.smith;if(sb.lvl>0&&!sb.build&&Math.abs(DEF.smith.x-V.cx)<hw+200){const sp3=sprite('smith',sb.lvl),ax2=DEF.smith.x+sp3.bx0+26;L.push({z:-2,f:()=>{drawPerson(c,{x:ax2-10,z:-2,face:1,ph:0,look:{skin:'#b07a52',shirt:'#6a5a4a',pant:'#2e2a28',hatc:'#2a2622',hat:3,hs:1.05,g:1.3,beard:true,apron:false,vest:'#3a2a1e'},pose:'hammer'});}});const hk=(G.t*3.2+(ax2-10)*.1)%1;if(hk>.58&&hk<.64){puff(ax2+2,-12,'spark',2);if(Math.abs(ax2-P.x)<420&&Math.random()<.5)tone(rnd(1700,1900),.18,'triangle',.035);}}}
  // horses at the saloon rail, hens by the store, and your dog
  {const b=T.b.saloon,d=DEF.saloon;if(b.lvl>0&&!b.build&&Math.abs(d.x-V.cx)<hw+200){const sp2=sprite('saloon',b.lvl),rx=d.x+sp2.bx1+30;L.push({z:-6,f:()=>{c.fillStyle='#6a4a30';c.fillRect(rx-20,-20,3,20);c.fillRect(rx+17,-20,3,20);c.fillRect(rx-23,-22,46,3);for(let i=0;i<Math.min(2,b.lvl);i++)drawHorse(c,{x:rx-8+i*22,z:-3+i*3,face:-1,ph:0,speed:0,coat:[4,3,5,2][(T.i+i)%4],saddle:1,graze:Math.sin(G.t*.3+i*3)>.6});}});}}
  {const b=T.b.store,d=DEF.store;if(b.lvl>0&&Math.abs(d.x-V.cx)<hw+300)for(let i=0;i<4;i++){const base=d.x-d.w/2-34+i*17,wob=Math.sin(G.t*.35+i*2.1)*26+Math.sin(G.t*.9+i)*6;let hx=base+wob;const near=Math.abs(hx-P.x)<46&&Math.abs(P.vx)>40,run=near||T.wx.twister&&Math.abs(T.wx.twister.x-hx)<300;if(near)hx+=(hx>P.x?1:-1)*(46-Math.abs(hx-P.x));const face=run?(hx>P.x?1:-1):Math.cos(G.t*.35+i*2.1)>0?1:-1;L.push({z:6+i*2,f:()=>drawHen(c,hx,6+i*2,face,!run&&Math.sin(G.t*2.3+i*1.7)>.55,run,i)});}}
  if(T.dog&&T!==TITLE_T&&G.mode!=='title'&&P.down<=0)L.push({z:17,f:()=>drawDog(c,T.dog)});
  if(T!==TITLE_T&&G.mode!=='title')L.push({z:14,f:()=>{const sp=Math.abs(P.vx)/160,gs=gunStat();if(P.hurt>0&&Math.sin(G.t*40)>0)c.globalAlpha=.45;
      if(P.down>0){drawHorse(c,{x:P.x+30,z:14,face:P.face,ph:0,speed:0,coat:0,saddle:1,graze:1});drawPerson(c,{x:P.x-10,z:15,face:P.face,ph:0,look:Object.assign({hat:0,hs:1,g:1},PLOOK),pose:'down'});}
      else drawHorse(c,{x:P.x,z:14,face:P.face,ph:P.ph,speed:sp,coat:0,saddle:1,rider:riderOn(PLOOK,{duster:'#7a5a3c',scarf:'#b8342c',band:'#b8342c',arm:P.armT,aim:P.aimT>0?(P.aimDir===P.face?0:Math.PI):(G.mode==='duel'&&G.duel.ph==='won'?0:null),long:gs.long})});
      c.globalAlpha=1;if(P.roping>0){c.strokeStyle='#d8c090';c.lineWidth=1.2;c.beginPath();c.ellipse(P.x+P.face*12,-78,13,5,G.t*9,0,TAU);c.stroke();}
      if(P.wind<.98&&G.mode==='play'){c.fillStyle='rgba(0,0,0,.45)';c.beginPath();c.roundRect(P.x-18,22,36,4.6,2.3);c.fill();c.fillStyle=P.winded?'#d8452e':'#8ad0f0';c.beginPath();c.roundRect(P.x-17.2,22.8,34.4*clamp(P.wind,0,1),3,1.5);c.fill();}
      if(SK.night>.4)light(P.x,-30,120,'#ffd9a0',.42);}});
  if(TOWNS[T.i].dustwind>0||T.wx.storm>.3)for(let i=0;i<4;i++){const sp=46*(1+T.wx.storm*2.5+T.wx.dust*2)+i*9,tx=((G.t*sp+i*1370)%(2*HALF+600))-HALF-300;if(Math.abs(tx-V.cx)>hw)continue;L.push({z:i*4-2,f:()=>{const hop=Math.abs(Math.sin(G.t*3.1+i*2))*9,r=6.5+i;c.fillStyle='rgba(0,0,0,.18)';c.beginPath();c.ellipse(tx,i*4-1,r,1.8,0,0,TAU);c.fill();c.save();c.translate(tx,i*4-2-r-hop);c.rotate(G.t*sp*.09);c.strokeStyle='#8a7350';c.lineWidth=.9;for(let q=0;q<7;q++){c.beginPath();c.ellipse(0,0,r,r*(.35+.1*q),q*.9,0,TAU);c.stroke();}c.strokeStyle='#b89a6a';c.beginPath();c.arc(0,0,r*.55,0,TAU);c.stroke();c.restore();}});}
  L.sort((a,b)=>a.z-b.z);for(const e of L)e.f();
  for(const f of T.fly){const tx=f.tx===null?P.x:f.tx,ty=f.ty===null?-56:f.ty;for(let q=3;q>=0;q--){const k=clamp(f.t-q*.05,0,1),x=lerp(f.sx,tx,k),y=lerp(f.sy,ty,k)-Math.sin(k*Math.PI)*34;if(q){c.fillStyle='rgba(255,226,130,'+(.28-q*.07)+')';c.beginPath();c.arc(x,y,3.4-q*.6,0,TAU);c.fill();}else coinAt(c,x,y,3.8,k*14);}}
  for(const f of T.fx)if(f.k==='stick'){const k=f.t/f.max,x=lerp(f.x,f.tx,k),y=lerp(f.y,-3,k)-Math.sin(k*Math.PI)*70;c.save();c.translate(x,y);c.rotate(f.t*14);c.fillStyle='#b8342c';c.fillRect(-4.4,-1.3,8.8,2.6);c.fillStyle='#e8dcc0';c.fillRect(-4.4,-1.3,1,2.6);c.restore();puff(x,y,'spark');c.fillStyle='rgba(255,90,60,'+(.25+.4*k)+')';c.beginPath();c.ellipse(f.tx,2,22*k+6,4*k+1.5,0,0,TAU);c.fill();}
}
const PUFF={};function puffSpr(col){if(PUFF[col])return PUFF[col];const cv=mkc(64,64),x=cv.getContext('2d'),g=x.createRadialGradient(32,32,0,32,32,32);g.addColorStop(0,rgba(col,.95));g.addColorStop(.45,rgba(col,.55));g.addColorStop(1,rgba(col,0));x.fillStyle=g;x.fillRect(0,0,64,64);return PUFF[col]=cv;}
const softPuff=(c,col,x,y,r,a)=>{c.globalAlpha=a;c.drawImage(puffSpr(col),x-r,y-r,r*2,r*2);c.globalAlpha=1;};
function drawParts(c,glow){setCam(c);
  for(const p of T.parts){const k=p.t/p.max;
    if(!glow){if(p.kind==='smoke')softPuff(c,'#9a98a0',p.x,p.y,p.s*(1.5+k*4),.34*(1-k));
      else if(p.kind==='loco')softPuff(c,k<.3?'#3a3a40':'#5a5a62',p.x,p.y,p.s*(1.5+k*4.2),.62*(1-k));
      else if(p.kind==='gsmoke')softPuff(c,'#e4e4ea',p.x,p.y,p.s*(1.4+k*3.6),.55*(1-k));
      else if(p.kind==='steam'||p.kind==='wsteam')softPuff(c,'#f4f6fa',p.x,p.y,p.s*(1.5+k*3.2),.6*(1-k));
      else if(p.kind==='dust')softPuff(c,mixh(TOWNS[T.i].dirt,'#ffffff',.18),p.x,p.y,p.s*(1.5+k*2.8),.5*(1-k));
      else if(p.kind==='chip'){c.save();c.translate(p.x,p.y);c.rotate(p.rot+p.t*9);c.fillStyle=p.glass?'rgba(220,236,250,.9)':'#6a4e34';c.fillRect(-p.s,-p.s*.3,p.s*2,p.s*.6);c.restore();}}
    else{if(p.kind==='spark'||p.kind==='ember'){c.fillStyle='rgba(255,'+(200-k*120|0)+',70,'+(1-k)+')';c.fillRect(p.x,p.y,p.s,p.s);}
      else if(p.kind==='fw'){c.fillStyle=rgba(p.col,1-k);c.fillRect(p.x,p.y,p.s+1-k,p.s+1-k);if(k<.2)light(p.x,p.y,60,p.col,.5);}
      else if(p.kind==='flash'){c.fillStyle='rgba(255,236,170,'+(1-k)+')';c.beginPath();for(let i=0;i<8;i++){const a=i*TAU/8+p.x,r=i%2?p.s*.35:p.s;c.lineTo(p.x+Math.cos(a)*r,p.y+Math.sin(a)*r);}c.fill();}}}
  if(glow){for(const f of T.fx){const k=f.t/f.max;if(f.k==='tracer'){c.strokeStyle=f.hot?'rgba(255,200,90,'+(1-k)+')':'rgba(255,244,210,'+(.9*(1-k))+')';c.lineWidth=f.hot?1.6:1.2;c.beginPath();c.moveTo(lerp(f.x,f.tx,k*.6),lerp(f.y,f.ty,k*.6));c.lineTo(f.tx,f.ty);c.stroke();}
      else if(f.k==='boom'){const g=c.createRadialGradient(f.x,f.y,0,f.x,f.y,30+k*110);g.addColorStop(0,'rgba(255,240,190,'+(1-k)+')');g.addColorStop(.4,'rgba(255,150,50,'+(.8*(1-k))+')');g.addColorStop(1,'rgba(255,80,20,0)');c.fillStyle=g;c.beginPath();c.arc(f.x,f.y,30+k*110,0,TAU);c.fill();}}
    const w=T.wx;if(w.boltT>0){const top=-(V.gy/V.s)-10;c.strokeStyle='rgba(235,240,255,'+clamp(w.boltT/.12,0,1)+')';c.lineWidth=3;c.shadowColor='#bcd0ff';c.shadowBlur=18;c.beginPath();let bxx=w.boltX+hash(w.boltSeed)*160-80;c.moveTo(bxx,top);for(let i=1;i<=12;i++){const yy=top*(1-i/12)-(i===12?0:0),nx=lerp(bxx,w.boltX,.3)+(hash(w.boltSeed+i*3.1)-.5)*70*(1-i/12);c.lineTo(i===12?w.boltX:nx,i===12?-40:yy);bxx=nx;}c.stroke();
      c.lineWidth=1.2;c.beginPath();const fy=top*.55;c.moveTo(w.boltX+20,fy);c.lineTo(w.boltX+70,fy+50);c.lineTo(w.boltX+60,fy+90);c.stroke();c.shadowBlur=0;}}
  if(!glow)for(const f of T.fx){const k=f.t/f.max;if(f.k==='hat'){c.save();c.translate(f.x+f.vx*f.t,Math.min(-1,f.y+f.vy*f.t+230*f.t*f.t));c.rotate(f.rot+f.t*7);c.fillStyle=f.col;c.beginPath();c.ellipse(0,0,7.6,1.7,0,0,TAU);c.fill();c.fillRect(-3.4,-5,7,5);c.restore();}
    else if(f.k==='ring'){c.strokeStyle='rgba(255,240,200,'+(.7*(1-k))+')';c.lineWidth=2.4*(1-k)+.4;c.beginPath();c.ellipse(f.x,f.y,(f.w*.5+20)*(.3+k),(f.air?(f.w*.5+20)*(.3+k):9*(.3+k)),0,0,TAU);c.stroke();}}
  if(glow&&SK.night>.5&&TOWNS[T.i].land!=='alpine'&&!T.wx.rain){const hw2=V.w/2/V.s;for(let i=0;i<90;i++){const fx=hash(i*1.31+T.i)*2*HALF-HALF+Math.sin(G.t*.4+i)*26;if(Math.abs(fx-V.cx)>hw2)continue;const bl=Math.sin(G.t*(1.2+hash(i)*1.5)+i*4);if(bl<.2)continue;const fy=-12-hash(i*5.7)*58+Math.sin(G.t*.7+i*2)*8;c.fillStyle='rgba(200,255,120,'+(bl*.9)+')';c.fillRect(fx,fy,1.6,1.6);c.fillStyle='rgba(200,255,120,'+(bl*.18)+')';c.beginPath();c.arc(fx+.8,fy+.8,5,0,TAU);c.fill();}}
  if(!glow&&T.muz)light(T.muz.x,T.muz.y,210,'#ffe6a0',1);
  if(!glow)for(const f of T.fx)if(f.k==='boom')light(f.x,f.y,420,'#ffb060',1);
}
// tool racks beside the shops, the posse rail, and the floating coin rack for whatever you are nearest
function drawRacks(c){setCam(c);
  for(const k of ['store','sheriff','ranch']){const b=T.b[k],d=DEF[k];if(b.lvl===0)continue;const x=d.x+d.w/2+40;c.fillStyle='rgba(0,0,0,.25)';c.fillRect(x-17,2,36,3);c.fillStyle='#6a4a30';c.fillRect(x-15,-34,3,36);c.fillRect(x+12,-34,3,36);c.fillRect(x-17,-36,34,3.4);c.fillRect(x-15,-17,30,2.2);
    for(let i=0;i<(T.tools[k]||0);i++){c.fillStyle='#3a2a1e';c.fillRect(x-9.6+i*9,-33,1.2,5);icon(c,d.tool,x-9+i*9,-23,7,d.tool==='deputy'?'#f0cc5a':d.tool==='rancher'?'#d8c090':'#c8ccd4');}}
  if(T.b.sheriff.lvl>=3){const x=DEF.sheriff.x-DEF.sheriff.w/2-44;c.fillStyle='#6a4a30';c.fillRect(x-22,-20,3,20);c.fillRect(x+19,-20,3,20);c.fillRect(x-25,-22,50,3.2);c.fillStyle='rgba(0,0,0,.2)';c.fillRect(x-24,1,50,3);}
  const p=NEAR;if(!p||G.mode!=='play'||P.down>0||G.cine||V!==V||PIPING)return;const d=Math.abs(p.x-P.x),a=clamp((150-d)/60,0,1);if(a<=0)return;c.globalAlpha=a;
  const rows=Math.ceil(p.cost/10),per=Math.min(10,p.cost),bw=Math.max(per*11+16,92),bh=rows*12+10,by=p.y-(rows-1)*12-11+Math.sin(G.t*2)*1.2;
  c.fillStyle='rgba(0,0,0,.3)';c.beginPath();c.roundRect(p.x-bw/2+1.5,by+2,bw,bh,5);c.fill();c.fillStyle='#4a3424';c.beginPath();c.roundRect(p.x-bw/2,by,bw,bh,5);c.fill();c.fillStyle='#6a4c32';c.beginPath();c.roundRect(p.x-bw/2+1.6,by+1.6,bw-3.2,bh-3.2,3.6);c.fill();
  c.strokeStyle='rgba(40,26,14,.35)';c.lineWidth=.6;c.beginPath();for(let q=1;q<rows*2+1;q++){const gy2=by+q*bh/(rows*2+1);c.moveTo(p.x-bw/2+3,gy2);c.quadraticCurveTo(p.x,gy2+(q%2?1.2:-1.2),p.x+bw/2-3,gy2);}c.stroke();c.fillStyle='#c8ccd4';for(const [qx,qy] of [[-bw/2+3.4,3.4],[bw/2-3.4,3.4],[-bw/2+3.4,bh-3.4],[bw/2-3.4,bh-3.4]]){c.beginPath();c.arc(p.x+qx,by+qy,.9,0,TAU);c.fill();}
  c.fillStyle='#4a3424';c.fillRect(p.x-1.2,by+bh,2.4,Math.max(0,-by-bh-2)>26?26:Math.max(0,-by-bh));
  const paid=T.pay[p.id]||0;for(let i=0;i<p.cost;i++){const s=slotPos(p,i);c.fillStyle='#2a1c12';c.beginPath();c.arc(s[0],s[1]+Math.sin(G.t*2)*1.2,4.4,0,TAU);c.fill();if(i<paid)coinAt(c,s[0],s[1]+Math.sin(G.t*2)*1.2,4);else{c.strokeStyle='rgba(242,200,74,.5)';c.lineWidth=.8;c.beginPath();c.arc(s[0],s[1]+Math.sin(G.t*2)*1.2,3.2,0,TAU);c.stroke();}}
  // the name plate, and under it one line on what the thing is for
  c.font='9px '+FONT;c.textAlign='center';c.textBaseline='middle';const nm=p.name,nw=c.measureText(nm).width+30;pill(c,p.x-nw/2,by-17,nw,14,'#f1e3bd');icon(c,p.icon,p.x-nw/2+9,by-10,5.2,'#5a2a1c');c.fillStyle='#3a2018';c.fillText(nm,p.x+6,by-9.6);
  c.font='600 7.5px system-ui,sans-serif';const tw=c.measureText(p.tip).width+14;pill(c,p.x-tw/2,by+bh+3,tw,12,'rgba(20,14,10,.78)');c.fillStyle='#f4e6c0';c.fillText(p.tip,p.x,by+bh+9.3);
  c.globalAlpha=1;
}
// ---------- one view of the world: sky, then the world on its own layer so the dark only falls on what is solid
const MAINR={ctx:X,wc:null,wx:null,lc:null};let WCV=mkc(8,8),WX=WCV.getContext('2d');
function renderView(c,cx,s,w,h,gy,dpr,wcv,wxx){
  V.cx=cx;V.s=s;V.w=w;V.h=h;V.gy=gy;V.dpr=dpr;LIGHTS.length=0;skyNow();
  drawSky(c);drawNightSky(c);
  wxx.setTransform(1,0,0,1,0,0);wxx.clearRect(0,0,wcv.width,wcv.height);
  drawLand(wxx);drawGround(wxx);drawSeam(wxx);drawCastShadows(wxx);setCam(wxx);drawCamps(wxx);
  const keys=BKEYS.slice().sort((a,b)=>(a==='hall')-(b==='hall'));const late=['towerE','wallE'];for(const k of keys)if(!late.includes(k)&&Math.abs(DEF[k].x-cx)<w/2/s+260)drawBuilding(wxx,k);
  if(isFinal())drawGallery(wxx);drawWayside(wxx);drawWayLife(wxx);drawWisps(wxx);drawStreetProps(wxx);drawTownLife(wxx);drawFlutter(wxx);drawDrifts(wxx);drawEdges(wxx);drawMore(wxx);drawRoadEast(wxx);if(T.train)drawTrain(wxx,T.train);setCam(wxx);for(const k of late)if(Math.abs(DEF[k].x-cx)<w/2/s+260)drawBuilding(wxx,k);drawLamps(wxx);drawRacksBase(wxx);drawEntities(wxx);drawParts(wxx,false);if(T.wx.twister)drawTwister(wxx,T.wx.twister);
  drawForeground(wxx);drawDark(wxx);
  setScr(c);c.drawImage(wcv,0,0,w,h);drawGlow(c);
  drawParts(c,true);if(T.wx.ufo){setCam(c);drawUfo(c,T.wx.ufo);}drawRacks(c);drawWeather(c);
}
function drawRacksBase(c){}
// ---------- HUD
let GUNRECT=null;
function drawHud(c){
  setScr(c);const u=clamp(W/820,.72,1.15),pad=10*u,hh=30*u;c.textBaseline='middle';
  // purse
  let x=pad+(window.SAFE_L||0);const cap=purseCap(),full=G.coins>=cap;pill(c,x,pad,96*u,hh,'rgba(24,16,10,.72)');icon(c,'coin',x+16*u,pad+hh/2,10*u);c.fillStyle=full?'#ffb45a':'#f8ecc8';c.font='700 '+(15*u)+'px system-ui,sans-serif';c.textAlign='left';c.fillText(G.coins,x+31*u,pad+hh/2+1);const cw=c.measureText(G.coins).width;c.fillStyle='rgba(248,236,200,.55)';c.font='600 '+(10.5*u)+'px system-ui,sans-serif';c.fillText('/ '+cap,x+34*u+cw,pad+hh/2+2);x+=104*u;
  // day dial
  pill(c,x,pad,92*u,hh,'rgba(24,16,10,.72)');const dx=x+16*u,dy=pad+hh/2,n=isNight(T.tod);c.strokeStyle='rgba(248,236,200,.25)';c.lineWidth=2.4*u;c.beginPath();c.arc(dx,dy,9.5*u,0,TAU);c.stroke();c.strokeStyle=n?'#9ab4ff':'#ffd27a';c.beginPath();const k=n?(T.tod-NIGHT0)/(NIGHT1-NIGHT0):T.tod<NIGHT0?T.tod/NIGHT0:1;c.arc(dx,dy,9.5*u,-Math.PI/2,-Math.PI/2+TAU*clamp(k,0,1));c.stroke();icon(c,n?'moon':'sun',dx,dy,5.2*u,n?'#c8d6ff':'#ffd27a');
  c.fillStyle='#f8ecc8';c.font='700 '+(12.5*u)+'px system-ui,sans-serif';c.fillText('Day '+T.day,x+32*u,pad+hh/2+1);x+=100*u;
  // hands
  const jobs=[['idle','#f8ecc8'],['builder','#c8ccd4'],['deputy','#f0cc5a'],['rancher','#d8c090']],jw=jobs.length*36*u+8*u;if(x+jw<W-70*u){pill(c,x,pad,jw,hh,'rgba(24,16,10,.72)');jobs.forEach(([j,col],i)=>{const jx=x+16*u+i*36*u;icon(c,j,jx,pad+hh/2,6.4*u,col);c.fillStyle='#f8ecc8';c.font='700 '+(12*u)+'px system-ui,sans-serif';c.fillText(jobCount(j),jx+9*u,pad+hh/2+1);});}
  // the road: a strip of the whole map with you, the town, and anything coming
  const mw=Math.min(W*.56,460*u),mx=(W-mw)/2,my=pad+hh+9*u,mh=9*u,mapx=wx=>mx+(wx+HALF+200)/(2*HALF+400)*mw;pill(c,mx-6*u,my-3*u,mw+12*u,mh+6*u,'rgba(24,16,10,.62)');
  c.fillStyle='rgba(248,236,200,.18)';c.fillRect(mx,my+mh/2-1,mw,2);if(T.rails>0){c.fillStyle='#b8bcc4';c.fillRect(mapx(DEF.station.x),my+mh/2-1,(mapx(HALF+200)-mapx(DEF.station.x))*T.rails,2);}
  for(const kk of BKEYS){const b=T.b[kk];if(b.lvl===0&&!b.build)continue;c.fillStyle=b.fire>0?'#ff7a3a':b.dmg>0?'#8a8078':kk.startsWith('wall')?'#c9a06a':'#f1e3bd';const bw2=kk.startsWith('wall')?2.4*u:Math.max(3,DEF[kk].w/(2*HALF+400)*mw);c.fillRect(mapx(DEF[kk].x)-bw2/2,my+(kk.startsWith('wall')?0:mh*.25),bw2,kk.startsWith('wall')?mh:mh*.5);}
  if(T.hide.alive){c.fillStyle='#d8452e';c.beginPath();c.moveTo(mapx(HIDEX),my);c.lineTo(mapx(HIDEX)+5*u,my+mh);c.lineTo(mapx(HIDEX)-5*u,my+mh);c.fill();}
  for(const cx of [CAMPW,CAMPE]){c.fillStyle='#ffb45a';c.beginPath();c.arc(mapx(cx),my+mh/2,2*u,0,TAU);c.fill();}
  if(T.train){c.fillStyle='#ffd84a';c.fillRect(mapx(T.train.x),my+1,Math.max(6,trainLen(T.train)/(2*HALF+400)*mw),mh-2);}
  if(T.wx.twister){c.fillStyle='#c8ccd4';c.beginPath();c.moveTo(mapx(T.wx.twister.x)-5*u,my-2);c.lineTo(mapx(T.wx.twister.x)+5*u,my-2);c.lineTo(mapx(T.wx.twister.x),my+mh+2);c.fill();}
  for(const r of T.raiders){if(r.dead||r.guard)continue;c.fillStyle='#ff4a3a';c.beginPath();c.arc(mapx(r.x),my+mh/2,(r.boss?3.6:2.4)*u*(1+.2*Math.sin(G.t*8)),0,TAU);c.fill();}
  for(const h of T.wild){c.fillStyle='#8ad0f0';c.fillRect(mapx(h.x)-1.5,my+mh/2-1.5,3,3);}
  if(isHide()&&!T.hide.alive&&T.hide.burn<=0){c.fillStyle='#8a8078';c.fillRect(mapx(HIDEX)-3*u,my+2,6*u,mh-4);}
  if(eastOpen()){const ex=mx+mw+11*u,bb=Math.sin(G.t*4)*2*u;c.fillStyle='#8ae08a';c.beginPath();c.moveTo(ex+bb,my-2*u);c.lineTo(ex+7*u+bb,my+mh/2);c.lineTo(ex+bb,my+mh+2*u);c.fill();}
  c.fillStyle='#ffffff';c.beginPath();c.moveTo(mapx(P.x),my+mh+1);c.lineTo(mapx(P.x)+4.5*u,my-3*u);c.lineTo(mapx(P.x)-4.5*u,my-3*u);c.fill();
  // what was just said
  const ts=G.toast;if(ts){ts.t+=G.rdt;const a=clamp(ts.t/.25,0,1)*clamp((4.2-ts.t)/.5,0,1);if(ts.t>4.2)G.toast=null;else{c.globalAlpha=a;c.font='700 '+(13*u)+'px system-ui,sans-serif';const tw=c.measureText(ts.s).width+46*u,ty=my+mh+12*u+(1-a)*-8;pill(c,(W-tw)/2,ty,tw,28*u,'rgba(24,16,10,.86)');icon(c,ts.ico||'coin',(W-tw)/2+17*u,ty+14*u,7*u,ts.ico==='raid'||ts.ico==='fire'?'#ff7a5a':'#ffd27a');c.fillStyle='#f8ecc8';c.textAlign='left';c.fillText(ts.s,(W-tw)/2+31*u,ty+14.5*u);c.globalAlpha=1;}}
  // morning count
  const sm2=G.summary;if(sm2){sm2.t+=G.rdt;const a=clamp(sm2.t/.4,0,1)*clamp((7.5-sm2.t)/.6,0,1);if(sm2.t>7.5)G.summary=null;else{const items=Object.entries(sm2.inc).filter(e=>e[1]>0),cw2=Math.max(150*u,items.length*52*u+30*u),cx2=W-cw2-pad-(window.SAFE_R||0),cy=pad+hh+26*u-(1-a)*20;c.globalAlpha=a;c.fillStyle='rgba(24,16,10,.88)';c.beginPath();c.roundRect(cx2,cy,cw2,64*u,10*u);c.fill();c.fillStyle='#ffd27a';c.font=(13*u)+'px '+FONT;c.textAlign='left';c.fillText('Morning, day '+sm2.day,cx2+12*u,cy+15*u);c.textAlign='right';c.fillStyle='#8fe07a';c.fillText('+'+sm2.total+' coins',cx2+cw2-12*u,cy+15*u);c.textAlign='left';
      c.font='700 '+(12*u)+'px system-ui,sans-serif';if(!items.length){c.fillStyle='rgba(248,236,200,.7)';c.fillText('Nothing earned yet',cx2+12*u,cy+40*u);}items.forEach(([kk,v],i)=>{const ix=cx2+18*u+i*52*u,shown=Math.min(v,Math.floor((sm2.t-.5-i*.25)*14));if(shown<0)return;icon(c,kk==='cattle'?'cattle':kk==='bounty'?'deputy':kk==='hands'?'idle':kk==='interest'?'coin':kk==='train'?'rail':kk==='wild'?'horse':'build',ix,cy+40*u,6.5*u,'#f1e3bd');c.fillStyle='#8ae08a';c.fillText('+'+shown,ix+10*u,cy+41*u);c.fillStyle='rgba(248,236,200,.62)';c.font='600 '+(7.5*u)+'px system-ui,sans-serif';c.fillText(kk==='hands'?'hands':kk==='interest'?'interest':kk,ix-7*u,cy+55*u);c.font='700 '+(12*u)+'px system-ui,sans-serif';});c.globalAlpha=1;}}
  // rounds in the gun, drawn around its button
  if(GUNRECT&&G.mode==='play'){const gs=gunStat(),gx=GUNRECT.x,gy=GUNRECT.y,gr=GUNRECT.r+7;for(let i=0;i<gs.cap;i++){const a=-Math.PI*.95+i*(Math.PI*.9/(gs.cap-1));c.fillStyle=i<P.ammo?'#f2c84a':'rgba(248,236,200,.22)';c.beginPath();c.arc(gx+Math.cos(a)*gr,gy+Math.sin(a)*gr,2.6,0,TAU);c.fill();}
    if(P.reload>0){c.strokeStyle='#ffd27a';c.lineWidth=3.5;c.beginPath();c.arc(gx,gy,GUNRECT.r+1,-Math.PI/2,-Math.PI/2+TAU*(1-P.reload/gs.reload));c.stroke();}}
  // thumb pad
  if(PAD.on){c.fillStyle='rgba(248,236,200,.12)';c.strokeStyle='rgba(248,236,200,.4)';c.lineWidth=2;c.beginPath();c.arc(PAD.x0,PAD.y0,44,0,TAU);c.fill();c.stroke();c.fillStyle='rgba(248,236,200,.6)';c.beginPath();c.arc(PAD.x0+clamp(PAD.dx,-44,44),PAD.y0,20,0,TAU);c.fill();}
}
function drawPip(c){const p=G.pip;if(!p)return;p.t+=G.rdt;if(p.t>p.dur){G.pip=null;return;}const a=clamp(p.t/.3,0,1)*clamp((p.dur-p.t)/.4,0,1),pw=Math.min(W*.36,340),ph=pw*.5,px=p.side<0?12+(window.SAFE_L||0):W-pw-12-(window.SAFE_R||0),py=H*.2;
  if(!PIPC||PIPC.width!==Math.round(pw*DPR)){PIPC=mkc(pw*DPR,ph*DPR);PIPW=mkc(pw*DPR,ph*DPR);}const pc=PIPC.getContext('2d'),save=[V.cx,V.s,V.w,V.h,V.gy,V.dpr,LC,LX],lc2=PIPL&&PIPL.width===Math.ceil(pw/3)?PIPL:(PIPL=mkc(Math.ceil(pw/3),Math.ceil(ph/3)));LC=lc2;LX=lc2.getContext('2d');PIPING=true;
  let fx=p.x;const lead=T.raiders.find(r=>!r.dead&&!r.guard&&r.side===p.side);if(lead)fx=lead.x+(-p.side)*60;p.fx=p.fx===undefined?fx:lerp(p.fx,fx,.08);
  renderView(pc,p.fx,S*.62,pw,ph,ph*.74,DPR,PIPW,PIPW.getContext('2d'));[V.cx,V.s,V.w,V.h,V.gy,V.dpr,LC,LX]=save;PIPING=false;
  X.setTransform(DPR,0,0,DPR,0,0);X.globalAlpha=a;X.fillStyle='rgba(0,0,0,.4)';X.beginPath();X.roundRect(px-5+2,py-5+4,pw+10,ph+10,10);X.fill();X.fillStyle='#3a2418';X.beginPath();X.roundRect(px-5,py-5,pw+10,ph+10,10);X.fill();X.save();X.beginPath();X.roundRect(px,py,pw,ph,6);X.clip();X.drawImage(PIPC,px,py,pw,ph);X.restore();
  X.strokeStyle='#d8452e';X.lineWidth=2;X.beginPath();X.roundRect(px,py,pw,ph,6);X.stroke();X.font='11px '+FONT;X.textAlign='center';X.textBaseline='middle';pill(X,px+pw/2-52,py-13,104,18,'#d8452e');X.fillStyle='#fff3e0';X.fillText(p.side<0?'WEST ROAD':'EAST ROAD',px+pw/2,py-3.4);X.globalAlpha=1;}
let PIPC=null,PIPW=null,PIPL=null,PIPING=false;
function drawCine(c){
  setScr(c);const ci=G.cine,d=G.duel,bar=clamp(G.barK,0,1)*H*.13;if(bar>1){c.fillStyle='#0a0705';c.fillRect(0,0,W,bar);c.fillRect(0,H-bar,W,bar+2);}
  if(ci){const s0=ci.steps[ci.i];if(s0&&s0.card){const same0=ci.i>0&&ci.steps[ci.i-1].card===s0.card,same1=ci.i<ci.steps.length-1&&ci.steps[ci.i+1].card===s0.card;
      drawCard(c,s0.card,(same0?1:clamp(ci.t/.7,0,1))*(same1?1:clamp((s0.d-ci.t)/.6,0,1)));setScr(c);if(bar>1){c.fillStyle='#0a0705';c.fillRect(0,0,W,bar*.28);c.fillRect(0,H-bar,W,bar+2);}}}
  if(ci){const st=ci.steps[ci.i];if(st&&st.cap){const a=clamp(ci.t/.6,0,1)*clamp((st.d-ci.t)/.5,0,1);c.globalAlpha=a;c.textAlign='center';c.textBaseline='middle';const u=clamp(W/820,.7,1.2);
      if(st.big){if(st.card){const pg=c.createLinearGradient(0,H*.34-48*u,0,H*.34+48*u);pg.addColorStop(0,'rgba(8,5,8,0)');pg.addColorStop(.5,'rgba(8,5,8,.66)');pg.addColorStop(1,'rgba(8,5,8,0)');c.fillStyle=pg;c.fillRect(0,H*.34-48*u,W,96*u);}c.font=(40*u)+'px '+FONT;c.fillStyle='rgba(0,0,0,.6)';c.fillText(st.cap,W/2+2,H*.34+3);c.fillStyle='#ffe2a0';c.fillText(st.cap,W/2,H*.34);}
      else{c.font='600 '+(17*u)+'px Georgia,serif';const tw=c.measureText(st.cap).width;if(tw>W*.9){c.font='600 '+(17*u*W*.9/tw)+'px Georgia,serif';}c.fillStyle='#f4e6c0';c.fillText(st.cap,W/2,H-bar/2);}c.globalAlpha=1;}}
  if(d){const u=clamp(W/820,.75,1.2),bw=Math.min(W*.62,440),bx0=(W-bw)/2,by=H*.2;c.textAlign='center';c.textBaseline='middle';c.font=(22*u)+'px '+FONT;c.fillStyle='rgba(0,0,0,.6)';c.fillText(TOWNS[T.i].boss,W/2+2,by-34*u+2);c.fillStyle='#ffe2a0';c.fillText(TOWNS[T.i].boss,W/2,by-34*u);
    if(d.ph==='draw'||d.ph==='hit'){pill(c,bx0-6,by-6,bw+12,34*u+12,'rgba(24,16,10,.85)');c.fillStyle='#3a2a1e';c.beginPath();c.roundRect(bx0,by,bw,34*u,8);c.fill();const zw=bw*d.zone;c.fillStyle='#d8452e';c.beginPath();c.roundRect(W/2-zw/2,by,zw,34*u,6);c.fill();c.fillStyle='#fff3e0';c.fillRect(W/2-1,by,2,34*u);
      const mx=bx0+bw*d.m;c.fillStyle='#ffd84a';c.beginPath();c.roundRect(mx-5,by-5,10,34*u+10,4);c.fill();
      c.font='700 '+(14*u)+'px system-ui,sans-serif';const lab=d.ph==='hit'?'Missed. Again':'Fire when the bar is on the red';const lw=c.measureText(lab).width+28;pill(c,W/2-lw/2,by+34*u+14,lw,26*u,d.ph==='hit'?'#d8452e':'rgba(24,16,10,.85)');c.fillStyle='#f8ecc8';c.fillText(lab,W/2,by+34*u+14+13*u);
      for(let i=0;i<3;i++){c.fillStyle=i<3-d.miss?'#f2c84a':'rgba(248,236,200,.2)';c.beginPath();c.arc(W/2-16+i*16,by+34*u+52*u,4.5,0,TAU);c.fill();}}}
  if(G.fade>0){c.fillStyle='rgba(8,5,4,'+clamp(G.fade,0,1)+')';c.fillRect(0,0,W,H);}
}

// the last touches over the whole frame: a warm cast at the ends of the day, a cool one at night, and darkened corners
let VIG=null;
function drawGrade(c){setScr(c);if(!VIG||VIG.width!==Math.ceil(W/2)||VIG.height!==Math.ceil(H/2)){VIG=mkc(Math.ceil(W/2),Math.ceil(H/2));const v=VIG.getContext('2d'),g=v.createRadialGradient(W/4,H/4.4,Math.min(W,H)*.22,W/4,H/4,Math.hypot(W,H)*.3);g.addColorStop(0,'rgba(10,6,4,0)');g.addColorStop(1,'rgba(10,6,4,.46)');v.fillStyle=g;v.fillRect(0,0,VIG.width,VIG.height);}
  const d=SK.dusk||0,n=SK.night;c.globalCompositeOperation='soft-light';if(d>.03){c.fillStyle='rgba(255,150,70,'+(.3*d)+')';c.fillRect(0,0,W,H);}if(n>.05){c.fillStyle='rgba(60,90,200,'+(.16*n)+')';c.fillRect(0,0,W,H);}c.globalCompositeOperation='source-over';c.drawImage(VIG,0,0,W,H);}
