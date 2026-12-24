// Generated from 01-core.js. Do not edit by hand.
import Foundation

var TOWNS: [Ent] = [Ent.mk { $0.name = "REDEMPTION"; $0.sub = "Red mesa country"; $0.land = "mesa"; $0.dirt = 68714857050.0; $0.dirt2 = 68712094780.0; $0.far = 68714256188.0; $0.mid = 68712811056.0; $0.near = 68710910510.0; $0.sky = Ent.mk { $0.d0 = 68706734040.0; $0.d1 = 68716324594.0 }; $0.storm = 0.22; $0.twisterP = 0.0; $0.snow = 0.0; $0.dustwind = 0.25; $0.bossN = "Dutch Varga"; $0.gang = "the Varga boys"; $0.raid = 1.0; $0.need = 4.0; $0.hideHp = 90.0; $0.plant = "saguaro" }, Ent.mk { $0.name = "COPPERHEAD"; $0.sub = "Twister alley"; $0.land = "plains"; $0.dirt = 68713744218.0; $0.dirt2 = 68710851136.0; $0.far = 68710005850.0; $0.mid = 68711057998.0; $0.near = 68709675584.0; $0.sky = Ent.mk { $0.d0 = 68707714756.0; $0.d1 = 68716978896.0 }; $0.storm = 0.4; $0.twisterP = 0.55; $0.snow = 0.0; $0.dustwind = 0.1; $0.bossN = "The Widow Kane"; $0.gang = "the Kane riders"; $0.raid = 1.35; $0.need = 6.0; $0.hideHp = 140.0; $0.plant = "grass" }, Ent.mk { $0.name = "WHITEWATER"; $0.sub = "High timber, first snow"; $0.land = "alpine"; $0.dirt = 68712828806.0; $0.dirt2 = 68710000224.0; $0.far = 68710927014.0; $0.mid = 68708298890.0; $0.near = 68706850376.0; $0.sky = Ent.mk { $0.d0 = 68706531520.0; $0.d1 = 68717374196.0 }; $0.storm = 0.2; $0.twisterP = 0.0; $0.snow = 0.6; $0.dustwind = 0.0; $0.bossN = "Colonel Ash"; $0.gang = "Ash's company"; $0.raid = 1.75; $0.need = 8.0; $0.hideHp = 200.0; $0.plant = "pine" }]
func RK() -> Double {
  return ((T !== NIL) ? floor(T.i / 2.0) : 0.0)
}
func isHide() -> Bool {
  return (T !== NIL) && (TOWNS[T.i].kind != "town")
}
func isFinal() -> Bool {
  return (T !== NIL) && (TOWNS[T.i].kind == "final")
}
var DEF = Ent.mk { $0.hall = Ent.mk { $0.name = "TOWN HALL"; $0.x = 0.0; $0.w = 190.0; $0.cost = [0.0, 10.0, 20.0, 32.0]; $0.tier = 0.0; $0.pay = 2.0; $0.tip = "Opens new lots"; $0.wall = 68716972451.0; $0.trim = 68710718010.0; $0.roof = 68709726762.0 }; $0.store = Ent.mk { $0.name = "STORE"; $0.x = -300.0; $0.w = 150.0; $0.cost = [5.0, 10.0, 18.0]; $0.tier = 1.0; $0.pay = 2.0; $0.tip = "Hammers make builders"; $0.tool = "builder"; $0.toolCost = 2.0; $0.wall = 68711062150.0; $0.trim = 68718092222.0; $0.roof = 68713596218.0 }; $0.sheriff = Ent.mk { $0.name = "SHERIFF"; $0.x = 290.0; $0.w = 140.0; $0.cost = [6.0, 12.0, 20.0]; $0.tier = 1.0; $0.pay = 0.0; $0.tip = "Badges make deputies"; $0.tool = "deputy"; $0.toolCost = 3.0; $0.wall = 68709220510.0; $0.trim = 68718092222.0; $0.roof = 68706059612.0 }; $0.wallW = Ent.mk { $0.name = "WEST GATE"; $0.x = -1500.0; $0.w = 90.0; $0.cost = [3.0, 8.0, 14.0]; $0.tier = 1.0; $0.pay = 0.0; $0.tip = "Holds the west road"; $0.wall = 68711770696.0 }; $0.wallE = Ent.mk { $0.name = "EAST GATE"; $0.x = 1680.0; $0.w = 90.0; $0.cost = [3.0, 8.0, 14.0]; $0.tier = 1.0; $0.pay = 0.0; $0.tip = "Holds the east road"; $0.wall = 68711770696.0 }; $0.saloon = Ent.mk { $0.name = "SALOON"; $0.x = -540.0; $0.w = 190.0; $0.cost = [8.0, 14.0, 22.0, 34.0]; $0.tier = 2.0; $0.pay = 3.0; $0.tip = "Pays well every morning"; $0.wall = 68714261820.0; $0.trim = 68708939293.0; $0.roof = 68708939293.0 }; $0.ranch = Ent.mk { $0.name = "RANCH"; $0.x = -1000.0; $0.w = 200.0; $0.cost = [8.0, 14.0, 20.0]; $0.tier = 2.0; $0.pay = 0.0; $0.tip = "Lassos make ranchers. Cattle sell"; $0.tool = "rancher"; $0.toolCost = 3.0; $0.wall = 68712941110.0; $0.trim = 68718092222.0; $0.roof = 68707560484.0 }; $0.smith = Ent.mk { $0.name = "GUNSMITH"; $0.x = 520.0; $0.w = 130.0; $0.cost = [8.0, 14.0, 22.0]; $0.tier = 2.0; $0.pay = 1.0; $0.tip = "A better gun for you"; $0.wall = 68709671512.0; $0.trim = 68716376176.0; $0.roof = 68706513968.0 }; $0.towerW = Ent.mk { $0.name = "WATCHTOWER"; $0.x = -1340.0; $0.w = 70.0; $0.cost = [6.0, 12.0]; $0.tier = 2.0; $0.pay = 0.0; $0.tip = "Deputies shoot farther"; $0.wall = 68711770696.0 }; $0.towerE = Ent.mk { $0.name = "WATCHTOWER"; $0.x = 1520.0; $0.w = 70.0; $0.cost = [6.0, 12.0]; $0.tier = 2.0; $0.pay = 0.0; $0.tip = "Deputies shoot farther"; $0.wall = 68711770696.0 }; $0.stable = Ent.mk { $0.name = "STABLE"; $0.x = 760.0; $0.w = 170.0; $0.cost = [8.0, 16.0]; $0.tier = 2.0; $0.pay = 0.0; $0.tip = "A faster horse, more wind"; $0.wall = 68713601588.0; $0.trim = 68718092222.0; $0.roof = 68708216862.0 }; $0.bank = Ent.mk { $0.name = "BANK"; $0.x = -770.0; $0.w = 150.0; $0.cost = [12.0, 20.0, 30.0]; $0.tier = 3.0; $0.pay = 2.0; $0.tip = "Carry more. Earns interest"; $0.wall = 68715922100.0; $0.trim = 68707568210.0; $0.roof = 68706647110.0 }; $0.church = Ent.mk { $0.name = "CHURCH"; $0.x = -1215.0; $0.w = 130.0; $0.cost = [10.0, 18.0]; $0.tier = 3.0; $0.pay = 0.0; $0.tip = "The bell warns. The hurt mend"; $0.wall = 68718422232.0; $0.trim = 68711774822.0; $0.roof = 68708616768.0 }; $0.mansion = Ent.mk { $0.name = "GOVERNOR'S MANSION"; $0.x = 985.0; $0.w = 200.0; $0.cost = [30.0, 45.0, 60.0]; $0.tier = 4.0; $0.pay = 4.0; $0.tip = "One, two, then three stories. Pays best of all"; $0.wall = 68712811064.0; $0.trim = 68718553816.0; $0.roof = 68706649684.0 }; $0.station = Ent.mk { $0.name = "STATION"; $0.x = 1250.0; $0.w = 230.0; $0.cost = [14.0, 24.0, 36.0]; $0.tier = 3.0; $0.pay = 0.0; $0.tip = "Brings the train"; $0.wall = 68715847770.0; $0.trim = 68708612642.0; $0.roof = 68710708264.0 } }
var BKEYS = keys(DEF)
var HALF = 2600.0
var CAMPW = -2000.0
var CAMPE = 2150.0
var HIDEX = 99999.0
func EASTX() -> Double {
  return (isFinal() ? HALF : (isHide() ? HIDEX + 1100.0 : HALF))
}
func WESTX() -> Double {
  return (isHide() ? -1300.0 : -HALF)
}
var DAYLEN = 170.0
var NIGHT0 = 0.66
var NIGHT1 = 0.965
func isNight(_ t: Double) -> Bool {
  return (t >= NIGHT0) && (t < NIGHT1)
}
func nightAmt(_ t: Double) -> Double {
  return ((t < 0.03) ? 1.0 - sm((t + 0.035) / 0.065) : ((t < 0.58) ? 0.0 : ((t < 0.68) ? sm((t - 0.58) / 0.1) : ((t < 0.955) ? 1.0 : 1.0 - sm((t - 0.955) / 0.08) * 0.55))))
}
var G = Ent.mk { $0.mode = "title"; $0.t = 0.0; $0.dt = 0.0; $0.town = 0.0; $0.coins = 0.0; $0.gun = 0.0; $0.towns = []; $0.cam = Ent.mk { $0.x = -2100.0; $0.zoom = 1.0; $0.tz = 1.0; $0.shake = 0.0; $0.ox = 0.0 }; $0.slow = 1.0; $0.flash = 0.0; $0.best = 0.0; $0.mute = false; $0.cine = NIL; $0.duel = NIL; $0.toast = NIL; $0.summary = NIL; $0.pip = NIL; $0.opened = 1.0 }
var T: Ent = NIL
var P = Ent.mk { $0.x = -2300.0; $0.vx = 0.0; $0.face = 1.0; $0.wind = 1.0; $0.ph = 0.0; $0.ammo = 6.0; $0.reload = 0.0; $0.tossCd = 0.0; $0.shootCd = 0.0; $0.hurt = 0.0; $0.down = 0.0; $0.ride = 0.0; $0.armT = 0.0; $0.rope = 0.0; $0.posse = false }
func newTown(_ i: Double) -> Ent {
  var b = Ent()
  for k in BKEYS {
    b[k] = Ent.mk { $0.lvl = 0.0; $0.paid = 0.0; $0.prog = 0.0; $0.dmg = 0.0; $0.fire = 0.0; $0.shake = 0.0; $0.build = false }
  }
  b.hall.lvl = ((TOWNS[i].kind == "hideout") ? 0.0 : 1.0)
  return Ent.mk { $0.i = i; $0.day = 1.0; $0.tod = 0.04; $0.b = b; $0.people = []; $0.cows = []; $0.raiders = []; $0.ground = []; $0.fly = []; $0.parts = []; $0.fx = []; $0.wild = []; $0.queue = []; $0.tools = NumMap(); $0.payM = NumMap(); $0.inc = NumMap(); $0.rails = 0.0; $0.train = NIL; $0.trainDue = (false ? 1.0 : 0.0); $0.hide = Ent.mk { $0.hp = TOWNS[i].hideHp; $0.max = TOWNS[i].hideHp; $0.alive = TOWNS[i].kind == "hideout"; $0.def = []; $0.burn = 0.0 }; $0.won = false; $0.raidPlan = 0.0; $0.raidLeft = []; $0.wx = Ent.mk { $0.storm = 0.0; $0.stormT = 0.0; $0.rain = 0.0; $0.wet = 0.0; $0.bolt = 0.0; $0.boltX = 0.0; $0.twister = NIL; $0.snow = 0.0; $0.snowCover = 0.0; $0.dust = 0.0; $0.ufo = NIL; $0.next = rnd(40.0, 90.0) }; $0.income = NumMap(); $0.seed = i * 97.0 + 13.0 }
}
func jobCount(_ j: String) -> Double {
  return T.people.jfilter({ p in return ((p.job == j) && !(p.gone != 0.0)) }).length
}
func purseCap() -> Double {
  return 20.0 + ((T !== NIL) ? T.b.bank.lvl * 12.0 : 0.0) + G.towns.jfilter({ (t, i) in return (t.won && (TOWNS[i].kind == "hideout")) }).length * 20.0 + floor(G.town / 2.0) * 4.0
}
func say(_ s: String, _ ico: String) {
  G.toast = Ent.mk { $0.msg = s; $0.ico = ico; $0.t = 0.0 }
}
func __init_01_core() {
  do {
    let __t23_7 = TOWNS
    var t0 = __t23_7[0]
    var t1 = __t23_7[1]
    var t2 = __t23_7[2]
    _ = assign(t0, Ent.mk { $0.kind = "town"; $0.bossN = "Dutch Varga"; $0.hallMax = 4.0; $0.skip = [] })
    var h0 = assign(Ent(), t0, Ent.mk { $0.name = "VARGA'S ROOST"; $0.kind = "hideout"; $0.sub = "Hideout of " + t0.gang; $0.bounty = 25.0; $0.guards = 4.0; $0.hideHp = 90.0; $0.skip = []; $0.hallMax = 0.0 })
    _ = assign(t1, Ent.mk { $0.kind = "town"; $0.bossN = "Colonel Ash"; $0.gang = "Ash's company"; $0.hallMax = 3.0; $0.skip = ["bank", "church", "mansion"]; $0.sub = "A small town. " + t1.sub })
    var fin = assign(Ent(), t2, Ent.mk { $0.name = "WHITEWATER"; $0.kind = "final"; $0.sub = "The last stand"; $0.bossN = "Colonel Ash"; $0.gang = "Ash's company"; $0.skip = []; $0.hallMax = 0.0 })
    TOWNS = [t0, h0, t1, fin]
  }
}
