// ---------- sound: everything is made here, nothing is loaded
const A={ac:null,master:null,beds:{},noise:null,nextNote:0,step:0,drumT:0};
function audioStart(){
  if(A.ac){if(A.ac.state==='suspended')A.ac.resume();return;}
  try{const AC=window.AudioContext||window.webkitAudioContext;if(!AC)return;A.ac=new AC();}catch(e){return;}
  const ac=A.ac;A.master=ac.createGain();A.master.gain.value=G.mute?0:.8;
  const comp=ac.createDynamicsCompressor();A.master.connect(comp);comp.connect(ac.destination);
  const n=ac.createBuffer(1,ac.sampleRate*2,ac.sampleRate),d=n.getChannelData(0);let b=0;
  for(let i=0;i<d.length;i++){const w=Math.random()*2-1;b=(b+.02*w)/1.02;d[i]=w*.5+b*3;}A.noise=n;
  const bed=(name,type,f,q)=>{const s=ac.createBufferSource();s.buffer=n;s.loop=true;const fl=ac.createBiquadFilter();fl.type=type;fl.frequency.value=f;fl.Q.value=q;const g=ac.createGain();g.gain.value=0;s.connect(fl);fl.connect(g);g.connect(A.master);s.start();A.beds[name]={g,fl};};
  bed('wind','bandpass',420,.6);bed('rain','highpass',2400,.3);bed('fire','bandpass',900,.8);bed('roar','lowpass',160,.9);bed('train','lowpass',240,.7);bed('crick','bandpass',4300,14);
}
const bedSet=(name,v,f)=>{const b=A.beds[name];if(!b)return;b.g.gain.setTargetAtTime(v,A.ac.currentTime,.25);if(f)b.fl.frequency.setTargetAtTime(f,A.ac.currentTime,.3);};
function tone(f,dur,type='sine',vol=.2,slide=0,delay=0){
  if(!A.ac)return;const ac=A.ac,t=ac.currentTime+delay,o=ac.createOscillator(),g=ac.createGain();o.type=type;o.frequency.setValueAtTime(f,t);
  if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(20,f*slide),t+dur);
  g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(vol,t+.008);g.gain.exponentialRampToValueAtTime(.0008,t+dur);
  o.connect(g);g.connect(A.master);o.start(t);o.stop(t+dur+.05);}
function burst(dur,f,type='lowpass',vol=.4,q=1,delay=0,slide=1){
  if(!A.ac)return;const ac=A.ac,t=ac.currentTime+delay,s=ac.createBufferSource();s.buffer=A.noise;s.playbackRate.value=.6+Math.random()*.8;
  const fl=ac.createBiquadFilter();fl.type=type;fl.frequency.setValueAtTime(f,t);if(slide!==1)fl.frequency.exponentialRampToValueAtTime(Math.max(30,f*slide),t+dur);fl.Q.value=q;
  const g=ac.createGain();g.gain.setValueAtTime(vol,t);g.gain.exponentialRampToValueAtTime(.0008,t+dur);
  s.connect(fl);fl.connect(g);g.connect(A.master);s.start(t,Math.random());s.stop(t+dur+.05);}
// a plucked string: a short burst through a tight filter, with a tone under it
function pluck(f,vol=.12,delay=0,dur=1.4){tone(f,dur,'triangle',vol,0,delay);tone(f*2.005,dur*.5,'sine',vol*.35,0,delay);burst(.03,f*3,'bandpass',vol*.7,3,delay);}
const SFX={
  coin(){tone(1900+rnd(300),.12,'square',.05);tone(2850+rnd(300),.2,'sine',.07,0,.03);},
  slot(){tone(1320,.09,'sine',.08);tone(1980,.16,'sine',.06,0,.05);},
  refund(){tone(1500,.1,'sine',.05,.7);},
  shot(v=1){burst(.22,1800,'lowpass',.5*v,.7,0,.2);burst(.5,300,'lowpass',.35*v,1,0,.4);tone(140,.12,'square',.12*v,.4);},
  far(){burst(.3,700,'lowpass',.14,.7,0,.3);},
  hoof(v=.1){burst(.05,rnd(260,420),'bandpass',v,2);},
  saw(){burst(.16,1500,'bandpass',.06,2.5);burst(.14,1100,'bandpass',.05,2.5,.2);},
  hammer(){burst(.04,2400,'bandpass',.12,5);tone(rnd(520,640),.06,'square',.03);},
  done(){[392,494,587,784].forEach((f,i)=>pluck(f,.13,i*.11));},
  hurt(){burst(.18,500,'lowpass',.35);tone(180,.2,'sawtooth',.12,.5);},
  boom(){burst(1.4,400,'lowpass',.9,.6,0,.12);tone(60,.9,'sine',.5,.5);},
  thunder(d=0){burst(2.6,260,'lowpass',.85,.4,d,.25);burst(.25,3000,'highpass',.25,.5,d);tone(48,1.8,'sine',.35,.7,d);},
  whistle(){[466,554,698].forEach(f=>{tone(f,1.5,'sawtooth',.045,.98);tone(f*1.01,1.5,'square',.02,.98);});burst(1.5,1800,'bandpass',.07,2);},
  chuff(v=.2){burst(.16,600,'bandpass',v,.8,0,.5);},
  bell(){tone(660,1.8,'sine',.16);tone(1320,1.2,'sine',.07);tone(1985,.7,'sine',.04);},
  ui(){tone(700,.06,'square',.04);},
  gat(){burst(.06,1500,'lowpass',.3,.8);tone(110,.05,'square',.08);},
  cow(){tone(150,.7,'sawtooth',.06,.8);tone(226,.6,'sine',.04,.85);},
  neigh(){tone(900,.5,'sawtooth',.05,.45);tone(1150,.35,'triangle',.04,.5,.05);},
  ufo(){tone(320,1.6,'sine',.07,1.9);tone(326,1.6,'sine',.07,1.85);},
  heart(){tone(58,.16,'sine',.5);tone(52,.2,'sine',.4,0,.2);},
  win(){[523,659,784,1047,784,1047,1319].forEach((f,i)=>pluck(f,.14,i*.14,1.8));},
  lose(){[330,294,247,196].forEach((f,i)=>pluck(f,.13,i*.25,2));},
  whoosh(){burst(.7,500,'bandpass',.25,.7,0,3);}
};
// music: a slow guitar over the day, a low pulse when the raid is on, a piano by the saloon after dark
const SCALES=[[146.8,174.6,196,220,261.6,293.7,349.2,392],[130.8,155.6,174.6,196,233.1,261.6,311.1,349.2],[164.8,185,220,246.9,277.2,329.6,370,440]];
function musicTick(dt){
  if(!A.ac||G.mode==='title'&&G.t<1)return;A.nextNote-=dt;
  const raid=T&&T.raiders.length>0&&G.mode==='play',n=T?nightAmt(T.tod):0,sc=SCALES[G.town%3];
  if(raid){A.drumT-=dt;if(A.drumT<=0){A.drumT=.42;const s=A.step++%8;tone(s%4===0?62:s%2?90:74,.22,'sine',s%4===0?.4:.16,.6);if(s%4===2)burst(.08,2000,'highpass',.06);if(s===7)pluck(sc[0]/2,.1);}return;}
  if(A.nextNote>0)return;
  const nearSaloon=T&&T.b.saloon.lvl>0&&n>.6&&Math.abs(P.x-DEF.saloon.x)<420;
  if(nearSaloon){const s=A.step++%16,pat=[0,4,2,4,1,4,2,5,0,4,2,4,3,5,4,2],f=sc[pat[s]]*2;tone(f,.22,'square',.03);tone(f*2,.2,'triangle',.035);if(s%2===0)tone(sc[[0,0,3,3,4,4,0,0][(s/2)|0]]/1,.3,'triangle',.05);A.nextNote=.17;return;}
  const s=A.step++,mel=[0,2,4,7,5,4,2,4,0,3,5,7,6,4,2,0],i=mel[s%16];
  if(hash(s*3.1+G.town)>.22)pluck(sc[i]*(n>.5?.5:1),n>.5?.07:.09,0,2.2);
  if(s%4===0)pluck(sc[[0,3,4,0][(s/4|0)%4]]/2,.08,0,2.6);
  A.nextNote=n>.5?.95:.52+(s%8===7?.5:0);
}
function bedsTick(){
  if(!A.ac||!T)return;const w=T.wx,n=nightAmt(T.tod),tw=w.twister?clamp(1-Math.abs(w.twister.x-P.x)/1400,0,1):0;
  bedSet('wind',.04+w.storm*.16+w.dust*.2+w.snow*.1+tw*.2,380+w.storm*300+tw*500);bedSet('rain',w.rain*.22);
  let fire=0;for(const k of BKEYS)if(T.b[k].fire>0)fire=Math.max(fire,clamp(1-Math.abs(DEF[k].x-P.x)/700,0,1));if(T.hide.burn>0)fire=Math.max(fire,clamp(1-Math.abs(HIDEX-P.x)/700,0,1));
  bedSet('fire',fire*.3);bedSet('roar',tw*.9,120+tw*80);
  const tr=T.train;bedSet('train',tr&&Math.abs(tr.v)>5?clamp(1-Math.abs(tr.x-P.x)/1500,0,1)*.6:0);
  bedSet('crick',n>.7&&!w.rain&&!w.snow&&G.mode!=='title'?.012*(1+.6*Math.sin(G.t*9)):0);
  A.master.gain.setTargetAtTime(G.mute||document.hidden?0:.8,A.ac.currentTime,.1);
}
