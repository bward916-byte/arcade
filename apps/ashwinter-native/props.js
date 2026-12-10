// Paints the web game's furniture into Art/*.png with the web game's own drawing code (run: node props.js, needs Playwright).
// Each piece is drawn on its own with the floor under its middle at the origin, trimmed, at 3x; manifest.json gives sizes for Props.swift.
const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const OUT = process.argv[2] || require('path').resolve(__dirname, 'Art');
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 852, height: 393 } });
  p.on('pageerror', e => console.log('ERR', e.message));
  await p.goto('file://' + require('path').resolve(__dirname, '../../ashwinter/index.html') + '?hero=0'); await p.waitForTimeout(1200);
  const res = await p.evaluate(() => {
    newGame('ash'); UI.modal = null;
    const S = 3, out = {};
    const world = { fy2y: () => 0, spotById: () => null, rooms: [] };
    function paint(name, fn) {
      const cw = 360, ch = 300, cv = document.createElement('canvas'); cv.width = cw * S; cv.height = ch * S;
      const g = cv.getContext('2d'); const keep = ctx; ctx = g; ctx.setTransform(S, 0, 0, S, (cw / 2) * S, (ch - 20) * S);
      try { fn(); } catch (e) { ctx = keep; return 'error ' + e.message; } ctx = keep;
      const d = g.getImageData(0, 0, cv.width, cv.height).data; let x0 = cv.width, y0 = cv.height, x1 = -1, y1 = -1;
      for (let y = 0; y < cv.height; y++) for (let x = 0; x < cv.width; x++) if (d[(y * cv.width + x) * 4 + 3] > 8) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
      if (x1 < 0) return 'empty';
      const t = document.createElement('canvas'); t.width = x1 - x0 + 1; t.height = y1 - y0 + 1; t.getContext('2d').drawImage(cv, -x0, -y0);
      out[name] = { png: t.toDataURL('image/png'), w: t.width / S, h: t.height / S, ax: ((cw / 2) * S - x0) / S, ay: ((ch - 20) * S - y0) / S };   // ax, ay: where the origin (the floor, the middle) is in the picture, from its top-left
      return 'ok';
    }
    const log = {};
    for (const t of ['sofa', 'table', 'shelf', 'bookcase', 'cabinet', 'medcab', 'fridge', 'counter', 'garshelf', 'storeshelf', 'dresser', 'bedframe', 'tub', 'sink', 'desk', 'crates', 'bench', 'boiler'])
      log[t] = paint('prop_' + t, () => drawProp(world, { t, x: 0, f: 0 }, false));
    G.built = { stove: 1, collector: 1, radio: 1, bed: 1 };
    for (const [t, id, act] of [['stove', 'stove', true], ['stove', 'stove', false], ['radio', 'radio'], ['bed', 'bed2'], ['collector', 'collector']]) {
      const nm = 'st_' + t + (t === 'stove' ? (act ? '_lit' : '_cold') : '');
      if (t === 'stove' && !act) { G.flags.fire = 0; } else { G.flags.fire = 8; }
      log[nm] = paint(nm, () => drawStation(world, { type: t, id, x: 0, f: 0, active: act }, false)); }
    for (const kind of ['under', 'closet', 'crate', 'curtain', 'behind', 'shadow']) log['hide_' + kind] = paint('hide_' + kind, () => drawHide(world, { kind, x: 0, f: 0 }));
    // what hangs on or is marked on the walls (DECO_KINDS): three of each, drawn with different seeds
    for (const t of ['poster', 'graffiti', 'wires', 'stain', 'soot', 'peel', 'frame', 'clock', 'sign', 'tires', 'cross', 'rail', 'chalk', 'board', 'stencil', 'map', 'cage', 'litter'])
      for (let v = 0; v < 3; v++) log['deco_' + t + v] = paint('deco_' + t + v, () => drawDeco(world, { f: 0, x: 0, t, s: 0.13 + v * 0.29, n: 2 + v * 3 }));
    // things that dress a room, as the web game makes them (lit from the upper left, darker toward the floor, grain, a soft edge): saved at 2x
    const dress = {};
    for (const [t, A] of Object.entries(DRESS_ART)) { if (!Array.isArray(A) || typeof A[2] !== 'function') continue; DSPR_ST.n = 0; DSPR.clear && DSPR.clear(); A.anim = false
      let e = null; try { e = dressSprite(t, 7, 1, A[1]); } catch (err) { log['dress_' + t] = 'error ' + err.message; continue }
      if (!e || e.bad || !e.cv) { log['dress_' + t] = 'none'; continue }
      dress['dress_' + t] = { png: e.cv.toDataURL('image/png'), w: e.w, h: e.h, ax: -e.x, ay: -e.y, kind: A[1] }; log['dress_' + t] = 'ok' }
    for (const t of Object.keys(STREET_ART)) log['street_' + t] = paint('street_' + t, () => drawStreetProp(t, 0, 0, 11));
    for (const [i, c] of ['#5a4a44', '#4f5a66', '#6a5f4a', '#5a3f3a'].entries()) log['car_' + i] = paint('car_' + i, () => drawCarAt(0, 0, 0.6, 20 + i, c, false));
    log.car_burnt = paint('car_burnt', () => drawCarAt(0, 0, 0.6, 33, '#5a4a44', true));
    log.drum = paint('drum', () => drawDrumAt(0, 0, 5));
    return { log, out, dress, sets: DRESS_SETS, decoSets: DECO_KINDS, hideSets: HIDE_KINDS };
  });
  console.log(JSON.stringify(res.log));
  const man = {};
  for (const [k, v] of Object.entries(res.out)) { fs.writeFileSync(OUT + '/' + k + '@3x.png', Buffer.from(v.png.split(',')[1], 'base64')); man[k] = { w: +v.w.toFixed(2), h: +v.h.toFixed(2), ax: +v.ax.toFixed(2), ay: +v.ay.toFixed(2) }; }
  for (const [k, v] of Object.entries(res.dress)) { fs.writeFileSync(OUT + '/' + k + '@2x.png', Buffer.from(v.png.split(',')[1], 'base64')); man[k] = { w: +v.w.toFixed(2), h: +v.h.toFixed(2), ax: +v.ax.toFixed(2), ay: +v.ay.toFixed(2), kind: v.kind }; }
  fs.writeFileSync(OUT + '/manifest.json', JSON.stringify(man, null, 1));
  fs.writeFileSync(OUT + '/sets.json', JSON.stringify({ dress: res.sets, deco: res.decoSets, hide: res.hideSets }, null, 1));
  await b.close();
})();
