// Tries the remaining parcel sources the way pull.js now asks (with a browser name).
const https = require('https');
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)';
function get(url) {
  return new Promise((resolve) => {
    const t = Date.now();
    const req = https.get(url, { agent: false, headers: { 'accept-encoding': 'identity', 'user-agent': UA } }, (res) => {
      let n = 0, head = '';
      res.on('data', (c) => { n += c.length; if (head.length < 400) head += c.toString().slice(0, 400); });
      res.on('end', () => resolve({ code: res.statusCode, n, ms: Date.now() - t, head }));
      res.on('error', (e) => resolve({ code: 'stream ' + e.message, n, head: '' }));
    });
    req.setTimeout(60000, () => req.destroy(new Error('timed out')));
    req.on('error', (e) => resolve({ code: 'ERROR ' + e.message, n: 0, head: '' }));
  });
}
const S = {
  florida: 'https://gis.fdot.gov/arcgis/rest/services/Parcels/FeatureServer',
  maryland: 'https://geodata.md.gov/imap/rest/services/PlanningCadastre/MD_ParcelBoundaries/MapServer/0',
  new_york: 'https://gisservices.its.ny.gov/arcgis/rest/services/NYS_Tax_Parcels_Public/FeatureServer/1',
  new_york_svc: 'https://gisservices.its.ny.gov/arcgis/rest/services/NYS_Tax_Parcels_Public/FeatureServer',
  connecticut: 'https://services3.arcgis.com/3FL1kr7L4LvwA2Kb/ArcGIS/rest/services/Connecticut_CAMA_and_Parcel_Layer/FeatureServer',
  delaware: 'https://hosting.firstmap.delaware.gov/hosting/rest/services/PlanningCadastre/DE_StateParcels_SP_Public/FeatureServer/0',
  ma_root: 'https://services1.arcgis.com/hGdibHYSPO59RG1h/ArcGIS/rest/services',
};
const short = (r) => `${r.code} ${r.n}b ${r.ms || ''}ms ${r.head.replace(/\s+/g, ' ').slice(0, 300)}`;
(async () => {
  for (const [name, url] of Object.entries(S)) {
    console.log('\n## ' + name);
    const info = await get(url + '?f=json');
    console.log('  info: ' + short(info));
    if (name === 'ma_root') {
      try { const d = JSON.parse(info.head.length >= 400 ? (await getFull(url + '?f=json')) : info.head); } catch (e) {}
      continue;
    }
    let layer = url;
    try {
      const d = JSON.parse(await getFull(url + '?f=json'));
      if (d.layers) { const l = d.layers.find((x) => /parcel|tax/i.test(x.name) && /Polygon/.test(x.geometryType || '')) || d.layers[0]; layer = url + '/' + l.id; console.log('  using layer ' + l.id + ' ' + l.name); }
      else console.log(`  formats=${d.supportedQueryFormats} max=${d.maxRecordCount} oid=${d.objectIdField}`);
    } catch (e) { console.log('  info not json'); }
    console.log('  count: ' + short(await get(layer + '/query?where=1%3D1&returnCountOnly=true&f=json')));
    console.log('  page:  ' + short(await get(layer + '/query?where=1%3D1&outFields=*&outSR=4326&resultOffset=0&resultRecordCount=5&f=geojson')));
  }
  const root = JSON.parse(await getFull(S.ma_root + '?f=json'));
  console.log('\n## MassGIS services with parcel/tax in the name:');
  for (const s of root.services || []) if (/par|tax|assess|l3/i.test(s.name)) console.log('  ' + s.name + ' (' + s.type + ')');
})();
function getFull(url) {
  return new Promise((resolve) => {
    https.get(url, { agent: false, headers: { 'user-agent': UA } }, (res) => { let b = ''; res.on('data', (c) => (b += c)); res.on('end', () => resolve(b)); }).on('error', () => resolve(''));
  });
}
