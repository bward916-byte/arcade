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
    for (const kind of ['under', 'closet', 'crate']) log['hide_' + kind] = paint('hide_' + kind, () => drawHide(world, { kind, x: 0, f: 0 }));
    return { log, out };
  });
  console.log(JSON.stringify(res.log));
  const man = {};
  for (const [k, v] of Object.entries(res.out)) { fs.writeFileSync(OUT + '/' + k + '@3x.png', Buffer.from(v.png.split(',')[1], 'base64')); man[k] = { w: +v.w.toFixed(2), h: +v.h.toFixed(2), ax: +v.ax.toFixed(2), ay: +v.ay.toFixed(2) }; }
  fs.writeFileSync(OUT + '/manifest.json', JSON.stringify(man, null, 1));
  await b.close();
})();
