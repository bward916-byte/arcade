// Tries replacement addresses for the parcel sources that failed.
const https = require('https');
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)';
function get(url) { return new Promise((r) => { const t = Date.now(); const req = https.get(url, { agent: false, headers: { 'user-agent': UA } }, (res) => { let b = ''; res.on('data', (c) => (b += c)); res.on('end', () => r({ code: res.statusCode, b, ms: Date.now() - t })); }); req.setTimeout(90000, () => req.destroy(new Error('timeout'))); req.on('error', (e) => r({ code: 'ERR ' + e.message, b: '', ms: Date.now() - t })); }); }
const S = {
  florida_fdacs: 'https://gis.fdacs.gov/mapping/rest/services/GIO_Parcels_for_OAWP_Optimized/FeatureServer',
  florida_fdor_landuse: 'https://services.arcgis.com/04HiymDgLlsbhaV4/ArcGIS/rest/services/FL_Statewide_LandUse_FDOR_2025/FeatureServer',
  maryland_mdgeodata: 'https://mdgeodata.md.gov/imap/rest/services/PlanningCadastre/MD_ParcelBoundaries/MapServer/0',
  new_york_geohub: 'https://nysgeohub.ny.gov/arcgis/rest/services/Parcels/NYS_Tax_Parcels_Public/FeatureServer/1',
  massachusetts_cvi: 'https://services1.arcgis.com/B4MnusZHL3vmqU3t/ArcGIS/rest/services/TaxParcels_CVI/FeatureServer',
};
const short = (r) => `${r.code} ${r.ms}ms ${r.b.replace(/\s+/g, ' ').slice(0, 220)}`;
(async () => {
  for (const [name, url0] of Object.entries(S)) {
    console.log('\n## ' + name + '  ' + url0);
    let url = url0;
    const i = await get(url + '?f=json');
    let d; try { d = JSON.parse(i.b); } catch (e) { console.log('  info: ' + short(i)); continue; }
    if (d.error) { console.log('  info error: ' + JSON.stringify(d.error).slice(0, 200)); continue; }
    if (d.layers && !d.fields) {
      console.log('  layers: ' + d.layers.map((l) => `${l.id}:${l.name}[${(l.geometryType || '').replace('esriGeometry', '')}]`).join(', '));
      const l = d.layers.find((x) => /Polygon/.test(x.geometryType || '')) || d.layers[0];
      url += '/' + l.id; d = JSON.parse((await get(url + '?f=json')).b);
    }
    const oid = d.objectIdField || (d.fields || []).find((f) => f.type === 'esriFieldTypeOID')?.name;
    console.log(`  LAYER ${d.name} max=${d.maxRecordCount} formats=${d.supportedQueryFormats} oid=${oid}`);
    console.log('  fields: ' + (d.fields || []).map((f) => f.name).slice(0, 40).join(', '));
    console.log('  count: ' + short(await get(url + '/query?where=1%3D1&returnCountOnly=true&f=json')));
    const p = await get(url + '/query?' + new URLSearchParams({ where: `${oid} > 0`, outFields: '*', outSR: '4326', orderByFields: oid, resultRecordCount: '5', f: 'geojson' }));
    console.log('  page by id: ' + short(p));
  }
})();
