# Asks each map service what it holds, so the layer list is built from what the servers say.
import json, sys, urllib.request, urllib.parse, concurrent.futures as cf
HEADERS = {"User-Agent": "TrailLog-layer-build/1.0"}

def get(url, timeout=45):
    req = urllib.request.Request(url, headers={"User-Agent": "TrailLog-layer-build/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.status, r.read(600000).decode("utf-8", "replace")

def probe(name, url):
    out = [f"## {name}  {url}"]
    if "f=image" in url:
        try:
            req = urllib.request.Request(url, headers=HEADERS)
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
                out.append(f"  image http {r.status} {r.headers.get('Content-Type')} {len(data)} bytes")
                if data[:4] == b"\x89PNG" or data[:2] == b"\xff\xd8": open(f"{sys.argv[2]}/{name}.png", "wb").write(data)
                else: out.append("  body: " + data[:300].decode("utf-8", "replace"))
        except Exception as e:
            out.append(f"  FAILED {type(e).__name__}: {str(e)[:200]}")
        return "\n".join(out)
    try:
        u = url if "?" in url else url + "?f=json"
        status, text = get(u)
        try: d = json.loads(text)
        except Exception:
            import re
            out.append(f"  http {status}, not json: {text[:160].strip()!r}")
            names = re.findall(r"<Name>([^<]+)</Name>", text)
            if names: out.append("  names: " + ", ".join(names[:80]))
            return "\n".join(out)
        if "error" in d: out.append(f"  ERROR {json.dumps(d['error'])[:200]}"); return "\n".join(out)
        if "count" in d: out.append(f"  count: {d['count']}")
        if "resultCount" in d: out.append("  apps: " + " | ".join(f"{r.get('trackName')} ({r.get('sellerName')})" for r in d.get("results", [])[:8])[:900])
        if d.get("features") is not None:
            if any("geometry" in f for f in d["features"]) or "geometryType" in d: out.append(f"  without a shape: {sum(1 for f in d['features'] if not (f.get('geometry') or {}).get('paths'))} of {len(d['features'])}")
            if d["features"]: out.append("  first geometry: " + json.dumps(d["features"][0].get("geometry"))[:200] + " | keys " + str(list(d.keys()))[:200] + " | next " + str([l.get("href") for l in d.get("links", []) if l.get("rel") == "next"])[:300])
            out.append(f"  {len(d['features'])} features: " + json.dumps([f.get("attributes") or f.get("properties") for f in d["features"][:40]])[:3500])
        if "services" in d or "folders" in d:
            out.append("  folders: " + ", ".join(d.get("folders", [])[:60]))
            out.append("  services: " + ", ".join(f"{s['name']}({s['type'][:3]})" for s in d.get("services", [])[:120]))
        if d.get("tileInfo"): out.append(f"  cached tiles, {len(d['tileInfo'].get('lods', []))} zoom levels, fused={d.get('singleFusedMapCache')}")
        if "layers" in d and "fields" not in d:
            out.append(f"  formats={d.get('supportedQueryFormats')} max={d.get('maxRecordCount')} caps={d.get('capabilities')}")
            for l in d["layers"][:40]: out.append(f"  layer {l.get('id')}: {l.get('name')} [{(l.get('geometryType') or l.get('type') or '')[:22]}] scale {l.get('minScale')}")
        if "fields" in d and d.get("fields") is not None:
            oid = next((f["name"] for f in d["fields"] if f.get("type") == "esriFieldTypeOID"), d.get("objectIdField"))
            out.append(f"  LAYER {d.get('name')} [{d.get('geometryType')}] max={d.get('maxRecordCount')} formats={d.get('supportedQueryFormats')} oid={oid} minScale={d.get('minScale')}")
            out.append("  fields: " + ", ".join(f["name"] for f in d["fields"][:45]))
            try:
                s2, t2 = get(url + "/query?" + urllib.parse.urlencode({"where": "1=1", "returnCountOnly": "true", "f": "json"}), 90)
                out.append("  count: " + t2[:80].strip())
            except Exception as e: out.append(f"  count failed: {e}")
        if "pixelType" in d: out.append(f"  IMAGE {d.get('name')} pixel={d.get('pixelType')} bands={d.get('bandCount')} caps={d.get('capabilities')}")
        if "licenseInfo" in d:
            import re
            plain = lambda t: re.sub(r"<[^>]+>", " ", t or "")[:900]
            out.append(f"  ITEM url={d.get('url')} type={d.get('type')} access={plain(d.get('accessInformation'))}")
            out.append("  license: " + plain(d.get("licenseInfo")))
            try:
                s3, t3 = get(d["url"] + "?f=json")
                for l in json.loads(t3).get("layers", [])[:30]: out.append(f"  layer {l.get('id')}: {l.get('name')}")
            except Exception as e: out.append(f"  layers failed: {e}")
        if len(out) == 1: out.append("  raw: " + text[:2500])
        lic = (d.get("copyrightText") or "")[:140]
        if lic: out.append("  credit: " + lic.replace("\n", " "))
    except Exception as e:
        out.append(f"  FAILED {type(e).__name__}: {str(e)[:160]}")
    return "\n".join(out)

items = [l.split(None, 1) for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
with cf.ThreadPoolExecutor(12) as ex:
    for res in ex.map(lambda it: probe(it[0], it[1].strip()), items): print(res, flush=True)
