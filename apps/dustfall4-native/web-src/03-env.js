// ---------- the picture: one canvas, drawn in world units with the street at y=0 and up as minus
const C=document.getElementById('game'),X=C.getContext('2d');
let W=800,H=450,DPR=1,S=1,GY=340;
const V={cx:0,s:1,w:800,h:450,gy:340,dpr:1};     // the view being drawn (the main camera, or the little raid window)
const LIGHTS=[];let LC=mkc(8,8),LX=LC.getContext('2d');
function resize(){
  const vv=window.visualViewport,w=Math.max(200,Math.round(vv?vv.width:innerWidth)),h=Math.max(160,Math.round((vv?vv.height:innerHeight)-6));
  DPR=Math.min(window.devicePixelRatio||1,w*h>700000?1.5:2);W=w;H=h;C.width=Math.round(W*DPR);C.height=Math.round(H*DPR);C.style.width=W+'px';C.style.height=H+'px';
  S=Math.min(H/430,W/640);GY=Math.round(H-104*S-(H>W?H*.10:0));
  LC=mkc(Math.ceil(W/3),Math.ceil(H/3));LX=LC.getContext('2d');
  document.body.classList.toggle('portrait',H>W*1.05);
}
const setCam=(c,par=1,yo=0)=>c.setTransform(V.s*V.dpr,0,0,V.s*V.dpr,(V.w/2-V.cx*par*V.s)*V.dpr,(V.gy+yo)*V.dpr);
const setScr=c=>c.setTransform(V.dpr,0,0,V.dpr,0,0);
const sx=(x,par=1)=>V.w/2+(x-V.cx*par)*V.s,sy=y=>V.gy+y*V.s;
const light=(x,y,r,c='#ffb060',k=1)=>{LIGHTS.push({x:sx(x),y:sy(y),r:r*V.s,c,k});};

// ---------- sky colours through the day
const SKYK=[[0,'#46508c','#f2a877'],[.07,'#4f8fd0','#f6d9b0'],[.16,0,0],[.5,0,0],[.585,'#4a6aa8','#f5bd78'],[.645,'#2e2a60','#e2643e'],[.71,'#0a0f2c','#1b2850'],[.94,'#0a0f2c','#1b2850'],[.985,'#232a5c','#a85f55'],[1,'#46508c','#f2a877']];
const SK={top:'#000000',bot:'#000000',night:0,sunx:0,suny:0,sunc:'#fff',u:0,amb:'#ffffff'};
function skyNow(){
  const t=T.tod,tw=TOWNS[T.i];let i=0;while(i<SKYK.length-2&&t>=SKYK[i+1][0])i++;
  const a=SKYK[i],b=SKYK[i+1],k=(t-a[0])/(b[0]-a[0]),st=clamp(T.wx.storm+T.wx.dust*.6+(T.wx.twister?.7:0),0,1);
  let top=mixh(a[1]||tw.sky.d0,b[1]||tw.sky.d0,k),bot=mixh(a[2]||tw.sky.d1,b[2]||tw.sky.d1,k);
  const stc=T.wx.twister?'#4d5a44':T.wx.dust>.3?'#a07a52':'#4a4e5c';
  SK.top=mixh(top,shade(stc,-.35),st*.85);SK.bot=mixh(bot,stc,st*.8);SK.night=nightAmt(t);
  const day=t<NIGHT0,u=day?t/NIGHT0:(t-NIGHT0)/(1-NIGHT0);SK.u=u;SK.day=day;
  SK.sunx=V.w*(.08+.84*u);SK.suny=V.gy-18*V.s-Math.sin(u*Math.PI)*V.gy*.74;
  const low=day?1-clamp(Math.sin(u*Math.PI)*2.2,0,1):0;SK.shx=day?(u<.5?1:-1)*low*(1-st):0;SK.dusk=Math.min(1,clamp(1-Math.abs(t-.63)/.09,0,1)+clamp(1-Math.abs(t)/.06,0,1)+clamp(1-Math.abs(t-1)/.05,0,1))*(1-st);
  SK.sunc=day?mixh('#ff9a4a','#fff6d8',clamp(Math.sin(u*Math.PI)*1.8,0,1)):'#e8eeff';
}
// ---------- clouds, drawn once as soft sprites in three tints
const CLOUDS=[];let cloudSpr=null;
function makeClouds(){
  cloudSpr=[];for(let v=0;v<4;v++){const set=[];for(const [body,under] of [['#ffffff','#c9d6e6'],['#ffc49a','#c7667a'],['#3c4a78','#20284c'],['#565a68','#2c2f3a']]){
    const c=mkc(420,170),x=c.getContext('2d');
    for(let pass=0;pass<2;pass++)for(let i=0;i<16;i++){const px=60+hash(v*31+i)*300,py=95-hash(v*17+i*3)*52*Math.sin((px-40)/340*Math.PI)+pass*14,r=30+hash(v*7+i*5)*40;
      const g=x.createRadialGradient(px,py,0,px,py,r);g.addColorStop(0,pass?body:under);g.addColorStop(.6,rgba(pass?body:under,.75));g.addColorStop(1,rgba(pass?body:under,0));x.fillStyle=g;x.beginPath();x.arc(px,py-(pass?12:0),r,0,TAU);x.fill();}
    set.push(c);}cloudSpr.push(set);}
  CLOUDS.length=0;for(let i=0;i<11;i++)CLOUDS.push({x:hash(i*3.3)*1.6-.3,y:.04+hash(i*7.7)*.36,s:.5+hash(i*1.9)*.9,sp:.003+hash(i*5.1)*.006,v:i%4,st:i>6});
}
const STARS=[];for(let i=0;i<170;i++)STARS.push([hash(i*1.7),hash(i*3.9)*.74,.5+hash(i*9.1)*1.3,hash(i*5.3)*TAU]);

function drawSky(c){
  setScr(c);const g=c.createLinearGradient(0,0,0,V.gy);g.addColorStop(0,SK.top);g.addColorStop(.72,mixh(SK.top,SK.bot,.72));g.addColorStop(1,SK.bot);c.fillStyle=g;c.fillRect(0,0,V.w,V.gy+2);
  const st=clamp(T.wx.storm+(T.wx.twister?.8:0)+T.wx.dust*.7,0,1),n=SK.night;
  if(SK.day&&st<.9){                                   // the sun, its glow, and long rays when it is low
    const lowSun=1-clamp(Math.sin(SK.u*Math.PI)*2.2,0,1),r=(26+lowSun*16)*V.s;
    let gl=c.createRadialGradient(SK.sunx,SK.suny,0,SK.sunx,SK.suny,r*9);gl.addColorStop(0,rgba(SK.sunc,.55*(1-st)));gl.addColorStop(.25,rgba(SK.sunc,.16*(1-st)));gl.addColorStop(1,rgba(SK.sunc,0));
    c.fillStyle=gl;c.fillRect(0,0,V.w,V.gy);
    if(lowSun>.3){c.save();c.globalCompositeOperation='lighter';c.translate(SK.sunx,SK.suny);for(let i=0;i<9;i++){const a=-Math.PI*.5+(i-4)*.33+Math.sin(G.t*.07+i)*.05,wd=.05+.03*hash(i);
      const rg=c.createLinearGradient(0,0,Math.cos(a)*V.w*.9,Math.sin(a)*V.w*.9);rg.addColorStop(0,rgba(SK.sunc,.10*lowSun*(1-st)));rg.addColorStop(1,rgba(SK.sunc,0));c.fillStyle=rg;
      c.beginPath();c.moveTo(0,0);c.lineTo(Math.cos(a-wd)*V.w,Math.sin(a-wd)*V.w);c.lineTo(Math.cos(a+wd)*V.w,Math.sin(a+wd)*V.w);c.fill();}c.restore();}
    c.fillStyle=SK.sunc;c.beginPath();c.arc(SK.sunx,SK.suny,r,0,TAU);c.fill();
  }
  // clouds: two tints cross-faded by the hour, a storm deck on top
  const dusk=clamp(1-Math.abs(T.tod-.63)/.09,0,1)+clamp(1-Math.abs(T.tod-.0)/.06,0,1)+clamp(1-Math.abs(T.tod-1)/.05,0,1);
  for(const cl of CLOUDS){const xx=((cl.x+G.t*cl.sp*(1+st*6))%1.9+1.9)%1.9-.45,w=420*cl.s*V.s*1.15,h=170*cl.s*V.s*1.15,px=xx*V.w-V.cx*.02*V.s%50,py=cl.y*V.gy;
    const base=cl.st?st:1;if(base<.02)continue;const set=cloudSpr[cl.v];
    if(st>0){c.globalAlpha=base*st*.95;c.drawImage(set[3],px,py-(cl.st?20:0),w*(cl.st?1.7:1),h*(cl.st?1.5:1));}
    if(!cl.st){c.globalAlpha=(1-st)*(1-n)*(1-Math.min(1,dusk))*.92;if(c.globalAlpha>.01)c.drawImage(set[0],px,py,w,h);
      c.globalAlpha=(1-st)*Math.min(1,dusk)*.95;if(c.globalAlpha>.01)c.drawImage(set[1],px,py,w,h);
      c.globalAlpha=(1-st)*n*(1-Math.min(1,dusk))*.85;if(c.globalAlpha>.01)c.drawImage(set[2],px,py,w,h);}}
  c.globalAlpha=1;
  if(SK.day&&st<.5){c.strokeStyle=rgba('#2a2018',.55);c.lineWidth=1.3*V.s;c.lineCap='round';for(let i=0;i<6;i++){const bx2=((hash(i*4.1)+G.t*.012*(1+hash(i)*.6))%1.2-.1)*V.w,by2=(.14+hash(i*2.3)*.3)*V.gy+Math.sin(G.t*.7+i)*6,fl=Math.sin(G.t*7+i*2)*3*V.s,wsp=5*V.s*(.7+hash(i*9)*.6);c.beginPath();c.moveTo(bx2-wsp,by2-fl);c.quadraticCurveTo(bx2-wsp*.4,by2-fl*.2-1,bx2,by2);c.quadraticCurveTo(bx2+wsp*.4,by2-fl*.2-1,bx2+wsp,by2-fl);c.stroke();}}
}
// stars, moon and the northern lights are drawn after the dark goes on, so they shine through it
// high thin cloud on a fair day
function drawCirrus(c){const k=SK.day*(1-clamp(T.wx.storm+T.wx.dust,0,1));if(k<.1)return;setScr(c);c.fillStyle='#ffffff';
  for(let i=0;i<7;i++){const x=(((hash(i*2.3)+G.t*.0016*(1+hash(i)))%1.4+1.4)%1.4-.2)*V.w,y=(.05+hash(i*3.7)*.24)*V.gy,rx=(110+hash(i*5.1)*170)*V.s;c.globalAlpha=k*(.1+hash(i*7.3)*.1);c.save();c.translate(x,y);c.rotate(-.1+hash(i)*.08);c.beginPath();c.ellipse(0,0,rx,2.6*V.s,0,0,TAU);c.fill();c.beginPath();c.ellipse(rx*.3,5*V.s,rx*.6,1.8*V.s,0,0,TAU);c.fill();c.beginPath();c.ellipse(-rx*.4,-4*V.s,rx*.45,1.5*V.s,0,0,TAU);c.fill();c.restore();}c.globalAlpha=1;}
function drawNightSky(c){
  drawCirrus(c);
  const n=SK.night,st=clamp(T.wx.storm+(T.wx.twister?1:0)+T.wx.dust,0,1),a=n*(1-st);if(a<.03)return;setScr(c);
  // the Milky Way, and now and then a shooting star
  {c.save();c.translate(V.w*.56,V.gy*.36);c.rotate(-.44);const bw=70*V.s,mg=c.createLinearGradient(0,-bw,0,bw);mg.addColorStop(0,'rgba(150,170,255,0)');mg.addColorStop(.5,'rgba(170,185,255,'+(.13*a)+')');mg.addColorStop(1,'rgba(150,170,255,0)');c.fillStyle=mg;c.fillRect(-V.w,-bw,V.w*2,bw*2);c.fillStyle='#e6ecff';for(let i=0;i<120;i++){const u=hash(i*1.31)*2-1,v=(hash(i*2.17)+hash(i*5.3)-1)*.8,r=(.5+hash(i*4.1)*.7)*V.s;c.globalAlpha=a*(.25+hash(i*3.7)*.45);c.fillRect(u*V.w,v*bw,r,r);}c.restore();c.globalAlpha=1;
    const sn=Math.floor(G.t/9),st2=G.t-sn*9;if(st2<.8&&hash(sn*3.3)>.35){const x0=(.15+hash(sn*1.7)*.7)*V.w,y0=(.06+hash(sn*2.9)*.3)*V.gy,dx=(120+hash(sn)*120)*V.s*(hash(sn*7)>.5?1:-1),dy=60*V.s,u=st2/.8;c.strokeStyle='rgba(255,255,255,'+(a*(1-u)*.9)+')';c.lineWidth=1.4*V.s;c.lineCap='round';c.beginPath();c.moveTo(x0+dx*u,y0+dy*u);c.lineTo(x0+dx*Math.max(0,u-.25),y0+dy*Math.max(0,u-.25));c.stroke();c.lineCap='butt';}}
  for(const s of STARS){const tw=.55+.45*Math.sin(G.t*1.7+s[3]);c.globalAlpha=a*tw*(s[2]>1.4?1:.7);const r=s[2]*V.s*.9,px=s[0]*V.w,py=s[1]*V.gy;c.fillStyle=s[3]>5?'#ffe0b0':s[3]<1.2?'#b8d0ff':'#ffffff';c.fillRect(px,py,r,r);if(s[2]>1.55){c.globalAlpha=a*tw*.5;c.fillRect(px-r*1.6,py+r*.35,r*4.2,r*.3);c.fillRect(px+r*.35,py-r*1.6,r*.3,r*4.2);}}
  c.globalAlpha=a*.10;c.save();c.translate(V.w*.5,V.gy*.3);c.rotate(-.5);const mg=c.createLinearGradient(0,-V.gy*.22,0,V.gy*.22);mg.addColorStop(0,'rgba(190,200,255,0)');mg.addColorStop(.5,'rgba(200,210,255,1)');mg.addColorStop(1,'rgba(190,200,255,0)');c.fillStyle=mg;c.fillRect(-V.w,-V.gy*.22,V.w*2,V.gy*.44);c.restore();
  if(!SK.day){c.globalAlpha=a;const mx=SK.sunx,my=SK.suny+V.gy*.08,r=17*V.s;let gl=c.createRadialGradient(mx,my,0,mx,my,r*7);gl.addColorStop(0,'rgba(200,215,255,.35)');gl.addColorStop(1,'rgba(200,215,255,0)');c.fillStyle=gl;c.fillRect(mx-r*7,my-r*7,r*14,r*14);
    c.fillStyle='#f2f4ff';c.beginPath();c.arc(mx,my,r,0,TAU);c.fill();c.fillStyle='rgba(150,165,205,.5)';for(const [dx,dy,rr] of [[-.3,-.2,.22],[.25,.2,.3],[-.1,.45,.16],[.4,-.35,.13]]){c.beginPath();c.arc(mx+dx*r,my+dy*r,rr*r,0,TAU);c.fill();}}
  if(TOWNS[T.i].land==='alpine'){c.save();c.globalCompositeOperation='lighter';for(let rb=0;rb<3;rb++)for(let i=0;i<46;i++){const px=(i/46)*V.w*1.1-V.w*.05,wv=Math.sin(i*.33+G.t*.35+rb*2)+Math.sin(i*.11-G.t*.2+rb),h=(.22+.1*wv)*V.gy,y0=(.1+rb*.07+.03*Math.sin(i*.21+G.t*.25))*V.gy;
      const gr=c.createLinearGradient(0,y0,0,y0+h);gr.addColorStop(0,'rgba(90,255,170,0)');gr.addColorStop(.25,rb===1?'rgba(170,120,255,.9)':'rgba(90,255,170,.9)');gr.addColorStop(1,'rgba(60,160,255,0)');c.fillStyle=gr;c.globalAlpha=a*(.05+.05*Math.max(0,wv));c.fillRect(px,y0,V.w/40,h);}c.restore();}
  c.globalAlpha=1;
  if(hash(Math.floor(G.t/7))>.7){const k=(G.t/7)%1;if(k<.12){const h0=hash(Math.floor(G.t/7)*3.3),x0=V.w*(.2+.6*h0),y0=V.gy*(.08+.2*h0);c.strokeStyle='rgba(255,255,255,'+(a*(1-k/.12))+')';c.lineWidth=1.5*V.s;c.beginPath();c.moveTo(x0+k*900*V.s,y0+k*360*V.s);c.lineTo(x0+k*900*V.s-50*V.s,y0+k*360*V.s-20*V.s);c.stroke();}}
}
// ---------- far country: three bands that slide at their own speed. Shapes are made once per town
let LAND=null;
function makeLand(i){
  const tw=TOWNS[i],L={far:[],mid:[],near:[],deco:[],fg:[]},sd=i*100;
  if(tw.land==='mesa'){for(let k=0;k<22;k++){const h1=hash(sd+k*2.1),big=h1>.6;L.far.push({x:-900+k*330+hash(sd+k)*190,w:(big?330:110)+hash(sd+k*5)*160,h:(big?150:215)+hash(sd+k*7)*90,sk:.16+hash(sd+k*9)*.2});}
    for(let k=0;k<26;k++)L.mid.push({x:-1300+k*420+hash(sd+k*4)*260,w:230+hash(sd+k*6)*330,h:62+hash(sd+k*8)*74,sk:.3+hash(sd+k*3)*.25});}
  else if(tw.land==='alpine'){for(let k=0;k<26;k++)L.far.push({x:-900+k*270+hash(sd+k)*160,w:380+hash(sd+k*5)*300,h:230+hash(sd+k*7)*190,j:hash(sd+k*11)});
    for(let k=0;k<30;k++)L.mid.push({x:-1300+k*380+hash(sd+k*4)*200,w:520+hash(sd+k*6)*300,h:90+hash(sd+k*8)*80,j:hash(sd+k*13)});}
  for(let k=0;k<150;k++)L.deco.push({x:-1700+k*74+hash(sd+k*1.3)*60,s:.5+hash(sd+k*2.7)*.9,v:hash(sd+k*4.1),y:hash(sd+k*6.6)});
  for(let k=0;k<90;k++)L.fg.push({x:-3600+k*84+hash(sd+k*3.1)*60,v:hash(sd+k*5.9),s:.7+hash(sd+k*8.3)*.8});
  LAND=L;
}
const ridge=(x,f,amp,sd)=>Math.sin(x*f+sd)*amp+Math.sin(x*f*2.3+sd*2)*amp*.45+Math.sin(x*f*5.1+sd*3)*amp*.18;
function ridgePath(c,par,f,amp,base,sd,x0,x1){c.beginPath();c.moveTo(x0,60);for(let x=x0;x<=x1+24;x+=24)c.lineTo(x,-base-ridge(x,f,amp,sd)-amp);c.lineTo(x1+24,60);c.closePath();}
const lgr=(c,y0,y1,c0,c1)=>{const g=c.createLinearGradient(0,y0,0,y1);g.addColorStop(0,c0);g.addColorStop(1,c1);return g;};
const jag=(x,f,amp,sd)=>Math.abs(Math.sin(x*f+sd))*amp+Math.abs(Math.sin(x*f*2.7+sd*2))*amp*.42+Math.sin(x*f*7+sd)*amp*.08;
function jagPath(c,f,amp,base,sd,x0,x1){c.beginPath();c.moveTo(x0,60);for(let x=x0;x<=x1+12;x+=12)c.lineTo(x,-base-jag(x,f,amp,sd));c.lineTo(x1+12,60);c.closePath();}
// one mesa: lit cap, banded face, fissures, a shadow side and a talus skirt
function mesa(c,m,col,hz,k){const sk=m.w*m.sk*.5,h=m.h,hc=(cc,kk)=>mixh(cc,hz,kk===undefined?k:kk);
  c.fillStyle=lgr(c,-h,10,hc(col),hc(shade(col,.1),k+.14));c.beginPath();c.moveTo(m.x-sk*.9,10);c.lineTo(m.x,-h*.42);c.lineTo(m.x+sk*.25,-h);c.lineTo(m.x+m.w-sk*.25,-h);c.lineTo(m.x+m.w,-h*.42);c.lineTo(m.x+m.w+sk*.9,10);c.fill();
  c.fillStyle=hc(shade(col,.3));c.fillRect(m.x+sk*.25,-h,m.w-sk*.5,h*.045);c.fillStyle=hc(shade(col,.14));c.fillRect(m.x+sk*.25,-h*.955,m.w-sk*.5,h*.05);
  c.fillStyle=hc(shade(col,-.2));c.fillRect(m.x+sk*.2,-h*.74,m.w-sk*.4,h*.04);c.fillRect(m.x+sk*.12,-h*.56,m.w-sk*.24,h*.03);c.fillStyle=hc(shade(col,.12));c.fillRect(m.x+sk*.16,-h*.66,m.w-sk*.32,h*.025);
  c.strokeStyle=rgba(mixh(shade(col,-.22),hz,k),.5);c.lineWidth=.7;c.beginPath();for(let q=0;q<9;q++){const yy=-h*(.44+q*.056+hash(m.x+q*7)*.02),ins=sk*.25*(1-(-yy/h-.42)/.58);c.moveTo(m.x+ins+2,yy);c.lineTo(m.x+m.w-ins-2,yy+(hash(q+m.x)-.5)*2);}c.stroke();
  c.strokeStyle=hc(shade(col,-.3));c.lineWidth=1.2;c.beginPath();for(let q=0;q<8;q++){const fx=m.x+m.w*(.07+.11*q+hash(m.x+q)*.05),fl=h*(.2+hash(m.x*2+q)*.34);c.moveTo(fx,-h*.95);c.lineTo(fx+(hash(q+m.w)-.5)*7,-h*.95+fl);}c.stroke();
  c.fillStyle=hc(shade(col,-.3));c.beginPath();c.moveTo(m.x+m.w*.64,-h);c.lineTo(m.x+m.w-sk*.25,-h);c.lineTo(m.x+m.w,-h*.42);c.lineTo(m.x+m.w+sk*.9,10);c.lineTo(m.x+m.w*.72,10);c.fill();
  for(let q=0;q<2;q++){if(hash(m.x*1.3+q*4.1)<.45)continue;const ax=m.x+m.w*(.2+.38*q+hash(m.x+q*9)*.1),aw=m.w*.045+5,ah=h*.14;c.fillStyle=hc(shade(col,-.4));c.beginPath();c.moveTo(ax-aw,-h*.4);c.lineTo(ax-aw,-h*.4-ah*.5);c.quadraticCurveTo(ax,-h*.4-ah*1.35,ax+aw,-h*.4-ah*.5);c.lineTo(ax+aw,-h*.4);c.fill();}
  c.fillStyle=rgba(mixh(shade(col,.16),hz,k+.1),.75);c.beginPath();c.moveTo(m.x-sk*.9,10);c.lineTo(m.x-sk*.05,-h*.4);for(let q=0;q<=6;q++)c.lineTo(m.x+m.w*q/6,-h*(.4-.05*hash(m.x+q*3)-(q%2)*.03));c.lineTo(m.x+m.w+sk*.9,10);c.fill();
  c.fillStyle=rgba(mixh('#5a6a3a',hz,k+.1),.55);for(let q=0;q<14;q++){const tx=m.x-sk*.6+hash(m.x*3+q)*(m.w+sk*1.2),ty=-h*.36*hash(m.x+q*5)*(1-Math.abs((tx-m.x-m.w/2)/(m.w/2+sk))*.8);c.beginPath();c.ellipse(tx,ty,2.4,1.3,0,0,TAU);c.fill();}
  if(hash(m.x*.7)>.62){const px=m.x-sk-30-hash(m.x)*30,pw=14+hash(m.x*3)*16,ph=h*(.55+hash(m.x*5)*.3);c.fillStyle=lgr(c,-ph,10,hc(col),hc(shade(col,.1),k+.14));c.beginPath();c.moveTo(px-pw,10);c.lineTo(px-pw*.4,-ph*.5);c.lineTo(px-pw*.3,-ph);c.lineTo(px+pw*.3,-ph*.96);c.lineTo(px+pw*.5,-ph*.5);c.lineTo(px+pw,10);c.fill();c.fillStyle=hc(shade(col,-.28));c.beginPath();c.moveTo(px+pw*.05,-ph*.97);c.lineTo(px+pw*.3,-ph*.96);c.lineTo(px+pw*.5,-ph*.5);c.lineTo(px+pw,10);c.lineTo(px+pw*.3,10);c.fill();}
  // moonlight catches the rim and the near face
  if(SK.night>.2){const ma=(SK.night-.2)*.75;c.fillStyle=rgba('#9db6e8',ma*.24);c.beginPath();c.moveTo(m.x-sk*.9,10);c.lineTo(m.x,-h*.42);c.lineTo(m.x+sk*.25,-h);c.lineTo(m.x+m.w*.64,-h);c.lineTo(m.x+m.w*.72,10);c.fill();c.strokeStyle=rgba('#d4e2ff',Math.min(1,ma*1.5));c.lineWidth=1.7;c.lineJoin='round';c.beginPath();c.moveTo(m.x-sk*.4,-h*.2);c.lineTo(m.x,-h*.42);c.lineTo(m.x+sk*.25,-h);c.lineTo(m.x+m.w-sk*.25,-h);c.stroke();}}
function hazeBand(c,x0,x1,y0,y1,a){const g=c.createLinearGradient(0,y0,0,y1);g.addColorStop(0,rgba(SK.bot,0));g.addColorStop(1,rgba(mixh(SK.bot,'#ffffff',.15*(1-SK.night)),a));c.fillStyle=g;c.fillRect(x0,y0,x1-x0,y1-y0+30);}
// a painted backdrop for the far country, when the app carries one: it rides the world layer, so night falls on it like everything else
function drawBack(c){const tw=TOWNS[T.i],nm=tw.land==='plains'?'back_plains':tw.land==='alpine'?'back_alpine':'back_mesa',p=pic(nm,Math.round(V.w*V.dpr*1.3));if(p.width<4)return false;
  setScr(c);const w=p.width/V.dpr,h=p.height/V.dpr,t=clamp((V.cx+HALF+400)/(2*HALF+800),0,1);const hid=isHide(),bx=Math.round(-(w-V.w)*t*V.dpr)/V.dpr;if(hid){c.save();c.translate(V.w,0);c.scale(-1,1);c.drawImage(p,bx,V.gy-h+1.5,w,h);c.restore();}else c.drawImage(p,bx,V.gy-h+1.5,w,h);
  c.globalCompositeOperation='source-atop';const dk=SK.dusk||0;if(hid){c.fillStyle='rgba(74,34,70,.3)';c.fillRect(0,V.gy-h,V.w,h+2);}if(SK.night<.9){const hzA=.3*(1-SK.night)*(1-SK.night)*(1-(SK.dusk||0)*.6);c.fillStyle='rgba(222,212,224,'+hzA+')';c.fillRect(0,V.gy-h,V.w,h+2);const hg=c.createLinearGradient(0,V.gy-h*.45,0,V.gy);hg.addColorStop(0,'rgba(236,222,214,0)');hg.addColorStop(1,'rgba(236,222,214,'+(hzA*.75)+')');c.fillStyle=hg;c.fillRect(0,V.gy-h*.45,V.w,h*.45+2);}if(dk>.03){c.fillStyle='rgba(255,128,64,'+(.15*dk*(1-SK.night))+')';c.fillRect(0,V.gy-h,V.w,h+2);}
  if(SK.night>.2){c.fillStyle='rgba(60,92,190,'+(.17*SK.night)+')';c.fillRect(0,V.gy-h,V.w,h+2);}
  if(SK.night<.6)for(let i=0;i<3;i++){const sx=((G.t*(5+i*2)+i*V.w*.45)%(V.w*1.6))-V.w*.3;const rx=V.w*(.18+i*.03),sg=c.createRadialGradient(0,0,0,0,0,rx);sg.addColorStop(0,'rgba(20,10,30,'+(.2*(1-SK.night))+')');sg.addColorStop(1,'rgba(20,10,30,0)');c.save();c.translate(sx,V.gy-h*(.28+i*.14));c.scale(1,h*.26/rx);c.fillStyle=sg;c.beginPath();c.arc(0,0,rx,0,6.283);c.fill();c.restore();}
  c.globalCompositeOperation='source-over';
  if(SK.night<.5){for(let i=0;i<4;i++){c.fillStyle='rgba(255,236,214,'+(.055*(1-SK.night*2))+')';c.fillRect(0,V.gy-7-i*6,V.w,8+i*6);}
    const sp=(G.t%120)/120;if(sp<.6){const cxx=V.w*(1.05-sp*1.9),cy=V.gy-h*.1;c.fillStyle='rgba(60,40,30,.7)';c.fillRect(cxx,cy-2.2,5,2.2);c.fillRect(cxx-3.4,cy-1.4,3,1.2);for(let i=0;i<5;i++){c.fillStyle='rgba(226,200,166,'+(.2-i*.035)+')';c.beginPath();c.arc(cxx+7+i*5,cy-1.5-i*.7,1.6+i*.9,0,6.283);c.fill();}}}
  else{c.globalCompositeOperation='lighter';for(let i=0;i<3;i++){const fx=V.w*(.2+i*.31),fy=V.gy-h*(.2+((i*7)%3)*.06),fk=.6+.4*Math.sin(G.t*(7+i)+i*2);c.fillStyle='rgba(255,170,80,'+(.75*fk)+')';c.beginPath();c.arc(fx,fy,1.1,0,6.283);c.fill();c.fillStyle='rgba(255,140,60,'+(.12*fk)+')';c.beginPath();c.arc(fx,fy,6,0,6.283);c.fill();}c.globalCompositeOperation='source-over';}
  const gp=(G.t%52)/52;if(gp<.5&&SK.night<.5){const gx=-60+gp*2*(V.w+120),gy=V.gy-h*.86+Math.sin(G.t*.4)*6;c.strokeStyle='rgba(40,30,40,.7)';c.lineWidth=1;for(let i=0;i<7;i++){const k=i-3,bx=gx-Math.abs(k)*9,by=gy+k*5,fl=2+Math.sin(G.t*7+i)*1.4;c.beginPath();c.moveTo(bx-3.5,by-fl);c.lineTo(bx,by);c.lineTo(bx+3.5,by-fl);c.stroke();}}
  return true;}
// a picture laid over the whole screen: the title, and the cards that open each part of the story
function drawCard(c,name,a){let p=pic(name,Math.round(W*DPR));if(p.width<4)return false;if(p.height<H*DPR-2)p=pic(name,Math.ceil(W*DPR*H*DPR/p.height));
  const w=p.width/DPR,h=p.height/DPR;c.setTransform(DPR,0,0,DPR,0,0);c.globalAlpha=a;const dy=Math.max(0,(h-H)/2)*.85*Math.sin(G.t*.11),dx=Math.max(0,(w-W)/2)*.85*Math.sin(G.t*.09);c.drawImage(p,(W-w)/2+dx,(H-h)/2+dy,w,h);c.globalCompositeOperation='lighter';c.fillStyle='rgba(255,170,90,'+(.035+.03*Math.sin(G.t*.7))+')';c.fillRect(0,0,W,H);for(let i=0;i<10;i++){const sx=(hash(i*9.1)*W+G.t*(3+hash(i*2.1)*4))%W,sy=(hash(i*6.3)*H+Math.sin(G.t*.4+i)*12+H)%H;c.fillStyle='rgba(255,244,224,'+(.16+.1*Math.sin(G.t*1.3+i))+')';c.beginPath();c.arc(sx,sy,.9,0,6.283);c.fill();}c.globalCompositeOperation='source-over';const vg=c.createRadialGradient(W/2,H/2,Math.min(W,H)*.5,W/2,H/2,Math.hypot(W,H)*.6);vg.addColorStop(0,'rgba(8,4,6,0)');vg.addColorStop(1,'rgba(8,4,6,.5)');c.fillStyle=vg;c.fillRect(0,0,W,H);c.globalAlpha=1;return true;}
// 4: embers rising and a few stars winking over the title picture
function drawTitleFx(c){c.setTransform(DPR,0,0,DPR,0,0);c.globalCompositeOperation='lighter';for(let i=0;i<16;i++){const sp=7+hash(i*3.7)*9,ph=((G.t*sp+hash(i*1.9)*H)%(H*.7)),x=hash(i*5.3)*W+Math.sin(G.t*.6+i)*14,y=H-ph,a=.5*(1-ph/(H*.7));c.fillStyle='rgba(255,186,104,'+a+')';c.beginPath();c.arc(x,y,1.1+hash(i)*1.1,0,6.283);c.fill();}
  for(let i=0;i<9;i++){const a=.25+.25*Math.sin(G.t*(1.2+hash(i*2.2))+i*1.7);c.fillStyle='rgba(255,246,226,'+a+')';c.beginPath();c.arc(hash(i*7.1)*W,hash(i*4.3)*H*.22,1,0,6.283);c.fill();}
  const pu=.5+.5*Math.sin(G.t*.9);for(let i=0;i<3;i++){const sg=c.createRadialGradient(W*.906,H*.47,0,W*.906,H*.47,H*(.12+i*.09));sg.addColorStop(0,'rgba(255,196,110,'+(.07+.05*pu)+')');sg.addColorStop(1,'rgba(255,196,110,0)');c.fillStyle=sg;c.beginPath();c.arc(W*.906,H*.47,H*(.12+i*.09),0,6.283);c.fill();}
  c.globalCompositeOperation='source-over';for(let i=0;i<5;i++){const ph=((G.t*.11+i*.2)%1);const px=W*.955+ph*W*.05+Math.sin(G.t*.7+i)*4,py=H*.66-ph*H*.22,pr=H*(.03+ph*.07),pg=c.createRadialGradient(px,py,0,px,py,pr);pg.addColorStop(0,'rgba(236,226,214,'+(.2*(1-ph))+')');pg.addColorStop(1,'rgba(236,226,214,0)');c.fillStyle=pg;c.beginPath();c.arc(px,py,pr,0,6.283);c.fill();}
  const ss=(G.t%17)/17;if(ss<.07){const k=ss/.07,x0=W*(.2+hash(Math.floor(G.t/17)*3.1)*.5),y0=H*.06;c.strokeStyle='rgba(255,250,236,'+(.8*(1-k))+')';c.lineWidth=1.3;c.beginPath();c.moveTo(x0+k*W*.16,y0+k*H*.1);c.lineTo(x0+k*W*.16-W*.04,y0+k*H*.1-H*.025);c.stroke();}}

function drawLand(c){
  if(drawBack(c))return;
  const tw=TOWNS[T.i],hz=mixh(mixh(SK.bot,tw.dirt,.24*(1-SK.night)),'#000000',SK.night*.2),haze=(col,k)=>mixh(col,hz,k);
  const span=par=>{const hw=V.w/2/V.s;return [V.cx*par-hw-40,V.cx*par+hw+40];};
  // far
  let par=.07;setCam(c,par,-16*V.s);let [x0,x1]=span(par);
  if(tw.land==='mesa'){c.fillStyle=lgr(c,-60,10,haze(tw.far,.56),haze(tw.far,.72));ridgePath(c,par,.0021,20,18,1,x0,x1);c.fill();
    for(const m of LAND.far){if(m.x+m.w<x0-140||m.x>x1+140)continue;mesa(c,m,tw.far,hz,.36);}hazeBand(c,x0,x1,-70,10,.5);}
  else if(tw.land==='alpine'){c.fillStyle=lgr(c,-330,0,haze('#8fa0c4',.5),haze('#8fa0c4',.8));jagPath(c,.0041,150,90,3,x0,x1);c.fill();c.fillStyle=rgba('#f4f8ff',.5*(1-SK.night*.5));c.beginPath();for(let x=x0;x<=x1;x+=12){const y=-90-jag(x,.0041,150,3);if(y<-205){c.moveTo(x-9,y+26+hash(x)*14);c.lineTo(x,y);c.lineTo(x+12,y+30+hash(x+1)*16);}}c.fill();
    for(const m of LAND.far){if(m.x+m.w<x0-80||m.x>x1+80)continue;const ax=m.x+m.w*(.4+.2*m.j),h=m.h,w=m.w;
      c.fillStyle=lgr(c,-h,20,haze(shade(tw.far,.12),.42),haze(tw.far,.7));c.beginPath();c.moveTo(m.x,20);c.lineTo(m.x+w*.2,-h*.45);c.lineTo(ax-w*.1,-h*.78);c.lineTo(ax,-h);c.lineTo(ax+w*.12,-h*.7);c.lineTo(m.x+w*.8,-h*.38);c.lineTo(m.x+w,20);c.fill();
      c.fillStyle=lgr(c,-h,20,haze(shade(tw.far,-.3),.42),haze(shade(tw.far,-.12),.68));c.beginPath();c.moveTo(ax,-h);c.lineTo(ax+w*.12,-h*.7);c.lineTo(m.x+w*.8,-h*.38);c.lineTo(m.x+w,20);c.lineTo(ax+w*.1,20);c.lineTo(ax+w*.02,-h*.4);c.lineTo(ax+w*.05,-h*.62);c.fill();
      c.fillStyle=haze(shade(tw.far,-.2),.46);c.beginPath();c.moveTo(ax-w*.1,-h*.78);c.lineTo(ax-w*.16,-h*.3);c.lineTo(ax-w*.2,20);c.lineTo(ax-w*.12,20);c.lineTo(ax-w*.07,-h*.5);c.fill();c.beginPath();c.moveTo(m.x+w*.2,-h*.45);c.lineTo(m.x+w*.24,-h*.1);c.lineTo(m.x+w*.3,20);c.lineTo(m.x+w*.22,20);c.fill();
      c.fillStyle=haze('#f6f9ff',.2);c.beginPath();c.moveTo(ax,-h);c.lineTo(ax-w*.1,-h*.78);c.lineTo(ax-w*.15,-h*.56);c.lineTo(ax-w*.105,-h*.63);c.lineTo(ax-w*.08,-h*.5);c.lineTo(ax-w*.04,-h*.62);c.lineTo(ax-w*.01,-h*.47);c.lineTo(ax+w*.02,-h*.6);c.fill();
      c.fillStyle=haze('#c4d0ea',.25);c.beginPath();c.moveTo(ax,-h);c.lineTo(ax+w*.02,-h*.6);c.lineTo(ax+w*.05,-h*.5);c.lineTo(ax+w*.08,-h*.6);c.lineTo(ax+w*.11,-h*.46);c.lineTo(ax+w*.12,-h*.7);c.fill();
      c.fillStyle=haze('#f6f9ff',.3);for(let q=0;q<5;q++){const sx2=m.x+w*(.24+q*.035),sy2=-h*(.42+q*.07);c.beginPath();c.moveTo(sx2,sy2);c.lineTo(sx2+w*.03,sy2+h*.14);c.lineTo(sx2+w*.012,sy2+h*.1);c.fill();}}
    hazeBand(c,x0,x1,-110,20,.75);}
  else{c.fillStyle=lgr(c,-150,0,haze('#7a86a8',.55),haze('#7a86a8',.85));jagPath(c,.0013,46,62,2,x0,x1);c.fill();
    c.fillStyle=lgr(c,-120,10,haze(tw.far,.52),haze(tw.far,.72));ridgePath(c,par,.0016,46,30,2,x0,x1);c.fill();
    c.fillStyle=haze(shade(tw.far,-.35),.5);for(let x=Math.floor(x0/46)*46;x<x1;x+=46){if(hash(x*.31)<.45)continue;const y=-30-ridge(x,.0016,46,2)-46,r=5+hash(x)*7;c.beginPath();c.arc(x,y-r*.5,r,0,TAU);c.arc(x+r,y-r*.2,r*.8,0,TAU);c.arc(x-r*.9,y-r*.1,r*.7,0,TAU);c.fill();}
    c.fillStyle=lgr(c,-70,10,haze(shade(tw.far,.1),.36),haze(tw.far,.6));ridgePath(c,par,.0031,26,8,5,x0,x1);c.fill();hazeBand(c,x0,x1,-60,10,.45);}
  // mid
  par=.2;setCam(c,par,-10*V.s);[x0,x1]=span(par);
  if(tw.land==='mesa'){c.fillStyle=lgr(c,-40,10,haze(tw.mid,.34),haze(tw.mid,.5));ridgePath(c,par,.0032,13,10,7,x0,x1);c.fill();
    for(const m of LAND.mid){if(m.x+m.w<x0-140||m.x>x1+140)continue;mesa(c,m,tw.mid,hz,.15);}hazeBand(c,x0,x1,-36,10,.32);}
  else if(tw.land==='alpine'){c.fillStyle=lgr(c,-150,10,haze('#33503f',.3),haze('#33503f',.52));ridgePath(c,par,.0026,40,50,3,x0,x1);c.fill();
    c.fillStyle=haze('#2a4334',.3);c.beginPath();for(let x=Math.floor(x0/13)*13;x<x1;x+=13){const y=-50-ridge(x,.0026,40,3)-40,hh=16+hash(x*.77)*20;c.moveTo(x-7,y+5);c.lineTo(x,y-hh);c.lineTo(x+7,y+5);}c.fill();
    c.fillStyle=rgba('#f4f8ff',.32*(.4+T.wx.snowCover*.6));c.beginPath();for(let x=Math.floor(x0/13)*13;x<x1;x+=13){if(hash(x*.4)<.5)continue;const y=-50-ridge(x,.0026,40,3)-40,hh=16+hash(x*.77)*20;c.moveTo(x-3,y-hh*.55);c.lineTo(x,y-hh);c.lineTo(x+3,y-hh*.55);}c.fill();
    c.fillStyle=haze('#213629',.22);c.beginPath();for(let x=Math.floor(x0/19)*19;x<x1;x+=19){const y=-50-ridge(x,.0026,40,3)-40+26+hash(x)*26,hh=20+hash(x*.5)*16;c.moveTo(x-8,y+6);c.lineTo(x,y-hh);c.lineTo(x+8,y+6);}c.fill();hazeBand(c,x0,x1,-70,10,.5);}
  else{c.fillStyle=lgr(c,-60,10,haze(tw.mid,.26),haze(shade(tw.mid,-.1),.4));ridgePath(c,par,.0036,22,16,9,x0,x1);c.fill();
    // fields quilted over the hills, and a fence line
    for(let x=Math.floor(x0/150)*150;x<x1;x+=150){const v=hash(x*.13);if(v<.3)continue;c.fillStyle=rgba(v>.7?'#d8b85a':v>.5?'#5f7a3a':'#b8a04a',.5*(1-SK.night*.5));c.beginPath();const w2=90+v*50;for(let q=0;q<=6;q++){const xx=x+w2*q/6;c.lineTo(xx,-16-ridge(xx,.0036,22,9)-22+4);}for(let q=6;q>=0;q--){const xx=x+w2*q/6+12;c.lineTo(xx,-16-ridge(xx,.0036,22,9)-22+17);}c.fill();
      c.strokeStyle=rgba('#3a3a20',.22);c.lineWidth=.8;c.beginPath();for(let q=1;q<6;q++){const xx=x+w2*q/6;c.moveTo(xx,-16-ridge(xx,.0036,22,9)-22+4);c.lineTo(xx+12,-16-ridge(xx+12,.0036,22,9)-22+17);}c.stroke();}
    c.fillStyle=haze(shade(tw.mid,-.4),.2);for(let x=Math.floor(x0/90)*90;x<x1;x+=90){if(hash(x*.57)<.55)continue;const y=-16-ridge(x,.0036,22,9)-22,r=7+hash(x)*8;c.fillRect(x-1,y-r,2,r);c.beginPath();c.arc(x,y-r*1.4,r,0,TAU);c.arc(x+r*.8,y-r,r*.7,0,TAU);c.arc(x-r*.8,y-r*.9,r*.75,0,TAU);c.fill();}
    hazeBand(c,x0,x1,-34,10,.3);}
  // near: a low rise with the plants of the place, a line of telegraph poles once the wire is up
  par=.45;setCam(c,par,-6*V.s);[x0,x1]=span(par);const ncol=haze(tw.near,.14);c.fillStyle=ncol;ridgePath(c,par,.0052,9,12,4,x0,x1);c.fill();
  const dcol=haze(shade(tw.near,-.25),.1);c.fillStyle=dcol;c.strokeStyle=dcol;
  for(const d of LAND.deco){if(d.x<x0-40||d.x>x1+40)continue;const by=-12-ridge(d.x,.0052,9,4)-9+3,s=d.s;
    if(tw.plant==='saguaro'){const hi=haze(shade(tw.near,.05),.1);
      if(d.v<.3){c.lineWidth=5*s;c.lineCap='round';c.beginPath();c.moveTo(d.x,by);c.lineTo(d.x,by-34*s);c.moveTo(d.x-9*s,by-24*s);c.lineTo(d.x-9*s,by-12*s);c.quadraticCurveTo(d.x-9*s,by-9*s,d.x,by-9*s);if(d.y>.4){c.moveTo(d.x+9*s,by-30*s);c.lineTo(d.x+9*s,by-18*s);c.quadraticCurveTo(d.x+9*s,by-15*s,d.x,by-15*s);}c.stroke();c.strokeStyle=hi;c.lineWidth=.8;c.beginPath();c.moveTo(d.x-1.2*s,by-2);c.lineTo(d.x-1.2*s,by-33*s);c.stroke();c.strokeStyle=dcol;if(d.y>.8){c.fillStyle='#f1e8d2';c.fillRect(d.x-1.4,by-37*s,2.8,1.6);c.fillStyle=dcol;}}
      else if(d.v<.42){for(const [px,py,r] of [[0,-5,5],[-6,-10,4.4],[5,-12,4.6],[-1,-17,4],[9,-5,3.6]]){c.beginPath();c.ellipse(d.x+px*s,by+py*s,r*s*.8,r*s,px*.05,0,TAU);c.fill();}c.fillStyle='#c8506a';c.fillRect(d.x-7*s,by-15*s,1.6,1.6);c.fillRect(d.x+5*s,by-18*s,1.6,1.6);c.fillStyle=dcol;}
      else if(d.v<.54){c.lineWidth=1.3;c.beginPath();for(let q=-4;q<=4;q++){c.moveTo(d.x,by);c.lineTo(d.x+q*3.4*s,by-(13-Math.abs(q)*1.6)*s);}c.moveTo(d.x,by);c.lineTo(d.x+1,by-27*s);c.stroke();c.fillStyle='#e8dcc0';c.beginPath();c.ellipse(d.x+1,by-27*s,2*s,5*s,0,0,TAU);c.fill();c.fillStyle=dcol;}
      else if(d.v<.62){c.lineWidth=2.2*s;c.beginPath();c.moveTo(d.x,by);c.lineTo(d.x+2*s,by-18*s);c.lineTo(d.x-6*s,by-30*s);c.moveTo(d.x+2*s,by-18*s);c.lineTo(d.x+10*s,by-27*s);c.moveTo(d.x+1*s,by-10*s);c.lineTo(d.x-8*s,by-16*s);c.stroke();}
      else if(d.v<.7){c.lineWidth=1.2;c.beginPath();for(let q=0;q<7;q++){c.moveTo(d.x,by);c.quadraticCurveTo(d.x+(q-3)*2*s,by-16*s,d.x+(q-3)*5*s,by-(24+hash(q+d.x)*8)*s);}c.stroke();c.fillStyle='#c84a2e';for(let q=0;q<7;q+=2)c.fillRect(d.x+(q-3)*5*s-1,by-(26+hash(q+d.x)*8)*s,2,2.4);c.fillStyle=dcol;}
      else{c.beginPath();c.ellipse(d.x,by-3*s,12*s,6*s,0,0,TAU);c.fill();c.fillStyle=hi;c.beginPath();c.ellipse(d.x-3*s,by-5.4*s,6*s,2.2*s,-.2,0,TAU);c.fill();c.fillStyle=dcol;if(d.y>.86){c.fillStyle='#e8e0d0';c.beginPath();c.ellipse(d.x+16*s,by-2,3.4,2.4,0,0,TAU);c.fill();c.strokeStyle='#e8e0d0';c.lineWidth=1;c.beginPath();c.moveTo(d.x+13*s,by-3);c.quadraticCurveTo(d.x+10*s,by-7,d.x+12*s,by-9);c.moveTo(d.x+19*s,by-3);c.quadraticCurveTo(d.x+22*s,by-7,d.x+20*s,by-9);c.stroke();c.fillStyle=dcol;c.strokeStyle=dcol;}}}
    else if(tw.plant==='pine'){const n=d.v<.75?3:2;for(let k=0;k<n;k++){const ww=(15-k*4)*s,yy=by-k*13*s;c.beginPath();c.moveTo(d.x-ww,yy);c.lineTo(d.x,yy-22*s);c.lineTo(d.x+ww,yy);c.fill();}c.fillRect(d.x-1.5*s,by,3*s,5*s);
      if(T.wx.snowCover>.2){c.fillStyle=rgba('#ffffff',.5*T.wx.snowCover);c.beginPath();c.moveTo(d.x-6*s,by-(n-1)*13*s-10*s);c.lineTo(d.x,by-(n-1)*13*s-22*s);c.lineTo(d.x+6*s,by-(n-1)*13*s-10*s);c.fill();c.fillStyle=dcol;}}
    else{if(d.v<.12){c.lineWidth=2;c.beginPath();c.moveTo(d.x,by);c.lineTo(d.x,by-46*s);c.stroke();c.beginPath();c.moveTo(d.x-6*s,by);c.lineTo(d.x,by-40*s);c.lineTo(d.x+6*s,by);c.stroke();c.fillRect(d.x,by-47*s,12*s,2);c.fillRect(d.x+9*s,by-50*s,5*s,8*s);c.save();c.translate(d.x,by-46*s);c.rotate(G.t*(1.5+T.wx.storm*6));for(let k=0;k<12;k++){c.rotate(TAU/12);c.beginPath();c.moveTo(0,0);c.lineTo(-1.6*s,8*s);c.lineTo(1.6*s,8*s);c.fill();}c.restore();}
      else if(d.v<.3){c.fillRect(d.x-1.5,by-18*s,3,18*s);c.beginPath();c.arc(d.x,by-24*s,13*s,0,TAU);c.arc(d.x+8*s,by-18*s,9*s,0,TAU);c.fill();}
      else{c.lineWidth=1.2;const sw=Math.sin(G.t*2+d.x*.05)*(2+T.wx.storm*5);for(let k=-2;k<=2;k++){c.beginPath();c.moveTo(d.x+k*3,by+2);c.lineTo(d.x+k*5+sw,by-9*s);c.stroke();}}}}
  for(let k=Math.floor(x0/760);k*760<x1+80;k++){if(hash(k*3.3+T.i)<.45)continue;const hx=k*760+hash(k+T.i)*300,hy=-12-ridge(hx,.0052,9,4)-9+2,wl=haze(tw.land==='alpine'?'#5a4636':'#8a6a4c',.16),rf=haze(tw.land==='alpine'?'#e8eef6':'#5a3428',.16);
    c.fillStyle=wl;c.fillRect(hx,hy-11,22,11);c.fillStyle=rf;c.beginPath();c.moveTo(hx-3,hy-11);c.lineTo(hx+11,hy-19);c.lineTo(hx+25,hy-11);c.fill();c.fillStyle=SK.night>.4?'#ffc060':haze('#2a2018',.1);c.fillRect(hx+4,hy-8,4,4);c.fillStyle=haze('#2a2018',.1);c.fillRect(hx+13,hy-8,4.4,8);c.fillStyle=wl;c.fillRect(hx+17,hy-22,3,6);
    c.strokeStyle=haze('#e8e4dc',.2);c.lineWidth=1.4;c.globalAlpha=.5;c.beginPath();c.moveTo(hx+18.5,hy-23);c.quadraticCurveTo(hx+22+Math.sin(G.t*.8+k)*3,hy-31,hx+19+Math.sin(G.t*.6+k)*5,hy-40);c.stroke();c.globalAlpha=1;
    c.strokeStyle=haze('#5a4632',.14);c.lineWidth=1;c.beginPath();for(let q=0;q<6;q++){c.moveTo(hx+30+q*7,hy);c.lineTo(hx+30+q*7,hy-7);}c.moveTo(hx+30,hy-5.4);c.lineTo(hx+65,hy-5.4);c.moveTo(hx+30,hy-2.4);c.lineTo(hx+65,hy-2.4);c.stroke();c.fillStyle=haze('#6a4630',.14);c.fillRect(hx+38,hy-4.6,6,3.6);c.fillRect(hx+50,hy-4.2,5,3.2);}
  if(T.b.church.lvl>0||T.b.station.lvl>0){c.strokeStyle=haze('#3a2a20',.12);c.fillStyle=c.strokeStyle;c.lineWidth=1;const step=230,k0=Math.floor(x0/step);
    for(let k=k0;k*step<x1+step;k++){const px=k*step,py=-12-ridge(px,.0052,9,4)-9,nx=px+step,ny=-12-ridge(nx,.0052,9,4)-9;c.fillRect(px-1.5,py-58,3,62);c.fillRect(px-10,py-54,20,2.5);
      c.beginPath();c.moveTo(px-9,py-54);c.quadraticCurveTo((px+nx)/2,(py+ny)/2-38,nx-9,ny-54);c.moveTo(px+9,py-54);c.quadraticCurveTo((px+nx)/2,(py+ny)/2-36,nx+9,ny-54);c.stroke();}}
}
// ---------- the street: packed dirt with ruts and stones, drawn once as a strip and laid end to end
let dirtTile=null,dirtFor=-1;
function makeDirt(i){
  const tw=TOWNS[i],c=mkc(1024,260),x=c.getContext('2d');dirtTile=c;dirtFor=i;
  const g=x.createLinearGradient(0,0,0,260);g.addColorStop(0,shade(tw.dirt,.16));g.addColorStop(.16,tw.dirt);g.addColorStop(.6,mixh(tw.dirt,tw.dirt2,.6));g.addColorStop(1,shade(tw.dirt2,-.25));x.fillStyle=g;x.fillRect(0,0,1024,260);
  // worn and sun-bleached patches, so the street is not one flat tone
  for(let k=0;k<18;k++){const px=hash(k*9.1+i)*1024,py=20+hash(k*5.7+i)*220,rx=70+hash(k*3.1)*120,lt=k%2===0,pg=x.createRadialGradient(0,0,0,0,0,rx);pg.addColorStop(0,lt?rgba(shade(tw.dirt,.42),.2):rgba(shade(tw.dirt2,-.5),.17));pg.addColorStop(1,lt?rgba(shade(tw.dirt,.42),0):rgba(shade(tw.dirt2,-.5),0));
    for(const ox of [0,-1024,1024]){x.save();x.translate(px+ox,py);x.scale(1,.3);x.fillStyle=pg;x.fillRect(-rx,-rx,rx*2,rx*2);x.restore();}}
  for(let k=0;k<2600;k++){const px=hash(k*1.3+i)*1024,py=hash(k*2.9+i)*260,d=py/260;x.fillStyle=hash(k*7.7)>.5?rgba(shade(tw.dirt,.3),.22):rgba(shade(tw.dirt2,-.4),.2);x.fillRect(px,py,1+d*3*hash(k*3.3),1+d*1.5);}
  x.strokeStyle=rgba(shade(tw.dirt2,-.35),.28);x.lineWidth=3;for(const yy of [44,62,96,128]){x.beginPath();for(let px=0;px<=1024;px+=16)x.lineTo(px,yy+Math.sin(px/1024*TAU*3+yy)*3+Math.sin(px/1024*TAU*7)*1.5);x.stroke();}
  x.strokeStyle=rgba(shade(tw.dirt,.3),.2);x.lineWidth=1;for(const yy of [42,60,94,126]){x.beginPath();for(let px=0;px<=1024;px+=16)x.lineTo(px,yy-2+Math.sin(px/1024*TAU*3+yy)*3+Math.sin(px/1024*TAU*7)*1.5);x.stroke();}
  // hoofprints down the middle of the street, in two wandering lines
  for(let k=0;k<64;k++){const row=k%2,px=(k*16+hash(k*1.9+i)*6)%1024,py=(row?76:52)+Math.sin(px/1024*TAU*2+row*2)*5+hash(k*4.3)*3,r=2.3+row*.7;
    x.strokeStyle=rgba(shade(tw.dirt2,-.55),.34);x.lineWidth=1.3;x.beginPath();x.arc(px,py,r,Math.PI*.15,Math.PI*.85,true);x.stroke();x.strokeStyle=rgba(shade(tw.dirt,.4),.22);x.lineWidth=.8;x.beginPath();x.arc(px,py+1.1,r,Math.PI*.2,Math.PI*.8,true);x.stroke();}
  x.strokeStyle=rgba(shade(tw.dirt2,-.5),.22);x.lineWidth=.8;for(let k=0;k<26;k++){let px=hash(k*3.7+i)*1000,py=16+hash(k*6.1+i)*230;x.beginPath();x.moveTo(px,py);for(let q=0;q<4;q++){px+=6+hash(k+q)*10;py+=(hash(k*2+q)-.5)*7;x.lineTo(px,py);}x.stroke();}
  for(let k=0;k<120;k++){const px=hash(k*2.3+i)*1010,py=14+hash(k*4.9+i)*110;x.fillStyle=rgba(shade(tw.dirt2,-.45),.22);x.beginPath();x.arc(px,py,2.2,.3,Math.PI-.3,true);x.arc(px+.2,py+.4,1.4,Math.PI-.3,.3);x.fill();}
  x.strokeStyle=rgba(i===2?'#8a8f7a':'#b8a05a',.55);x.lineWidth=1;for(let k=0;k<60;k++){const px=hash(k*7.9+i)*1010,py=10+hash(k*3.3+i)*240,d=.5+py/260;for(let q=-2;q<=2;q++){x.beginPath();x.moveTo(px+q,py);x.lineTo(px+q*2.4*d,py-(4+hash(k+q)*5)*d);x.stroke();}}
  for(let k=0;k<70;k++){const px=hash(k*5.1+i)*1000+10,py=20+hash(k*8.7+i)*230,r=2+hash(k*2.2)*5*(py/260+.3);x.fillStyle=rgba('#000000',.2);x.beginPath();x.ellipse(px+1,py+r*.5,r*1.2,r*.45,0,0,TAU);x.fill();
    x.fillStyle=shade(tw.dirt2,hash(k)*.3-.1);x.beginPath();x.ellipse(px,py,r,r*.7,0,0,TAU);x.fill();x.fillStyle=rgba('#ffffff',.18);x.beginPath();x.ellipse(px-r*.25,py-r*.25,r*.45,r*.25,0,0,TAU);x.fill();}
}
const PUD=[];for(let i=0;i<34;i++)PUD.push([-2500+i*152+hash(i*2.3)*90,12+hash(i*4.4)*64,26+hash(i*6.1)*52]);
function drawGround(c){
  if(dirtFor!==T.i)makeDirt(T.i);setCam(c);const hw=V.w/2/V.s,x0=V.cx-hw-10,x1=V.cx+hw+10,tw=TOWNS[T.i];
  const k0=Math.floor(x0/512);for(let k=k0;k*512<x1;k++)c.drawImage(dirtTile,k*512,-12,513,(V.h-V.gy)/V.s+14);
  const hz=c.createLinearGradient(0,-12,0,6);hz.addColorStop(0,rgba(mixh(SK.bot,tw.dirt,.5),.85));hz.addColorStop(1,rgba(tw.dirt,0));c.fillStyle=hz;c.fillRect(x0,-12,x1-x0,18);
  const sc=T.wx.snowCover||0;if(sc>.02){const sg=c.createLinearGradient(0,-12,0,90);sg.addColorStop(0,rgba('#f4f8ff',.9*sc));sg.addColorStop(1,rgba('#dfe8f6',.75*sc));c.fillStyle=sg;c.fillRect(x0,-12,x1-x0,200);
    c.fillStyle=rgba(tw.dirt2,.35*sc);for(const yy of [8,26])c.fillRect(x0,yy,x1-x0,5);}
  // the iron road: ties and rails from the station east to the end of the line
  if(T.rails>0){const rx0=DEF.station.x+90,rx1=rx0+(HALF+300-rx0)*T.rails,a=Math.max(x0,rx0),b=Math.min(x1,rx1);if(b>a){const bg=c.createLinearGradient(0,-12,0,3);bg.addColorStop(0,'rgba(120,112,104,0)');bg.addColorStop(.3,'rgba(120,112,104,.85)');bg.addColorStop(.8,'rgba(104,96,90,.85)');bg.addColorStop(1,'rgba(104,96,90,0)');c.fillStyle=bg;c.fillRect(a,-12,b-a,15);for(let px=Math.ceil(a/5)*5;px<b;px+=5){c.fillStyle=hash(px)>.5?'rgba(200,196,188,.5)':'rgba(50,46,42,.4)';c.fillRect(px+hash(px*3)*3,-11+hash(px*7)*12,1.3,1);}
      c.fillStyle='#5b4634';for(let px=Math.ceil(a/14)*14;px<b;px+=14){c.fillRect(px,-9,6,9);c.fillStyle='#2a2420';c.fillRect(px+2.4,-9.4,1.2,1.2);c.fillRect(px+2.4,-2.6,1.2,1.2);c.fillStyle='#5b4634';}
      if(rx0>a-30){c.fillStyle='#5a4030';c.fillRect(rx0-4,-22,4,22);c.fillRect(rx0-10,-22,4,22);c.fillStyle='#8a2420';c.fillRect(rx0-13,-20,16,6);c.fillStyle='#f1e8d2';c.fillRect(rx0-9,-20,3,6);c.fillRect(rx0-2,-20,3,6);}
      c.fillStyle='#8c8f98';c.fillRect(a,-9.5,b-a,2);c.fillStyle='#c9ccd4';c.fillRect(a,-9.5,b-a,.7);c.fillStyle='#8c8f98';c.fillRect(a,-2.5,b-a,2.4);c.fillStyle='#d6d9e0';c.fillRect(a,-2.5,b-a,.8);}}
  // cloud shadow sliding down the street on a clear day
  if(SK.day&&T.wx.storm<.4){for(let i=0;i<3;i++){const span2=hw*2+900,cx2=x0-450+((G.t*16+i*span2/3+hash(i)*300)%span2),g=c.createRadialGradient(cx2,0,0,cx2,0,300);g.addColorStop(0,'rgba(10,10,40,'+(.13*(1-T.wx.storm*2.5))+')');g.addColorStop(1,'rgba(10,10,40,0)');c.save();c.translate(0,44);c.scale(1,.3);c.fillStyle=g;c.fillRect(cx2-300,-300,600,600);c.restore();}}
  const wet=T.wx.wet;if(wet>.03){for(const p of PUD){if(p[0]<x0-80||p[0]>x1+80)continue;const g=c.createRadialGradient(p[0],p[1],0,p[0],p[1],p[2]);g.addColorStop(0,rgba(mixh(SK.bot,'#ffffff',G.flash*.6),.55*wet));g.addColorStop(.7,rgba(SK.top,.4*wet));g.addColorStop(1,rgba(SK.top,0));
      c.save();c.translate(p[0],p[1]);c.scale(1,.22);c.translate(-p[0],-p[1]);c.fillStyle=g;c.beginPath();c.arc(p[0],p[1],p[2],0,TAU);c.fill();
      if(T.wx.rain>.1){c.strokeStyle=rgba('#ffffff',.35*T.wx.rain);c.lineWidth=1.2;for(let k=0;k<2;k++){const ph=(G.t*1.6+hash(p[0]+k))%1,rr=ph*p[2]*.5;c.globalAlpha=1-ph;c.beginPath();c.arc(p[0]+(hash(p[0]*k+Math.floor(G.t*1.6+hash(p[0]+k)))-.5)*p[2],p[1],rr,0,TAU);c.stroke();}c.globalAlpha=1;}
      c.restore();}}
}
function drawForeground(c){
  setCam(c,1.3,(V.h-V.gy)+2*V.s);const hw=V.w/2/V.s,x0=V.cx*1.3-hw-60,x1=V.cx*1.3+hw+60,tw=TOWNS[T.i],col=shade(tw.dirt2,-.62);c.fillStyle=col;c.strokeStyle=col;
  for(const f of LAND.fg){if(f.x<x0||f.x>x1)continue;const s=f.s;
    if(f.v<.5){c.lineWidth=1.8;const sw=Math.sin(G.t*2.2+f.x)*(2+T.wx.storm*7+T.wx.dust*6);for(let k=-3;k<=3;k++){c.beginPath();c.moveTo(f.x+k*4,8);c.quadraticCurveTo(f.x+k*5,-6*s,f.x+k*7+sw,-13*s-hash(k+f.x)*9);c.stroke();}}
    else if(f.v<.72){c.beginPath();c.ellipse(f.x,6,24*s,11*s,0,Math.PI,0);c.fill();}
    else if(f.v<.86){c.fillRect(f.x-3,-18*s,5,30*s);c.fillRect(f.x+60,-16*s,5,28*s);c.lineWidth=1.6;c.beginPath();c.moveTo(f.x,-12*s);c.lineTo(f.x+63,-11*s);c.moveTo(f.x,-3*s);c.lineTo(f.x+63,-2*s);c.stroke();}
    else if(tw.plant==='saguaro'){c.lineWidth=7*s;c.lineCap='round';c.beginPath();c.moveTo(f.x,8);c.lineTo(f.x,-22*s);c.moveTo(f.x-10*s,-4*s);c.lineTo(f.x-10*s,-14*s);c.moveTo(f.x-10*s,-4*s);c.lineTo(f.x,-4*s);c.stroke();}
    else{c.beginPath();c.ellipse(f.x,4,14*s,9*s,0,Math.PI,0);c.fill();}}
}
// ---------- weather on the glass: rain, snow, blown dust
const DROPS=[];for(let i=0;i<260;i++)DROPS.push([Math.random(),Math.random(),.7+Math.random()*.6]);
function drawWeather(c){
  setScr(c);const w=T.wx;
  {const fk=SK.day*(1-clamp(w.storm+w.dust,0,1));if(fk>.3&&SK.suny<V.gy&&SK.sunx>0&&SK.sunx<V.w){const dx=V.w/2-SK.sunx,dy=V.gy*.55-SK.suny;c.globalCompositeOperation='lighter';for(const [u,r,al] of [[.45,26,.05],[.8,12,.07],[1.25,40,.035],[1.6,18,.05]]){const fx=SK.sunx+dx*u,fy=SK.suny+dy*u,g=c.createRadialGradient(fx,fy,0,fx,fy,r*V.s);g.addColorStop(0,'rgba(255,230,180,'+(al*fk)+')');g.addColorStop(.7,'rgba(255,200,150,'+(al*fk*.6)+')');g.addColorStop(1,'rgba(255,200,150,0)');c.fillStyle=g;c.beginPath();c.arc(fx,fy,r*V.s,0,TAU);c.fill();}c.globalCompositeOperation='source-over';}}
  // bats at dusk and dawn
  if(SK.night>.15&&SK.night<.8&&!isFinal()){c.strokeStyle='rgba(20,14,24,.85)';c.lineWidth=1.2*V.s;c.lineJoin='round';for(let i=0;i<6;i++){const bt=G.t*(.5+hash(i)*.4)+i*9,x=(.5+.46*Math.sin(bt*.37+i)+.06*Math.sin(bt*2.3))*V.w,y=(.18+.14*Math.sin(bt*.53+i*2)+.04*Math.sin(bt*3.1))*V.gy,wg=Math.sin(G.t*17+i*2)*3*V.s,s2=(2.6+hash(i*3)*1.4)*V.s;c.beginPath();c.moveTo(x-s2*2,y-wg);c.lineTo(x-s2,y+wg*.3);c.lineTo(x,y-s2*.3);c.lineTo(x+s2,y+wg*.3);c.lineTo(x+s2*2,y-wg);c.stroke();}}
  // fireflies in the near grass after dark
  if(SK.night>.5&&!isFinal()&&w.storm<.3){c.globalCompositeOperation='lighter';for(let i=0;i<16;i++){const bl=Math.max(0,Math.sin(G.t*(1.1+hash(i)*1.3)+i*4)),x=(((hash(i*4.7)+Math.sin(G.t*.21+i)*.03-V.cx*.0006)%1)+1)%1*V.w,y=V.h-(8+hash(i*2.9)*52+Math.sin(G.t*.8+i*3)*5)*V.s,r=3.4*V.s;if(bl<.05)continue;const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,'rgba(210,255,120,'+(.8*bl*SK.night)+')');g.addColorStop(1,'rgba(160,230,80,0)');c.fillStyle=g;c.fillRect(x-r,y-r,r*2,r*2);}c.globalCompositeOperation='source-over';}
  // motes of dust in the sunlight
  {const mk2=SK.day*(1-clamp(w.storm+w.dust,0,1));if(mk2>.3&&!isFinal()){c.fillStyle='#fff2c8';for(let i=0;i<26;i++){const x=(((hash(i*6.1)+G.t*.006*(1+hash(i*2)))%1)+1)%1*V.w,y=(hash(i*3.9)*.9+Math.sin(G.t*.3+i)*.02)*V.h,r=(.8+hash(i*8.3)*.9)*V.s;c.globalAlpha=mk2*(.06+.1*Math.max(0,Math.sin(G.t*.9+i*2.2)));c.fillRect(x,y,r,r);}c.globalAlpha=1;}}
  if(isFinal()){for(let i=0;i<70;i++){const sp=.05+hash(i*1.7)*.07,y=((hash(i*3.3)+G.t*sp)%1)*V.h,x=(((hash(i*5.1)+Math.sin(G.t*.6+i)*.01+G.t*.008)%1)+1)%1*V.w,r=(1+hash(i*7.7)*1.6)*V.s;c.fillStyle=y>V.gy-6*V.s?'rgba(120,140,175,.95)':'rgba(255,255,255,.9)';c.globalAlpha=.35+hash(i)*.5;c.beginPath();c.arc(x,y,r,0,TAU);c.fill();}c.globalAlpha=1;}
  {const t=T.tod,mk=(t<.09?1-t/.09:t>.97?(t-.97)/.03:0)*(1-w.storm)*(1-w.dust);if(mk>.03&&typeof puffSpr==='function'){const sp=puffSpr('#f2ece4');for(let i=0;i<12;i++){const fx=((hash(i*3.7)+G.t*.006*(1+hash(i))-V.cx*.0004)%1.3+1.3)%1.3-.15,r=(90+hash(i*5.1)*110)*V.s;c.globalAlpha=mk*(.2+.14*hash(i*9));c.drawImage(sp,fx*V.w-r,V.gy-r*.34+hash(i*2.2)*26*V.s,r*2,r*.62);}c.globalAlpha=1;}}
  if(w.dust>.02){c.fillStyle=rgba('#b98a5a',w.dust*.42);c.fillRect(0,0,V.w,V.h);c.strokeStyle=rgba('#e6c08a',.22*w.dust);c.lineWidth=2*V.s;for(let i=0;i<46;i++){const y=hash(i*3.1)*V.h,x=((hash(i*5.7)+G.t*(.5+hash(i)*.7))%1.3-.15)*V.w,l=(50+hash(i*2)*140)*V.s;c.beginPath();c.moveTo(x,y);c.quadraticCurveTo(x+l*.5,y+Math.sin(G.t*3+i)*7,x+l,y+Math.sin(G.t*2+i)*4);c.stroke();}}
  if(w.rain>.02){const n=Math.floor(260*w.rain),wind=.25+w.storm*.2;c.strokeStyle='rgba(205,220,245,.5)';c.lineWidth=1.1*V.s;c.beginPath();for(let i=0;i<n;i++){const d=DROPS[i],y=((d[1]+G.t*2.1*d[2])%1)*V.h,x=((d[0]+y/V.h*wind+G.t*.05)%1.2-.1)*V.w,l=15*V.s*d[2];c.moveTo(x,y);c.lineTo(x+l*wind,y+l);}c.stroke();
    c.fillStyle='rgba(220,232,255,.5)';for(let i=0;i<n/5;i++){const ph=(G.t*3+hash(i))%1,x=hash(i*7.3+Math.floor(G.t*3+hash(i)))*V.w,y=V.gy+hash(i*3.7)*(V.h-V.gy);c.fillRect(x-ph*4*V.s,y-ph*3*V.s,1.5,1.5);c.fillRect(x+ph*4*V.s,y-ph*3*V.s,1.5,1.5);}}
  if(w.snow>.02){c.fillStyle='rgba(255,255,255,.9)';const n=Math.floor(240*w.snow);for(let i=0;i<n;i++){const d=DROPS[i],y=((d[1]+G.t*.16*d[2])%1)*V.h,x=((d[0]+Math.sin(G.t*.8+i)*.012+G.t*.03*d[2])%1)*V.w,r=(1+d[2]*1.3)*V.s;c.globalAlpha=.45+.5*hash(i);c.beginPath();c.arc(x,y,r,0,TAU);c.fill();}c.globalAlpha=1;}
}
// ---------- the dark, with holes burned in it by every lamp, window, fire and gunshot
function drawDark(c){
  const n=SK.night,st=clamp(T.wx.storm*.42+(T.wx.twister?.42:0),0,.6),fl=G.flash,a=clamp((1-(1-n*.78)*(1-st))*(1-fl*.9),0,.9);V.dark=a;setScr(c);
  if(a>.02){LX.setTransform(1/3,0,0,1/3,0,0);LX.globalCompositeOperation='source-over';LX.clearRect(0,0,V.w,V.h);LX.fillStyle=n>.3?'rgba(6,9,30,'+a+')':'rgba(22,24,36,'+a+')';LX.fillRect(0,0,V.w,V.h);LX.globalCompositeOperation='destination-out';
    for(const l of LIGHTS){if(l.x<-l.r||l.x>V.w+l.r)continue;const g=LX.createRadialGradient(l.x,l.y,0,l.x,l.y,l.r);g.addColorStop(0,'rgba(0,0,0,'+(.92*l.k)+')');g.addColorStop(.45,'rgba(0,0,0,'+(.5*l.k)+')');g.addColorStop(1,'rgba(0,0,0,0)');LX.fillStyle=g;LX.fillRect(l.x-l.r,l.y-l.r,l.r*2,l.r*2);}
    c.globalCompositeOperation='source-atop';c.drawImage(LC,0,0,V.w,V.h);c.globalCompositeOperation='source-over';}
}
function drawGlow(c){const a=V.dark||0,fl=G.flash;setScr(c);
  if(a>.02){c.globalCompositeOperation='lighter';for(const l of LIGHTS){if(l.x<-l.r||l.x>V.w+l.r)continue;const r=l.r*.85,g=c.createRadialGradient(l.x,l.y,0,l.x,l.y,r);g.addColorStop(0,rgba(l.c,.26*l.k*a));g.addColorStop(1,rgba(l.c,0));c.fillStyle=g;c.fillRect(l.x-r,l.y-r,r*2,r*2);}c.globalCompositeOperation='source-over';}
  if(fl>.02){c.fillStyle='rgba(225,235,255,'+(fl*.3)+')';c.fillRect(0,0,V.w,V.h);}
}
