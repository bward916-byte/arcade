// ---------- timers that run on the game's own clock, so nothing fires into a town you have left
const TIMERS=[];const after=(s,fn)=>TIMERS.push({t:s,fn,town:T});
function timersTick(rdt){for(let i=TIMERS.length-1;i>=0;i--){const m=TIMERS[i];m.t-=rdt;if(m.t<=0){TIMERS.splice(i,1);if(m.town===T)m.fn();}}}
// ---------- particles
function puff(x,y,kind,n=1){for(let i=0;i<n;i++){const p={x,y,kind,t:0};
  if(kind==='smoke'){p.vx=rnd(-4,10)+18*T.wx.storm;p.vy=rnd(-26,-14);p.max=rnd(2.2,3.6);p.s=rnd(4,7);}
  else if(kind==='loco'){p.vx=rnd(-6,14);p.vy=rnd(-70,-40);p.max=rnd(2.6,4.2);p.s=rnd(9,14);}
  else if(kind==='gsmoke'){p.vx=rnd(-10,10);p.vy=rnd(-16,-6);p.max=rnd(.7,1.2);p.s=rnd(2.5,4);}
  else if(kind==='wsteam'){p.vx=rnd(4,22);p.vy=rnd(-80,-50);p.max=rnd(.6,1);p.s=rnd(4,7);}
  else if(kind==='steam'){p.vx=rnd(-50,-10);p.vy=rnd(-12,2);p.max=rnd(.7,1.3);p.s=rnd(5,9);}
  else if(kind==='spark'||kind==='ember'){p.vx=rnd(-22,22);p.vy=rnd(-70,-25);p.max=rnd(.5,1.3);p.s=rnd(.8,1.6);}
  else if(kind==='dust'){p.vx=rnd(-20,20);p.vy=rnd(-16,-4);p.max=rnd(.5,1.1);p.s=rnd(3,6);}
  else if(kind==='chip'){p.vx=rnd(-60,60);p.vy=rnd(-110,-30);p.max=rnd(.5,1);p.s=rnd(1.5,3.5);p.g=260;p.rot=rnd(6);}
  else if(kind==='fw'){const a=rnd(TAU),v=rnd(40,150);p.vx=Math.cos(a)*v;p.vy=Math.sin(a)*v;p.max=rnd(.9,1.6);p.s=1.6;p.g=60;p.col=T.fwCol||'#ffd84a';}
  else if(kind==='flash'){p.vx=p.vy=0;p.max=.09;p.s=14;}
  T.parts.push(p);}if(T.parts.length>520)T.parts.splice(0,T.parts.length-520);}
function partsTick(dt){for(let i=T.parts.length-1;i>=0;i--){const p=T.parts[i];p.t+=dt;if(p.t>=p.max){T.parts.splice(i,1);continue;}p.x+=p.vx*dt;p.y+=p.vy*dt;if(p.g){p.vy+=p.g*dt;if(p.y>2&&p.kind==='chip'){p.y=2;p.vy*=-.3;p.vx*=.5;}}else if(p.kind!=='flash'){p.vx*=1-dt*.6;p.vy*=1-dt*.5;}}}
// ---------- coins: in the air, on the ground, in the racks
const flyCoin=(sx0,sy0,tx,ty,done,dur=.42)=>T.fly.push({sx:sx0,sy:sy0,tx,ty,t:0,dur,done});
const dropCoin=(x,own=true,vx=0)=>T.ground.push({x,t:0,own,vx,y:-rnd(18,30),vy:-rnd(40,90),spin:rnd(6)});
function give(n,fromX,fromY=-30){for(let i=0;i<n;i++)after(i*.07,()=>{flyCoin(fromX+rnd(-8,8),fromY,null,null,()=>{if(G.coins<purseCap()){G.coins++;SFX.coin();}else dropCoin(P.x+rnd(-30,30));},.5);});}
// every place a coin can be spent: a lot to build or raise, a tool rack beside a shop, the posse post
function posts(){
  const out=[],hl=T.b.hall.lvl,tw=TOWNS[T.i];if(isHide())return out;
  for(const k of BKEYS){const d=DEF[k],b=T.b[k];if(d.tier>hl||tw.skip.includes(k))continue;
    if(!b.build&&b.lvl<d.cost.length&&(k==='hall'?b.lvl<tw.hallMax:b.lvl<hl)&&d.cost[b.lvl]>0&&b.dmg<=0&&!(T.won&&k.startsWith('wall')))out.push({id:k,x:d.x,cost:d.cost[b.lvl],name:d.name,tip:b.lvl===0?d.tip:'Raise it',icon:b.lvl===0?'build':'up',lvl:b.lvl,y:-Math.min(150,sprite(k,b.lvl).h)-26,
      full(){b.build=true;b.prog=0;T.queue.push(k);SFX.done();if(!jobCount('builder')&&!jobCount('idle'))say('No hands to build. Toss a coin to a drifter','idle');}});
    if(d.tool&&b.lvl>0){const id='tool_'+k,have=T.tools[k]||0;if(have<3)out.push({id,x:d.x+d.w/2+40,cost:d.toolCost,name:{builder:'HAMMER',deputy:'BADGE',rancher:'LASSO'}[d.tool],tip:{builder:'One citizen becomes a builder',deputy:'One citizen becomes a deputy',rancher:'One citizen becomes a rancher'}[d.tool],icon:d.tool,y:-66,rack:k,
      full(){T.tools[k]=(T.tools[k]||0)+1;SFX.done();if(!jobCount('idle'))say('No free hands. Toss a coin to a drifter','idle');}});}}
  if(T.b.sheriff.lvl>=3&&eastOpen()&&!T.won&&!P.posse&&!isNight(T.tod)&&T.tod<.5&&jobCount('deputy')>0)out.push({id:'posse',x:DEF.sheriff.x-DEF.sheriff.w/2-44,cost:4,name:'POSSE',tip:'Your deputies ride east with you to the hideout',icon:'posse',y:-66,
    full(){startPosse();}});
  return out;
}
let POSTS=[],NEAR=null;
function toss(fresh){
  if(P.tossCd>0||G.coins<=0||P.down>0)return;
  const hx=P.x+P.face*6,hy=-66;let best=null,bd=78;
  for(const p of POSTS){const need=p.cost-(T.pay[p.id]||0)-(T.inc[p.id]||0);if(need<=0)continue;const d=Math.abs(p.x-P.x);if(d<bd){bd=d;best=p;}}
  if(!best&&!fresh)return;                 // a held button only feeds a rack; it never spills coins on the street
  P.tossCd=.17;P.armT=1;G.coins--;SFX.coin();
  if(best){const slot=(T.pay[best.id]||0)+(T.inc[best.id]||0),sp=slotPos(best,slot);T.inc[best.id]=(T.inc[best.id]||0)+1;
    flyCoin(hx,hy,sp[0],sp[1],()=>{T.inc[best.id]--;const cur=posts().find(q=>q.id===best.id);if(!cur){dropCoin(best.x);return;}T.pay[best.id]=(T.pay[best.id]||0)+1;SFX.slot();if(T.pay[best.id]>=cur.cost){T.pay[best.id]=0;puff(cur.x,cur.y,'spark',16);T.fx.push({k:'ring',x:cur.x,y:cur.y,t:0,max:.5,w:60,air:1});cur.full();}});}
  else T.ground.push({x:P.x+P.face*rnd(30,46),t:0,own:true,vx:P.vx*.4,y:-60,vy:-60,spin:0});
}
const slotPos=(p,i)=>{const per=Math.min(p.cost,10),rows=Math.ceil(p.cost/10),r=(i/10)|0,inRow=r===rows-1?p.cost-r*10:10,c=i%10;return [p.x+(c-(inRow-1)/2)*11,p.y-(rows-1-r)*12];};
function coinsTick(dt){
  for(let i=T.fly.length-1;i>=0;i--){const f=T.fly[i];f.t+=dt/f.dur;if(f.t>=1){T.fly.splice(i,1);f.done();}}
  // walk away from a half-paid rack and the coins come back to you
  for(const id in T.pay){if(T.pay[id]>0){const p=POSTS.find(q=>q.id===id);if(!p||Math.abs(p.x-P.x)>190){const n=T.pay[id],px=p?p.x:P.x,py=p?p.y:-40;T.pay[id]=0;for(let k=0;k<n;k++)after(k*.06,()=>{SFX.refund();flyCoin(px+rnd(-10,10),py,null,null,()=>{if(G.coins<purseCap())G.coins++;else dropCoin(P.x);},.5);});}}}
  for(let i=T.ground.length-1;i>=0;i--){const g=T.ground[i];g.t+=dt;if(g.y<0||g.vy<0){g.vy+=420*dt;g.y+=g.vy*dt;g.x+=g.vx*dt;g.spin+=dt*14;if(g.y>=0){g.y=0;if(g.vy>70){g.vy*=-.35;g.y=-.1;}else{g.vy=0;g.vx=0;}}}
    if(g.t>(g.own?1.1:.5)&&Math.abs(g.x-P.x)<26&&G.coins<purseCap()&&P.down<=0&&G.mode==='play'){T.ground.splice(i,1);G.coins++;SFX.coin();puff(g.x,-8,'spark',2);}
    else if(g.t>150)T.ground.splice(i,1);}
}
// ---------- people
let PID=1;
function addPerson(job,x){const sd=Math.random()*1000,p={id:PID++,job,x,z:rnd(-3,9),face:1,ph:rnd(6),tx:x,look:mkLook(sd,job==='drifter'?'drifter':'cit'),hp:2,cd:rnd(1),wait:rnd(2),side:0,pose:''};T.people.push(p);return p;}
function setJob(p,job){p.job=job;p.look.ragged=job==='drifter';p.badge=job==='deputy';p.tool=job==='deputy'?'rifle':null;p.hp=job==='deputy'?3:2;p.posse=false;p.side=0;if(job==='rancher')p.look.hat=0;}
function knock(p,from){ // a raider gets to a townsman: he drops what he carries and runs for the camps
  if(p.job==='drifter'||p.gone)return;puff(p.x,-20,'dust',5);SFX.hurt();
  if(T.b.church.lvl>0&&Math.random()<.3*T.b.church.lvl&&p.job!=='deputy'){p.stun=3;return;}
  if(p.job==='deputy')say('A deputy is down. His badge is lost','deputy');setJob(p,'drifter');p.flee=true;p.tx=p.x<0?CAMPW+rnd(-60,60):CAMPE+rnd(-60,60);p.posse=false;}
function walkTo(p,dt,speed){const d=p.tx-p.x;if(Math.abs(d)<3){p.moving=false;return true;}p.face=d>0?1:-1;p.x+=p.face*Math.min(Math.abs(d),speed*dt);p.ph+=dt*speed*.21;p.moving=true;return false;}
function deputyPost(p,i,list){const side=i%2?1:-1,wk=side<0?'wallW':'wallE',tk=side<0?'towerW':'towerE',rank=(i/2)|0,tw=T.b[tk];p.side=side;p.perch=0;
  if(tw.lvl>0&&!tw.build&&tw.dmg<=0&&rank<tw.lvl+1){p.perch=sprite(tk,tw.lvl).perch;return DEF[tk].x+(rank-.5*tw.lvl)*14;}
  const base=T.b[wk].lvl>0?DEF[wk].x-side*(60+rank*26):side*(520+rank*30);return base;}
function peopleTick(dt){
  const night=isNight(T.tod),deps=T.people.filter(p=>p.job==='deputy'),fires=BKEYS.filter(k=>T.b[k].fire>0),hurt=BKEYS.filter(k=>T.b[k].dmg>0&&T.b[k].lvl>0);
  // free tools go to the nearest free hands
  for(const k in T.tools){if(T.tools[k]>0){const rx=DEF[k].x+DEF[k].w/2+40;let claimed=T.people.filter(p=>p.claim===k).length;while(claimed<T.tools[k]){let best=null,bd=1e9;for(const p of T.people)if(p.job==='idle'&&!p.claim&&!p.stun){const d=Math.abs(p.x-rx);if(d<bd){bd=d;best=p;}}if(!best)break;best.claim=k;best.tx=rx+rnd(-8,8);claimed++;}}}
  let di=0,crew=0;const nBuild=jobCount('builder'),bw=T.queue[0],range=(TOWNS[T.i].land,300+T.b.sheriff.lvl*40)*(T.wx.dust>.4?.6:1);
  for(let i=T.people.length-1;i>=0;i--){const p=T.people[i];p.cd-=dt;p.pose='';p.run=false;
    if(p.stun>0){p.stun-=dt;p.pose='down';p.moving=false;continue;}
    if(p.tipCd>0)p.tipCd-=dt;if(p.tip>0){p.tip-=dt;if(p.job!=='drifter'&&!p.posse&&!(p.by<-3)){p.pose='tip';p.moving=false;p.face=P.x>p.x?1:-1;continue;}}
    else if(!(p.tipCd>0)&&p.job!=='drifter'&&p.job!=='deputy'&&!p.claim&&!T.raiders.length&&Math.abs(p.x-P.x)<44&&Math.abs(P.vx)>30&&Math.abs(P.vx)<200&&G.mode==='play'){p.tip=1;p.tipCd=rnd(14,26);}
    if(T.wx.twister&&Math.abs(T.wx.twister.x-p.x)<70&&!p.perch){p.stun=3;puff(p.x,-10,'dust',4);continue;}
    if(p.job==='drifter'){let best=null,bd=p.flee?0:340;for(const g of T.ground){const d=Math.abs(g.x-p.x);if(d<bd&&g.y>=-1){bd=d;best=g;}}
      if(best){p.tx=best.x;p.run=true;if(walkTo(p,dt,105)){const gi=T.ground.indexOf(best);if(gi>=0){T.ground.splice(gi,1);setJob(p,'idle');p.tx=rnd(-200,200);p.cheer=1.2;SFX.done();puff(p.x,-30,'spark',6);}}}
      else{if(walkTo(p,dt,p.flee?120:30)){p.flee=false;p.wait-=dt;p.pose='warm';const camp=p.x<0?CAMPW:CAMPE;p.face=camp>p.x?1:-1;if(p.wait<0){p.wait=rnd(4,10);p.tx=camp+rnd(-100,100);}}else p.run=p.flee;}}
    else if(p.job==='idle'){if(p.cheer>0){p.cheer-=dt;p.pose='cheer';p.moving=false;continue;}
      if(p.claim){if(!(T.tools[p.claim]>0)){p.claim=null;}else if(walkTo(p,dt,78)){T.tools[p.claim]--;setJob(p,DEF[p.claim].tool);p.claim=null;p.cheer=0;SFX.slot();puff(p.x,-30,'spark',5);}}
      else if(bw&&!nBuild&&T.queue[0]===bw&&T.b[bw].build){const d=DEF[bw],b=T.b[bw],S2=siteOf(bw);p.tx=d.x+S2.L+6+((p.id*37)%100/100)*(S2.R-S2.L-12);if(walkTo(p,dt,70)){p.face=p.id%2?1:-1;p.pose=p.id%3===0?'saw':'hammer';if(p.pose==='saw')p.tx=d.x+S2.saw-8;if(p.cd<0){p.cd=.42;SFX.hammer();puff(p.x+8,-22-rnd(20),'dust');}b.prog+=dt*.55/(6+d.cost[b.lvl]*.85);if(b.prog>=1)finishBuild(bw);}}
      else if(night&&T.raiders.length){p.tx=clamp(p.x,-160,160);p.run=true;walkTo(p,dt,90);}
      else if(walkTo(p,dt,30)){p.wait-=dt;const o=p.pal&&T.people.includes(p.pal)&&p.pal.job==='idle'&&!p.pal.moving&&Math.abs(p.pal.x-p.x)<26?p.pal:null;if(o){p.face=o.x>p.x?1:-1;if(Math.floor(G.t/2.4+p.id)%2===0)p.pose='talk';}
        if(p.wait<0){p.wait=rnd(3,8);const others=T.people.filter(q=>q!==p&&q.job==='idle');if(others.length&&Math.random()<.6){p.pal=pick(others);p.tx=clamp(p.pal.tx+(p.id%2?16:-16),-300,300);p.wait=rnd(5,10);}else{p.pal=null;p.tx=rnd(-260,260);}}}}
    else if(p.job==='builder'){let site=null,mode='';if(fires.length){site=fires[p.id%fires.length];mode='bucket';}else if(bw&&T.queue[0]===bw&&T.b[bw].build){site=bw;mode='hammer';}else if(hurt.length){site=hurt[0];mode='fix';}
      if(site&&mode==='hammer'){
        // a crew, not a row of hammers: one up on the top deck, one at the sawhorses, one carrying boards from the stack, the rest nailing
        const d=DEF[site],b=T.b[site],S2=siteOf(site),role=(crew++ +Math.floor(G.t/14))%5,span=S2.R-S2.L,slot=S2.L+6+((p.id*37)%100/100)*(span-12);let want=0,pose='hammer';
        if(role===1){p.tx=d.x+S2.saw-8;pose='saw';}
        else if(role===2){if(p.leg!=='site'&&p.leg!=='pile')p.leg='pile';p.tx=p.leg==='pile'?d.x+S2.pile+6:d.x+slot;pose='';}
        else{p.tx=d.x+slot;want=role===0?S2.deck:role===4?Math.min(0,S2.deck+24):0;}
        const here=walkTo(p,dt,82);if(role===2&&p.leg==='site'&&!here)p.pose='carry';
        if(here){if(role===2){p.leg=p.leg==='pile'?'site':'pile';p.pose=p.leg==='site'?'carry':'';if(p.leg==='pile')puff(p.x,-20,'dust');}
          else{p.face=role===1?1:(p.id%2?1:-1);p.pose=pose;if(p.cd<0){if(pose==='saw'){p.cd=.45;SFX.saw();puff(p.x+12,-12,'chip');}else{p.cd=rnd(.26,.4);SFX.hammer();puff(p.x+p.face*8,(p.by||0)-20-rnd(8),'dust');}}}}
        p.by=(p.by||0)+((here||role===2?want:0)-(p.by||0))*Math.min(1,dt*2.4);
        if(Math.abs(p.x-d.x)<span/2+90){b.prog+=dt/(6+d.cost[b.lvl]*.85);if(Math.random()<dt*3)puff(d.x+rnd(S2.L,S2.R),-S2.work,'dust');if(b.prog>=1){finishBuild(site);for(const q of T.people)q.by=0;}}}
      else if(site){p.by=0;const d=DEF[site],off=((p.id*37)%100/100-.5)*d.w*.8;p.tx=d.x+off;p.run=mode==='bucket';if(walkTo(p,dt,mode==='bucket'?120:82)){p.face=1;const b=T.b[site];
          if(mode==='bucket'){p.pose='bucket';b.fire-=dt*.16;if(Math.random()<dt*3)puff(p.x+6,-34,'steam');if(b.fire<=0){b.fire=0;}}
          else{p.pose='hammer';if(p.cd<0){p.cd=.31;SFX.hammer();puff(p.x+8,-22-rnd(20),'dust');}
            {b.dmg-=dt/9;if(b.dmg<=0){b.dmg=0;if(site.startsWith('wall'))b.hp=wallMax(site);SFX.done();}}}}}
      else{p.by=0;if(walkTo(p,dt,30)){p.wait-=dt;if(p.wait<0){p.wait=rnd(3,8);p.tx=DEF.store.x+rnd(-150,150);}}}}
    else if(p.job==='rancher'){if(walkTo(p,dt,34)){p.wait-=dt;if(T.cows.length&&p.wait<1)p.pose='lasso';if(p.wait<0){p.wait=rnd(3,8);p.tx=DEF.ranch.x+rnd(-230,170);}}}
    else if(p.job==='deputy'){const idx=di++;
      if(p.posse){p.tx=P.x-P.face*(46+idx*40);const d=p.tx-p.x,sp=Math.min(Math.abs(d)*2.4,290);if(Math.abs(d)>4){p.face=d>0?1:-1;p.x+=p.face*sp*dt;p.ph+=dt*(4+sp*.06);p.speed=sp/160;}else{p.speed=0;p.face=P.face;}p.perch=0;}
      else{p.speed=0;const hx=deputyPost(p,idx,deps);p.tx=hx;if(!walkTo(p,dt,88)){p.perch=0;}else p.face=p.side||1;}
      // shoot the nearest raider in reach; a tower sees farther
      let tg=null,bd=range+(p.perch?170:0)+(p.posse?40:0);for(const r of T.raiders){if(r.dead||r.hidden)continue;const d=Math.abs(r.x-p.x);if(d<bd){bd=d;tg=r;}}
      if(tg&&!p.moving||tg&&p.posse){p.face=tg.x>p.x?1:-1;p.pose='aim';const dy=(p.perch||0);p.aim=p.perch?Math.atan2(-p.perch-4,Math.abs(tg.x-p.x)):0;
        if(p.cd<0){p.cd=rnd(1.5,2.3)-T.b.sheriff.lvl*.12;shotFx(p.x+p.face*14,(p.perch||0)-26,tg.x,-24,false);if(Math.random()<.42+T.b.sheriff.lvl*.07+(SK.night>.5&&T.b.hall.lvl<2?-.1:0))hitRaider(tg,1);}}
      else if(p.posse&&T.hide.alive&&Math.abs(p.x-HIDEX)<420&&!T.hide.def.some(r=>!r.dead)){p.face=HIDEX+30>p.x?1:-1;p.pose='aim';p.aim=0;if(p.cd<0){p.cd=rnd(.9,1.5);shotFx(p.x+p.face*14,-56,HIDEX+rnd(-20,40),-rnd(10,40),false);hideHit(2.2);}}}
    p.x=clamp(p.x,-HALF-80,HALF+80);
  }
}
function finishBuild(k){const b=T.b[k],d=DEF[k];b.lvl++;b.build=false;b.prog=0;T.queue.shift();if(k.startsWith('wall'))b.hp=wallMax(k);SFX.done();puff(d.x,-40,'dust',16);G.cam.shake=Math.max(G.cam.shake,2);if(!k.startsWith('wall')&&!k.startsWith('tower')){give(1+b.lvl,d.x,-70);say('The town chips in '+(1+b.lvl)+' coins','coin');}
  for(const p of T.people)if(Math.abs(p.x-d.x)<260&&p.job!=='drifter'&&p.job!=='deputy'){p.cheer=1.6;if(p.job==='idle')continue;}
  T.fwCol=pick(['#ffd84a','#ff7a5a','#8ad8ff']);puff(d.x,-sprite(k,b.lvl).h-20,'fw',26);
  if(k==='hall')say(['','','New lots are open','More of the town is open','The town stands whole'][b.lvl],'build');
  if(k==='station'&&b.lvl===1){say('Rails are going down','rail');}
  if(k==='smith'){P.ammo=gunStat().cap;}T.fx.push({k:'ring',x:d.x,y:2,t:0,max:.9,w:d.w});save();}
const wallMax=k=>[0,45,100,175][T.b[k].lvl]||0;
const gunStat=()=>{const l=T?T.b.smith.lvl:0;return {cap:[6,6,8,10][l],reload:[2,1.5,1.25,1][l],dmg:[1,1.5,2,2.5][l],long:l>=2,rate:[.42,.36,.3,.24][l]};};
// ---------- gunfire
function shotFx(x,y,tx,ty,mine){T.fx.push({k:'tracer',x,y,tx,ty,t:0,max:.09});puff(x,y,'flash');puff(x,y,'gsmoke',2);if(ty>-60)puff(tx+rnd(-18,18),-1,'dust',2);T.muz={x,y,t:.07};if(Math.abs(x-P.x)<900)mine?SFX.shot(1):Math.abs(x-P.x)<400?SFX.shot(.45):SFX.far();}
function hitRaider(r,dmg){if(r.dead)return;r.hp-=dmg;r.hurt=.2;puff(r.x,-22,'chip',3);puff(r.x,-22,'dust',2);
  if(r.hp<=0){r.dead=true;r.deadT=0;if(r.mounted&&!r.boss){r.mounted=false;T.wild.push({x:r.x,dir:r.side||1,v:235,ph:r.ph,coat:r.coat,z:r.z,face:r.side||1});}
    if(r.guard&&isHide()&&!T.hide.def.some(q=>!q.dead)){G.slow=.3;after(.9,()=>{G.slow=1;});say('The yard is clear. Bring the shack down','raid');}T.fx.push({k:'hat',x:r.x,y:r.mounted?-70:-36,vx:rnd(-50,50),vy:-rnd(90,150),t:0,max:1.6,col:r.look.hatc,rot:rnd(6)});puff(r.x,-4,'dust',6);if(Math.random()<.4)T.ground.push({x:r.x,t:0,own:false,vx:rnd(-30,30),y:-20,vy:-90,spin:0});if(r.boss)bossDown();}}
function shoot(){
  const gs=gunStat();if(P.shootCd>0||P.reload>0||P.down>0)return;if(P.ammo<=0){P.reload=gs.reload;return;}P.shootCd=gs.rate;P.ammo--;
  let tg=null,bd=470;for(const r of T.raiders){if(r.dead||r.hidden)continue;const d=Math.abs(r.x-P.x);if(d<bd){bd=d;tg=r;}}
  const nearHide=T.hide.alive&&Math.abs(P.x-HIDEX-30)<460,dir=tg?(tg.x>P.x?1:-1):nearHide?(HIDEX+30>P.x?1:-1):P.face;P.aimDir=dir;P.aimT=.32;const mx=P.x+dir*16,my=-58;G.cam.shake=Math.max(G.cam.shake,1.6);
  if(tg){shotFx(mx,my,tg.x,-26,true);if(Math.random()<(tg.sniper?.42:.86-bd/2200))hitRaider(tg,gs.dmg);else if(tg.guard){puff(tg.x+rnd(-10,10),(tg.perch||0)-20,'chip',3);tone(rnd(1500,2400),.2,'sine',.04,.4);}}
  else if(nearHide){const hid=T.raiders.filter(r=>r.guard&&!r.dead&&r.hidden&&Math.abs(r.x-P.x)<470);if(hid.length&&Math.random()<.55){const r=pick(hid),cx=r.x+r.face*8;shotFx(mx,my,cx,-14-rnd(8),true);puff(cx,-18,'chip',5);puff(cx,-18,'spark',3);tone(rnd(1500,2400),.22,'sine',.05,.4);}else{shotFx(mx,my,HIDEX+rnd(10,90),-rnd(8,40),true);hideHit(3*gs.dmg);}}
  else shotFx(mx,my,P.x+dir*520,-58+rnd(-14,14),true);
  if(P.ammo<=0)P.reload=gs.reload;
}
// ---------- raiders
function addRaider(type,x,o={}){const mounted=type==='rider'||type==='boss',r=Object.assign({type,x,z:rnd(2,12),face:x<0?1:-1,ph:rnd(6),hp:{foot:2,rider:3.5,torch:2,dyn:2,boss:16}[type]*(1+RK()*.22),cd:rnd(1,2.2),look:mkLook(Math.random()*999,'raider'),mounted,coat:mounted?1+((Math.random()*2)|0)*4:0,speed:{foot:56,rider:118,torch:74,dyn:82,boss:92}[type],state:'in',side:x<0?-1:1},o);
  if(type==='boss'){r.boss=true;r.look.hatc='#16131a';r.look.shirt='#6a1e1a';r.look.pant='#1c1a20';r.look.mask=false;r.look.hat=0;r.look.beard=true;r.look.fem=false;r.look.duster='#16131a';r.look.hs=1.08;r.look.g=1.15;r.coat=1;}T.raiders.push(r);return r;}
function planRaid(){
  const tw=TOWNS[T.i];if(T.won||isHide()){T.raidLeft=[];return;}
  let n=Math.round((1.2+T.day*1.15)*tw.raid);if(T.day===1&&T.i===0)n=2;const both=T.day>=(T.i===0?4:2),list=[];
  for(let i=0;i<n;i++){const side=both&&i%3===2?-1:1,r=Math.random(),type=T.day>=5&&r<.14?'dyn':T.day>=3&&r<.3?'torch':T.day>=2&&r<.55+RK()*.08?'rider':'foot';list.push({t:4+i*rnd(2.2,4.2)+(i>n/2?8:0),type,side});}
  T.raidLeft=list.sort((a,b)=>a.t-b.t);T.raidT=0;T.raidWarned=false;
}
function raidTick(dt){
  if(isNight(T.tod)&&T.raidLeft.length){T.raidT+=dt;while(T.raidLeft.length&&T.raidLeft[0].t<=T.raidT){const s=T.raidLeft.shift(),x=s.side<0?(T.i===0?-HALF-44-rnd(12):-(HALF+70+rnd(60))):(eastOpen()?HALF+70+rnd(60):EASTX()-58-rnd(10));puff(x,-10,'dust',3);addRaider(s.type,x);
      if(!T.raidWarned){T.raidWarned=true;G.pip={x:s.side<0?-HALF+60:HALF-60,t:0,dur:5.2,side:s.side};say('Raiders on the '+(s.side<0?'west':'east')+' road','raid');if(T.b.church.lvl)SFX.bell();else SFX.neigh();}}}
  const dawn=!isNight(T.tod);
  for(let i=T.raiders.length-1;i>=0;i--){const r=T.raiders[i];if(r.hurt>0)r.hurt-=dt;
    if(r.dead){r.deadT+=dt;if(r.deadT>3.5)T.raiders.splice(i,1);continue;}
    if(r.guard){r.cd-=dt;r.moving=false;const d=Math.abs(P.x-r.x);let tg=null,bd=340;for(const p of T.people)if(p.job==='deputy'&&p.posse){const dd=Math.abs(p.x-r.x);if(dd<bd){bd=dd;tg=p;}}
      const alert=d<520||tg||T.hide.hp<T.hide.max;if(!alert){r.hidden=false;r.pose=r.sniper?'':'warm';r.face=r.sniper?-1:r.x<HIDEX+120?1:-1;continue;}
      if(r.sniper){ // the man on the lookout: he takes his time, you see the glint, and he seldom misses a rider standing still
        r.hidden=false;r.face=P.x>r.x?1:-1;r.pose='aim';r.aim=Math.atan2(-r.perch-30,Math.max(40,d));if(d<620){r.sn=(r.sn||0)+dt;if(r.sn>2.2){r.sn=-rnd(.6,1.4);shotFx(r.x+r.face*14,r.perch-26,P.x,-44,false);SFX.shot(.8);if(Math.random()<(Math.abs(P.vx)<110?.6:.14))hurtPlayer(3,r.x);else puff(P.x+rnd(-20,20),-2,'dust',4);}}else r.sn=0;continue;}
      r.covT=(r.covT||0)-dt;if(r.covT<=0){r.up=!r.up;r.covT=r.up?rnd(1.3,2.1):rnd(1.2,2.6);if(r.up)r.cd=rnd(.25,.6);}r.hidden=!r.up;r.face=(tg&&bd<d?tg.x:P.x)>r.x?1:-1;r.pose=r.up?(r.dyn?'torch':'aim'):'';r.aim=0;
      if(r.up&&r.cd<0&&r.dyn&&d<360){r.cd=rnd(3,4.4);const tx=clamp(P.x+P.vx*.9,r.x-340,r.x+340);T.fx.push({k:'stick',x:r.x+r.face*8,y:-34,tx,t:0,max:1.25});tone(900,.25,'sawtooth',.03,.5);after(1.25,()=>{boomFx(tx);if(Math.abs(P.x-tx)<50)hurtPlayer(3,tx);for(const p of T.people)if(p.posse&&Math.abs(p.x-tx)<44){p.hp-=2;if(p.hp<=0)knock(p);}});}
      else if(r.up&&r.cd<0&&!r.dyn&&(d<430||tg)){r.cd=rnd(.9,1.5);const atP=d<430&&(!tg||Math.random()<.45),t2=atP?P:tg;if(t2){shotFx(r.x+r.face*14,-26,t2.x,atP?-50:-40,false);if(Math.random()<.2+RK()*.03){if(atP)hurtPlayer(2,r.x);else{tg.hp--;if(tg.hp<=0)knock(tg);}}}}
      continue;}
    if(r.duel){r.moving=false;r.pose='';r.face=P.x>r.x?1:-1;continue;}
    if(dawn&&r.state!=='flee'&&!r.boss){r.state='flee';}
    r.cd-=dt;let dir=-r.side,blocked=false;r.pose=r.type==='torch'?'torch':'';
    if(r.state==='flee'){dir=r.side;r.x+=dir*r.speed*1.35*dt;r.face=dir;r.ph+=dt*(r.mounted?9:r.speed*.2);r.moving=true;if(Math.abs(r.x)>HALF+150)T.raiders.splice(i,1);continue;}
    // the gate on his side stops him while it stands
    const wk=r.side<0?'wallW':'wallE',wb=T.b[wk],wx=DEF[wk].x;
    if(wb.lvl>0&&wb.dmg<=0&&!wb.build&&(r.side<0?r.x<wx-30:r.x>wx+30)){const stop=wx+r.side*(46+(r.z%3)*9);if(r.side<0?r.x>=stop:r.x<=stop){blocked=true;
        if(r.type==='dyn'){boom(r.x,70);wb.hp-=70;r.dead=true;r.deadT=3;}else if(r.cd<0){r.cd=r.mounted?.8:1;wb.hp-=r.type==='boss'?9:r.mounted?4.5:3.2;wb.shake=.25;puff(wx+r.side*30,-rnd(10,40),'chip',3);SFX.hammer();}
        if(wb.hp<=0){wb.dmg=1;wb.hp=0;boomFx(wx);say((r.side<0?'West':'East')+' gate is down','raid');}}}
    // shots at whoever is close
    if(r.type!=='torch'&&r.type!=='dyn'){let tg=null,bd=250;for(const p of T.people)if(p.job==='deputy'){const d=Math.abs(p.x-r.x)+(p.perch?80:0);if(d<bd){bd=d;tg=p;}}const dp=Math.abs(P.x-r.x);
      if((tg||dp<250)&&r.shootCd===undefined)r.shootCd=rnd(1,2);if(r.shootCd!==undefined){r.shootCd-=dt;if(r.shootCd<0&&(tg||dp<250)){r.shootCd=rnd(2.2,3.4);const atP=dp<250&&(!tg||Math.random()<.4);r.pose='aim';r.aimT=.4;shotFx(r.x-r.side*14,r.mounted?-56:-26,atP?P.x:tg.x,atP?-50:(tg.perch||0)-24,false);
          if(Math.random()<(r.boss?.4:.2)){if(atP)hurtPlayer(r.boss?4:2,r.x);else{tg.hp--;tg.stun=.5;if(tg.hp<=0)knock(tg);}}}}}
    if(r.aimT>0){r.aimT-=dt;r.pose='aim';r.aim=0;}
    if(!blocked){
      if(r.loot){r.lootT-=dt;r.moving=false;if(r.lootT<=0){const b=T.b[r.loot];if(r.type==='torch'){b.fire=1;say(DEF[r.loot].name+' is on fire','fire');}else{b.dmg=1;if(r.loot==='hall'){const lost=Math.ceil(G.coins/2);G.coins-=lost;say('The hall is robbed. '+lost+' coins gone','raid');}else say(DEF[r.loot].name+' is wrecked','raid');}puff(DEF[r.loot].x,-30,'chip',12);r.state='flee';r.loot=null;}continue;}
      // a townsman in reach gets run down
      for(const p of T.people){if(p.job!=='drifter'&&p.job!=='deputy'&&!p.stun&&Math.abs(p.x-r.x)<16){knock(p);break;}if(p.job==='deputy'&&!p.perch&&Math.abs(p.x-r.x)<12&&r.cd<0){r.cd=1;p.hp--;if(p.hp<=0)knock(p);}}
      if(Math.abs(P.x-r.x)<20&&r.cd<0&&P.down<=0){r.cd=1.1;hurtPlayer(3,r.x);}
      for(let g=T.ground.length-1;g>=0;g--)if(Math.abs(T.ground[g].x-r.x)<12&&T.ground[g].y>=-1){T.ground.splice(g,1);r.got=(r.got||0)+1;}
      for(const k of BKEYS){const b=T.b[k],d=DEF[k];if(k.startsWith('wall')||k.startsWith('tower')||b.lvl===0||b.dmg>0||b.fire>0||(k==='hall'&&b.lvl===1))continue;if(Math.abs(d.x-r.x)<14&&!T.raiders.some(q=>q.loot===k)&&(r.type==='torch'||Math.random()<.5)){r.loot=k;r.lootT=r.type==='torch'?1.6:3.2;break;}}
      if(r.got>=3&&!r.boss){r.state='flee';}
      r.x+=dir*r.speed*dt;r.face=dir;r.ph+=dt*(r.mounted?8.5:r.speed*.2);r.moving=true;if(Math.abs(r.x)<30)r.boss?(r.side=-r.side,r.x+=dir*40):(r.state='flee');
    }else{r.moving=false;r.face=dir;if(r.type!=='torch')r.pose='aim',r.aim=.3;}
  }
  for(const k of ['wallW','wallE'])if(T.b[k].shake>0)T.b[k].shake-=dt;
}
function boomFx(x){SFX.boom();G.cam.shake=9;puff(x,-20,'chip',30);puff(x,-20,'spark',24);puff(x,-30,'smoke',12);T.fx.push({k:'boom',x,y:-20,t:0,max:.5});G.flash=Math.max(G.flash,.5);}
function boom(x,rad){boomFx(x);for(const r of T.raiders)if(!r.dead&&Math.abs(r.x-x)<rad&&!r.boss)hitRaider(r,3);if(Math.abs(P.x-x)<rad*.7)hurtPlayer(3,x);}
function hurtPlayer(n,fromX){if(P.hurt>0||P.down>0||G.mode!=='play')return;P.hurt=1.1;SFX.hurt();G.cam.shake=6;puff(P.x,-40,'dust',6);
  if(G.coins<=0){P.down=1;return;}const lost=Math.min(G.coins,n);G.coins-=lost;for(let i=0;i<lost;i++)T.ground.push({x:P.x,t:0,own:false,vx:(fromX<P.x?1:-1)*rnd(20,90)+rnd(-30,30),y:-50,vy:-rnd(60,160),spin:0});}
// ---------- the posse, the hideout, and the man who runs it
function startPosse(){P.posse=true;let n=0;for(const p of T.people)if(p.job==='deputy'){p.posse=true;p.coat=[0,2,3,4,5][n++%5];}SFX.neigh();SFX.done();say('Posse is up. Ride east, off the end of the road','posse');}
function endPosse(){if(!P.posse)return;P.posse=false;for(const p of T.people)p.posse=false;}
function hideHit(d){const h=T.hide;if(!h.alive)return;if(T.hide.def.some(r=>!r.dead))d*=.25;h.hp-=d;
  if(!h.blown&&h.hp<h.max*.5){h.blown=true;const kx=HIDEX+150;boomFx(kx);after(.25,()=>boomFx(kx+34));G.slow=.35;after(.8,()=>{G.slow=1;});say('The powder store went up. Riders coming from the east','fire');for(const r of T.raiders)if(r.guard&&!r.dead&&!r.sniper&&Math.abs(r.x-kx)<80)hitRaider(r,9);
    after(3.5,()=>{if(!h.alive)return;const n=2+RK();for(let q=0;q<n;q++){const r=addRaider('rider',HIDEX+820+q*90);r.side=1;}G.pip={x:HIDEX+700,t:0,dur:4.4,side:1};});}puff(HIDEX+rnd(-20,50),-rnd(10,40),'chip',2);
  if(h.hp<=0){h.alive=false;h.burn=40;boomFx(HIDEX+10);G.slow=.25;after(.9,()=>{G.slow=1;});for(const r of T.raiders)if(r.guard&&!r.dead){r.guard=false;r.state='flee';}
    after(2.6,()=>{if(G.mode==='play')startDuel();});}}
function startDuel(){const tw=TOWNS[T.i];endPosseKeep();G.mode='duel';G.duel={ph:'walk',t:0,m:0,dir:1,speed:.95+RK()*.28,zone:.15-RK()*.025,miss:0,res:null,bx:HIDEX-330};P.x=HIDEX-610;P.vx=0;P.face=1;G.cam.tz=1.55;G.pip=null;T.raiders=T.raiders.filter(r=>r.dead);
  G.duelBoss=addRaider('boss',G.duel.bx,{guard:false,mounted:false,face:1,state:'duel',duel:true});SFX.bell();}
const endPosseKeep=()=>{};
function duelTap(){const d=G.duel;if(!d||d.ph!=='draw')return;const off=Math.abs(d.m-.5);if(off<d.zone/2){d.ph='won';d.t=0;G.slow=.2;shotFx(P.x+16,-58,d.bx,-26,true);G.duelBoss.dead=true;G.duelBoss.deadT=-6;G.flash=.5;after(1.3,()=>{G.slow=1;});}
  else{d.miss++;d.ph='hit';d.t=0;shotFx(d.bx-14,-26,P.x,-50,false);SFX.hurt();G.cam.shake=8;const lost=Math.min(G.coins,4);G.coins-=lost;P.hurt=.8;d.speed*=1.12;}}
function duelTick(dt){const d=G.duel;d.t+=dt;P.vx=0;
  if(d.ph==='walk'){if(Math.floor(d.t/.8)!==Math.floor((d.t-dt)/.8))SFX.heart();if(d.t>3.4){d.ph='draw';d.t=0;d.m=0;}}
  else if(d.ph==='draw'){d.m+=d.dir*dt*d.speed;if(d.m>1){d.m=1;d.dir=-1;}if(d.m<0){d.m=0;d.dir=1;}if(Math.floor(d.t/.6)!==Math.floor((d.t-dt)/.6))SFX.heart();}
  else if(d.ph==='hit'){if(d.t>1.3){if(d.miss>=3){d.ph='lost';d.t=0;}else{d.ph='draw';d.t=0;}}}
  else if(d.ph==='lost'){if(d.t>.2&&!d.fled){d.fled=true;const b=G.duelBoss;b.duel=false;b.state='flee';b.boss=false;b.speed=190;b.side=1;SFX.lose();say(TOWNS[T.i].boss+' broke for the hills. Here he comes again, mounted','raid');T.hide.alive=false;after(5,()=>{if(!T.won){const nb=addRaider('boss',HIDEX+760);nb.side=1;G.pip={x:HIDEX+600,t:0,dur:4,side:1};}});}
    if(d.t>2.6){G.mode='play';G.duel=null;G.cam.tz=1;endPosse();}}
  else if(d.ph==='won'){if(d.t>2.4){G.duel=null;G.cam.tz=1;endPosse();townWon();}}
}
function bossDown(){if(G.mode==='play'&&!T.won){G.slow=.25;after(1.4,()=>{G.slow=1;townWon();});}}
function townWon(){if(T.won)return;T.won=true;G.pip=null;T.raidLeft=[];for(const r of T.raiders)if(!r.dead)r.state='flee';SFX.win();const tw=TOWNS[T.i],last=T.i===TOWNS.length-1;G.opened=Math.max(G.opened,Math.min(TOWNS.length,T.i+2));
  if(T.i>0)G.towns[T.i-1].won=true;for(const p of T.people)if(p.job!=='drifter')p.cheer=6;T.fwT=10;G.mode='play';
  // the bounty: the strongbox in the ruins bursts and the price on his head is yours to pick up
  const bx2=HIDEX-330;boomFx(HIDEX+60);for(let i=0;i<tw.bounty;i++)after(.4+i*.05,()=>T.ground.push({x:bx2+rnd(-150,150),t:0,own:true,vx:rnd(-40,40),y:-rnd(20,60),vy:-rnd(60,160),spin:0}));T.income={bounty:tw.bounty};save();
  G.cine={steps:[{d:1.4,x:P.x,z:1.25},{d:4.6,x:bx2,z:1.1,cap:tw.boss+' is finished.',big:1},{d:4.6,x:bx2,z:1,cap:'Bounty: '+tw.bounty+' coins. Pick it up, then ride on east to '+TOWNS[T.i+1].name+'.'}],i:0,t:0,done(){say(TOWNS[T.i-1].name+' is free. The road east is open','up');}};}
// ---------- the train
function trainCars(){const l=T.b.station.lvl,c=['loco','tender','pass','cattle'];if(l>=2)c.splice(2,0,'pass');if(l>=3&&T.trainNight)c.splice(2,0,'gat');c.push('caboose');return c;}
function callTrain(night){T.trainNight=night;const cars=trainCars();T.train={x:HALF+500,v:-330,cars,state:'in',t:0,cattle:0,stopX:DEF.station.x+DEF.station.w/2+34,night,gatCd:0,gatAim:Math.PI};
  if(Math.abs(P.x-DEF.station.x)<1700)SFX.whistle();T.train.wh=1.4;if(!T.trainSeen){T.trainSeen=true;G.cine={steps:[{d:1,x:P.x,z:1},{d:7.5,follow:'train',z:.86,cap:'The first train into '+TOWNS[T.i].name+'.'},{d:1.2,x:P.x,z:1}],i:0,t:0};}}
function trainTick(dt){
  const st=T.b.station;if(st.lvl>0&&T.rails<1){T.rails=Math.min(1,T.rails+dt/26);const hx=DEF.station.x+90+(HALF+300-DEF.station.x-90)*T.rails;if(Math.random()<dt*5){puff(hx,-6,'spark',2);if(Math.abs(hx-P.x)<700)SFX.hammer();}if(T.rails>=1){say('The line is open','rail');T.trainDue=.02;}}
  const tr=T.train;if(!tr){if(T.trainDue&&T.rails>=1){T.trainDue-=dt/DAYLEN;if(T.trainDue<=0){T.trainDue=0;callTrain(T.trainDueNight);}}return;}
  tr.t+=dt;const sp=Math.abs(tr.v);tr.stack=[tr.x+26,-116];tr.cyl=[tr.x+18,-32];{let off=0;tr.gat=null;for(const k of tr.cars){if(k==='gat')tr.gat=[tr.x+off+CARLEN.gat/2,-76];off+=CARLEN[k]+5;}}if(tr.stack&&sp>4){tr.chuffT=(tr.chuffT||0)-dt;if(tr.chuffT<=0){tr.chuffT=clamp(34/sp,.09,.6);puff(tr.stack[0],tr.stack[1],'loco',2);if(Math.abs(tr.x-P.x)<900)SFX.chuff(.16*clamp(1-Math.abs(tr.x-P.x)/900,0,1));}}
  if(tr.wh>0){tr.wh-=dt;if(Math.random()<dt*30)puff(tr.x+112,-86,'wsteam');}
  if(tr.state==='in'){const d=tr.x-tr.stopX;if(d<280&&d>6&&Math.random()<dt*26)puff(tr.x+[26,44,82,116][(Math.random()*4)|0]+rnd(-3,3),-11,'spark');tr.v=-clamp(d*.9+14,14,330);tr.x+=tr.v*dt;if(Math.abs(tr.x-P.x)<700&&sp>80)G.cam.shake=Math.max(G.cam.shake,1.5);if(tr.cyl&&d<300&&Math.random()<dt*14)puff(tr.cyl[0],tr.cyl[1],'steam');
    if(d<2){tr.state='stop';tr.v=0;tr.t=0;SFX.bell();for(let i=0;i<8;i++)puff(tr.cyl[0],tr.cyl[1],'steam');
      const pay=st.lvl*3,sold=T.cows.length,price=3+(T.b.ranch.lvl>=3?1:0);if(!tr.night){for(let i=0;i<pay;i++)dropCoin(DEF.station.x+rnd(-90,90));tr.cattle=sold;if(sold){for(const cw of T.cows)puff(cw.x,-14,'dust',3);T.cows=[];for(let i=0;i<sold*price;i++)dropCoin(DEF.station.x+rnd(-110,110));SFX.cow();}
        T.income.train=(T.income.train||0)+pay+sold*price;const n=Math.min(st.lvl,2);for(let i=0;i<n;i++){const p=addPerson('idle',DEF.station.x+60+i*24);p.tx=rnd(-200,200);}say('Train is in: payroll'+(sold?', '+sold+' head sold':'')+', '+n+' new hands','rail');}
      else say('The night train holds the east road','rail');}}
  else if(tr.state==='stop'){const leave=tr.night?(!isNight(T.tod)&&T.tod>.02&&T.tod<.5):tr.t>24;if(tr.cars.includes('gat')&&tr.gat){tr.gatCd-=dt;let tg=null,bd=760;for(const r of T.raiders){if(r.dead||r.guard)continue;const d=Math.abs(r.x-tr.gat[0]);if(d<bd){bd=d;tg=r;}}
        if(tg){const want=Math.atan2(-24-tr.gat[1]+10,tg.x-tr.gat[0]);tr.gatAim=want;if(tr.gatCd<=0){tr.gatCd=.085;const mx=tr.gat[0]+Math.cos(want)*34,my=tr.gat[1]+Math.sin(want)*34;T.fx.push({k:'tracer',x:mx,y:my,tx:tg.x+rnd(-14,14),ty:-rnd(4,40),t:0,max:.06,hot:1});puff(mx,my,'flash');T.muz={x:mx,y:my,t:.05};if(Math.abs(mx-P.x)<1000)SFX.gat();if(Math.random()<.3)hitRaider(tg,1);}}}
    if(leave){tr.state='out';tr.t=0;tr.wh=1.2;if(Math.abs(tr.x-P.x)<1500)SFX.whistle();}}
  else{tr.v=Math.min(300,tr.v+dt*46);tr.x+=tr.v*dt;if(tr.cyl&&tr.t<3&&Math.random()<dt*16)puff(tr.cyl[0],tr.cyl[1],'steam');if(tr.x>HALF+700){T.train=null;}}
}
// ---------- cattle, wild horses
function herdTick(dt){
  for(const cw of T.cows){if(cw.air)continue;cw.wait-=dt;if(Math.abs(cw.tx-cw.x)>3){cw.face=cw.tx>cw.x?1:-1;const sp=cw.scare>0?120:16;cw.x+=cw.face*sp*dt;cw.ph+=dt*(cw.scare>0?14:4);cw.moving=true;cw.graze=false;}else{cw.moving=false;cw.graze=cw.wait>2;if(cw.wait<0){cw.wait=rnd(4,12);cw.tx=DEF.ranch.x+rnd(-260,200);}}if(cw.scare>0)cw.scare-=dt;}
  for(let i=T.wild.length-1;i>=0;i--){const h=T.wild[i];
    if(h.roped){const d=(P.x-P.face*54)-h.x;h.face=Math.abs(d)>6?(d>0?1:-1):P.face;const sp=Math.min(Math.abs(d)*3,300);if(Math.abs(d)>6){h.x+=h.face*sp*dt;h.ph+=dt*(4+sp*.05);}h.speed=sp/160;
      if(Math.abs(P.x-(T.b.stable.lvl?DEF.stable.x:0))<110){T.wild.splice(i,1);const n=5+T.b.stable.lvl*2;give(n,h.x,-40);SFX.neigh();say('Mustang sold: '+n+' coins','horse');T.income.wild=(T.income.wild||0)+n;}continue;}
    h.x+=h.dir*h.v*dt;h.face=h.dir;h.ph+=dt*(4+h.v*.05);h.speed=h.v/160;const d=Math.abs(h.x-P.x);if(d<230&&h.v<215)h.v+=dt*120;
    if(d<46&&Math.abs(P.vx)>150&&!T.wild.some(w=>w.roped)){h.rope=(h.rope||0)+dt;P.roping=.2;if(h.rope>.9){h.roped=true;SFX.neigh();say('Roped. Lead it home','horse');}}else h.rope=Math.max(0,(h.rope||0)-dt);
    if(Math.abs(h.x)>HALF+300)T.wild.splice(i,1);}
}
// ---------- weather and the strange
function weatherTick(dt){
  const w=T.wx,tw=TOWNS[T.i];w.next-=dt;
  if(w.next<=0&&!w.ev&&G.mode==='play'){w.next=rnd(70,130);const r=Math.random(),night=isNight(T.tod);
    if(r<tw.twister*.5&&!night&&T.day>=2){w.ev='twister';w.evT=0;say('The sky is going green','twister');}
    else if(r<tw.twister*.5+tw.storm){w.ev='storm';w.evT=0;w.dur=rnd(34,52);}
    else if(r<tw.twister*.5+tw.storm+tw.dustwind&&!night){w.ev='dust';w.evT=0;say('Dust wall coming','dust');}
    else if(r<tw.twister*.5+tw.storm+tw.dustwind+tw.snow&&tw.snow>0){w.ev='snow';w.evT=0;w.dur=rnd(40,70);}
    else if(night&&T.cows.length&&Math.random()<.5&&!w.ufo){const cw=pick(T.cows);w.ufo={x:cw.x-900,y:-330,cow:cw,st:0,t:0,beam:0};SFX.ufo();}
    else if(!night&&T.wild.length===0&&T.tod>.08&&T.tod<.5){const dir=Math.random()<.5?1:-1;for(let i=0;i<3;i++)T.wild.push({x:-dir*(HALF+200+i*70),dir,v:150+i*8,ph:rnd(6),coat:[2,3,4,5,6,0][(Math.random()*6)|0],z:rnd(-2,10),face:dir});say('Mustangs on the run. Gallop alongside to rope one','horse');}}
  let stT=0,rainT=0,dustT=0,snowT=0;
  if(w.ev==='storm'){w.evT+=dt;const k=w.evT/w.dur;stT=k<.18?k/.18:k>.85?(1-k)/.15:1;rainT=clamp((k-.12)/.12,0,1)*(k>.88?(1-k)/.12:1);if(tw.land==='alpine'){snowT=rainT;rainT=0;}
    if(stT>.7){w.bolt-=dt;if(w.bolt<=0){w.bolt=rnd(2.2,7);lightning();}}if(k>=1)w.ev=null;}
  else if(w.ev==='dust'){w.evT+=dt;dustT=w.evT<6?w.evT/6:w.evT>26?Math.max(0,(32-w.evT)/6):1;if(w.evT>32)w.ev=null;}
  else if(w.ev==='snow'){w.evT+=dt;const k=w.evT/w.dur;snowT=k<.1?k/.1:k>.9?(1-k)/.1:1;stT=snowT*.4;if(k>=1)w.ev=null;}
  else if(w.ev==='twister'){w.evT+=dt;stT=clamp(w.evT/8,0,1);
    if(w.evT>8&&!w.twister&&!w.twDone){const dir=Math.random()<.5?1:-1;w.twister={x:-dir*(HALF+260),dir,a:0,debris:[],hit:{}};for(let i=0;i<26;i++)w.twister.debris.push({kind:pick(['plank','plank','weed','roof','plank']),h:rnd(10,300),a:rnd(TAU),w:rnd(3,6),spin:rnd(6),s:rnd(4,9),v:0});if(T.b.church.lvl)SFX.bell();say('Twister! Get clear of it','twister');G.cam.tz=.82;}
    const t=w.twister;if(t){t.x+=t.dir*(78+T.i*6)*dt;t.a=Math.min(1,t.a+dt*.4);const dP=Math.abs(t.x-P.x);G.cam.shake=Math.max(G.cam.shake,clamp(1-dP/700,0,1)*5);
      for(const d of t.debris){d.a+=d.w*dt;d.spin+=dt*5;d.h+=Math.sin(G.t+d.s)*12*dt;}
      if(Math.random()<dt*10)puff(t.x+rnd(-60,60),-4,'dust');
      for(const k of BKEYS){const b=T.b[k],d=DEF[k];if(!t.hit[k]&&Math.abs(d.x-t.x)<24){t.hit[k]=1;if(b.lvl>0&&k!=='hall'&&!k.startsWith('wall')&&Math.random()<.5){b.dmg=1;b.shake=1;puff(d.x,-50,'chip',26);SFX.boom();say(d.name+' is torn open','twister');for(let i=0;i<4;i++)t.debris.push({kind:i%2?'roof':'plank',h:rnd(40,200),a:rnd(TAU),w:rnd(3,6),spin:0,s:rnd(5,10),v:0});}}}
      for(let i=T.cows.length-1;i>=0;i--){const cw=T.cows[i];if(!cw.air&&Math.abs(cw.x-t.x)<50&&t.debris.filter(d=>d.kind==='cow').length<4){cw.air=true;SFX.cow();t.debris.push({kind:'cow',h:20,a:rnd(TAU),w:4,spin:0,s:0,v:cw.v,cow:cw,rise:1});}}
      for(const d of t.debris)if(d.rise&&d.h<220)d.h+=50*dt;
      if(dP<56&&P.down<=0&&P.hurt<=0){hurtPlayer(3,t.x);P.vx=(P.x>t.x?1:-1)*420;say('Thrown clear','twister');}
      if(Math.abs(t.x)>HALF+320){for(const d of t.debris)if(d.cow){d.cow.air=false;d.cow.x=clamp(t.x-t.dir*rnd(500,1400),-HALF+200,HALF-200);d.cow.tx=d.cow.x;d.cow.scare=0;}w.twister=null;w.twDone=true;G.cam.tz=1;}}
    if(w.twDone&&!w.twister){w.evT2=(w.evT2||0)+dt;stT=clamp(1-w.evT2/8,0,1);rainT=stT*.6;if(w.evT2>8){w.ev=null;w.twDone=false;w.evT2=0;}}}
  w.storm+=(stT-w.storm)*dt*.9;w.rain+=(rainT-w.rain)*dt*.8;w.dust+=(dustT-w.dust)*dt*.8;w.snow+=(snowT-w.snow)*dt*.6;
  if(w.rain>.2)w.wet=Math.min(1,w.wet+dt*.07);else w.wet=Math.max(0,w.wet-dt*.012);
  if(w.snow>.2)w.snowCover=Math.min(1,w.snowCover+dt*.035);else w.snowCover=Math.max(tw.land==='alpine'?.18:0,w.snowCover-dt*.004);
  if(G.flash>0)G.flash=Math.max(0,G.flash-dt*3.2);
  for(const k of BKEYS){const b=T.b[k];if(b.fire>0){b.fire+=dt*.02;if(w.rain>.4)b.fire-=dt*.08;if(b.fire>1.6){b.fire=0;b.dmg=1;say(DEF[k].name+' burned','fire');}if(b.fire<0)b.fire=0;}if(b.shake>0&&!k.startsWith('wall'))b.shake=Math.max(0,b.shake-dt);}
  if(T.hide.burn>0)T.hide.burn-=dt;
  // the visitor: comes for one cow, and only a cow
  const u=w.ufo;if(u){u.t+=dt;if(u.st===0){u.x+=(u.cow.x-u.x)*dt*1.4;u.y+=(-250-u.y)*dt;if(Math.abs(u.x-u.cow.x)<6){u.st=1;u.t=0;SFX.ufo();}}
    else if(u.st===1){u.beam=Math.min(1,u.t);if(u.t>1){u.cow.air=true;u.cow.lift=(u.cow.lift||0)+dt*60;u.cow.scale=clamp(1-u.cow.lift/260,.15,1);if(u.cow.lift>230){const i=T.cows.indexOf(u.cow);if(i>=0)T.cows.splice(i,1);u.st=2;u.t=0;SFX.ufo();say('Something took a cow','ufo');}}}
    else{u.beam=Math.max(0,1-u.t*2);u.x+=dt*(200+u.t*900);u.y-=dt*(40+u.t*300);if(u.t>2.4)w.ufo=null;}}
}
function lightning(){const w=T.wx,near=Math.random()<.5,x=near?P.x+rnd(-700,700):P.x+rnd(-1600,1600);G.flash=1;w.boltX=x;w.boltT=.22;w.boltSeed=Math.random()*100;SFX.thunder(near?.12:.5+Math.random());if(near)G.cam.shake=Math.max(G.cam.shake,4);
  if(Math.random()<.16){let k=null,bd=260;for(const q of BKEYS){const b=T.b[q];if(b.lvl>0&&b.fire<=0&&b.dmg<=0&&q!=='hall'&&!q.startsWith('wall')&&Math.abs(DEF[q].x-x)<bd){bd=Math.abs(DEF[q].x-x);k=q;}}if(k){w.boltX=DEF[k].x;T.b[k].fire=.6;say('Lightning hit the '+DEF[k].name.toLowerCase(),'fire');puff(DEF[k].x,-60,'spark',20);}}
  for(const cw of T.cows)if(Math.abs(cw.x-x)<500){cw.scare=2.5;cw.tx=cw.x+(cw.x>x?1:-1)*rnd(80,200);}}
// ---------- dawn and dusk
function dawn(){
  if(isHide()){T.day++;save();return;}
  T.day++;const inc={};let total=0;
  for(const k of BKEYS){const b=T.b[k],d=DEF[k];if(b.lvl>0&&b.dmg<=0&&d.pay){const n=d.pay*b.lvl+1;inc[k]=n;total+=n;give(n,d.x,-60);}}
  if(T.b.bank.lvl>0&&T.b.bank.dmg<=0){const n=Math.min(2+T.b.bank.lvl*2,Math.floor(G.coins/8)*T.b.bank.lvl);if(n>0){inc.interest=n;total+=n;give(n,DEF.bank.x);}}
  const odd=Math.min(6,jobCount('idle'));if(odd){inc.hands=odd;total+=odd;give(odd,DEF.hall.x+60);}
  const rn=jobCount('rancher'),cap=Math.min(14,rn*2*Math.max(1,T.b.ranch.lvl));if(T.cows.length){const n=Math.ceil(T.cows.length*.5);inc.cattle=n;total+=n;give(n,DEF.ranch.x);}
  for(let i=0;i<rn&&T.cows.length<cap;i++)T.cows.push({x:DEF.ranch.x+rnd(-240,180),tx:DEF.ranch.x+rnd(-240,180),z:rnd(-4,6),face:1,ph:rnd(6),v:(Math.random()*4)|0,wait:rnd(5)});
  // new drifters find the camps; a lively saloon draws more
  for(const cx of [CAMPW,CAMPE]){const have=T.people.filter(p=>p.job==='drifter'&&Math.abs(p.x-cx)<400).length,want=2+(T.b.saloon.lvl>0?1:0)+(T.day>4?1:0);for(let i=have;i<Math.min(want,have+2);i++)addPerson('drifter',cx+rnd(-90,90));}
  if(T.b.station.lvl>0&&T.rails>=1){T.trainDue=.03;T.trainDueNight=false;}
  tone(620,.1,'sawtooth',.028,1.25,0);tone(780,.1,'sawtooth',.028,1.1,.14);tone(780,.1,'sawtooth',.028,1.1,.28);tone(930,.5,'sawtooth',.03,.72,.42);
  if(T.day%5===0){give(5,DEF.hall.x,-80);for(const p of T.people)p.cheer=2.2;after(9,()=>say('Founders Day: the town gives you 5 coins','coin'));}
  else if(T.i===0&&T.day===2)after(9,()=>say('Hold the coin button by a building to build it up','up'));
  else if(T.i===0&&T.day===3)after(9,()=>say('Toss a coin to a drifter to give the town a new hand','idle'));
  else if(T.i===0&&T.day===4)after(9,()=>say('Build the Town Hall all the way up to open the road east','build'));
  if(total>0){tone(880,.12,'triangle',.11,0,.25);tone(1175,.12,'triangle',.11,0,.36);tone(1568,.22,'triangle',.11,0,.47);}
  endPosse();T.income=inc;G.summary={t:0,inc,total,day:T.day};T.wx.twDone=false;save();
}
function dusk(){if(isHide())return;planRaid();if(T.raidLeft.length){say('Night is coming','moon');}if(T.b.station.lvl>=3&&T.rails>=1&&!T.train&&T.raidLeft.length){T.trainDue=.012;T.trainDueNight=true;}endPosse();}
// ---------- the rider
function playerTick(dt,ax){
  P.tossCd-=dt;P.shootCd-=dt;if(P.armT>0)P.armT-=dt*3.2;if(P.aimT>0)P.aimT-=dt;if(P.hurt>0)P.hurt-=dt;if(P.roping>0)P.roping-=dt;
  if(P.reload>0){P.reload-=dt;if(P.reload<=0){P.ammo=gunStat().cap;SFX.slot();}}
  if(P.down>0){P.down+=dt;P.vx*=.9;if(P.down>3.2&&isHide()){P.down=0;P.x=-950;P.vx=0;G.fade=1;T.hide.hp=Math.min(T.hide.max,T.hide.hp+T.hide.max*.25);say('You came to back down the trail','church');return;}
    if(P.down>3.2){P.down=0;P.x=0;P.vx=0;G.fade=1;T.tod=.9995;T.raidLeft=[];T.raiders=T.raiders.filter(r=>r.guard||r.boss);const ks=BKEYS.filter(k=>T.b[k].lvl>0&&T.b[k].dmg<=0&&k!=='hall'&&!k.startsWith('wall'));if(ks.length)T.b[pick(ks)].dmg=1;say('Shot down. They carried you to the hall','church');}return;}
  const st=T.b.stable.lvl,trot=150*(1+st*.07),gal=255*(1+st*.09),want=ax!==0;
  if(want){P.face=ax;P.ride+=dt;}else P.ride=0;
  const galloping=want&&P.ride>.75&&P.wind>.02&&!P.winded;if(galloping){P.wind-=dt/(9+st*4);if(P.wind<=0){P.winded=true;SFX.neigh();}}else{P.wind=Math.min(1,P.wind+dt/(want?14:5));if(P.wind>.4)P.winded=false;}
  const top=galloping?gal:trot,tv=ax*top*(T.wx.snowCover>.5?.92:1);P.vx+=(tv-P.vx)*Math.min(1,dt*(want?(Math.sign(tv)!==Math.sign(P.vx)&&Math.abs(P.vx)>20?7:3.2):6.5));
  P.x=clamp(P.x+P.vx*dt,-HALF-40,HALF+40);const sp=Math.abs(P.vx);P.ph+=dt*(3.6+sp*.047);
  if(sp>30){P.hoofT=(P.hoofT||0)-dt;if(P.hoofT<=0){P.hoofT=sp>190?.115:.2;SFX.hoof(.05+sp/3200);if(Math.random()<.7)puff(P.x-P.face*14,-2,'dust');if(sp>190){puff(P.x-P.face*22,-3,'dust',2);if(Math.random()<.5)puff(P.x-P.face*18,-2,'chip');}}}
  // the dog keeps to your heel, sits when you stop, and tells you about raiders
  const dg=T.dog||(T.dog={x:P.x-60,z:17,ph:0,face:1,sit:0,bark:0,sp:0}),want2=P.x-P.face*36,dd=want2-dg.x;if(Math.abs(dd)>9){const v=Math.min(Math.abs(dd)*3.4,300);dg.face=dd>0?1:-1;dg.x+=dg.face*v*dt;dg.ph+=dt*(6+v*.09);dg.sp=v/160;dg.sit=0;}else{dg.sp=0;dg.sit+=dt;dg.face=P.face;}
  if(dg.bark>0)dg.bark-=dt;else if(T.raiders.some(r=>!r.dead&&!r.guard&&Math.abs(r.x-dg.x)<380)&&Math.random()<dt*1.4){dg.bark=.22;dg.face=T.raiders.find(r=>!r.dead&&!r.guard).x>dg.x?1:-1;tone(520,.07,'square',.05,.7);tone(430,.08,'square',.04,.7,.09);}
}
// ---------- one step of the town
function townTick(dt){
  const t0=T.tod;if(!(isFinal()&&!T.won))T.tod+=dt/DAYLEN;if(T.tod>=1){T.tod-=1;dawn();}if(t0<.6&&T.tod>=.6)dusk();
  POSTS=posts();NEAR=null;let bd=150;for(const p of POSTS){const d=Math.abs(p.x-P.x);if(d<bd){bd=d;NEAR=p;}}
  coinsTick(dt);peopleTick(dt);raidTick(dt);trainTick(dt);herdTick(dt);weatherTick(dt);partsTick(dt);
  for(let i=T.fx.length-1;i>=0;i--){T.fx[i].t+=dt;if(T.fx[i].t>=T.fx[i].max)T.fx.splice(i,1);}if(T.muz){T.muz.t-=dt;if(T.muz.t<=0)T.muz=null;}
  if(T.wx.boltT>0)T.wx.boltT-=dt;
  if(T.fwT>0){T.fwT-=dt;if(Math.random()<dt*2.2){T.fwCol=pick(['#ffd84a','#ff6a5a','#7ad8ff','#b08aff','#8aff9a']);puff(P.x+rnd(-420,420),-rnd(170,300),'fw',34);if(Math.random()<.6)burst(.25,900,'bandpass',.2,1,rnd(.1));}}
  if(P.posse&&isNight(T.tod)&&!isHide())endPosse();
  // the road runs on east: past a built town to the gang's hideout, past a cleared hideout to the next small town. West leads back
  if(G.mode==='play'&&T!==TITLE_T&&!G.cine&&!G.leaving){const E=EASTX(),Wx=WESTX();
    if(eastOpen()){if(!T.eastSaid){T.eastSaid=true;G.opened=Math.max(G.opened,T.i+2);if(!isHide())say('The road east is open. Something is out there','up');}if(P.x>E+24){G.leaving=true;travel(T.i+1,'west');}}
    else if(!isFinal()&&P.x>E-112){P.x=E-112;P.vx=Math.min(0,P.vx);if(!(T.eastCd>0)){T.eastCd=6;say(T.i===TOWNS.length-1?'End of the line':isHide()?'Finish it here first':'Road closed. Raise the town hall all the way to open it','build');}}
    if(T.i>0&&P.x<Wx-24){G.leaving=true;travel(T.i-1,'east');}else if(T.i===0&&P.x<-HALF-30){P.x=-HALF-30;P.vx=Math.max(0,P.vx);}
    if(T.eastCd>0)T.eastCd-=dt;}
}
