// Captures the web game's 3D people as frames, with the web game's own figure code (run: node heroes.js, needs Playwright).
// One sheet per look in Art/hero_<look>.png, every sheet the same grid; heroes.json lists the poses (first frame, count).
// Usage: node heroes.js [outDir] [onlyLook]
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const S = 2.5, CW = 64, CH = 88, OX = 32, OY = 84, COLS = 12, LX = 36, LY = 48;   // lying poses are captured stood on end, their ground point at (LX, LY)   // cell in web units; the feet stand at (OX, OY) from the cell's top-left
// pose name, web pose, speed (units/s), frames, steps between frames (0: find one stride and spread the frames over it), extra, set-up
const POSES = [
  ['idle', 'idle', 0, 4, 12, {}], ['walk', 'walk', 1.3, 8, 0, {}], ['run', 'run', 4.6, 8, 0, {}], ['sneak', 'crouch', 0.8, 8, 0, {}], ['sneakidle', 'crouch', 0, 1, 1, {}],
  ['search', 'search', 0, 6, 9, {}], ['searchlow', 'search', 0, 6, 9, {}, 'low'], ['dig', 'dig', 0, 8, 4, {}], ['hammer', 'hammer', 0, 8, 3, {}], ['cook', 'cook', 0, 6, 6, {}],
  ['sit', 'sit', 0, 1, 1, {}], ['warm', 'warm', 0, 4, 8, {}], ['sleep', 'sleep', 0, 1, 1, {}], ['climb', 'climb', 0, 8, 3, {}, 'climb'],
  ['bat', 'guard', 0, 1, 1, { weapon: 'bat' }], ['knife', 'guard', 0, 1, 1, { weapon: 'knife' }], ['pistol', 'aimGun', 0, 1, 1, { weapon: 'pistol' }], ['rifle', 'aimGun', 0, 1, 1, { weapon: 'rifle' }],
  ['swing', 'attack', 0, 6, 2, { weapon: 'bat' }, 'strike'], ['stab', 'attack', 0, 5, 2, { weapon: 'knife', style: 'stab' }, 'strike'], ['punch', 'attack', 0, 5, 2, {}, 'strike'],
  ['dead', 'dead', 0, 1, 1, {}, 'dead']
];
(async () => {
  const OUT = process.argv[2] || path.resolve(__dirname, 'Art'), only = process.argv[3] || '', onlyPose = process.argv[4] || '';   // a pose name here captures just that pose, each in its own cell, the rest left empty
  const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await b.newPage({ viewport: { width: 852, height: 393 } }); p.on('pageerror', e => console.log('ERR', e.message));
  await p.goto('file://' + path.resolve(__dirname, '../../ashwinter/index.html')); await p.waitForTimeout(4000);
  const SETUP = "\n    window.requestAnimationFrame = () => 0;   // the game's own loop stops here, so nothing else touches the figures between captures\n    newGame('ash'); UI.modal = null; G.inv.shovel = 1; EXTRAS.shadows = false; breathFx = () => {};\n    const L = {}, T = n => Object.assign(makeSurvivor(SURVIVOR_TEMPLATES.find(t => t.name === n), 0), { scale: 1 });\n    for (const n of ['Dale', 'Noor', 'Teo', 'Ines', 'Marcus']) { L[n.toLowerCase()] = T(n); L[n.toLowerCase() + '_a'] = Object.assign(T(n), { gear: { vest: { id: 'kevlar', w: 0 }, head: { id: 'helmet', w: 0 } } }) }\n    L.asha = { name: 'Asha', seed: 'asha3', alive: true, scale: 1, hairStyle: 'long' };\n    for (let k = 0; k < 10; k++) L['s' + k] = { drifter: true, folk: true, name: 'folk' + k * 7, alive: true, scale: 1 };\n    const rr = mulberry(77); for (let k = 0; k < 6; k++) { const z = makeZombie(0, 0, rr); z.scale = 1; L['r' + k] = z; }\n    for (let k = 0; k < 2; k++) L['g' + k] = { name: 'guard' + k, seed: 'g' + k, alive: true, scale: 1, coat: ['#4a5038', '#3e4632'][k], pants: '#33382c', gear: { vest: { id: 'plate', w: 0 }, head: { id: 'helmet', w: 0 }, boots: { id: 'combat', w: 0 } } };\n     window.__L = L;";
  await p.evaluate(SETUP); const looks = await p.evaluate(() => Object.keys(window.__L));
  const idx = {}; let at = 0; for (const q of POSES) { idx[q[0]] = [at, q[3]]; at += q[3]; }
  fs.writeFileSync(path.join(__dirname, 'heroes.json'), JSON.stringify({ cell: [CW, CH], origin: [OX, OY], lying: [LX, LY], cols: COLS, scale: S, frames: at, poses: idx, looks }, null, 1));
  for (const look of looks) { if (only && look !== only) continue;
    await p.reload(); await p.waitForTimeout(3500);
    const r = await p.evaluate(({ look, POSES, S, CW, CH, OX, OY, COLS, SETUP, LX, LY, onlyPose }) => { eval(SETUP);
      const total = POSES.reduce((n, q) => n + q[3], 0), rows = Math.ceil(total / COLS), P = HERO.ppu, log = [];
      const cv = document.createElement('canvas'); cv.width = CW * S * COLS; cv.height = CH * S * rows; const g = cv.getContext('2d');
      const tmp = document.createElement('canvas'); tmp.width = CW * S; tmp.height = CH * S; const tg = tmp.getContext('2d'), keep = ctx; let n = 0;
      const small = document.createElement('canvas'); small.width = 32; small.height = 44; const sg = small.getContext('2d');
      const sig = () => { sg.clearRect(0, 0, 32, 44); sg.drawImage(tmp, 0, 0, 32, 44); return sg.getImageData(0, 0, 32, 44).data; };
      const put = () => { g.drawImage(tmp, (n % COLS) * CW * S, Math.floor(n / COLS) * CH * S); n++; };
      for (const [name, pose, sp, cnt, gap, ex, setup] of POSES) { if (onlyPose && name !== onlyPose) { n += cnt; continue; }
        const a = Object.assign({}, window.__L[look]); a.x = 0; a.y = 0; a.facing = 1; a.alive = setup !== 'dead'; a.hurtT = 0; const lying = name === 'dead' || name === 'sleep'; if (setup === 'low') a.searchLow = true; if (a.zombie && ex.weapon) a.wpn = ex.weapon;
        const step = (ps) => { _T += 1 / 30; a.x += sp * P / 30; 
          tg.setTransform(1, 0, 0, 1, 0, 0); tg.clearRect(0, 0, tmp.width, tmp.height); if (lying) tg.setTransform(0, -S, S, 0, LX * S, LY * S); else tg.setTransform(S, 0, 0, S, (OX - a.x) * S, (OY - a.y) * S); ctx = tg;
          try { drawPerson(a, ps || pose, _T, ex); } catch (e) { if (log.length < 4) log.push(name + ': ' + e.message); } ctx = keep; };
        if (setup === 'climb') { for (let k = 0; k < 20; k++) step(); for (let f = 0; f < cnt; f++) { a.climbPh = f / cnt; for (let k = 0; k < 3; k++) step(); put(); } continue; }   // hand over hand: the web game drives the climb by how far up the rung they are
        if (setup === 'strike') { for (let k = 0; k < 30; k++) step('idle'); for (let f = 0; f < cnt; f++) { for (let k = 0; k < gap; k++) step(); put(); } continue; }
        for (let k = 0; k < 45; k++) step();
        if (gap === 0) {   // one stride: step on until the picture comes back to where it started, then take the frames evenly from that span
          const frames = [], sigs = []; for (let k = 0; k < 44; k++) { step(); const c = document.createElement('canvas'); c.width = tmp.width; c.height = tmp.height; c.getContext('2d').drawImage(tmp, 0, 0); frames.push(c); sigs.push(sig()); }
          let best = 16, bd = 1e18; for (let k = 10; k < 44; k++) { let d = 0; for (let i = 3; i < sigs[0].length; i += 4) d += Math.abs(sigs[k][i] - sigs[0][i]); if (d < bd) { bd = d; best = k; } }
          for (let f = 0; f < cnt; f++) { tg.setTransform(1, 0, 0, 1, 0, 0); tg.clearRect(0, 0, tmp.width, tmp.height); tg.drawImage(frames[Math.round(f * best / cnt)], 0, 0); put(); } log.push(name + ' stride ' + best);
        } else for (let f = 0; f < cnt; f++) { for (let k = 0; k < gap; k++) step(); put(); }
      }
      return { png: cv.toDataURL('image/png'), log };
    }, { look, POSES, S, CW, CH, OX, OY, COLS, SETUP, LX, LY, onlyPose });
    fs.writeFileSync(path.join(OUT, 'hero_' + look + '.png'), Buffer.from(r.png.split(',')[1], 'base64')); console.log(look, r.log.join(' | '));
  }
  await b.close();
})();
