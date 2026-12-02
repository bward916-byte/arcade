// Tries the Forest Service layers the way pull.js asks, with and without a browser-like User-Agent,
// to find out why the connection is reset.
const https = require('https');
const base = 'https://apps.fs.usda.gov/arcx/rest/services/EDW/';
const layers = ['EDW_MVUM_01/MapServer/1', 'EDW_MVUM_01/MapServer/2', 'EDW_RecreationOpportunities_01/MapServer/0'];
function get(url, ua) {
  return new Promise((resolve) => {
    const headers = { 'accept-encoding': 'identity' };
    if (ua) headers['user-agent'] = ua;
    const t = Date.now();
    const req = https.get(url, { agent: false, headers }, (res) => {
      let n = 0, head = '';
      res.on('data', (c) => { n += c.length; if (head.length < 220) head += c.toString().slice(0, 220); });
      res.on('end', () => resolve(`http ${res.statusCode} ${n} bytes ${Date.now() - t}ms  ${head.replace(/\s+/g, ' ').slice(0, 200)}`));
      res.on('error', (e) => resolve('stream error ' + e.message));
    });
    req.setTimeout(90000, () => req.destroy(new Error('timed out')));
    req.on('error', (e) => resolve('ERROR ' + e.message + ` after ${Date.now() - t}ms`));
  });
}
(async () => {
  for (const l of layers) {
    const u = base + l;
    console.log('\n## ' + l);
    const q = (extra) => u + '/query?' + new URLSearchParams(Object.assign({ where: '1=1', outFields: '*', returnGeometry: 'true', outSR: '4326', geometryPrecision: '6', f: 'geojson' }, extra));
    const tests = {
      'layer info': u + '?f=json',
      'count': u + '/query?where=1%3D1&returnCountOnly=true&f=json',
      'page like pull.js (OBJECTID, 1000)': q({ orderByFields: 'OBJECTID', resultOffset: '0', resultRecordCount: '1000' }),
      'small page (100)': q({ orderByFields: 'OBJECTID', resultOffset: '0', resultRecordCount: '100' }),
      'json not geojson (100)': q({ orderByFields: 'OBJECTID', resultOffset: '0', resultRecordCount: '100', f: 'json' }),
    };
    for (const [name, url] of Object.entries(tests)) {
      for (const ua of [null, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)']) {
        console.log(`  ${name.padEnd(36)} ${ua ? 'browser UA' : 'no UA     '}  ${await get(url, ua)}`);
      }
    }
  }
})();
