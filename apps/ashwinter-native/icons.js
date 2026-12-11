// The web game's own icons (items, gear, actions) painted into Art/ic_<name>@3x.png with its drawing code (run: node icons.js).
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
(async () => {
  const OUT = process.argv[2] || path.resolve(__dirname, 'Art');
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 852, height: 393 } }); p.on('pageerror', e => console.log('ERR', e.message));
  await p.goto('file://' + path.resolve(__dirname, '../../ashwinter/index.html') + '?hero=0'); await p.waitForTimeout(1200);
  const res = await p.evaluate(() => { newGame('ash'); UI.modal = null; const out = {}, S = 3, B = 40;
    const names = ['alert', 'ammo', 'arrow', 'back', 'backpack', 'bandage', 'bat', 'bed', 'bench', 'board', 'books', 'canned', 'check', 'clock', 'close', 'cloth', 'cold', 'collector', 'cook', 'craft', 'crowbar', 'cutters', 'dead', 'eat', 'exit', 'eye', 'eyeOff', 'ff', 'fight', 'fire', 'fuel', 'guard', 'heal', 'heart', 'hide', 'hideSpot', 'home', 'hungry', 'hurt', 'infected', 'key', 'knife', 'lock', 'lockpick', 'meal', 'meds', 'moon', 'parts', 'people', 'pin', 'pistol', 'play', 'plus', 'radio', 'rain', 'raw', 'repair', 'rifle', 'run', 'sad', 'scrap', 'search', 'shove', 'shovel', 'sleep', 'sneak', 'stove', 'sun', 'throw', 'tired', 'trade', 'trap', 'water', 'wood', 'valve', 'antibiotics', 'flue', 'filter', 'letter', 'seeds', 'atlas', 'batteries']
      .concat(Object.keys(ITEMS).filter(k => k.startsWith('g_')));
    for (const n of names) { const cv = document.createElement('canvas'); cv.width = B * S; cv.height = B * S; const g = cv.getContext('2d'), keep = ctx; ctx = g; ctx.setTransform(S, 0, 0, S, B / 2 * S, B / 2 * S);
      try { drawIcon(n, 0, 0, 32); } catch (e) { ctx = keep; continue; } ctx = keep; out[n] = cv.toDataURL('image/png'); }
    return out; });
  for (const [n, d] of Object.entries(res)) fs.writeFileSync(path.join(OUT, 'ic_' + n + '@3x.png'), Buffer.from(d.split(',')[1], 'base64'));
  console.log(Object.keys(res).length, 'icons', Object.keys(res).filter(k => k.startsWith('g_')).join(' ')); await b.close();
})();
