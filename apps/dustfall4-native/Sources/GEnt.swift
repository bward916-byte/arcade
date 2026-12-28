// Generated. Every game object is one of these.
import Foundation

final class Ent {
  var __d: [String: Ent] = [:]
  var __order: [String] = []
  var Ht: Double = 0.0
  var L: Double = 0.0
  var R: Double = 0.0
  var a: Double = 0.0
  var aim: Double = 0.0
  var aimDir: Double = 0.0
  var aimOn: Bool = false
  var aimT: Double = 0.0
  var air: Double = 0.0
  var alive: Bool = false
  var amb: Double = 0.0
  var ammo: Double = 0.0
  var apron: Bool = false
  var arm: Double = 0.0
  var armT: Double = 0.0
  var __b: Ent? = nil
  var b: Ent { get { return __b ?? NIL } set { __b = newValue === NIL ? nil : newValue } }
  var badge: Double = 0.0
  var balcony: Double = 0.0
  var band: Double = 0.0
  var bank: Ent { get { return __d["bank"] ?? NIL } set { self["bank"] = newValue } }
  var banner: Double = 0.0
  var barA: Double = 0.0
  var barK: Double = 0.0
  var bark: Double = 0.0
  var bars: Double = 0.0
  var bat: Double = 0.0
  var beam: Double = 0.0
  var beard: Bool = false
  var __bell: Ent? = nil
  var bell: Ent { get { return __bell ?? NIL } set { __bell = newValue === NIL ? nil : newValue } }
  var best: Double = 0.0
  var big: Double = 0.0
  var blown: Bool = false
  var body: (Double, Double, Double, Double) -> Void = { _, _, _, _ in }
  var bolt: Double = 0.0
  var boltSeed: Double = 0.0
  var boltT: Double = 0.0
  var boltX: Double = 0.0
  var boss: Bool = false
  var bossHp: Double = 0.0
  var bossN: String = ""
  var __bossT: Ent? = nil
  var bossT: Ent { get { return __bossT ?? NIL } set { __bossT = newValue === NIL ? nil : newValue } }
  var bot: Double = 0.0
  var bounty: Double = 0.0
  var box: Double = 0.0
  var broken: [Ent] = []
  var build: Bool = false
  var burn: Double = 0.0
  var bx: Double = 0.0
  var bx0: Double = 0.0
  var bx1: Double = 0.0
  var by: Double = 0.0
  var __cam: Ent? = nil
  var cam: Ent { get { return __cam ?? NIL } set { __cam = newValue === NIL ? nil : newValue } }
  var cap: Double = 0.0
  var capS: String = ""
  var card: String = ""
  var cars: [String] = []
  var cattle: Double = 0.0
  var cd: Double = 0.0
  var cheer: Double = 0.0
  var __chim: Ent? = nil
  var chim: Ent { get { return __chim ?? NIL } set { __chim = newValue === NIL ? nil : newValue } }
  var chuffT: Double = 0.0
  var church: Ent { get { return __d["church"] ?? NIL } set { self["church"] = newValue } }
  var __cine: Ent? = nil
  var cine: Ent { get { return __cine ?? NIL } set { __cine = newValue === NIL ? nil : newValue } }
  var claim: String = ""
  var coat: Double = 0.0
  var coinB: Bool = false
  var coins: Double = 0.0
  var col: Double = 0.0
  var cost: [Double] = []
  var covT: Double = 0.0
  var cover: Double = 0.0
  var __cow: Ent? = nil
  var cow: Ent { get { return __cow ?? NIL } set { __cow = newValue === NIL ? nil : newValue } }
  var cows: [Ent] = []
  var crest: Double = 0.0
  var __ctx: Ctx? = nil
  var ctx: Ctx { get { return __ctx ?? NOCTX } set { __ctx = newValue } }
  var curt: Double = 0.0
  var __cv: Cv? = nil
  var cv: Cv { get { return __cv ?? NOCV } set { __cv = newValue } }
  var cx: Double = 0.0
  var cyl: [Double] = []
  var d: Double = 0.0
  var d0: Double = 0.0
  var d1: Double = 0.0
  var dark: Double = 0.0
  var day: Double = 0.0
  var dead: Bool = false
  var deadT: Double = 0.0
  var debris: [Ent] = []
  var deck: Double = 0.0
  var deco: [Ent] = []
  var deep: Double = 0.0
  var def: [Ent] = []
  var dir: Double = 0.0
  var dirt: Double = 0.0
  var dirt2: Double = 0.0
  var dmg: Double = 0.0
  var __dog: Ent? = nil
  var dog: Ent { get { return __dog ?? NIL } set { __dog = newValue === NIL ? nil : newValue } }
  var done: () -> Void = { }
  var door: Double = 0.0
  var down: Double = 0.0
  var dph: String = ""
  var dpr: Double = 0.0
  var dt: Double = 0.0
  var __duel: Ent? = nil
  var duel: Ent { get { return __duel ?? NIL } set { __duel = newValue === NIL ? nil : newValue } }
  var __duelBoss: Ent? = nil
  var duelBoss: Ent { get { return __duelBoss ?? NIL } set { __duelBoss = newValue === NIL ? nil : newValue } }
  var dur: Double = 0.0
  var dusk: Double = 0.0
  var dust: Double = 0.0
  var duster: Double = 0.0
  var dustwind: Double = 0.0
  var dx: Double = 0.0
  var dyn: Bool = false
  var eastCd: Double = 0.0
  var eastSaid: Bool = false
  var ev: String = ""
  var evT: Double = 0.0
  var evT2: Double = 0.0
  var f: () -> Void = { }
  var face: Double = 0.0
  var fade: Double = 0.0
  var fall: Double = 0.0
  var far: Double = 0.0
  var farA: [Ent] = []
  var fcx: Double = 0.0
  var fem: Bool = false
  var fg: [Ent] = []
  var fire: Double = 0.0
  var flash: Double = 0.0
  var fled: Bool = false
  var flee: Bool = false
  var fly: [Ent] = []
  var fn: () -> Void = { }
  var follow: String = ""
  var forge: Double = 0.0
  var fr: Double = 0.0
  var full: () -> Void = { }
  var fwCol: Double = 0.0
  var fwT: Double = 0.0
  var fx: [Ent] = []
  var g: Double = 0.0
  var gable: Double = 0.0
  var __gal: Ent? = nil
  var gal: Ent { get { return __gal ?? NIL } set { __gal = newValue === NIL ? nil : newValue } }
  var galBroken: [Ent] = []
  var gang: String = ""
  var gap: [Double] = []
  var gatAim: Double = 0.0
  var gatCd: Double = 0.0
  var gatP: [Double] = []
  var glass: Double = 0.0
  var glow: [Ent] = []
  var gone: Double = 0.0
  var got: Double = 0.0
  var graze: Double = 0.0
  var ground: [Ent] = []
  var `guard`: Bool = false
  var guards: Double = 0.0
  var gun: Double = 0.0
  var gunB: Bool = false
  var gy: Double = 0.0
  var h: Double = 0.0
  var hall: Ent { get { return __d["hall"] ?? NIL } set { self["hall"] = newValue } }
  var hallMax: Double = 0.0
  var hat: Double = 0.0
  var hatc: Double = 0.0
  var hearts: Double = 0.0
  var hh: Double = 0.0
  var hidden: Bool = false
  var __hide: Ent? = nil
  var hide: Ent { get { return __hide ?? NIL } set { __hide = newValue === NIL ? nil : newValue } }
  var hideHp: Double = 0.0
  var hint: Double = 0.0
  var __hit: NumMap? = nil
  var hit: NumMap { get { if let m = __hit { return m }; let m = NumMap(); __hit = m; return m } set { __hit = newValue } }
  var hoofT: Double = 0.0
  var hot: Double = 0.0
  var hp: Double = 0.0
  var hs: Double = 0.0
  var hurt: Double = 0.0
  var i: Double = 0.0
  var ico: String = ""
  var icon: String = ""
  var id: Double = 0.0
  var inDuel: Bool = false
  var __inc: NumMap? = nil
  var inc: NumMap { get { if let m = __inc { return m }; let m = NumMap(); __inc = m; return m } set { __inc = newValue } }
  var __income: NumMap? = nil
  var income: NumMap { get { if let m = __income { return m }; let m = NumMap(); __income = m; return m } set { __income = newValue } }
  var j: Double = 0.0
  var job: String = ""
  var k: String = ""
  var ker: Double = 0.0
  var key: String = ""
  var kills: Double = 0.0
  var kind: String = ""
  var l: Double = 0.0
  var lamp: Double = 0.0
  var land: String = ""
  var lc: Double = 0.0
  var leaving: Bool = false
  var left: Double = 0.0
  var leg: String = ""
  var lift: Double = 0.0
  var lk: Double = 0.0
  var long: Double = 0.0
  var __look: Ent? = nil
  var look: Ent { get { return __look ?? NIL } set { __look = newValue === NIL ? nil : newValue } }
  var loot: String = ""
  var lootT: Double = 0.0
  var lvl: Double = 0.0
  var m: Double = 0.0
  var mansion: Ent { get { return __d["mansion"] ?? NIL } set { self["mansion"] = newValue } }
  var mask: Bool = false
  var max: Double = 0.0
  var mh: Double = 0.0
  var mid: Double = 0.0
  var midA: [Ent] = []
  var __mill: Ent? = nil
  var mill: Ent { get { return __mill ?? NIL } set { __mill = newValue === NIL ? nil : newValue } }
  var miss: Double = 0.0
  var mode: String = ""
  var mounted: Bool = false
  var moving: Double = 0.0
  var msg: String = ""
  var mute: Bool = false
  var __muz: Ent? = nil
  var muz: Ent { get { return __muz ?? NIL } set { __muz = newValue === NIL ? nil : newValue } }
  var muzP: [Double] = []
  var mw: Double = 0.0
  var n: Double = 0.0
  var name: String = ""
  var near: Double = 0.0
  var nearA: [Ent] = []
  var need: Double = 0.0
  var next: Double = 0.0
  var night: Double = 0.0
  var noShadow: Bool = false
  var __nx: Ent? = nil
  var nx: Ent { get { return __nx ?? NIL } set { __nx = newValue === NIL ? nil : newValue } }
  var on: Bool = false
  var open: Double = 0.0
  var opened: Double = 0.0
  var over: Double = 0.0
  var own: Bool = false
  var ox: Double = 0.0
  var p: Double = 0.0
  var paid: Double = 0.0
  var __pal: Ent? = nil
  var pal: Ent { get { return __pal ?? NIL } set { __pal = newValue === NIL ? nil : newValue } }
  var pant: Double = 0.0
  var parapet: Double = 0.0
  var parts: [Ent] = []
  var pay: Double = 0.0
  var __payM: NumMap? = nil
  var payM: NumMap { get { if let m = __payM { return m }; let m = NumMap(); __payM = m; return m } set { __payM = newValue } }
  var people: [Ent] = []
  var perch: Double = 0.0
  var ph: Double = 0.0
  var pile: Double = 0.0
  var __pip: Ent? = nil
  var pip: Ent { get { return __pip ?? NIL } set { __pip = newValue === NIL ? nil : newValue } }
  var plain: Double = 0.0
  var plant: String = ""
  var pmode: String = ""
  var porch: Double = 0.0
  var porchCol: Double = 0.0
  var pose: String = ""
  var posse: Bool = false
  var posts: [Double] = []
  var price: Double = 0.0
  var prog: Double = 0.0
  var queue: [String] = []
  var queueN: Double = 0.0
  var r: Double = 0.0
  var rack: String = ""
  var ragged: Bool = false
  var raid: Double = 0.0
  var raidLeft: [Ent] = []
  var raidPlan: Double = 0.0
  var raidT: Double = 0.0
  var raidWarned: Bool = false
  var raiders: [Ent] = []
  var rails: Double = 0.0
  var rain: Double = 0.0
  var ranch: Ent { get { return __d["ranch"] ?? NIL } set { self["ranch"] = newValue } }
  var rate: Double = 0.0
  var rdt: Double = 0.0
  var red: Double = 0.0
  var reload: Double = 0.0
  var res: Double = 0.0
  var ride: Double = 0.0
  var rider: ((Ctx, Double, Double) -> Void)? = nil
  var rise: Double = 0.0
  var roof: Double = 0.0
  var rope: Double = 0.0
  var roped: Bool = false
  var roping: Double = 0.0
  var rot: Double = 0.0
  var round: Double = 0.0
  var run: Double = 0.0
  var s: Double = 0.0
  var saddle: Double = 0.0
  var saloon: Ent { get { return __d["saloon"] ?? NIL } set { self["saloon"] = newValue } }
  var saw: Double = 0.0
  var scale: Double = 0.0
  var scare: Double = 0.0
  var scarf: Double = 0.0
  var seed: Double = 0.0
  var sh: Double = 0.0
  var shake: Double = 0.0
  var sheriff: Ent { get { return __d["sheriff"] ?? NIL } set { self["sheriff"] = newValue } }
  var shirt: Double = 0.0
  var shootCd: Double = 0.0
  var shx: Double = 0.0
  var side: Double = 0.0
  var signBg: Double = 0.0
  var signH: Double = 0.0
  var signInk: Double = 0.0
  var signTxt: String = ""
  var signW: Double = 0.0
  var signY: Double = 0.0
  var sit: Double = 0.0
  var sk: Double = 0.0
  var skin: Double = 0.0
  var skip: [String] = []
  var __sky: Ent? = nil
  var sky: Ent { get { return __sky ?? NIL } set { __sky = newValue === NIL ? nil : newValue } }
  var __slot: Ent? = nil
  var slot: Ent { get { return __slot ?? NIL } set { __slot = newValue === NIL ? nil : newValue } }
  var slots: [Ent] = []
  var slow: Double = 0.0
  var smith: Ent { get { return __d["smith"] ?? NIL } set { self["smith"] = newValue } }
  var sn: Double = 0.0
  var sniper: Bool = false
  var snow: Double = 0.0
  var snowCover: Double = 0.0
  var sp: Double = 0.0
  var spawnT: Double = 0.0
  var speed: Double = 0.0
  var spin: Double = 0.0
  var st: Double = 0.0
  var stable: Ent { get { return __d["stable"] ?? NIL } set { self["stable"] = newValue } }
  var stache: Bool = false
  var stack: [Double] = []
  var star: Double = 0.0
  var started: Bool = false
  var state: String = ""
  var station: Ent { get { return __d["station"] ?? NIL } set { self["station"] = newValue } }
  var steps: [Ent] = []
  var stoneBase: Double = 0.0
  var stopX: Double = 0.0
  var store: Ent { get { return __d["store"] ?? NIL } set { self["store"] = newValue } }
  var storm: Double = 0.0
  var stormT: Double = 0.0
  var stripe: Double = 0.0
  var stun: Double = 0.0
  var sub: String = ""
  var __summary: Ent? = nil
  var summary: Ent { get { return __summary ?? NIL } set { __summary = newValue === NIL ? nil : newValue } }
  var sunc: Double = 0.0
  var sunx: Double = 0.0
  var suny: Double = 0.0
  var susp: Bool = false
  var sx: Double = 0.0
  var sy: Double = 0.0
  var t: Double = 0.0
  var temp: Bool = false
  var tg: [Ent] = []
  var tier: Double = 0.0
  var tip: String = ""
  var tipCd: Double = 0.0
  var tipT: Double = 0.0
  var __toast: Ent? = nil
  var toast: Ent { get { return __toast ?? NIL } set { __toast = newValue === NIL ? nil : newValue } }
  var tod: Double = 0.0
  var tool: String = ""
  var toolCost: Double = 0.0
  var __tools: NumMap? = nil
  var tools: NumMap { get { if let m = __tools { return m }; let m = NumMap(); __tools = m; return m } set { __tools = newValue } }
  var top: Double = 0.0
  var tossCd: Double = 0.0
  var total: Double = 0.0
  var towerE: Ent { get { return __d["towerE"] ?? NIL } set { self["towerE"] = newValue } }
  var towerW: Ent { get { return __d["towerW"] ?? NIL } set { self["towerW"] = newValue } }
  var town: Double = 0.0
  var towns: [Ent] = []
  var __train: Ent? = nil
  var train: Ent { get { return __train ?? NIL } set { __train = newValue === NIL ? nil : newValue } }
  var trainDue: Double = 0.0
  var trainDueNight: Bool = false
  var trainNight: Bool = false
  var trainSeen: Bool = false
  var trim: Double = 0.0
  var ttT: Double = 0.0
  var twDone: Bool = false
  var __twister: Ent? = nil
  var twister: Ent { get { return __twister ?? NIL } set { __twister = newValue === NIL ? nil : newValue } }
  var twisterP: Double = 0.0
  var __twn: Ent? = nil
  var twn: Ent { get { return __twn ?? NIL } set { __twn = newValue === NIL ? nil : newValue } }
  var two: Bool = false
  var tx: Double = 0.0
  var ty: Double = 0.0
  var type: String = ""
  var tz: Double = 0.0
  var u: Double = 0.0
  var __ufo: Ent? = nil
  var ufo: Ent { get { return __ufo ?? NIL } set { __ufo = newValue === NIL ? nil : newValue } }
  var up: Double = 0.0
  var upWins: Double = 0.0
  var v: Double = 0.0
  var vest: Double = 0.0
  var vx: Double = 0.0
  var vy: Double = 0.0
  var w: Double = 0.0
  var wait: Double = 0.0
  var wall: Double = 0.0
  var wallE: Ent { get { return __d["wallE"] ?? NIL } set { self["wallE"] = newValue } }
  var wallW: Ent { get { return __d["wallW"] ?? NIL } set { self["wallW"] = newValue } }
  var wave: Double = 0.0
  var wc: Double = 0.0
  var wet: Double = 0.0
  var wh: Double = 0.0
  var wild: [Ent] = []
  var win: Bool = false
  var wind: Double = 0.0
  var winded: Bool = false
  var wins: [Ent] = []
  var won: Bool = false
  var work: Double = 0.0
  var __wx: Ent? = nil
  var wx: Ent { get { return __wx ?? NIL } set { __wx = newValue === NIL ? nil : newValue } }
  var x: Double = 0.0
  var x0: Double = 0.0
  var y: Double = 0.0
  var y0: Double = 0.0
  var z: Double = 0.0
  var z0: Double = 0.0
  var zone: Double = 0.0
  var zoom: Double = 0.0
  func copyFrom(_ o: Ent) {
    for k in o.__order { self[k] = o.__d[k] ?? NIL }
    if o.Ht != 0 { Ht = o.Ht }
    if o.L != 0 { L = o.L }
    if o.R != 0 { R = o.R }
    if o.a != 0 { a = o.a }
    if o.aim != 0 { aim = o.aim }
    if o.aimDir != 0 { aimDir = o.aimDir }
    if o.aimOn { aimOn = true }
    if o.aimT != 0 { aimT = o.aimT }
    if o.air != 0 { air = o.air }
    if o.alive { alive = true }
    if o.amb != 0 { amb = o.amb }
    if o.ammo != 0 { ammo = o.ammo }
    if o.apron { apron = true }
    if o.arm != 0 { arm = o.arm }
    if o.armT != 0 { armT = o.armT }
    if o.__b != nil { __b = o.__b }
    if o.badge != 0 { badge = o.badge }
    if o.balcony != 0 { balcony = o.balcony }
    if o.band != 0 { band = o.band }
    if o.banner != 0 { banner = o.banner }
    if o.barA != 0 { barA = o.barA }
    if o.barK != 0 { barK = o.barK }
    if o.bark != 0 { bark = o.bark }
    if o.bars != 0 { bars = o.bars }
    if o.bat != 0 { bat = o.bat }
    if o.beam != 0 { beam = o.beam }
    if o.beard { beard = true }
    if o.__bell != nil { __bell = o.__bell }
    if o.best != 0 { best = o.best }
    if o.big != 0 { big = o.big }
    if o.blown { blown = true }
    if o.bolt != 0 { bolt = o.bolt }
    if o.boltSeed != 0 { boltSeed = o.boltSeed }
    if o.boltT != 0 { boltT = o.boltT }
    if o.boltX != 0 { boltX = o.boltX }
    if o.boss { boss = true }
    if o.bossHp != 0 { bossHp = o.bossHp }
    if o.bossN != "" { bossN = o.bossN }
    if o.__bossT != nil { __bossT = o.__bossT }
    if o.bot != 0 { bot = o.bot }
    if o.bounty != 0 { bounty = o.bounty }
    if o.box != 0 { box = o.box }
    if !o.broken.isEmpty { broken = o.broken }
    if o.build { build = true }
    if o.burn != 0 { burn = o.burn }
    if o.bx != 0 { bx = o.bx }
    if o.bx0 != 0 { bx0 = o.bx0 }
    if o.bx1 != 0 { bx1 = o.bx1 }
    if o.by != 0 { by = o.by }
    if o.__cam != nil { __cam = o.__cam }
    if o.cap != 0 { cap = o.cap }
    if o.capS != "" { capS = o.capS }
    if o.card != "" { card = o.card }
    if !o.cars.isEmpty { cars = o.cars }
    if o.cattle != 0 { cattle = o.cattle }
    if o.cd != 0 { cd = o.cd }
    if o.cheer != 0 { cheer = o.cheer }
    if o.__chim != nil { __chim = o.__chim }
    if o.chuffT != 0 { chuffT = o.chuffT }
    if o.__cine != nil { __cine = o.__cine }
    if o.claim != "" { claim = o.claim }
    if o.coat != 0 { coat = o.coat }
    if o.coinB { coinB = true }
    if o.coins != 0 { coins = o.coins }
    if o.col != 0 { col = o.col }
    if !o.cost.isEmpty { cost = o.cost }
    if o.covT != 0 { covT = o.covT }
    if o.cover != 0 { cover = o.cover }
    if o.__cow != nil { __cow = o.__cow }
    if !o.cows.isEmpty { cows = o.cows }
    if o.crest != 0 { crest = o.crest }
    if o.curt != 0 { curt = o.curt }
    if o.cx != 0 { cx = o.cx }
    if !o.cyl.isEmpty { cyl = o.cyl }
    if o.d != 0 { d = o.d }
    if o.d0 != 0 { d0 = o.d0 }
    if o.d1 != 0 { d1 = o.d1 }
    if o.dark != 0 { dark = o.dark }
    if o.day != 0 { day = o.day }
    if o.dead { dead = true }
    if o.deadT != 0 { deadT = o.deadT }
    if !o.debris.isEmpty { debris = o.debris }
    if o.deck != 0 { deck = o.deck }
    if !o.deco.isEmpty { deco = o.deco }
    if o.deep != 0 { deep = o.deep }
    if !o.def.isEmpty { def = o.def }
    if o.dir != 0 { dir = o.dir }
    if o.dirt != 0 { dirt = o.dirt }
    if o.dirt2 != 0 { dirt2 = o.dirt2 }
    if o.dmg != 0 { dmg = o.dmg }
    if o.__dog != nil { __dog = o.__dog }
    if o.door != 0 { door = o.door }
    if o.down != 0 { down = o.down }
    if o.dph != "" { dph = o.dph }
    if o.dpr != 0 { dpr = o.dpr }
    if o.dt != 0 { dt = o.dt }
    if o.__duel != nil { __duel = o.__duel }
    if o.__duelBoss != nil { __duelBoss = o.__duelBoss }
    if o.dur != 0 { dur = o.dur }
    if o.dusk != 0 { dusk = o.dusk }
    if o.dust != 0 { dust = o.dust }
    if o.duster != 0 { duster = o.duster }
    if o.dustwind != 0 { dustwind = o.dustwind }
    if o.dx != 0 { dx = o.dx }
    if o.dyn { dyn = true }
    if o.eastCd != 0 { eastCd = o.eastCd }
    if o.eastSaid { eastSaid = true }
    if o.ev != "" { ev = o.ev }
    if o.evT != 0 { evT = o.evT }
    if o.evT2 != 0 { evT2 = o.evT2 }
    if o.face != 0 { face = o.face }
    if o.fade != 0 { fade = o.fade }
    if o.fall != 0 { fall = o.fall }
    if o.far != 0 { far = o.far }
    if !o.farA.isEmpty { farA = o.farA }
    if o.fcx != 0 { fcx = o.fcx }
    if o.fem { fem = true }
    if !o.fg.isEmpty { fg = o.fg }
    if o.fire != 0 { fire = o.fire }
    if o.flash != 0 { flash = o.flash }
    if o.fled { fled = true }
    if o.flee { flee = true }
    if !o.fly.isEmpty { fly = o.fly }
    if o.follow != "" { follow = o.follow }
    if o.forge != 0 { forge = o.forge }
    if o.fr != 0 { fr = o.fr }
    if o.fwCol != 0 { fwCol = o.fwCol }
    if o.fwT != 0 { fwT = o.fwT }
    if !o.fx.isEmpty { fx = o.fx }
    if o.g != 0 { g = o.g }
    if o.gable != 0 { gable = o.gable }
    if o.__gal != nil { __gal = o.__gal }
    if !o.galBroken.isEmpty { galBroken = o.galBroken }
    if o.gang != "" { gang = o.gang }
    if !o.gap.isEmpty { gap = o.gap }
    if o.gatAim != 0 { gatAim = o.gatAim }
    if o.gatCd != 0 { gatCd = o.gatCd }
    if !o.gatP.isEmpty { gatP = o.gatP }
    if o.glass != 0 { glass = o.glass }
    if !o.glow.isEmpty { glow = o.glow }
    if o.gone != 0 { gone = o.gone }
    if o.got != 0 { got = o.got }
    if o.graze != 0 { graze = o.graze }
    if !o.ground.isEmpty { ground = o.ground }
    if o.`guard` { `guard` = true }
    if o.guards != 0 { guards = o.guards }
    if o.gun != 0 { gun = o.gun }
    if o.gunB { gunB = true }
    if o.gy != 0 { gy = o.gy }
    if o.h != 0 { h = o.h }
    if o.hallMax != 0 { hallMax = o.hallMax }
    if o.hat != 0 { hat = o.hat }
    if o.hatc != 0 { hatc = o.hatc }
    if o.hearts != 0 { hearts = o.hearts }
    if o.hh != 0 { hh = o.hh }
    if o.hidden { hidden = true }
    if o.__hide != nil { __hide = o.__hide }
    if o.hideHp != 0 { hideHp = o.hideHp }
    if o.hint != 0 { hint = o.hint }
    if o.hoofT != 0 { hoofT = o.hoofT }
    if o.hot != 0 { hot = o.hot }
    if o.hp != 0 { hp = o.hp }
    if o.hs != 0 { hs = o.hs }
    if o.hurt != 0 { hurt = o.hurt }
    if o.i != 0 { i = o.i }
    if o.ico != "" { ico = o.ico }
    if o.icon != "" { icon = o.icon }
    if o.id != 0 { id = o.id }
    if o.inDuel { inDuel = true }
    if o.j != 0 { j = o.j }
    if o.job != "" { job = o.job }
    if o.k != "" { k = o.k }
    if o.ker != 0 { ker = o.ker }
    if o.key != "" { key = o.key }
    if o.kills != 0 { kills = o.kills }
    if o.kind != "" { kind = o.kind }
    if o.l != 0 { l = o.l }
    if o.lamp != 0 { lamp = o.lamp }
    if o.land != "" { land = o.land }
    if o.lc != 0 { lc = o.lc }
    if o.leaving { leaving = true }
    if o.left != 0 { left = o.left }
    if o.leg != "" { leg = o.leg }
    if o.lift != 0 { lift = o.lift }
    if o.lk != 0 { lk = o.lk }
    if o.long != 0 { long = o.long }
    if o.__look != nil { __look = o.__look }
    if o.loot != "" { loot = o.loot }
    if o.lootT != 0 { lootT = o.lootT }
    if o.lvl != 0 { lvl = o.lvl }
    if o.m != 0 { m = o.m }
    if o.mask { mask = true }
    if o.max != 0 { max = o.max }
    if o.mh != 0 { mh = o.mh }
    if o.mid != 0 { mid = o.mid }
    if !o.midA.isEmpty { midA = o.midA }
    if o.__mill != nil { __mill = o.__mill }
    if o.miss != 0 { miss = o.miss }
    if o.mode != "" { mode = o.mode }
    if o.mounted { mounted = true }
    if o.moving != 0 { moving = o.moving }
    if o.msg != "" { msg = o.msg }
    if o.mute { mute = true }
    if o.__muz != nil { __muz = o.__muz }
    if !o.muzP.isEmpty { muzP = o.muzP }
    if o.mw != 0 { mw = o.mw }
    if o.n != 0 { n = o.n }
    if o.name != "" { name = o.name }
    if o.near != 0 { near = o.near }
    if !o.nearA.isEmpty { nearA = o.nearA }
    if o.need != 0 { need = o.need }
    if o.next != 0 { next = o.next }
    if o.night != 0 { night = o.night }
    if o.noShadow { noShadow = true }
    if o.__nx != nil { __nx = o.__nx }
    if o.on { on = true }
    if o.open != 0 { open = o.open }
    if o.opened != 0 { opened = o.opened }
    if o.over != 0 { over = o.over }
    if o.own { own = true }
    if o.ox != 0 { ox = o.ox }
    if o.p != 0 { p = o.p }
    if o.paid != 0 { paid = o.paid }
    if o.__pal != nil { __pal = o.__pal }
    if o.pant != 0 { pant = o.pant }
    if o.parapet != 0 { parapet = o.parapet }
    if !o.parts.isEmpty { parts = o.parts }
    if o.pay != 0 { pay = o.pay }
    if !o.people.isEmpty { people = o.people }
    if o.perch != 0 { perch = o.perch }
    if o.ph != 0 { ph = o.ph }
    if o.pile != 0 { pile = o.pile }
    if o.__pip != nil { __pip = o.__pip }
    if o.plain != 0 { plain = o.plain }
    if o.plant != "" { plant = o.plant }
    if o.pmode != "" { pmode = o.pmode }
    if o.porch != 0 { porch = o.porch }
    if o.porchCol != 0 { porchCol = o.porchCol }
    if o.pose != "" { pose = o.pose }
    if o.posse { posse = true }
    if !o.posts.isEmpty { posts = o.posts }
    if o.price != 0 { price = o.price }
    if o.prog != 0 { prog = o.prog }
    if !o.queue.isEmpty { queue = o.queue }
    if o.queueN != 0 { queueN = o.queueN }
    if o.r != 0 { r = o.r }
    if o.rack != "" { rack = o.rack }
    if o.ragged { ragged = true }
    if o.raid != 0 { raid = o.raid }
    if !o.raidLeft.isEmpty { raidLeft = o.raidLeft }
    if o.raidPlan != 0 { raidPlan = o.raidPlan }
    if o.raidT != 0 { raidT = o.raidT }
    if o.raidWarned { raidWarned = true }
    if !o.raiders.isEmpty { raiders = o.raiders }
    if o.rails != 0 { rails = o.rails }
    if o.rain != 0 { rain = o.rain }
    if o.rate != 0 { rate = o.rate }
    if o.rdt != 0 { rdt = o.rdt }
    if o.red != 0 { red = o.red }
    if o.reload != 0 { reload = o.reload }
    if o.res != 0 { res = o.res }
    if o.ride != 0 { ride = o.ride }
    if o.rise != 0 { rise = o.rise }
    if o.roof != 0 { roof = o.roof }
    if o.rope != 0 { rope = o.rope }
    if o.roped { roped = true }
    if o.roping != 0 { roping = o.roping }
    if o.rot != 0 { rot = o.rot }
    if o.round != 0 { round = o.round }
    if o.run != 0 { run = o.run }
    if o.s != 0 { s = o.s }
    if o.saddle != 0 { saddle = o.saddle }
    if o.saw != 0 { saw = o.saw }
    if o.scale != 0 { scale = o.scale }
    if o.scare != 0 { scare = o.scare }
    if o.scarf != 0 { scarf = o.scarf }
    if o.seed != 0 { seed = o.seed }
    if o.sh != 0 { sh = o.sh }
    if o.shake != 0 { shake = o.shake }
    if o.shirt != 0 { shirt = o.shirt }
    if o.shootCd != 0 { shootCd = o.shootCd }
    if o.shx != 0 { shx = o.shx }
    if o.side != 0 { side = o.side }
    if o.signBg != 0 { signBg = o.signBg }
    if o.signH != 0 { signH = o.signH }
    if o.signInk != 0 { signInk = o.signInk }
    if o.signTxt != "" { signTxt = o.signTxt }
    if o.signW != 0 { signW = o.signW }
    if o.signY != 0 { signY = o.signY }
    if o.sit != 0 { sit = o.sit }
    if o.sk != 0 { sk = o.sk }
    if o.skin != 0 { skin = o.skin }
    if !o.skip.isEmpty { skip = o.skip }
    if o.__sky != nil { __sky = o.__sky }
    if o.__slot != nil { __slot = o.__slot }
    if !o.slots.isEmpty { slots = o.slots }
    if o.slow != 0 { slow = o.slow }
    if o.sn != 0 { sn = o.sn }
    if o.sniper { sniper = true }
    if o.snow != 0 { snow = o.snow }
    if o.snowCover != 0 { snowCover = o.snowCover }
    if o.sp != 0 { sp = o.sp }
    if o.spawnT != 0 { spawnT = o.spawnT }
    if o.speed != 0 { speed = o.speed }
    if o.spin != 0 { spin = o.spin }
    if o.st != 0 { st = o.st }
    if o.stache { stache = true }
    if !o.stack.isEmpty { stack = o.stack }
    if o.star != 0 { star = o.star }
    if o.started { started = true }
    if o.state != "" { state = o.state }
    if !o.steps.isEmpty { steps = o.steps }
    if o.stoneBase != 0 { stoneBase = o.stoneBase }
    if o.stopX != 0 { stopX = o.stopX }
    if o.storm != 0 { storm = o.storm }
    if o.stormT != 0 { stormT = o.stormT }
    if o.stripe != 0 { stripe = o.stripe }
    if o.stun != 0 { stun = o.stun }
    if o.sub != "" { sub = o.sub }
    if o.__summary != nil { __summary = o.__summary }
    if o.sunc != 0 { sunc = o.sunc }
    if o.sunx != 0 { sunx = o.sunx }
    if o.suny != 0 { suny = o.suny }
    if o.susp { susp = true }
    if o.sx != 0 { sx = o.sx }
    if o.sy != 0 { sy = o.sy }
    if o.t != 0 { t = o.t }
    if o.temp { temp = true }
    if !o.tg.isEmpty { tg = o.tg }
    if o.tier != 0 { tier = o.tier }
    if o.tip != "" { tip = o.tip }
    if o.tipCd != 0 { tipCd = o.tipCd }
    if o.tipT != 0 { tipT = o.tipT }
    if o.__toast != nil { __toast = o.__toast }
    if o.tod != 0 { tod = o.tod }
    if o.tool != "" { tool = o.tool }
    if o.toolCost != 0 { toolCost = o.toolCost }
    if o.top != 0 { top = o.top }
    if o.tossCd != 0 { tossCd = o.tossCd }
    if o.total != 0 { total = o.total }
    if o.town != 0 { town = o.town }
    if !o.towns.isEmpty { towns = o.towns }
    if o.__train != nil { __train = o.__train }
    if o.trainDue != 0 { trainDue = o.trainDue }
    if o.trainDueNight { trainDueNight = true }
    if o.trainNight { trainNight = true }
    if o.trainSeen { trainSeen = true }
    if o.trim != 0 { trim = o.trim }
    if o.ttT != 0 { ttT = o.ttT }
    if o.twDone { twDone = true }
    if o.__twister != nil { __twister = o.__twister }
    if o.twisterP != 0 { twisterP = o.twisterP }
    if o.__twn != nil { __twn = o.__twn }
    if o.two { two = true }
    if o.tx != 0 { tx = o.tx }
    if o.ty != 0 { ty = o.ty }
    if o.type != "" { type = o.type }
    if o.tz != 0 { tz = o.tz }
    if o.u != 0 { u = o.u }
    if o.__ufo != nil { __ufo = o.__ufo }
    if o.up != 0 { up = o.up }
    if o.upWins != 0 { upWins = o.upWins }
    if o.v != 0 { v = o.v }
    if o.vest != 0 { vest = o.vest }
    if o.vx != 0 { vx = o.vx }
    if o.vy != 0 { vy = o.vy }
    if o.w != 0 { w = o.w }
    if o.wait != 0 { wait = o.wait }
    if o.wall != 0 { wall = o.wall }
    if o.wave != 0 { wave = o.wave }
    if o.wc != 0 { wc = o.wc }
    if o.wet != 0 { wet = o.wet }
    if o.wh != 0 { wh = o.wh }
    if !o.wild.isEmpty { wild = o.wild }
    if o.win { win = true }
    if o.wind != 0 { wind = o.wind }
    if o.winded { winded = true }
    if !o.wins.isEmpty { wins = o.wins }
    if o.won { won = true }
    if o.work != 0 { work = o.work }
    if o.__wx != nil { __wx = o.__wx }
    if o.x != 0 { x = o.x }
    if o.x0 != 0 { x0 = o.x0 }
    if o.y != 0 { y = o.y }
    if o.y0 != 0 { y0 = o.y0 }
    if o.z != 0 { z = o.z }
    if o.z0 != 0 { z0 = o.z0 }
    if o.zone != 0 { zone = o.zone }
    if o.zoom != 0 { zoom = o.zoom }
  }
}
