'use strict';
// ---------- small tools
const TAU=Math.PI*2,clamp=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,t)=>a+(b-a)*t,sm=t=>{t=clamp(t,0,1);return t*t*(3-2*t);};
const hash=n=>{const s=Math.sin(n*127.1+311.7)*43758.5453;return s-Math.floor(s);};
const rnd=(a=1,b)=>b===undefined?Math.random()*a:a+Math.random()*(b-a),pick=a=>a[(Math.random()*a.length)|0];
const hex=c=>[parseInt(c.slice(1,3),16),parseInt(c.slice(3,5),16),parseInt(c.slice(5,7),16)];
const mixc=(a,b,t)=>{const A=hex(a),B=hex(b);return 'rgb('+((A[0]+(B[0]-A[0])*t)|0)+','+((A[1]+(B[1]-A[1])*t)|0)+','+((A[2]+(B[2]-A[2])*t)|0)+')';};
const mixh=(a,b,t)=>{const A=hex(a),B=hex(b);return '#'+[0,1,2].map(i=>('0'+Math.round(A[i]+(B[i]-A[i])*t).toString(16)).slice(-2)).join('');};
const shade=(c,k)=>k<0?mixh(c,'#000000',-k):mixh(c,'#ffffff',k);
const rgba=(c,a)=>{const A=hex(c);return 'rgba('+A[0]+','+A[1]+','+A[2]+','+a+')';};
const mkc=(w,h)=>{const c=document.createElement('canvas');c.width=Math.max(1,w|0);c.height=Math.max(1,h|0);return c;};

// ---------- the three towns: land, sky, weather, and the gang that holds each one
const TOWNS=[
 {name:'REDEMPTION',sub:'Red mesa country',land:'mesa',dirt:'#b9825a',dirt2:'#8f5c3c',far:'#b0573c',mid:'#9a4a30',near:'#7d4a2e',sky:{d0:'#3d8fd8',d1:'#cfe6f2'},
  storm:.22,twister:.0,snow:0,dustwind:.25,boss:'Dutch Varga',gang:'the Varga boys',raid:1,need:4,hide:90,plant:'saguaro'},
 {name:'COPPERHEAD',sub:'Twister alley',land:'plains',dirt:'#a8875a',dirt2:'#7c6240',far:'#6f7c5a',mid:'#7f8a4e',near:'#6a7240',sky:{d0:'#4c86c4',d1:'#d9e2d0'},
  storm:.4,twister:.55,snow:0,dustwind:.1,boss:'The Widow Kane',gang:'the Kane riders',raid:1.35,need:6,hide:140,plant:'grass'},
 {name:'WHITEWATER',sub:'High timber, first snow',land:'alpine',dirt:'#9a8f86',dirt2:'#6f6660',far:'#7d8aa6',mid:'#55708a',near:'#3f5648',sky:{d0:'#3a78c0',d1:'#dfeaf4'},
  storm:.2,twister:0,snow:.6,dustwind:0,boss:'Colonel Ash',gang:"Ash's company",raid:1.75,need:8,hide:200,plant:'pine'}];

// the line: a town to build, the gang's hideout beyond it, a small town, and then the town the last of them hold
{const [t0,t1,t2]=TOWNS;Object.assign(t0,{kind:'town',boss:'Dutch Varga',hallMax:4,skip:[]});
 const h0=Object.assign({},t0,{name:"VARGA'S ROOST",kind:'hideout',sub:'Hideout of '+t0.gang,bounty:25,guards:4,hide:90,skip:[],hallMax:0});
 Object.assign(t1,{kind:'town',boss:'Colonel Ash',gang:"Ash's company",hallMax:3,skip:['bank','church','mansion'],sub:'A small town. '+t1.sub});
 const fin=Object.assign({},t2,{name:'WHITEWATER',kind:'final',sub:'The last stand',boss:'Colonel Ash',gang:"Ash's company",skip:[],hallMax:0});
 TOWNS.length=0;TOWNS.push(t0,h0,t1,fin);}
const RK=()=>T?Math.floor(T.i/2):0,isHide=()=>!!T&&TOWNS[T.i].kind!=='town',isFinal=()=>!!T&&TOWNS[T.i].kind==='final';
// ---------- buildings: where each stands, what each level costs, and what it is for
// x is the middle of the lot. tier is the town hall level that opens the lot.
const DEF={
 hall:   {name:'TOWN HALL',x:0,w:190,cost:[0,10,20,32],tier:0,pay:2,tip:'Opens new lots',wall:'#d9c9a3',trim:'#7a5a3a',roof:'#6b3a2a'},
 store:  {name:'STORE',x:-300,w:150,cost:[5,10,18],tier:1,pay:2,tip:'Hammers make builders',tool:'builder',toolCost:2,wall:'#7f9a86',trim:'#eadfbe',roof:'#a6453a'},
 sheriff:{name:'SHERIFF',x:290,w:140,cost:[6,12,20],tier:1,pay:0,tip:'Badges make deputies',tool:'deputy',toolCost:3,wall:'#63809e',trim:'#eadfbe',roof:'#33455c'},
 wallW:  {name:'WEST GATE',x:-1500,w:90,cost:[3,8,14],tier:1,pay:0,tip:'Holds the west road',wall:'#8a6a48'},
 wallE:  {name:'EAST GATE',x:1680,w:90,cost:[3,8,14],tier:1,pay:0,tip:'Holds the east road',wall:'#8a6a48'},
 saloon: {name:'SALOON',x:-540,w:190,cost:[8,14,22,34],tier:2,pay:3,tip:'Pays well every morning',wall:'#b06d3c',trim:'#5f361d',roof:'#5f361d'},
 ranch:  {name:'RANCH',x:-1000,w:200,cost:[8,14,20],tier:2,pay:0,tip:'Lassos make ranchers. Cattle sell',tool:'rancher',toolCost:3,wall:'#9c4636',trim:'#eadfbe',roof:'#4a2c24'},
 smith:  {name:'GUNSMITH',x:520,w:130,cost:[8,14,22],tier:2,pay:1,tip:'A better gun for you',wall:'#6a6258',trim:'#d0b070',roof:'#3a3430'},
 towerW: {name:'WATCHTOWER',x:-1340,w:70,cost:[6,12],tier:2,pay:0,tip:'Deputies shoot farther',wall:'#8a6a48'},
 towerE: {name:'WATCHTOWER',x:1520,w:70,cost:[6,12],tier:2,pay:0,tip:'Deputies shoot farther',wall:'#8a6a48'},
 stable: {name:'STABLE',x:760,w:170,cost:[8,16],tier:2,pay:0,tip:'A faster horse, more wind',wall:'#a65a34',trim:'#eadfbe',roof:'#54301e'},
 bank:   {name:'BANK',x:-770,w:150,cost:[12,20,30],tier:3,pay:2,tip:'Carry more. Earns interest',wall:'#c9c2b4',trim:'#4a4a52',roof:'#3c3c46'},
 church: {name:'CHURCH',x:-1215,w:130,cost:[10,18],tier:3,pay:0,tip:'The bell warns. The hurt mend',wall:'#efe8d8',trim:'#8a7a66',roof:'#5a4a40'},
 mansion:{name:"GOVERNOR'S MANSION",x:985,w:200,cost:[30,45,60],tier:4,pay:4,tip:'One, two, then three stories. Pays best of all',wall:'#9a4a38',trim:'#f1ead8',roof:'#3c4654'},
 station:{name:'STATION',x:1250,w:230,cost:[14,24,36],tier:3,pay:0,tip:'Brings the train',wall:'#c8a05a',trim:'#5a3a22',roof:'#7a3428'}};
const BKEYS=Object.keys(DEF);
const HALF=2600,CAMPW=-2000,CAMPE=2150;let HIDEX=99999;
const EASTX=()=>isFinal()?HALF:isHide()?HIDEX+1100:HALF,WESTX=()=>isHide()?-1300:-HALF;
const DAYLEN=170;                         // seconds for one full day
const NIGHT0=.66,NIGHT1=.965;             // when the dark comes and goes, as a share of the day
const isNight=t=>t>=NIGHT0&&t<NIGHT1;
const nightAmt=t=>t<.03?1-sm((t+.035)/.065):t<.58?0:t<.68?sm((t-.58)/.10):t<.955?1:1-sm((t-.955)/.08)*.55;

// ---------- state
const G={mode:'title',t:0,dt:0,town:0,coins:0,gun:0,towns:[],cam:{x:-2100,zoom:1,tz:1,shake:0,ox:0},slow:1,flash:0,best:0,mute:false,cine:null,duel:null,toast:null,summary:null,pip:null,opened:1};
let T=null;                               // the town you are in
const P={x:-2300,vx:0,face:1,wind:1,ph:0,ammo:6,reload:0,tossCd:0,shootCd:0,hurt:0,down:0,ride:0,armT:0,rope:null,posse:false};
const newTown=i=>{const b={};for(const k of BKEYS)b[k]={lvl:0,paid:0,prog:0,dmg:0,fire:0,shake:0,build:false};b.hall.lvl=TOWNS[i].kind==='hideout'?0:1;
  return {i,day:1,tod:.04,b,people:[],cows:[],raiders:[],ground:[],fly:[],parts:[],fx:[],wild:[],queue:[],tools:{},pay:{},inc:{},
   rails:0,train:null,trainDue:false,hide:{hp:TOWNS[i].hide,max:TOWNS[i].hide,alive:TOWNS[i].kind==='hideout',def:[],burn:0},won:false,raidPlan:null,raidLeft:[],
   wx:{storm:0,stormT:0,rain:0,wet:0,bolt:0,boltX:0,twister:null,snow:0,snowCover:0,dust:0,ufo:null,next:rnd(40,90)},income:{},seed:i*97+13};};
const jobCount=j=>T.people.filter(p=>p.job===j&&!p.gone).length;
const purseCap=()=>20+(T?T.b.bank.lvl*12:0)+G.towns.filter((t,i)=>t.won&&TOWNS[i].kind==='hideout').length*20+Math.floor(G.town/2)*4;
const say=(s,ico)=>{G.toast={s,ico,t:0};};
