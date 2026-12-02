const https = require('https');
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)';
const L = 'https://services2.arcgis.com/XVOqAjTOJ5P6ngMu/ArcGIS/rest/services/Parcels_Composite_NJ_WM/FeatureServer/0';
function get(url) { return new Promise((r) => { const t = Date.now(); https.get(url, { agent: false, headers: { 'user-agent': UA } }, (res) => { let b = ''; res.on('data', (c) => (b += c)); res.on('end', () => r({ b, ms: Date.now() - t })); }).on('error', (e) => r({ b: 'ERR ' + e.message, ms: 0 })); }); }
const q = (p) => L + '/query?' + new URLSearchParams(Object.assign({ outFields: '*', returnGeometry: 'true', outSR: '4326', geometryPrecision: '6', f: 'geojson', orderByFields: 'OBJECTID', resultRecordCount: '2000' }, p));
const sum = (r) => { if (r.b.startsWith('{"type"')) { const d = JSON.parse(r.b); return `ok ${d.features.length} feats ${r.ms}ms ids ${d.features[0]?.id}..${d.features.at(-1)?.id}`; } return `${r.ms}ms ${r.b.slice(0, 140)}`; };
(async () => {
  for (const id of [2748000, 2780000, 3000000, 3400000, 3480000]) console.log(`where OBJECTID>${id}: ` + sum(await get(q({ where: `OBJECTID>${id}` }))));
})();
