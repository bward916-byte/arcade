// Tables the transpiler cannot work out for itself.
module.exports = {
  RENAME: {}, PROPRENAME: {},
  FIELD: { boss: 'B', bossT: 'R', hit: 'M',  fn: 'F', l: 'N',  rider: 'Frider',  cx: 'N', s: 'N', msg: 'S',  body: 'F',  posts: '[N]',  tools: 'M', payM: 'M', pay: 'N', inc: 'M', income: 'M', x: 'N', y: 'N', tx: 'N', ty: 'N', lvl: 'N', hp: 'N', max: 'N', ammo: 'N', boltX: 'N', train: 'R', town: 'N', kind: 'S', id: 'N', key: 'S', k: 'S', type: 'S', top: 'N', bot: 'N', sunc: 'N', cow: 'R', done: 'F', cv: 'V', hide: 'R', duel: 'R', twister: 'R', cost: '[N]', gatP: '[N]' },
  FNRET: { uiGal: 'void', keys: '[S]', puffSpr: 'V',  riderOn: 'Frider',  audioMute: 'void',  readSave: 'B', save: 'void', hideAll: 'void', gunRect: 'void', audioStart: 'void', tone: 'void', burst: 'void', bedSet: 'void', afterReal: 'void', uiCine: 'void',  mixc: 'N', mixh: 'N', shade: 'N', rgba: 'N', hash: 'N', rnd: 'N', clamp: 'N', lerp: 'N', sm: 'N', mkc: 'V', pic: 'V', drawBack: 'B', drawCard: 'B' },
  GLOB: { NOXY: 'N',  SAFE_L: 'N', SAFE_R: 'N',  A: 'AudioState',  T: 'R', G: 'R', P: 'R', V: 'R', SK: 'R', DEF: 'R', TOWNS: '[R]', BKEYS: '[S]', X: 'X', C: 'V', NEAR: 'R', TITLE_T: 'R', W: 'N', H: 'N', S: 'N', DPR: 'N', GY: 'N', HIDEX: 'N', TAU: 'N' },
  PARAMS: { flyCoin: { done: 'F' }, deputyPost: { list: '[R]' },  after: { fn: 'F' },  renderView: { wcv: 'V', wxx: 'X' }, drawHen: { peck: 'B', run: 'B' },  arm: { hold: 'Fn3' }, porch: { posts: '[N]' }, porch0: { posts: '[N]' }, planks: { vert: 'B' }, planks0: { vert: 'B' } }, PARAMSW: {}, PNAME: { c: 'X', K: 'C:Kit' }, PFORCE: { c: 'X', K: 'C:Kit', cx: 'N' }, CLOSUREP: {}, KEYRET: {},
  NEW: {}, NEWMAP: {}, CALLMAP: {},
  SKIP: new Set('lastT_ SAVEKEY saveData save readSave loadSave $ hideAll gunRect showTitle startFromTitle openPause closePause openMap showWon wire KEYS onResize boot C X W H DPR S GY resize A audioStart bedSet tone burst TAU clamp lerp sm hash rnd pick hex mixc mixh shade rgba mkc'.split(' ')), CLOSUREVAR: new Set(), VART: { dirtTile: 'V', cloudSpr: '[[V]]',  CARLEN: 'M', PUFF: 'CM' }, LOCALT: { 'makeClouds.set': '[V]',  'dawn.inc': 'M',  'drawPerson.hold': 'Fn3',  'makeTitle.lv': 'M' },
  KEYED: new Set(['hall', 'store', 'sheriff', 'wallW', 'wallE', 'saloon', 'ranch', 'smith', 'towerW', 'towerE', 'stable', 'bank', 'church', 'mansion', 'station']),
  NOFIELD: new Set(['mk', 'assign', 'has', 'remove', 'getContext', 'width', 'height', 'addColorStop', 'data']),
  TYPES: { Fn3: { sw: '((Double, Double, Double) -> Void)?', arity: 3 }, Frider: { sw: '((Ctx, Double, Double) -> Void)?', arity: 3, ptypes: ['X', 'N', 'N'] } },
  FARITY: { body: 4 },
  EXTRA: { pmode: 'S' },
  FTYPE: { body: '(Double, Double, Double, Double) -> Void' }, FDEF: { body: '{ _, _, _, _ in }' }, ALLDEF: new Set(),
  CLASSLIT: new Set(['SFX', 'PAINT', 'DETAIL']), CLASSFN: { bx: 'Kit' }, DISPATCH: new Set(['PAINT_T', 'DETAIL_T']),
};
