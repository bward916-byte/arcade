// ---------- people. Thirty-four units tall, drawn limb by limb so they can walk, hammer, aim, cheer and fall
const SKIN=['#e0b088','#c98f66','#a9744e','#f0c8a0','#8a5a3c'],SHIRT=['#b24a3a','#3f6a8a','#d9c9a3','#5a7a4a','#8a6a9a','#c98a3a','#4a4a52','#a8a094','#7a3a4a','#2f6a6a'],PANT=['#4a3a2c','#3a3f52','#5a4a3a','#2e2a28','#6a5a44'],HATC=['#3b2a1e','#6a5038','#c9b68a','#2a2622','#8a7a66','#4a3424'];
const mkLook=(sd,kind)=>{const h=i=>hash(sd*7.13+i*3.7);return {skin:SKIN[(h(1)*5)|0],shirt:SHIRT[(h(2)*10)|0],pant:PANT[(h(3)*5)|0],hatc:HATC[(h(4)*6)|0],hat:kind==='raider'?(h(5)>.5?1:2):(h(5)*4)|0,hs:.9+h(6)*.2,g:.85+h(7)*.45,fem:kind!=='raider'&&h(8)>.62,beard:h(9)>.7,vest:h(10)>.5?shade(PANT[(h(11)*5)|0],.15):null,mask:kind==='raider'&&h(12)>.3,band:kind==='raider'&&h(18)>.4,susp:h(13)>.6,ker:h(14)>.5?SHIRT[(h(16)*10)|0]:null,stache:h(15)>.55,apron:h(17)>.6,
  ragged:kind==='drifter'};};
function drawPerson(c,e){
  const L=e.look,f=e.face||1,ph=e.ph||0,mv=e.moving?1:0,pose=e.pose||'',hs=L.hs*(e.scale||1);
  c.save();c.translate(e.x,e.z||0);
  if(!e.noShadow){const k=SK.shx||0;c.fillStyle='rgba(0,0,0,'+(.26-.08*Math.abs(k))+')';c.beginPath();c.ellipse(k*13,.5+Math.abs(k)*1.5,9*L.g+Math.abs(k)*13,2.4,0,0,TAU);c.fill();}
  if(pose==='down'){const k=e.fall===undefined?1:sm(e.fall);c.rotate(-f*1.45*k);c.translate(-f*2*k,-3*k-Math.sin(k*Math.PI)*5);}
  c.scale(f*hs,hs);const run=e.run?1.5:1,sw=Math.sin(ph)*5.5*mv*run,bob=mv?Math.abs(Math.cos(ph))*1.1:Math.sin(G.t*1.6+e.x)*.35;
  c.translate(0,-bob);c.lineCap='round';c.lineJoin='round';
  const sit=pose==='sit'||pose==='ride',hipY=sit?-13:-15,shY=hipY-11,pant=L.ragged?shade(L.pant,-.1):L.pant;
  // legs
  if(L.fem&&!sit){c.fillStyle=L.shirt;c.beginPath();c.moveTo(-3.2*L.g,hipY-1);c.lineTo(3.2*L.g,hipY-1);c.lineTo(6+Math.abs(sw)*.3,-2);c.lineTo(-6-Math.abs(sw)*.3,-2);c.fill();c.fillStyle=shade(L.shirt,-.25);c.fillRect(-6-Math.abs(sw)*.3,-4,12+Math.abs(sw)*.6,2);c.strokeStyle='#2a2018';c.lineWidth=2.6;c.beginPath();c.moveTo(-1.5-sw*.3,-2);c.lineTo(-1.5-sw*.3,0);c.moveTo(1.5+sw*.3,-2);c.lineTo(1.5+sw*.3,0);c.stroke();}
  else if(sit){c.strokeStyle=pant;c.lineWidth=3.6;c.beginPath();c.moveTo(0,hipY);c.lineTo(5,hipY+3);c.lineTo(4,hipY+13);c.stroke();c.strokeStyle='#2a2018';c.lineWidth=3.2;c.beginPath();c.moveTo(4,hipY+12);c.lineTo(6.5,hipY+13.5);c.stroke();}
  else for(const s of [-1,1]){const fx=s*sw,lift=mv?Math.max(0,-Math.cos(ph)*s)*2.6*run:0,kx=fx*.45+1.2*mv;c.strokeStyle=s<0?shade(pant,-.22):pant;c.lineWidth=3.5;c.beginPath();c.moveTo(s*.8,hipY);c.lineTo(kx,-7.5-lift*.5);c.lineTo(fx,-1.2-lift);c.stroke();c.strokeStyle=s<0?'#2a1c12':'#3a2618';c.lineWidth=3.8;c.beginPath();c.moveTo(lerp(kx,fx,.5),lerp(-7.5-lift*.5,-1.2-lift,.5));c.lineTo(fx,-1.2-lift);c.stroke();c.strokeStyle='#22160e';c.lineWidth=3.2;c.beginPath();c.moveTo(fx,-1.2-lift);c.lineTo(fx+2.6,-.9-lift);c.stroke();c.fillStyle='#22160e';c.fillRect(fx-1.8,-.4-lift,1.5,1.2);}
  // back arm
  const lean=pose==='hammer'?.18:pose==='saw'?.3:e.run?.16:0;c.save();c.translate(0,hipY);c.rotate(lean);c.translate(0,-hipY);
  const arm=(sxx,a,b,col,hold)=>{const ex=sxx+Math.sin(a)*6.5,ey=shY+1.5+Math.cos(a)*6.5,hx=ex+Math.sin(a+b)*6,hy=ey+Math.cos(a+b)*6;c.strokeStyle=col;c.lineWidth=2.8;c.beginPath();c.moveTo(sxx,shY+1.5);c.lineTo(ex,ey);c.lineTo(hx,hy);c.stroke();c.fillStyle=L.skin;c.beginPath();c.arc(hx,hy,1.5,0,TAU);c.fill();if(hold)hold(hx,hy,a+b);};
  let aF=-sw*.11,aB=sw*.11,bF=.25,bB=.25,hold=null;
  const rifle=(hx,hy)=>{c.save();c.translate(hx,hy);c.rotate(e.aim||0);c.fillStyle='#5a3a22';c.fillRect(-8,-1.2,9,2.8);c.fillStyle='#2e2e34';c.fillRect(0,-1,15,1.6);c.restore();};
  if(pose==='hammer'){const t=(G.t*3.2+e.x*.1)%1,k=t<.6?t/.6:1-(t-.6)/.4;aF=2.4-k*1.9;bF=.5;hold=(hx,hy,a)=>{c.save();c.translate(hx,hy);c.rotate(-a+ .2);c.fillStyle='#7a5a3a';c.fillRect(-.8,-8,1.6,9);c.fillStyle='#4a4a52';c.fillRect(-3,-10,6,3);c.restore();};}
  else if(pose==='saw'){const k=Math.sin(G.t*9+e.x);aF=1.15+k*.34;bF=.55-k*.3;aB=.9;bB=.5;hold=(hx,hy)=>{c.fillStyle='#b8bcc4';c.beginPath();c.moveTo(hx,hy-1);c.lineTo(hx+11,hy+.6);c.lineTo(hx+11,hy+2.4);c.lineTo(hx,hy+2);c.fill();c.fillStyle='#6a4a30';c.fillRect(hx-2.4,hy-1.6,3.4,4);};}
  else if(pose==='carry'){aF=2.75;bF=.5;hold=(hx,hy)=>{for(let q=0;q<2;q++){c.fillStyle=q?'#a8834c':'#d9b77c';c.fillRect(hx-15,hy-2.4+q*1.6,31,1.6);}};}
  else if(pose==='aim'||pose==='shoot'){aF=1.45-(e.aim||0);bF=.12;aB=1.1-(e.aim||0);bB=.6;hold=rifle;}
  else if(pose==='cheer'){aF=2.7+Math.sin(G.t*9+e.x)*.3;aB=-2.7+Math.sin(G.t*9+e.x)*.3;bF=bB=.1;}
  else if(pose==='bucket'){aF=1.1;bF=.3;hold=(hx,hy)=>{c.fillStyle='#8a8f98';c.fillRect(hx-2.5,hy,5,5);};}
  else if(pose==='torch'){aF=2.2;bF=.3;hold=(hx,hy)=>{c.strokeStyle='#5a3a22';c.lineWidth=1.5;c.beginPath();c.moveTo(hx,hy);c.lineTo(hx+2,hy-8);c.stroke();const fl=Math.sin(G.t*20+e.x)*1.2;c.fillStyle='#ff8a2a';c.beginPath();c.moveTo(hx-.5,hy-7);c.quadraticCurveTo(hx+2+fl,hy-17,hx+4.5,hy-7);c.fill();c.fillStyle='#ffe08a';c.beginPath();c.arc(hx+2,hy-9,1.6,0,TAU);c.fill();};}
  else if(pose==='lasso'){aF=2.5;bF=.2;hold=(hx,hy)=>{c.strokeStyle='#d8c090';c.lineWidth=1;c.beginPath();c.ellipse(hx+1,hy-7,7,3,G.t*8,0,TAU);c.stroke();};}
  else if(pose==='warm'){aF=1.3;aB=1.2;bF=bB=.2;}
  else if(pose==='tip'){aF=2.75;bF=-.75;}
  else if(pose==='sweep'){const k=Math.sin(G.t*4+e.x);aF=.75+k*.3;bF=.35;aB=.95+k*.3;bB=.3;hold=(hx,hy)=>{c.strokeStyle='#9a7a50';c.lineWidth=1.1;c.beginPath();c.moveTo(hx-3,hy-9);c.lineTo(hx+5+k*2,-3);c.stroke();c.fillStyle='#d2aa56';c.fillRect(hx+2.4+k*2,-3,5.4,2.8);};}
  else if(pose==='talk'){const k=Math.sin(G.t*5+e.x);aF=1.0+k*.5;bF=.9-k*.3;aB=.25;}
  else if(pose==='ride'){aF=.9;bF=.6;aB=.8;bB=.7;}
  if(e.tool==='rifle'&&!hold&&pose!=='down'&&pose!=='ride'){hold=(hx,hy)=>{c.save();c.translate(hx,hy);c.rotate(-1.2);c.fillStyle='#5a3a22';c.fillRect(-6,-1.2,8,2.6);c.fillStyle='#2e2e34';c.fillRect(1,-1,13,1.6);c.restore();};}
  arm(-.5,aB,bB,shade(L.shirt,-.25));
  // body
  const tw=3.9*L.g;c.fillStyle=L.shirt;c.beginPath();c.moveTo(-tw,shY+2);c.quadraticCurveTo(-tw-.6,shY-1,0,shY-1);c.quadraticCurveTo(tw+.6,shY-1,tw,shY+2);c.lineTo(tw*.9,hipY+1.5);c.lineTo(-tw*.9,hipY+1.5);c.fill();
  if(L.vest&&!L.fem){c.fillStyle=L.vest;c.fillRect(-tw,shY+1,tw*.75,hipY-shY-.5);c.fillRect(tw*.3,shY+1,tw*.7,hipY-shY-.5);}
  if(L.duster){const fl=Math.sin(G.t*2.4+e.x)*1.2+(mv?Math.sin(ph)*2:0);c.fillStyle=L.duster;c.beginPath();c.moveTo(-tw-.8,shY+.5);c.lineTo(-.9,shY+.5);c.lineTo(-1.6,hipY+2);c.lineTo(-2.4-fl,-5);c.lineTo(-tw-3.4-fl,-4.4);c.fill();c.beginPath();c.moveTo(1.3,shY+.5);c.lineTo(tw+.8,shY+.5);c.lineTo(tw+2.2,-5);c.lineTo(1.6,hipY+2);c.fill();c.fillStyle='rgba(255,255,255,.08)';c.fillRect(-tw-.8,shY+.5,1.2,11);}
  if(L.ragged){c.fillStyle='rgba(60,40,24,.35)';c.fillRect(-tw,shY+4,tw*.8,3);c.fillRect(0,hipY-3,tw,2.4);}
  c.fillStyle='#2a2018';c.fillRect(-tw*.9,hipY-.4,tw*1.8,1.6);
  if(!L.fem){c.fillStyle='rgba(0,0,0,.2)';c.fillRect(tw*.25,shY,tw*.75,hipY-shY);if(L.susp&&!L.vest){c.fillStyle='#3a2a1e';c.fillRect(-tw*.55,shY,1,hipY-shY);c.fillRect(tw*.4,shY,1,hipY-shY);}
    c.fillStyle='rgba(20,14,10,.55)';c.fillRect(.3,shY+2.6,.8,.8);c.fillRect(.3,shY+5,.8,.8);c.fillRect(.3,shY+7.4,.8,.8);c.fillStyle='#d8b060';c.fillRect(-.4,hipY-.6,1.9,1.9);}
  else{c.fillStyle='rgba(0,0,0,.16)';c.fillRect(tw*.3,shY,tw*.7,hipY-shY);if(L.apron&&!sit){c.fillStyle='rgba(244,238,224,.92)';c.beginPath();c.moveTo(-2.2,hipY-4);c.lineTo(2.6,hipY-4);c.lineTo(4,-4);c.lineTo(-3.4,-4);c.fill();c.fillStyle='rgba(0,0,0,.12)';c.fillRect(-3.4,-5,7.4,1);}}
  c.fillStyle=shade(L.shirt,.3);c.beginPath();c.moveTo(-1.4,shY-.6);c.lineTo(.6,shY+2);c.lineTo(2.4,shY-.6);c.fill();
  if(L.ker&&!L.fem){c.fillStyle=L.ker;c.beginPath();c.moveTo(-2.6,shY-.8);c.lineTo(3.2,shY-.8);c.lineTo(.6,shY+3.4);c.fill();}
  if(L.band){c.strokeStyle='#3a2618';c.lineWidth=1.7;c.beginPath();c.moveTo(-tw,shY+1);c.lineTo(tw*.9,hipY);c.stroke();c.fillStyle='#d8b060';for(let q=0;q<4;q++)c.fillRect(-tw+1+q*(tw*1.7/4),shY+1.4+q*((hipY-shY-1)/4),.9,1.5);}
  if(e.badge||e.tool==='rifle'){c.fillStyle='#2a1c12';c.fillRect(-tw*.9,hipY+.8,tw*1.8,1.3);c.beginPath();c.moveTo(-2.6,hipY+1);c.lineTo(.4,hipY+1);c.lineTo(-.4,hipY+6.4);c.lineTo(-2.4,hipY+6);c.fill();c.fillStyle='#8f9098';c.fillRect(-1.8,hipY,1.3,1.6);}
  if(e.badge){c.fillStyle='#f0cc5a';c.beginPath();for(let q=0;q<10;q++){const a=q*Math.PI/5-Math.PI/2,r=q%2?.9:2;c.lineTo(1.8+Math.cos(a)*r,shY+4.4+Math.sin(a)*r);}c.fill();}
  // head and hat
  const hy=shY-5.2;c.fillStyle=L.skin;c.beginPath();c.arc(.4,hy,4.1,0,TAU);c.fill();c.fillStyle='rgba(0,0,0,.14)';c.beginPath();c.arc(-.8,hy+.4,3.6,.6,2.8);c.fill();
  c.fillStyle=shade(L.skin,-.18);c.beginPath();c.arc(-2.2,hy+.3,1.3,0,TAU);c.fill();c.fillStyle=L.skin;c.beginPath();c.moveTo(4,hy-.6);c.lineTo(5.5,hy+1.1);c.lineTo(3.9,hy+1.5);c.fill();
  c.fillStyle='#f4efe6';c.fillRect(1.7,hy-1.2,2,1.6);c.fillStyle='#1c1410';c.fillRect(2.6,hy-1.1,1.1,1.4);c.fillStyle='rgba(40,26,16,.8)';c.fillRect(1.5,hy-2.2,2.4,.7);c.fillStyle='rgba(120,50,40,.7)';c.fillRect(2.6,hy+2.3,1.9,.6);
  if(L.beard){c.fillStyle='#5a4636';c.beginPath();c.arc(.9,hy+1.6,3.4,0,Math.PI);c.fill();c.fillRect(-2.6,hy-.4,1.3,2.4);}else if(L.stache&&!L.fem&&!L.mask){c.fillStyle='#4a3626';c.beginPath();c.moveTo(2,hy+1.5);c.quadraticCurveTo(4,hy+1.2,5,hy+2.6);c.lineTo(2.2,hy+2.3);c.fill();}
  if(L.mask){c.fillStyle='#8a2b22';c.beginPath();c.moveTo(-3.4,hy+.4);c.lineTo(4.4,hy+.4);c.lineTo(3.2,hy+5.2);c.lineTo(-1,hy+4.4);c.fill();}
  c.save();if(pose==='tip')c.translate(1.5,-3.2),c.rotate(.25);
  if(L.fem){c.fillStyle='#4a3020';c.beginPath();c.arc(-.6,hy-.6,4.4,2.2,5.6);c.fill();c.beginPath();c.arc(-4,hy+1.4,2.2,0,TAU);c.fill();c.fillStyle=L.hatc;c.beginPath();c.arc(-.3,hy-1,4.9,2.9,5.9);c.lineTo(5.2,hy-2.2);c.fill();c.fillStyle=shade(L.hatc,-.3);c.fillRect(-3.6,hy-3.4,6.6,.9);c.strokeStyle=shade(L.hatc,-.2);c.lineWidth=.8;c.beginPath();c.moveTo(-2.4,hy+2.6);c.lineTo(-1.4,hy+5.6);c.stroke();}
  else if(L.hat===0||L.hat===1){c.fillStyle=L.hatc;c.beginPath();c.ellipse(.4,hy-3.2,7.6,1.7,-.06,0,TAU);c.fill();c.beginPath();c.moveTo(-3.3,hy-3.2);c.quadraticCurveTo(-3.6,hy-8.8,.4,hy-8.4);c.quadraticCurveTo(4.2,hy-8.8,4,hy-3.2);c.fill();c.fillStyle=shade(L.hatc,-.4);c.fillRect(-3.3,hy-4.6,7.3,1.2);c.fillStyle='rgba(255,255,255,.14)';c.fillRect(-2.4,hy-8,1.2,3);c.fillStyle='rgba(0,0,0,.25)';c.beginPath();c.ellipse(.4,hy-2.7,6.8,1,-.06,0,Math.PI);c.fill();c.fillStyle='rgba(0,0,0,.2)';c.beginPath();c.moveTo(-.6,hy-8.5);c.lineTo(.4,hy-7);c.lineTo(1.6,hy-8.5);c.fill();}
  else if(L.hat===2){c.fillStyle=L.hatc;c.beginPath();c.ellipse(.4,hy-3,5.6,1.4,0,0,TAU);c.fill();c.beginPath();c.arc(.4,hy-3.4,3.7,Math.PI,0);c.fill();}
  else{c.fillStyle='#4a3626';c.beginPath();c.arc(.1,hy-.9,4.3,2.6,6.1);c.fill();}
  c.restore();
  if(T.wx.snowCover>.3&&pose!=='down'){const k=((G.t*.45+e.x*.13)%1+1)%1;if(k<.45){c.fillStyle='rgba(255,255,255,'+(.4*(1-k/.45))+')';c.beginPath();c.arc(5+k*9,hy+1-k*3,1.2+k*5,0,TAU);c.fill();}}
  arm(.8,aF,bF,L.shirt,hold);
  c.restore();c.restore();
}
// ---------- horses. Four jointed legs on a gait that moves from walk through trot into a gallop
const COATS=[['#7a4a2a','#1e1410','#f1e8d2'],['#3a2a22','#15100c','#3a2a22'],['#b08a5a','#e8dcc0','#e8dcc0'],['#8a8a88','#4a4a48','#d8d8d4'],['#c9a06a','#5a3a22','#f1e8d2'],['#5a3420','#2a1810','#5a3420'],['#e8e0d0','#c9c0ae','#e8e0d0']];
function drawHorse(c,h){
  // h: x,z,face,ph,speed(0..1.6),coat,saddle,rider:fn,tailFlow
  const [coat,mane,sock]=COATS[h.coat||0],sp=clamp(h.speed||0,0,1.7),gal=sm((sp-.75)/.4),trot=sm(sp/.5)*(1-gal),ph=h.ph||0;
  c.save();c.translate(h.x,h.z||0);{const k=SK.shx||0;c.fillStyle='rgba(0,0,0,'+(.28-.08*Math.abs(k))+')';c.beginPath();c.ellipse(k*26,.8+Math.abs(k)*2,27+Math.abs(k)*26,3.6+Math.abs(k),0,0,TAU);c.fill();}c.scale(h.face||1,1);const sc=h.scale||1;c.scale(sc,sc);
  const bob=sp>.02?(gal?Math.sin(ph*2+.6)*2.6:Math.abs(Math.sin(ph))*1.3*trot+Math.sin(ph*2)*.5):Math.sin(G.t*1.3+h.x)*.3,pitch=gal*Math.sin(ph*2)*.07;
  c.translate(0,-bob-gal*2);c.rotate(pitch);c.lineCap='round';c.lineJoin='round';
  const leg=(hx,hy,phase,front,far)=>{const p=ph+phase*TAU,amp=sp<.02?0:lerp(.34,.95,gal)+trot*.12,a=Math.sin(p)*amp*(front?1:.9)+(front?.04:-.08),lift=Math.max(0,Math.cos(p))*(sp<.02?0:lerp(.5,1.25,gal)),U=13.5,Lw=14;
    const kx=hx+Math.sin(a)*U,ky=hy+Math.cos(a)*U,a2=a+(front?-lift*1.1:lift*.9)+(front?0:.18),fx=kx+Math.sin(a2)*Lw,fy=ky+Math.cos(a2)*Lw,col=far?shade(coat,-.28):coat;
    c.strokeStyle=col;c.lineWidth=5.2;c.beginPath();c.moveTo(hx,hy);c.lineTo(kx,ky);c.stroke();c.lineWidth=3.4;c.beginPath();c.moveTo(kx,ky);c.lineTo(fx,fy);c.stroke();
    c.strokeStyle=far?shade(sock,-.3):sock;c.lineWidth=3.4;c.beginPath();c.moveTo(lerp(kx,fx,.6),lerp(ky,fy,.6));c.lineTo(fx,fy);c.stroke();c.fillStyle='#1c1410';c.beginPath();c.ellipse(fx+.8,fy+.6,2.7,1.9,a2*-.5,0,TAU);c.fill();};
  const pF=gal?[0,.09]:[0,.5],pH=gal?[.46,.56]:trot>.5?[.5,0]:[.25,.75];
  leg(15.5,-27,pF[1],true,true);leg(-14,-27.5,pH[1],false,true);
  // tail
  const tf=sp*14+Math.sin(G.t*3+h.x)*2;c.strokeStyle=mane;c.lineWidth=4.6;c.beginPath();c.moveTo(-21,-36);c.quadraticCurveTo(-30-tf,-36+gal*-3,-31-tf*1.2,-22+sp*8+Math.sin(ph*2)*2);c.stroke();c.lineWidth=2.6;c.beginPath();c.moveTo(-21,-35);c.quadraticCurveTo(-27-tf,-30,-28-tf*1.1,-17+sp*9);c.stroke();
  // barrel, chest, rump
  c.fillStyle=coat;c.beginPath();c.moveTo(-21,-38);c.quadraticCurveTo(-25,-33,-21,-25);c.quadraticCurveTo(-10,-20.5,2,-21.5);c.quadraticCurveTo(14,-21,20,-26);c.quadraticCurveTo(24,-32,20,-39);c.quadraticCurveTo(6,-42.5,-6,-40.5);c.quadraticCurveTo(-15,-42,-21,-38);c.fill();
  c.fillStyle='rgba(0,0,0,.16)';c.beginPath();c.moveTo(-21,-27);c.quadraticCurveTo(-10,-20.5,2,-21.5);c.quadraticCurveTo(14,-21,20,-26);c.quadraticCurveTo(8,-25,-4,-25.5);c.quadraticCurveTo(-14,-25,-21,-27);c.fill();
  c.fillStyle='rgba(255,255,255,.10)';c.beginPath();c.ellipse(-12,-37,8,3,-.1,0,TAU);c.ellipse(13,-37,6,3,.2,0,TAU);c.fill();
  c.strokeStyle='rgba(0,0,0,.16)';c.lineWidth=1.1;c.beginPath();c.arc(-13,-30,8,-2.2,-.5);c.moveTo(14,-38);c.quadraticCurveTo(9,-32,13,-25);c.moveTo(18,-36);c.quadraticCurveTo(21,-31,19,-27);c.stroke();c.fillStyle='rgba(255,255,255,.07)';c.beginPath();c.ellipse(1,-36,9,2.4,0,0,TAU);c.fill();
  // neck and head
  const nod=sp>.02?Math.sin(ph*2+1)*(1.5+gal*2.4):h.graze?12:Math.sin(G.t*.8+h.x)*.6-Math.pow(Math.max(0,Math.sin(G.t*.45+h.x*.7)),14)*5,hx=31+gal*4,hy=-52+nod+gal*5+(h.graze?22:0);
  c.fillStyle=coat;c.beginPath();c.moveTo(13,-40);c.quadraticCurveTo(20,-48,hx-6,hy-3);c.lineTo(hx+1,hy+4);c.quadraticCurveTo(24,-34,21,-28);c.fill();
  c.save();c.translate(hx-3,hy);c.rotate(.62+(h.graze?.5:0)+gal*.12);c.fillStyle=coat;c.beginPath();c.moveTo(-4,-4.5);c.lineTo(9,-3.4);c.quadraticCurveTo(15,-2.5,15,1.2);c.quadraticCurveTo(14,3.6,9,3.8);c.lineTo(-3,5.5);c.quadraticCurveTo(-6,0,-4,-4.5);c.fill();
  c.fillStyle=shade(coat,-.35);c.beginPath();c.ellipse(13.2,1,2.3,2.6,0,0,TAU);c.fill();c.fillStyle='#120c08';c.beginPath();c.arc(3.4,-1.4,1.15,0,TAU);c.fill();c.fillStyle='rgba(255,255,255,.75)';c.fillRect(3.5,-2,.6,.6);c.fillStyle='#120c08';c.beginPath();c.ellipse(13.4,.4,.8,1.1,0,0,TAU);c.fill();c.strokeStyle='rgba(0,0,0,.3)';c.lineWidth=.7;c.beginPath();c.moveTo(10.4,2.4);c.lineTo(14.2,2.6);c.stroke();c.strokeStyle=mane;c.lineWidth=1.6;c.beginPath();c.moveTo(-2,-5);c.quadraticCurveTo(2,-5.4,4.4,-3.4);c.stroke();if(sock!==coat){c.fillStyle=sock;c.beginPath();c.moveTo(1,-3.8);c.lineTo(10,-3);c.lineTo(11,-1.4);c.lineTo(2,-2.2);c.fill();}
  c.fillStyle=coat;c.beginPath();c.moveTo(-3.4,-4);c.lineTo(-5.2,-9.4);c.lineTo(-.6,-5);c.fill();if(h.saddle){c.strokeStyle='#2a1c14';c.lineWidth=1;c.beginPath();c.moveTo(-3,3);c.lineTo(9,-3.2);c.moveTo(8,-3.4);c.lineTo(9,3.6);c.moveTo(-2,-4.4);c.lineTo(-1,4.6);c.moveTo(-2,-4.2);c.lineTo(8.4,-3.4);c.stroke();c.fillStyle='#c8ccd4';c.beginPath();c.arc(9.2,3,1.1,0,TAU);c.fill();c.fillStyle='#d8b060';c.fillRect(-2.6,-1.6,1.4,1.4);}c.restore();
  c.strokeStyle=mane;c.lineWidth=3.2;c.beginPath();c.moveTo(13,-41);c.quadraticCurveTo(19,-50-sp*2,hx-7,hy-5);c.stroke();c.lineWidth=1.6;for(let i=0;i<5;i++){const k=i/5,mx=lerp(14,hx-8,k),my=lerp(-42,hy-5,k)-3*Math.sin(k*3);c.beginPath();c.moveTo(mx,my);c.lineTo(mx-3-sp*4,my+4+Math.sin(G.t*6+i)*sp*1.5);c.stroke();}
  if(h.saddle){c.fillStyle='#8a2b22';c.beginPath();c.moveTo(-10,-41.5);c.lineTo(9,-42);c.lineTo(10,-31);c.lineTo(-11,-30.5);c.fill();c.fillStyle='#e8c35a';c.fillRect(-11,-31.6,21.5,1.2);c.fillStyle='#4a2c1a';c.beginPath();c.moveTo(-8,-43);c.quadraticCurveTo(-9,-47,-5,-46);c.lineTo(5,-45);c.quadraticCurveTo(8,-47,8,-42.5);c.lineTo(5,-36);c.lineTo(-6,-36);c.fill();
    c.strokeStyle='#2a1c14';c.lineWidth=1;c.beginPath();c.moveTo(6,-44);c.quadraticCurveTo(18,-42,hx-2,hy+3.5);c.stroke();
    c.fillStyle='#f1e8d2';c.fillRect(-10.6,-39,20,.9);c.fillRect(-10.8,-34.4,20.6,.9);c.fillStyle='#33558a';c.fillRect(-10.7,-36.8,20.4,1);c.fillStyle='#3a2216';c.beginPath();c.moveTo(4.4,-45);c.lineTo(5.4,-49.4);c.lineTo(7.4,-49);c.lineTo(7.4,-44);c.fill();c.fillStyle='#5a3420';c.beginPath();c.moveTo(-8.4,-43.4);c.quadraticCurveTo(-10.4,-48.4,-6.6,-47);c.lineTo(-5,-44);c.fill();
    c.fillStyle='#5a3a22';c.beginPath();c.roundRect(-17.4,-37,8,9,2);c.fill();c.fillStyle='#3a2216';c.fillRect(-17.4,-34.4,8,1.1);c.fillStyle='#c8a040';c.fillRect(-14,-33.6,1.4,1.8);c.fillStyle='#8a7a5a';c.beginPath();c.ellipse(-13.4,-41,4.4,2.6,0,0,TAU);c.fill();c.fillStyle='#b8342c';c.fillRect(-15.4,-43.4,1,4.8);c.fillRect(-12.4,-43.4,1,4.8);
    c.strokeStyle='#2a1c14';c.lineWidth=1.3;c.beginPath();c.moveTo(13,-33);c.quadraticCurveTo(19,-29,22,-30);c.stroke();c.lineWidth=1;c.beginPath();c.moveTo(-2,-30.4);c.quadraticCurveTo(0,-23.6,3,-22.4);c.stroke();}
  if(T.wx.snowCover>.3){const k=((G.t*.6+h.x*.07)%1+1)%1;if(k<.5){c.fillStyle='rgba(255,255,255,'+(.45*(1-k/.5))+')';c.beginPath();c.arc(hx+13+k*12,hy+5-k*3,1.6+k*7,0,TAU);c.fill();}}
  if(h.rider)h.rider(c,sp,gal);
  leg(-11,-27.5,pH[0],false,false);leg(17.5,-27,pF[0],true,false);
  if(h.saddle){c.strokeStyle='#3a2a1e';c.lineWidth=1;c.beginPath();c.moveTo(0,-36);c.lineTo(1,-27);c.stroke();}
  c.restore();
}
// the man himself, sitting the saddle: duster flying, one arm free to toss or shoot
function riderOn(L,o){return (c,sp,gal)=>{
  const lean=gal*.22+sp*.04;c.save();c.translate(-1,-45);c.rotate(lean);
  if(o.duster){const fl=sp*9,w=Math.sin(G.t*11)*sp*2.2;c.fillStyle=o.duster;c.beginPath();c.moveTo(-3.5,-15);c.lineTo(3,-15);c.lineTo(3.4,2);c.quadraticCurveTo(-4,6+w,-9-fl,4+w*1.6);c.quadraticCurveTo(-7-fl*.5,-4,-3.5,-15);c.fill();}
  c.strokeStyle=L.pant;c.lineWidth=4.2;c.lineCap='round';c.beginPath();c.moveTo(0,0);c.lineTo(6,4.5);c.lineTo(4,15);c.stroke();c.strokeStyle='#2a1c14';c.lineWidth=3.6;c.beginPath();c.moveTo(4,14);c.lineTo(4.4,17.5);c.lineTo(8,18);c.stroke();
  c.fillStyle=L.shirt;c.beginPath();c.moveTo(-4,-15.5);c.quadraticCurveTo(0,-17.5,4.2,-15.5);c.lineTo(3.6,1);c.lineTo(-3.6,1);c.fill();if(L.vest){c.fillStyle=L.vest;c.fillRect(-4,-15,3.4,15.6);c.fillRect(1.4,-15,2.6,15.6);}
  c.fillStyle='rgba(0,0,0,.18)';c.fillRect(1.4,-15,2.6,15.6);c.fillStyle='rgba(20,14,10,.5)';for(let q=0;q<4;q++)c.fillRect(.5,-13+q*3,.8,.8);c.fillStyle='#2a1c12';c.fillRect(-3.8,-.8,7.6,1.8);c.fillStyle='#d8b060';c.fillRect(.2,-1,2,2.2);c.fillStyle='#2a1c12';c.beginPath();c.moveTo(-3,.6);c.lineTo(.4,.8);c.lineTo(-.4,6.6);c.lineTo(-2.8,6);c.fill();c.fillStyle='#e8e0d0';c.fillRect(-2.2,-.6,1.5,1.9);
  c.fillStyle='#b8bcc4';c.beginPath();c.arc(3.4,17.4,1.2,0,TAU);c.fill();
  if(o.badge){c.fillStyle='#f0cc5a';c.beginPath();c.arc(2,-10.5,1.6,0,TAU);c.fill();}
  const hy=-21.5;c.fillStyle=L.skin;c.beginPath();c.arc(.6,hy,4.3,0,TAU);c.fill();c.fillStyle=shade(L.skin,-.18);c.beginPath();c.arc(-2.2,hy+.4,1.3,0,TAU);c.fill();c.fillStyle=L.skin;c.beginPath();c.moveTo(4.4,hy-.6);c.lineTo(6,hy+1.2);c.lineTo(4.2,hy+1.6);c.fill();c.fillStyle='#f4efe6';c.fillRect(2,hy-1.2,2.1,1.6);c.fillStyle='#1c1410';c.fillRect(3,hy-1.1,1.1,1.4);c.fillStyle='rgba(40,26,16,.8)';c.fillRect(1.8,hy-2.3,2.6,.7);if(!L.mask){c.fillStyle='#4a3626';c.beginPath();c.moveTo(2.2,hy+1.6);c.quadraticCurveTo(4.4,hy+1.2,5.6,hy+2.8);c.lineTo(2.4,hy+2.5);c.fill();c.fillRect(-2.4,hy-1,1.2,2.6);}
  if(L.mask){c.fillStyle='#8a2b22';c.beginPath();c.moveTo(-3.4,hy+.4);c.lineTo(4.8,hy+.4);c.lineTo(3.4,hy+5.4);c.lineTo(-1,hy+4.6);c.fill();}else if(o.scarf){c.fillStyle=o.scarf;c.beginPath();c.moveTo(-3.6,hy+3.2);c.lineTo(4,hy+3.6);c.lineTo(1,hy+7);c.fill();c.beginPath();c.moveTo(-3,hy+4);c.lineTo(-9-sp*5,hy+5+Math.sin(G.t*12)*sp*2);c.lineTo(-3,hy+6);c.fill();}
  c.fillStyle=L.hatc;c.beginPath();c.ellipse(.5,hy-3.2,8.6,1.9,-.08,0,TAU);c.fill();c.beginPath();c.moveTo(-3.6,hy-3.2);c.quadraticCurveTo(-4,hy-9.6,.4,hy-9);c.quadraticCurveTo(4.8,hy-9.6,4.4,hy-3.2);c.fill();c.fillStyle=o.band||shade(L.hatc,-.4);c.fillRect(-3.6,hy-4.8,8,1.4);
  // the free arm
  const t=o.arm||0,aim=o.aim;let a=.9,b=.7;if(aim!==undefined&&aim!==null){a=Math.PI/2-aim*(1)-lean;b=.05;}else if(t>0){const k=1-t;a=k<.35?lerp(.9,-2.4,k/.35):lerp(-2.4,1.5,(k-.35)/.65);b=.25;}
  const sX=.8,sY=-13.5,ex=sX+Math.sin(a)*7,ey=sY+Math.cos(a)*7,hx=ex+Math.sin(a+b)*6.6,hy2=ey+Math.cos(a+b)*6.6;c.strokeStyle=o.duster||L.shirt;c.lineWidth=3.1;c.beginPath();c.moveTo(sX,sY);c.lineTo(ex,ey);c.lineTo(hx,hy2);c.stroke();c.fillStyle=L.skin;c.beginPath();c.arc(hx,hy2,1.7,0,TAU);c.fill();
  if(aim!==undefined&&aim!==null){c.save();c.translate(hx,hy2);c.rotate(-aim-lean);c.fillStyle='#2e2e34';if(o.long){c.fillRect(-6,-1.2,20,2);c.fillStyle='#5a3a22';c.fillRect(-9,-1,7,3);}else{c.fillRect(0,-1.6,9,2.2);c.fillStyle='#5a3a22';c.fillRect(-1,-.4,3,4);}c.restore();o.muz=[hx+Math.cos(aim+lean)*10,hy2-Math.sin(aim+lean)*10-45];}
  c.restore();};}
// ---------- cattle: longhorns
function drawCow(c,e){const f=e.face||1,ph=e.ph||0,mv=e.moving?1:0,col=['#8a4a2a','#d8c9b0','#3a2a22','#b0703a'][e.v%4],sp=['#f1e8d2','#8a4a2a','#f1e8d2','#f1e8d2'][e.v%4];
  c.save();c.translate(e.x,e.z||0);if(e.rot){c.rotate(e.rot);}c.fillStyle='rgba(0,0,0,.25)';if(!e.air){c.beginPath();c.ellipse(0,.6,19,3,0,0,TAU);c.fill();}c.scale(f*(e.scale||1),e.scale||1);c.lineCap='round';
  for(const [lx,phs,far] of [[11,.5,1],[-10,0,1],[-13,.5,0],[13,0,0]]){const a=Math.sin(ph+phs*TAU)*.45*mv;c.strokeStyle=far?shade(col,-.3):col;c.lineWidth=3.6;c.beginPath();c.moveTo(lx,-13);c.lineTo(lx+Math.sin(a)*12,-13+Math.cos(a)*12.5);c.stroke();c.strokeStyle='#1c1410';c.lineWidth=3.2;c.beginPath();c.moveTo(lx+Math.sin(a)*10.6,-13+Math.cos(a)*11);c.lineTo(lx+Math.sin(a)*12,-13+Math.cos(a)*12.5);c.stroke();}
  c.fillStyle=col;c.beginPath();c.moveTo(-18,-25);c.quadraticCurveTo(-21,-18,-17,-12);c.lineTo(15,-11);c.quadraticCurveTo(20,-16,18,-25);c.quadraticCurveTo(0,-28.5,-18,-25);c.fill();c.fillStyle=sp;c.beginPath();c.ellipse(-4,-20,6,4,.3,0,TAU);c.ellipse(9,-15,4,2.6,0,0,TAU);c.fill();
  const hd=e.graze?9:0;c.fillStyle=col;c.beginPath();c.moveTo(15,-25);c.lineTo(26,-24+hd);c.lineTo(28,-17+hd);c.lineTo(22,-15+hd);c.lineTo(15,-17);c.fill();c.fillStyle='#e8c0a8';c.fillRect(25,-19.5+hd,3.4,3.4);c.fillStyle='#120c08';c.fillRect(22,-22.5+hd,1.2,1.4);
  c.strokeStyle='#efe6d0';c.lineWidth=1.8;c.beginPath();c.moveTo(19,-25+hd);c.quadraticCurveTo(10,-31+hd,7,-36+hd);c.moveTo(22,-25+hd);c.quadraticCurveTo(31,-30+hd,35,-35+hd);c.stroke();
  c.strokeStyle=shade(col,-.2);c.lineWidth=1.6;c.beginPath();c.moveTo(-18,-23);c.quadraticCurveTo(-23,-18,-21+Math.sin(G.t*3+e.x)*2,-10);c.stroke();c.fillStyle='#2a1c14';c.beginPath();c.ellipse(-21+Math.sin(G.t*3+e.x)*2,-8.6,1.5,2.4,0,0,TAU);c.fill();
  c.fillStyle='rgba(0,0,0,.16)';c.beginPath();c.moveTo(-17,-13.5);c.lineTo(15,-12.4);c.quadraticCurveTo(0,-15.4,-17,-15);c.fill();c.fillStyle='rgba(255,255,255,.1)';c.beginPath();c.ellipse(-2,-24.6,12,1.8,0,0,TAU);c.fill();c.fillStyle=shade(col,-.25);c.beginPath();c.ellipse(16.4,-25.4+hd,2.6,1.5,-.5,0,TAU);c.fill();c.fillStyle='rgba(255,255,255,.7)';c.fillRect(22.2,-22.5+hd,.5,.5);c.strokeStyle='rgba(60,30,16,.55)';c.lineWidth=.8;c.beginPath();c.arc(-11,-18.4,2.2,0,TAU);c.moveTo(-12.4,-18.4);c.lineTo(-9.6,-18.4);c.stroke();c.fillStyle='#e8b8a8';if(e.v%2===0){c.beginPath();c.ellipse(-6,-11.6,3,1.6,0,0,Math.PI);c.fill();}c.restore();}
// ---------- the train: a 4-4-0 with a diamond stack, a tender, and whatever the station has earned behind it
const CARLEN={loco:150,tender:70,pass:126,cattle:118,gat:112,caboose:86};
function drawTrain(c,tr){
  const n=SK.night,roll=-tr.x/15;c.save();c.translate(tr.x,-10);let x=0;
  const wheel=(wx,r,col,drive)=>{c.fillStyle='#1a1a1e';c.beginPath();c.arc(wx,-r,r,0,TAU);c.fill();c.fillStyle=col;c.beginPath();c.arc(wx,-r,r-1.6,0,TAU);c.fill();c.strokeStyle='#1a1a1e';c.lineWidth=1.3;c.beginPath();const a0=-tr.x/r;for(let i=0;i<(drive?8:5);i++){const a=a0+i*TAU/(drive?8:5);c.moveTo(wx,-r);c.lineTo(wx+Math.cos(a)*(r-1.6),-r+Math.sin(a)*(r-1.6));}c.stroke();c.fillStyle='#1a1a1e';c.beginPath();c.arc(wx,-r,r*.22,0,TAU);c.fill();};
  for(const car of tr.cars){const L=CARLEN[car];
    if(car==='loco'){c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);
      c.fillStyle='#6a1e1a';c.beginPath();c.moveTo(x-12,-1);c.lineTo(x+8,-22);c.lineTo(x+16,-22);c.lineTo(x+16,-1);c.fill();c.strokeStyle='#2a1010';c.lineWidth=1.2;c.beginPath();for(let i=0;i<5;i++){c.moveTo(x+8+i*1.6,-22);c.lineTo(x-12+i*6,-1);}c.stroke();
      const g=c.createLinearGradient(0,-56,0,-24);g.addColorStop(0,'#4a4c56');g.addColorStop(.3,'#24252c');g.addColorStop(1,'#0e0e12');c.fillStyle=g;c.fillRect(x+14,-56,92,32);c.fillStyle='#16161a';c.fillRect(x+8,-54,8,28);
      c.fillStyle='#c9a44a';for(const bxx of [34,58,82])c.fillRect(x+bxx,-56,2.2,32);
      c.fillStyle='rgba(255,255,255,.22)';for(let px=x+18;px<x+104;px+=4.4){c.fillRect(px,-54.6,.9,.9);c.fillRect(px,-26.6,.9,.9);}c.strokeStyle='#b8bcc4';c.lineWidth=.9;c.beginPath();c.moveTo(x+16,-46);c.lineTo(x+103,-46);c.stroke();c.fillStyle='#b8bcc4';for(const px of [x+20,x+48,x+76,x+100])c.fillRect(px-.5,-46,1,3);
      c.fillStyle='#c9a44a';c.beginPath();c.arc(x+10.4,-40,4.4,0,TAU);c.fill();c.fillStyle='#16161a';c.beginPath();c.arc(x+10.4,-40,3.3,0,TAU);c.fill();c.fillStyle='#c9a44a';c.font='5px '+FONT;c.textAlign='center';c.textBaseline='middle';c.fillText('4',x+10.4,-39.6);
      c.fillStyle='#34353e';c.fillRect(x+16,-23,128,2);c.fillStyle='#2a2a30';for(const px of [x+106,x+142]){c.fillRect(px,-18,5,1.4);c.fillRect(px,-13,5,1.4);c.fillRect(px,-18,1.2,10);c.fillRect(px+3.8,-18,1.2,10);}
      c.fillStyle='#1a1a1e';c.fillRect(x+22,-78,9,22);c.beginPath();c.moveTo(x+18,-78);c.lineTo(x+13,-94);c.lineTo(x+40,-94);c.lineTo(x+35,-78);c.fill();c.fillStyle='#2e2e36';c.fillRect(x+12,-97,29,3.5);
      c.fillStyle='#c9a44a';c.beginPath();c.arc(x+54,-56,8,Math.PI,0);c.fill();c.fillRect(x+46,-57,16,2);c.fillStyle='#24252c';c.beginPath();c.arc(x+84,-56,7,Math.PI,0);c.fill();c.fillStyle='#c9a44a';c.beginPath();c.arc(x+69,-63,3.6,Math.PI,0);c.lineTo(x+73.5,-59);c.lineTo(x+64.5,-59);c.fill();c.fillRect(x+68.3,-68,1.4,5);
      c.fillStyle='#2e2e36';c.fillRect(x+4,-68,13,12);c.fillStyle=n>.2?'#fff2c0':'#c9c2a8';c.beginPath();c.arc(x+5,-62,4.6,0,TAU);c.fill();
      c.fillStyle='#b8bcc4';c.fillRect(x+90.4,-66,1.2,5);c.fillRect(x+89,-67.4,4,1.6);c.fillStyle='#7a1e1a';c.fillRect(x+104,-72,42,54);c.strokeStyle='#e8c35a';c.lineWidth=.8;c.strokeRect(x+107,-44,36,12);c.fillStyle='#e8c35a';c.font='6px '+FONT;c.textAlign='center';c.textBaseline='middle';c.fillText('No. 4',x+125,-37.6);if(n>.2){c.fillStyle='rgba(255,120,40,'+(.55*n)+')';c.fillRect(x+106,-22,36,3);}c.fillStyle='#5a1612';c.fillRect(x+104,-30,42,12);c.fillStyle='#2e2e36';c.beginPath();c.moveTo(x+99,-72);c.quadraticCurveTo(x+125,-80,x+150,-72);c.lineTo(x+150,-69);c.lineTo(x+99,-69);c.fill();c.fillStyle=n>.3?'#ffcf80':'#33455a';c.fillRect(x+112,-64,14,16);c.fillRect(x+130,-64,10,16);c.strokeStyle='#e8c35a';c.lineWidth=1;c.strokeRect(x+111.5,-64.5,15,17);
      c.fillStyle='#1a1a1e';c.fillRect(x+12,-26,134,5);wheel(x+26,7.5,'#8a2420');wheel(x+44,7.5,'#8a2420');wheel(x+82,15,'#a02a24',1);wheel(x+116,15,'#a02a24',1);
      c.fillStyle='#34353e';c.fillRect(x+16,-25,24,11);c.fillStyle='#c9a44a';c.fillRect(x+16,-25,24,1.6);const cr=9.5,cA=-tr.x/15,p1x=x+82+Math.cos(cA)*cr,p1y=-15+Math.sin(cA)*cr,p2x=x+116+Math.cos(cA)*cr,p2y=-15+Math.sin(cA)*cr;
      c.strokeStyle='#b8bcc4';c.lineWidth=2.6;c.beginPath();c.moveTo(p1x,p1y);c.lineTo(p2x,p2y);c.stroke();c.lineWidth=2;c.beginPath();c.moveTo(x+40,-19.5);c.lineTo(p1x,p1y);c.stroke();c.fillStyle='#e0e3ea';c.beginPath();c.arc(p1x,p1y,2,0,TAU);c.arc(p2x,p2y,2,0,TAU);c.fill();
      if(n>.15){light(tr.x+x+5,-72,130,'#fff0c0',1);c.save();c.globalCompositeOperation='lighter';const bg=c.createLinearGradient(x,0,x-360,0);bg.addColorStop(0,'rgba(255,240,190,'+(.34*n)+')');bg.addColorStop(1,'rgba(255,240,190,0)');c.fillStyle=bg;c.beginPath();c.moveTo(x+2,-62);c.lineTo(x-360,-124);c.lineTo(x-360,4);c.fill();c.restore();light(tr.x+x-110,-40,150,'#ffe8b0',.75);light(tr.x+x-240,-30,150,'#ffe8b0',.5);light(tr.x+x+122,-56,60,'#ffb45a',.8);}
      }
    else if(car==='tender'){c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);c.fillStyle='#1c1c22';c.fillRect(x+2,-52,L-6,34);c.fillStyle='#7a1e1a';c.fillRect(x+4,-50,L-10,26);c.strokeStyle='#e8c35a';c.lineWidth=1;c.strokeRect(x+8,-46,L-18,18);c.fillStyle='#e8c35a';c.font='9px '+FONT;c.textAlign='center';c.textBaseline='middle';c.fillText('D & R',x+L/2-1,-36.5);
      c.fillStyle='#6a4a30';for(let i=0;i<9;i++)c.fillRect(x+8+i*6,-57-(i%3)*2,5.4,6+(i%3)*2);c.fillStyle='#1a1a1e';c.fillRect(x+2,-20,L-6,4);wheel(x+16,8,'#8a2420');wheel(x+34,8,'#8a2420');wheel(x+54,8,'#8a2420');}
    else if(car==='pass'){c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);c.fillStyle='#2f5a4a';c.fillRect(x+3,-64,L-6,46);c.fillStyle='#244538';c.fillRect(x+3,-34,L-6,16);c.fillStyle='#e8c35a';c.fillRect(x+3,-35,L-6,1.4);c.fillStyle='#22262c';c.beginPath();c.moveTo(x,-64);c.quadraticCurveTo(x+L/2,-72,x+L,-64);c.lineTo(x+L,-62);c.lineTo(x,-62);c.fill();c.fillRect(x+12,-72,L-24,5);
      for(let i=0;i<6;i++){const wx=x+12+i*((L-24)/6);c.fillStyle=n>.2?'rgba(255,205,120,'+(.5+.5*n)+')':'#33455a';c.fillRect(wx,-58,12,17);c.strokeStyle='#e8c35a';c.lineWidth=.8;c.strokeRect(wx,-58,12,17);if(n>.2&&i%2===0)light(tr.x+wx+6,-44,60,'#ffc070',.7);
        if(hash(i*3.3+tr.cars.length)>.4){c.fillStyle='rgba(30,20,14,.75)';c.beginPath();c.arc(wx+6,-48,3,0,TAU);c.fill();c.fillRect(wx+2.5,-45,7,4);}}
      c.fillStyle='#e8c35a';c.fillRect(x+3,-61,L-6,.9);c.fillStyle='#22262c';for(let px=x+22;px<x+L-20;px+=26)c.fillRect(px,-75,8,3);c.fillStyle='#3a2a1e';c.fillRect(x+3,-58,5,40);c.fillRect(x+L-8,-58,5,40);c.fillStyle='#b8bcc4';c.fillRect(x+1,-44,1,26);c.fillRect(x+L-2,-44,1,26);c.fillStyle='#22262c';c.fillRect(x-2,-18,8,2);c.fillRect(x+L-6,-18,8,2);
      c.fillStyle='#1a1a1e';c.fillRect(x+2,-20,L-4,4);c.fillStyle='#2a2a30';c.fillRect(x+8,-13,30,3);c.fillRect(x+L-38,-13,30,3);wheel(x+14,8,'#3a3c44');wheel(x+32,8,'#3a3c44');wheel(x+L-32,8,'#3a3c44');wheel(x+L-14,8,'#3a3c44');}
    else if(car==='cattle'){c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);c.fillStyle='#2a1c14';c.fillRect(x+3,-60,L-6,42);for(let i=0;i<tr.cattle;i++){const cx2=x+14+(i%5)*20;c.fillStyle=['#8a4a2a','#d8c9b0','#b0703a'][i%3];c.fillRect(cx2,-40,17,14);c.fillStyle='#efe6d0';c.fillRect(cx2+12,-46,7,2);}
      c.fillStyle='#7a5236';for(let yy=-60;yy<-19;yy+=6.5)c.fillRect(x+3,yy,L-6,3.6);for(let px=x+3;px<x+L-3;px+=18)c.fillRect(px,-60,3,42);c.fillStyle='#4a3020';c.fillRect(x,-63,L,4);c.fillStyle='#1a1a1e';c.fillRect(x+2,-20,L-4,4);wheel(x+14,8,'#3a3c44');wheel(x+32,8,'#3a3c44');wheel(x+L-32,8,'#3a3c44');wheel(x+L-14,8,'#3a3c44');}
    else if(car==='gat'){c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);const g=c.createLinearGradient(0,-50,0,-18);g.addColorStop(0,'#6a6e78');g.addColorStop(1,'#34363e');c.fillStyle=g;c.fillRect(x+3,-48,L-6,30);c.fillStyle='#2a2c32';for(let px=x+8;px<x+L-6;px+=12){c.beginPath();c.arc(px,-44,1.3,0,TAU);c.arc(px,-22,1.3,0,TAU);c.fill();}c.fillRect(x+3,-34,L-6,1.5);for(let i=0;i<4;i++){c.fillStyle='#101014';c.fillRect(x+16+i*24,-42,10,4);}
      c.fillStyle='#4a4d56';c.fillRect(x+L/2-22,-64,44,16);c.fillStyle='#2a2c32';c.fillRect(x+L/2-24,-66,48,3);const ga=tr.gatAim||Math.PI;c.save();c.translate(x+L/2,-58);c.rotate(ga);c.fillStyle='#1a1a1e';c.fillRect(0,-3,34,6);c.fillStyle='#b8bcc4';for(let i=0;i<3;i++)c.fillRect(6,-2.4+i*2,30,1);c.fillStyle='#c9a44a';c.fillRect(0,-4,8,8);c.restore();
      c.fillStyle='#1a1a1e';c.fillRect(x+2,-20,L-4,4);wheel(x+14,8,'#3a3c44');wheel(x+32,8,'#3a3c44');wheel(x+L-32,8,'#3a3c44');wheel(x+L-14,8,'#3a3c44');}
    else{c.fillStyle='rgba(0,0,0,.3)';c.fillRect(x,-3,L,5);c.fillStyle='#a02a24';c.fillRect(x+3,-58,L-6,40);c.fillStyle='#7a1e1a';for(let px=x+3;px<x+L-3;px+=7)c.fillRect(px,-58,.9,40);c.fillStyle='#22262c';c.fillRect(x,-61,L,4);c.fillStyle='#a02a24';c.fillRect(x+L/2-14,-74,28,14);c.fillStyle='#22262c';c.fillRect(x+L/2-17,-77,34,4);c.fillStyle=n>.2?'#ffcf80':'#33455a';c.fillRect(x+L/2-10,-71,8,8);c.fillRect(x+L/2+2,-71,8,8);c.fillRect(x+14,-50,12,14);c.fillRect(x+L-26,-50,12,14);
      c.fillStyle=n>.2?'#ff4a3a':'#8a2420';c.beginPath();c.arc(x+L-2,-40,2.6,0,TAU);c.fill();if(n>.2)light(tr.x+x+L,-40,60,'#ff4030',.8);c.fillStyle='#1a1a1e';c.fillRect(x+2,-20,L-4,4);wheel(x+16,8,'#3a3c44');wheel(x+L-16,8,'#3a3c44');}
    c.fillStyle='#1a1a1e';c.fillRect(x+L-2,-16,8,3);x+=L+5;}
  c.restore();
}
const trainLen=tr=>tr.cars.reduce((a,k)=>a+CARLEN[k]+5,0);
// ---------- a twister: a leaning funnel of stacked rings, a skirt of dust, and whatever it has picked up
function drawTwister(c,tw){
  const top=-(V.gy/V.s)-30,Hh=-top,x=tw.x,a=tw.a;c.save();
  for(let i=0;i<34;i++){const k=i/33,y=-k*Hh,r=(18+Math.pow(k,1.7)*210)*a*(1+.08*Math.sin(G.t*3+i)),cx=x+Math.sin(k*4.2+G.t*1.7)*30*k*(1-k*.4)+Math.sin(G.t*.9)*14*k,sh=.5+.5*Math.sin(G.t*9+i*.9);
    c.fillStyle='rgba('+(52+sh*26|0)+','+(48+sh*22|0)+','+(42+sh*18|0)+','+(.52*a)+')';c.beginPath();c.ellipse(cx,y,r,r*.2+5,0,0,TAU);c.fill();
    c.strokeStyle='rgba(225,215,195,'+(.34*a)+')';c.lineWidth=2.2;const ph=G.t*(7-k*3)+i*.6;c.beginPath();c.ellipse(cx,y,r,r*.2+5,0,ph%TAU,(ph%TAU)+1.1);c.stroke();
    c.strokeStyle='rgba(20,18,16,'+(.28*a)+')';c.beginPath();c.ellipse(cx,y,r*.96,r*.19+4,0,(ph+2.6)%TAU,((ph+2.6)%TAU)+1.3);c.stroke();}
  for(let i=0;i<14;i++){const ph=G.t*.9+i*.7,r=40+22*Math.sin(ph*2+i);c.fillStyle='rgba(150,120,88,'+(.36*a)+')';c.beginPath();c.ellipse(x+Math.cos(ph*3+i)*70,-8-(i%4)*10,r*1.7,r*.55,0,0,TAU);c.fill();}
  for(const d of tw.debris){const k=d.h/Hh,r=(24+Math.pow(k,1.7)*210)*a*1.1,an=d.a,px=x+Math.cos(an)*r+Math.sin(k*4.2+G.t*1.7)*30*k,py=-d.h+Math.sin(an)*r*.2,front=Math.sin(an)>0;c.globalAlpha=(front?1:.5)*a;
    if(d.kind==='cow'){drawCow(c,{x:px,z:py,face:1,v:d.v,rot:d.spin,air:1,scale:front?1:.8});}
    else{c.save();c.translate(px,py);c.rotate(d.spin);c.fillStyle=d.kind==='plank'?'#7a5a3c':d.kind==='roof'?'#6b3a2a':'#8a7a5a';if(d.kind==='weed'){c.strokeStyle='#8a7a5a';c.lineWidth=1;c.beginPath();c.arc(0,0,6,0,TAU);c.arc(0,0,3,0,TAU);c.stroke();}else c.fillRect(-d.s,-1.6,d.s*2,d.kind==='roof'?6:3.2);c.restore();}}
  c.globalAlpha=1;c.restore();
}
function drawUfo(c,u){c.save();c.translate(u.x,u.y);const tl=Math.sin(G.t*2)*.05;c.rotate(tl);
  if(u.beam>0){c.save();c.globalCompositeOperation='lighter';const g=c.createLinearGradient(0,0,0,-u.y);g.addColorStop(0,'rgba(140,255,200,'+(.5*u.beam)+')');g.addColorStop(1,'rgba(140,255,200,'+(.12*u.beam)+')');c.fillStyle=g;c.beginPath();c.moveTo(-12,6);c.lineTo(12,6);c.lineTo(46,-u.y);c.lineTo(-46,-u.y);c.fill();c.restore();light(u.x,-10,170,'#8affc8',u.beam);}
  const g=c.createLinearGradient(0,-10,0,10);g.addColorStop(0,'#c9d2e0');g.addColorStop(1,'#4a5266');c.fillStyle=g;c.beginPath();c.ellipse(0,0,44,10,0,0,TAU);c.fill();c.fillStyle='rgba(150,255,220,.75)';c.beginPath();c.ellipse(0,-6,17,12,0,Math.PI,0);c.fill();c.fillStyle='rgba(255,255,255,.5)';c.beginPath();c.ellipse(-6,-11,5,3,-.4,0,TAU);c.fill();
  for(let i=0;i<7;i++){const a=G.t*3+i*TAU/7,px=Math.cos(a)*36,d=Math.sin(a);if(d<-.2)continue;c.fillStyle=['#ff5a4a','#ffd84a','#5affc0'][i%3];c.beginPath();c.arc(px,2+d*2,2.2,0,TAU);c.fill();}
  light(u.x,u.y,150,'#8affc8',.8);c.restore();}

// ---------- the dog that has adopted you, and the hens that own the street
function drawDog(c,d){const sp=clamp(d.sp||0,0,1.6),ph=d.ph;c.save();c.translate(d.x,d.z);c.fillStyle='rgba(0,0,0,.24)';c.beginPath();c.ellipse((SK.shx||0)*8,.5,9+Math.abs(SK.shx||0)*8,1.8,0,0,TAU);c.fill();c.scale(d.face,1);c.lineCap='round';
  const bob=sp>.05?Math.abs(Math.sin(ph))*1.2:0,sit=d.sit>0&&sp<.05;c.translate(0,-bob);
  if(sit){c.fillStyle='#b98a52';c.beginPath();c.moveTo(-5,0);c.quadraticCurveTo(-7,-7,-1,-10);c.lineTo(4,-9);c.lineTo(3,0);c.fill();c.strokeStyle='#b98a52';c.lineWidth=2;c.beginPath();c.moveTo(3,-8);c.lineTo(3.5,0);c.stroke();}
  else{for(const [lx,o,far] of [[5,0,1],[-5,.5,1],[-6,0,0],[6,.5,0]]){const a=Math.sin(ph+o*TAU)*(.3+sp*.5)*(sp>.05?1:0);c.strokeStyle=far?'#8f6a3c':'#b98a52';c.lineWidth=2;c.beginPath();c.moveTo(lx,-6);c.lineTo(lx+Math.sin(a)*6,-6+Math.cos(a)*6);c.stroke();}
    c.fillStyle='#b98a52';c.beginPath();c.ellipse(0,-8,8.5,3.6,0,0,TAU);c.fill();c.fillStyle='#f1e8d2';c.beginPath();c.ellipse(4,-6.6,3.6,1.8,0,0,TAU);c.fill();}
  const hx=sit?4:9,hy=sit?-13:-11.5;c.fillStyle='#b98a52';c.beginPath();c.ellipse(hx,hy,3.6,3.1,0,0,TAU);c.fill();c.beginPath();c.moveTo(hx+2,hy-1.4);c.lineTo(hx+7,hy+.2);c.lineTo(hx+6.6,hy+2);c.lineTo(hx+1.5,hy+2.4);c.fill();c.fillStyle='#1c1410';c.beginPath();c.arc(hx+6.8,hy+.6,.9,0,TAU);c.fill();c.fillRect(hx+1.6,hy-1.4,1,1.1);
  c.fillStyle='#6a4a2a';c.beginPath();c.moveTo(hx-2.6,hy-2.4);c.lineTo(hx-3.4,hy+3.4-(d.bark>0?3:0));c.lineTo(hx-.4,hy-1.4);c.fill();if(d.bark>0){c.strokeStyle='rgba(255,255,255,.7)';c.lineWidth=.8;c.beginPath();c.arc(hx+10,hy,3,-.6,.6);c.arc(hx+10,hy,5.5,-.5,.5);c.stroke();}
  const wag=Math.sin(G.t*(sit||sp<.05?14:7))*.5;c.strokeStyle='#b98a52';c.lineWidth=1.8;c.beginPath();c.moveTo(sit?-5:-8,sit?-3:-9);c.quadraticCurveTo(sit?-10:-12,sit?-4:-13,(sit?-11:-11)+wag*3,(sit?-8:-17)+Math.abs(wag));c.stroke();c.restore();}
function drawHen(c,x,z,face,peck,run,v){c.save();c.translate(x,z);c.fillStyle='rgba(0,0,0,.2)';c.beginPath();c.ellipse(0,.3,4.5,1.2,0,0,TAU);c.fill();c.scale(face,1);const col=['#f1e8d2','#a8582a','#3a3230','#d8b06a'][v%4],hop=run?Math.abs(Math.sin(G.t*22+x))*3:0;c.translate(0,-hop);
  c.strokeStyle='#d8a030';c.lineWidth=.9;c.beginPath();const lg=run?Math.sin(G.t*30)*2:0;c.moveTo(-1,-3);c.lineTo(-1+lg,0);c.moveTo(1.4,-3);c.lineTo(1.4-lg,0);c.stroke();
  c.fillStyle=col;c.beginPath();c.ellipse(0,-5,4.4,3.2,-.2,0,TAU);c.fill();c.beginPath();c.moveTo(-3.4,-6);c.lineTo(-7,-9.5);c.lineTo(-4,-4);c.fill();if(run){c.beginPath();c.ellipse(-.5,-7.5,3.4,1.6,-.8+Math.sin(G.t*40)*.6,0,TAU);c.fill();}
  const hy=peck?-2.6:-9;c.beginPath();c.arc(4.2,hy,2,0,TAU);c.fill();c.fillStyle='#c8342c';c.fillRect(3.4,hy-3,1.8,1.4);c.fillStyle='#e0a030';c.beginPath();c.moveTo(6,hy-.5);c.lineTo(8.4,hy+.4);c.lineTo(6,hy+1);c.fill();c.fillStyle='#120c08';c.fillRect(4.6,hy-.8,.8,.8);c.restore();}
