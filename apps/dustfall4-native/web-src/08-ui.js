// ---------- save: kept in this browser, written each dawn and whenever something is built
const SAVEKEY='dustfall4-save-v2';
function saveData(){if(!G.towns.length)return null;return {v:2,town:G.town,coins:G.coins,opened:G.opened,px:Math.round(P.x),towns:G.towns.map(t=>({day:t.day,tod:+t.tod.toFixed(3),won:t.won,rails:t.rails,seen:!!t.trainSeen,hide:[t.hide.alive,Math.round(t.hide.hp)],bossRaid:!!t.bossRaid,cows:t.cows.length,tools:t.tools,snow:+(t.wx.snowCover||0).toFixed(2),
  b:Object.fromEntries(BKEYS.map(k=>[k,[t.b[k].lvl,t.b[k].dmg>0?1:0,t.b[k].build?1:0]])),jobs:['drifter','idle','builder','deputy','rancher'].map(j=>t.people.filter(p=>p.job===j).length),started:!!t.started}))};}
function save(){if(G.mode==='title'||T===TITLE_T)return;try{localStorage.setItem(SAVEKEY,JSON.stringify(saveData()));}catch(e){}}
function readSave(){try{const s=JSON.parse(localStorage.getItem(SAVEKEY)||'null');return s&&s.v===2&&s.towns&&s.towns.length===TOWNS.length?s:null;}catch(e){return null;}}
function loadSave(s){G.towns=[];G.coins=s.coins;G.opened=s.opened||1;
  s.towns.forEach((d,i)=>{const t=newTown(i);T=t;t.day=d.day;t.tod=d.tod;t.won=d.won;t.rails=d.rails;t.trainSeen=d.seen;t.hide.alive=d.hide[0];t.hide.hp=d.hide[1];t.tools=d.tools||{};t.wx.snowCover=d.snow||0;t.started=d.started&&!(TOWNS[i].kind==='hideout'&&d.hide[0]);if(TOWNS[i].kind==='hideout'&&d.hide[0])t.hide.hp=t.hide.max;
    for(const k of BKEYS){const v=d.b[k]||[0,0,0];t.b[k].lvl=v[0];t.b[k].dmg=v[1];if(v[2]){t.b[k].build=true;t.queue.push(k);}if(k.startsWith('wall'))t.b[k].hp=v[1]?0:wallMax(k);}
    d.jobs.forEach((n,j)=>{const job=['drifter','idle','builder','deputy','rancher'][j];for(let q=0;q<n;q++){const x=job==='drifter'?(q%2?CAMPE:CAMPW)+rnd(-90,90):job==='rancher'?DEF.ranch.x+rnd(-150,150):rnd(-300,300),p=addPerson(job==='drifter'?'drifter':'idle',x);if(job!=='drifter'&&job!=='idle')setJob(p,job);}});
    for(let q=0;q<d.cows;q++)t.cows.push({x:DEF.ranch.x+rnd(-240,180),tx:DEF.ranch.x+rnd(-240,180),z:rnd(-4,6),face:1,ph:rnd(6),v:(Math.random()*4)|0,wait:rnd(5)});});
  enterTown(clamp(s.town||0,0,TOWNS.length-1),false);if(!isHide())P.x=clamp(s.px||0,-1400,1400);G.cam.x=P.x;}
// ---------- towns: starting one, riding into one
function enterTown(i,fresh,from){T=G.towns[i];G.town=i;makeLand(i);const hide=TOWNS[i].kind==='hideout';HIDEX=hide?420:99999;P.posse=false;P.vx=0;P.down=0;P.hurt=0;P.wind=1;P.ammo=gunStat().cap;P.reload=0;G.pip=null;G.duel=null;G.summary=null;G.toast=null;T.dog=null;
  T.people=T.people.filter(p=>!p.temp);for(const p of T.people){p.posse=false;p.by=0;}
  if(TOWNS[i].kind==='final'){if(!T.started){T.started=true;T.tod=.57;T.wx.snowCover=.85;}T.wx.next=99999;P.x=40;P.face=1;G.cam.x=0;G.cam.zoom=G.cam.tz=1;return;}
  if(!T.started){T.started=true;T.tod=hide?.2:.035;
    if(hide){// the gang at home: men by the fire until you are seen, then each to his cover
      const n=TOWNS[i].guards,xs=[-250,-170,-90,70,130,190,250,310,-330,360];for(let q=0;q<n;q++){const r=addRaider('foot',HIDEX+xs[q%xs.length]+rnd(-8,8),{guard:true,mounted:false,cv:q%4,up:false,covT:rnd(1,2)});r.z=rnd(4,12);r.hp=3*(1+Math.floor(i/2)*.25);if(q===2||q===6)r.dyn=true;T.hide.def.push(r);}
      const sn=addRaider('foot',HIDEX-119,{guard:true,mounted:false,sniper:true,perch:-176,up:true});sn.hp=2;sn.look.hat=0;sn.look.hatc='#16131a';T.hide.def.push(sn);}
    else{for(const cx of [CAMPW,CAMPE])for(let q=0;q<3;q++)addPerson('drifter',cx+rnd(-100,100));for(let q=0;q<2;q++)addPerson('idle',rnd(-120,120));for(let q=0;q<9;q++)T.ground.push({x:(q%2?1:-1)*rnd(140,1150),t:9,own:true,vx:0,y:0,vy:0,spin:0});T.wx.snowCover=TOWNS[i].land==='alpine'?.35:0;}}
  if(from==='east'){P.x=EASTX()-230;P.face=-1;}else{P.x=hide?-1000:fresh?-760:-420;P.face=1;}G.cam.x=P.x;G.cam.zoom=G.cam.tz=1;}
function newGame(){G.towns=TOWNS.map((_,i)=>newTown(i));G.coins=16;G.opened=1;enterTown(0,true);G.mode='play';
  G.cine={steps:[{d:5,x:0,z:1.12,cap:'Crane is gone. The towns he bled are still dying.',card:'story_intro'},{d:5,x:1250,z:1,cap:'The railroad is coming. It only stops where a town is alive.',card:'story_intro'},{d:5,x:2250,z:1.05,cap:'And every gang in the territory wants what it brings.'},{d:3.4,x:-420,z:1,cap:'REDEMPTION',big:1,ride:-420}],i:0,t:0,done(){say('Toss coins to raise the store','coin');}};G.cam.x=0;G.barK=1;}
function travel(i,from){G.fade=1.4;setTimeout(()=>{G.leaving=false;G.barA=0;save();
  // deputies who rode out with you come along as far as the hideout
  const riders=P.posse&&TOWNS[i].kind==='hideout'?T.people.filter(p=>p.job==='deputy'&&p.posse).map(p=>({look:p.look,coat:p.coat})):[];
  const first=!G.towns[i].started,tw=TOWNS[i],hide=tw.kind==='hideout';enterTown(i,true,from);hideAll();G.mode='play';
  riders.forEach((r,q)=>{const p=addPerson('idle',P.x-60-q*40);setJob(p,'deputy');p.look=r.look;p.coat=r.coat;p.posse=true;p.temp=true;});if(riders.length)P.posse=true;
  if(tw.kind==='final'){if(!T.won)G.cine={steps:[{d:3.6,x:0,z:1,cap:tw.name,big:1,card:'story_whitewater'},{d:5,x:0,z:1.04,cap:tw.boss+' and the last of the gangs hold the whole town. Shoot them out of it.',card:'story_whitewater'}],i:0,t:0,done(){startGallery();}};save();return;}
  const steps=[{d:3.6,x:P.x,z:1,cap:tw.name,big:1,card:first?(hide?'story_hideout':'story_copperhead'):''}];if(first&&hide)steps.push({d:4.6,x:HIDEX+40,z:1.05,cap:tw.gang[0].toUpperCase()+tw.gang.slice(1)+' are holed up here. '+tw.bounty+' coins on '+tw.boss+'.'});
  else if(first)steps.push({d:4.2,x:0,z:1.05,cap:'A small town on the line. Build it up and the road runs on.'});
  if(!(from&&!first))G.cine={steps,i:0,t:0};save();},450);}
// the town behind the title: built up, lit, with the train coming through
let TITLE_T=null;
function makeTitle(){HIDEX=99999;const t=newTown(0);TITLE_T=t;T=t;t.won=true;t.hide.alive=false;t.trainSeen=true;t.rails=1;t.tod=.5;t.day=9;t.started=true;
  const lv={hall:4,mansion:3,store:3,sheriff:2,saloon:4,ranch:2,smith:2,stable:2,bank:2,church:2,station:2,wallW:2,wallE:2,towerW:1,towerE:2};for(const k in lv){t.b[k].lvl=lv[k];if(k.startsWith('wall'))t.b[k].hp=100;}
  for(let q=0;q<9;q++)addPerson('idle',rnd(-700,900));for(let q=0;q<3;q++)setJob(addPerson('idle',rnd(-300,300)),'builder');for(let q=0;q<4;q++)setJob(addPerson('idle',rnd(-300,300)),'deputy');for(let q=0;q<2;q++)setJob(addPerson('idle',DEF.ranch.x+rnd(-100,100)),'rancher');
  for(let q=0;q<6;q++)t.cows.push({x:DEF.ranch.x+rnd(-240,180),tx:DEF.ranch.x+rnd(-240,180),z:rnd(-4,6),face:1,ph:rnd(6),v:q%4,wait:rnd(5)});for(const cx of [CAMPW,CAMPE])addPerson('drifter',cx+30);makeLand(0);t.wx.next=26;}
function titleTick(dt){T=TITLE_T;P.x=G.cam.x;POSTS=[];NEAR=null;T.tod=(T.tod+dt/70)%1;T.day=9;
  timersTick(dt);peopleTick(dt);trainTick(dt);herdTick(dt);weatherTick(dt);partsTick(dt);coinsTick(dt);for(let i=T.fx.length-1;i>=0;i--){T.fx[i].t+=dt;if(T.fx[i].t>=T.fx[i].max)T.fx.splice(i,1);}if(T.wx.boltT>0)T.wx.boltT-=dt;T.ground.length=0;
  if(!T.train){T.ttT=(T.ttT||6)-dt;if(T.ttT<=0){T.ttT=30;callTrain(false);G.cine=null;}}else if(T.train.state==='stop'&&T.train.t>7){T.train.state='out';T.train.t=0;}
  if(T.wx.next<=0&&!T.wx.ev){T.wx.ev='storm';T.wx.evT=0;T.wx.dur=26;T.wx.next=60;}
  G.cam.x=520+Math.sin(G.t*.045)*640;G.cam.zoom=1;G.toast=null;G.summary=null;}
// ---------- screens
const $=id=>document.getElementById(id);
function hideAll(){for(const id of ['title','pause','map','won'])$(id).classList.remove('on');document.body.classList.toggle('playing',true);gunRect();}
function gunRect(){const r=$('bGun').getBoundingClientRect();GUNRECT=r.width?{x:r.left+r.width/2,y:r.top+r.height/2,r:r.width/2}:null;}
function showTitle(){G.mode='title';hideAll();document.body.classList.remove('playing');$('title').classList.add('on');$('title').classList.remove('burn');$('bCont').style.display=readSave()?'':'none';if(!TITLE_T)makeTitle();T=TITLE_T;HIDEX=99999;makeLand(0);G.cine=null;G.duel=null;G.barK=0;}
function startFromTitle(fn){audioStart();SFX.whoosh();$('title').classList.add('burn');setTimeout(()=>{hideAll();G.fade=1;fn();},1150);}
function openPause(){if(G.mode!=='play'&&G.mode!=='gallery')return;G.pmode=G.mode;G.mode='pause';$('pause').classList.add('on');$('bSnd').querySelector('span').textContent=G.mute?'Sound is off':'Sound is on';}
function closePause(){$('pause').classList.remove('on');$('map').classList.remove('on');G.mode=G.pmode||'play';}
function openMap(){$('pause').classList.remove('on');const m=$('mapList');m.innerHTML='';TOWNS.forEach((tw,i)=>{const t=G.towns[i],open=i<G.opened,b=document.createElement('button');b.className='card'+(i===G.town?' here':'')+(open?'':' locked');b.disabled=!open||i===G.town;
    b.innerHTML='<b>'+tw.name+'</b><i>'+tw.sub+'</i><em>'+(i===G.town?'You are here':!open?(TOWNS[i-1].kind==='hideout'?'Clear '+TOWNS[i-1].name+' first':'Build '+TOWNS[i-1].name+' first'):tw.kind==='hideout'?(t.won?'Cleared':'Ride there'):t.won?'Free. Ride back':t.started?'Day '+t.day+'. Ride there':'Ride there')+'</em>';b.onclick=()=>{SFX.ui();if(G.gal)endGallery();travel(i);};m.appendChild(b);});$('map').classList.add('on');}
function showWon(last){G.mode='pause';const w=$('won');$('wonT').textContent='The line is open';$('wonS').textContent='Two towns built, a hideout burned, and Whitewater taken back, window by window. Dustfall IV, end of the line.';$('bNext').style.display='none';w.classList.add('on');}
function wire(){
  const tap=(id,fn)=>$(id).addEventListener('click',e=>{e.preventDefault();audioStart();SFX.ui();fn();});
  tap('bNew',()=>startFromTitle(newGame));tap('bCont',()=>startFromTitle(()=>{const s=readSave();if(s){loadSave(s);G.mode='play';if(isFinal()&&!T.won)startGallery();}else newGame();}));
  tap('bPause',openPause);tap('bResume',closePause);tap('bMap',openMap);tap('bMapBack',()=>{$('map').classList.remove('on');$('pause').classList.add('on');});
  tap('bSnd',()=>{G.mute=!G.mute;$('bSnd').querySelector('span').textContent=G.mute?'Sound is off':'Sound is on';});
  tap('bQuit',()=>{if(G.gal)endGallery();save();$('pause').classList.remove('on');showTitle();});tap('bStay',()=>{$('won').classList.remove('on');G.mode='play';});tap('bNext',()=>{$('won').classList.remove('on');travel(T.i+1);});
  const hold=(id,key)=>{const el=$(id),on=e=>{e.preventDefault();audioStart();if(G.mode==='duel'){duelTap();return;}if(G.cine){skipCine();return;}HOLD[key]=true;PRESS[key]=true;el.classList.add('dn');},off=()=>{HOLD[key]=false;el.classList.remove('dn');};el.addEventListener('pointerdown',on);for(const ev of ['pointerup','pointercancel','pointerleave'])el.addEventListener(ev,off);el.addEventListener('contextmenu',e=>e.preventDefault());};
  hold('bCoin','coin');hold('bGun','gun');
  C.addEventListener('pointerdown',e=>{audioStart();if(G.mode==='gallery'){if(G.cine)skipCine();else galleryTap(e.clientX,e.clientY);return;}if(G.mode==='duel'){duelTap();return;}if(G.mode!=='play')return;if(G.cine){skipCine();return;}if(e.clientX<W*.6&&!PAD.on){PAD.on=true;PAD.id=e.pointerId;PAD.x0=e.clientX;PAD.y0=e.clientY;PAD.dx=0;try{C.setPointerCapture(e.pointerId);}catch(_){}}});
  C.addEventListener('pointermove',e=>{if(PAD.on&&e.pointerId===PAD.id){PAD.dx=e.clientX-PAD.x0;if(Math.abs(PAD.dx)>70)PAD.x0=e.clientX-Math.sign(PAD.dx)*70;}});
  for(const ev of ['pointerup','pointercancel'])C.addEventListener(ev,e=>{if(e.pointerId===PAD.id){PAD.on=false;PAD.dx=0;}});
  addEventListener('keydown',e=>{if(e.repeat)return;const k=e.key.toLowerCase();KEYS[k]=true;audioStart();if(k==='escape'||k==='p'){G.mode==='play'?openPause():G.mode==='pause'&&$('pause').classList.contains('on')&&closePause();}
    if([' ','arrowdown','s'].includes(k))PRESS.coin=true;if(['f','x','arrowup','w'].includes(k))PRESS.gun=true;
    if([' ','enter','f','x'].includes(k)){if(G.mode==='duel')duelTap();else if(G.cine&&G.mode==='play')skipCine();}if([' ','arrowup','arrowdown','arrowleft','arrowright'].includes(k))e.preventDefault();});
  addEventListener('keyup',e=>{KEYS[e.key.toLowerCase()]=false;});addEventListener('blur',()=>{for(const k in KEYS)KEYS[k]=false;HOLD.coin=HOLD.gun=false;PAD.on=false;});
  addEventListener('resize',onResize);if(window.visualViewport)visualViewport.addEventListener('resize',onResize);document.addEventListener('visibilitychange',()=>{if(document.hidden){save();if(G.mode==='play'&&!G.cine)openPause();}});
}
const KEYS={},HOLD={coin:false,gun:false},PRESS={coin:false,gun:false},PAD={on:false,id:0,x0:0,y0:0,dx:0};
function onResize(){resize();WCV=mkc(C.width,C.height);WX=WCV.getContext('2d');clearSprites();gunRect();}
function skipCine(){const ci=G.cine;if(ci&&ci.t>.7)ci.t=ci.steps[ci.i].d;}
// ---------- the loop
let lastT=0;
function frame(now){
  requestAnimationFrame(frame);const rdt=Math.min(.05,(now-lastT)/1000||0);lastT=now;G.rdt=rdt;const dt=rdt*G.slow;G.dt=dt;
  if(G.mode==='title'){G.t+=dt;titleTick(dt);}
  else if(G.mode==='play'||G.mode==='duel'||G.mode==='gallery'){G.t+=dt;
    let ax=0;if(KEYS.arrowleft||KEYS.a)ax=-1;if(KEYS.arrowright||KEYS.d)ax=1;if(PAD.on&&Math.abs(PAD.dx)>12)ax=Math.sign(PAD.dx);
    const ci=G.cine;if(ci){ci.t+=rdt;const st=ci.steps[ci.i];ax=0;if(st.ride!==undefined&&Math.abs(st.ride-P.x)>20)ax=Math.sign(st.ride-P.x);if(ci.t>=st.d){ci.i++;ci.t=0;if(ci.i>=ci.steps.length){G.cine=null;if(ci.done)ci.done();}}}
    if(G.mode==='duel'){duelTick(rdt);ax=0;}else if(G.mode==='gallery'){galleryTick(rdt);ax=0;}
    else if(!G.cine){if(PRESS.coin||HOLD.coin||KEYS[' ']||KEYS.arrowdown||KEYS.s)toss(PRESS.coin);if(PRESS.gun||HOLD.gun||KEYS.f||KEYS.x||KEYS.arrowup||KEYS.w)shoot();}
    PRESS.coin=PRESS.gun=false;
    timersTick(rdt);playerTick(dt,ax);townTick(dt);
    // camera
    const c=G.cam,st=G.cine&&G.cine.steps[G.cine.i];let tx=P.x+P.face*70*clamp(Math.abs(P.vx)/150,0,1),tz=c.tz,k=3;
    if(st){tz=G.gal?G.gal.zoom:st.z||1;k=1.5;tx=st.follow==='train'&&T.train?T.train.x+230:st.x!==undefined?(st.ride!==undefined?P.x:st.x):tx;}else if(G.duel){tx=(P.x+G.duel.bx)/2;k=2;}else if(G.gal){tx=0;tz=G.gal.zoom;k=2;}
    c.x+=(tx-c.x)*Math.min(1,rdt*k);c.x=clamp(c.x,-HALF-120,HALF+120);c.zoom+=(tz-c.zoom)*Math.min(1,rdt*1.8);
  }
  const c=G.cam;c.shake=Math.max(0,c.shake-rdt*14);c.ox=(Math.random()-.5)*c.shake*2;G.barK+=((G.cine||G.duel?1:0)-G.barK)*Math.min(1,rdt*4);if(G.fade>0)G.fade-=rdt*1.1;
  if(!(G.mode==='title'&&drawCard(X,'title',1))){renderView(X,c.x+c.ox,S*c.zoom,W,H,GY+(Math.random()-.5)*c.shake,DPR,WCV,WX);drawGrade(X);}else drawTitleFx(X);
  if(G.gal){if(!G.cine&&G.mode==='gallery')drawGalHud(X);}else if(G.mode!=='title'){if(!G.cine&&!G.duel)drawHud(X);drawPip(X);}drawCine(X);
  musicTick(rdt);bedsTick();document.body.classList.toggle('cine',!!(G.cine||G.duel));
}
function boot(data){
  wire();onResize();makeClouds();showTitle();
  if(data&&data.v===2&&!readSave()){try{localStorage.setItem(SAVEKEY,JSON.stringify(data));}catch(e){}$('bCont').style.display='';}
  if(document.fonts&&document.fonts.load)document.fonts.load('20px Rye').then(clearSprites).catch(()=>{});
  requestAnimationFrame(frame);
}
boot({});
