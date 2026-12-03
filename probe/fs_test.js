const https = require('https');
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)';
const L = 'https://mdgeodata.md.gov/imap/rest/services/PlanningCadastre/MD_ParcelBoundaries/MapServer/0';
function get(url) { return new Promise((r) => { https.get(url, { agent: false, headers: { 'user-agent': UA } }, (res) => { let b = ''; res.on('data', (c) => (b += c)); res.on('end', () => r(b)); }).on('error', (e) => r('ERR ' + e.message)); }); }
(async () => {
  const d = JSON.parse(await get(L + '?f=json'));
  console.log('fields: ' + d.fields.map((f) => f.name).join(', '));
  const s = JSON.parse(await get(L + '/query?where=1%3D1&outFields=*&resultRecordCount=2&returnGeometry=false&f=json'));
  console.log(JSON.stringify(s.features.map((f) => f.attributes)).slice(0, 1500));
})();
