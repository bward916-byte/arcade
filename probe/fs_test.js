// Finds why New Jersey pages fail past about 2.75 million.
const https = require('https');
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)';
const L = 'https://services2.arcgis.com/XVOqAjTOJ5P6ngMu/ArcGIS/rest/services/Parcels_Composite_NJ_WM/FeatureServer/0';
function get(url) {
  return new Promise((resolve) => {
    const t = Date.now();
    https.get(url, { agent: false, headers: { 'user-agent': UA } }, (res) => {
      let b = ''; res.on('data', (c) => (b += c)); res.on('end', () => resolve({ code: res.statusCode, b, ms: Date.now() - t }));
    }).on('error', (e) => resolve({ code: 'ERR ' + e.message, b: '', ms: 0 }));
  });
}
const q = (p) => L + '/query?' + new URLSearchParams(Object.assign({ where: '1=1', outFields: '*', returnGeometry: 'true', outSR: '4326', geometryPrecision: '6', f: 'geojson' }, p));
const sum = (r) => { if (r.b.startsWith('{"type"')) { const d = JSON.parse(r.b); return `ok ${d.features.length} feats ${(r.b.length/1e6).toFixed(1)}MB ${r.ms}ms ids ${d.features[0]?.id}..${d.features.at(-1)?.id}`; } return `${r.code} ${r.ms}ms ${r.b.slice(0, 160)}`; };
(async () => {
  const info = JSON.parse((await get(L + '?f=json')).b);
  console.log('oid', info.objectIdField, 'max', info.maxRecordCount, 'formats', info.supportedQueryFormats, 'adv', JSON.stringify(info.advancedQueryCapabilities || {}).slice(0, 300));
  const oid = info.objectIdField;
  const stats = await get(L + '/query?' + new URLSearchParams({ where: '1=1', outStatistics: JSON.stringify([{ statisticType: 'min', onStatisticField: oid, outStatisticFieldName: 'lo' }, { statisticType: 'max', onStatisticField: oid, outStatisticFieldName: 'hi' }]), f: 'json' }));
  console.log('oid range', stats.b.slice(0, 200));
  for (const off of [2700000, 2750000, 2760000, 2780000, 2800000, 3000000, 3400000]) {
    for (const n of [2000, 500]) {
      console.log(`offset ${off} n ${n}: ` + sum(await get(q({ orderByFields: oid, resultOffset: String(off), resultRecordCount: String(n) }))));
    }
  }
  // the same rows asked for by id range instead of offset
  const lastOk = await get(q({ orderByFields: oid, resultOffset: '2748000', resultRecordCount: '1', outFields: oid, returnGeometry: 'false' }));
  console.log('id at 2748000: ' + lastOk.b.slice(0, 200));
  try {
    const id = JSON.parse(lastOk.b).features[0].id;
    for (const n of [2000, 500]) console.log(`where ${oid}>${id} n ${n}: ` + sum(await get(q({ where: `${oid}>${id}`, orderByFields: oid, resultRecordCount: String(n) }))));
  } catch (e) { console.log('no id', e.message); }
})();
