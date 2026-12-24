# Turns what probe/layers2.py pulled into one GeoJSON file per layer, ready for tippecanoe (-l data).
# Run in the folder holding the pulled *.jsonl.gz files. Each feature carries "name" and "info", as the app's cards read them.
import gzip, json, math, os, re, collections

def rows(name):
    if not os.path.exists(name + ".jsonl.gz"): print("missing", name); return
    for l in gzip.open(name + ".jsonl.gz", "rt", encoding="utf-8"): yield json.loads(l)

def title(s):
    s = (s or "").replace("\u00a0", " ").strip()
    if s.isupper() or s.islower(): s = re.sub(r"\b([A-Za-z])([A-Za-z']*)", lambda m: m.group(1).upper() + m.group(2).lower(), s)
    return s

def first(c):
    while isinstance(c[0], list): c = c[0]
    return c

def centre(geometry):
    pts = []
    def walk(c):
        if isinstance(c[0], list): [walk(x) for x in c]
        else: pts.append(c)
    walk(geometry["coordinates"])
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return [round((min(xs) + max(xs)) / 2, 5), round((min(ys) + max(ys)) / 2, 5)]

def far(seen, lon, lat, km):
    key = (round(lon / 0.05), round(lat / 0.05))
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for x, y in seen.get((key[0] + dx, key[1] + dy), []):
                if math.hypot((x - lon) * 88, (y - lat) * 111) < km: return False
    seen.setdefault(key, []).append((lon, lat))
    return True

def write(name, feats):
    with open(name + ".geojsonl", "w") as f:
        for props, geometry in feats: f.write(json.dumps({"type": "Feature", "properties": props, "geometry": geometry}, separators=(",", ":")) + "\n")
    print(name, len(feats))

def point(lon, lat): return {"type": "Point", "coordinates": [round(lon, 5), round(lat, 5)]}

ART = re.compile(r"petroglyph|pictograph|rock art|painted rock|picture rock|painted cave|newspaper rock|inscription|hieroglyphic|indian writing", re.I)

# Historic places: the National Register. Districts and large properties are marked at their middle.
out, seen, art = [], set(), []
for kind in ("nrhp_points", "nrhp_areas"):
    for g in rows(kind):
        p = g["properties"]
        ref = p.get("NRIS_Refnum") or p.get("RESNAME")
        if ref in seen or not p.get("RESNAME"): continue
        if str(p.get("STATUS", "")).lower().startswith(("removed", "delisted")): continue
        seen.add(ref)
        at = g["geometry"]["coordinates"] if g["geometry"]["type"] == "Point" else centre(g["geometry"])
        if g["geometry"]["type"] == "MultiPoint": at = first(g["geometry"]["coordinates"])
        bits = [title(p.get("ResType", ""))] if p.get("ResType") else []
        place = ", ".join(x for x in (title(p.get("City", "")), title(p.get("State", ""))) if x)
        if place: bits.append(place)
        when = p.get("CertDate")
        year = None
        if isinstance(when, (int, float)): year = 1970 + int(when / 31556952000)
        elif isinstance(when, str) and when[:4].isdigit(): year = int(when[:4])
        if year and 1960 < year < 2030: bits.append(f"Listed {year}")
        if str(p.get("Is_NHL", "")).strip().upper() in ("X", "Y", "YES", "1", "TRUE"): bits.append("National Historic Landmark")
        props = {"name": title(p["RESNAME"]), "info": ". ".join(bits)}
        out.append((props, point(at[0], at[1])))
        if ART.search(p["RESNAME"]): art.append((dict(props, info="On the National Register of Historic Places. " + place), point(at[0], at[1])))
write("nrhp", out)

# Past fires: one outline per fire and year, the largest where agencies each filed one.
best = {}
for g in rows("burn_scars"):
    p = g["properties"]
    if "prescribed" in str(p.get("FEATURE_CA", "")).lower(): continue
    c = first(g["geometry"]["coordinates"])
    key = (str(p.get("INCIDENT", "")).strip().lower(), p.get("FIRE_YEAR_INT"), round(c[0]), round(c[1]))
    if key not in best or (p.get("GIS_ACRES") or 0) > (best[key]["properties"].get("GIS_ACRES") or 0): best[key] = g
out = []
for g in best.values():
    p = g["properties"]
    name = title(str(p.get("INCIDENT", "")).strip()) or "Unnamed"
    if not re.search(r"fire|complex$", name, re.I): name += " Fire"
    out.append(({"name": name, "info": f"Burned in {p.get('FIRE_YEAR_INT')}. {int(round(p.get('GIS_ACRES') or 0)):,} acres."}, g["geometry"]))
write("burn_scars", out)

# BLM recreation sites: the long-term visitor areas, and the rock art sites BLM lists for visitors.
out = []
for g in rows("blm_sites_all"):
    p = g["properties"]
    name = (p.get("RecAreaName") or "").strip()
    at = g["geometry"]["coordinates"]
    if re.search(r"long.term visitor|ltva", name, re.I):
        stay = re.sub(r"\s+", " ", p.get("StayLimit") or "").strip()
        if len(stay) < 25: stay = "Permit season is September 15 to April 15. The rest of the year the limit is 14 days."
        out.append(({"name": name, "info": stay[:220]}, point(at[0], at[1])))
    if ART.search(name): art.append(({"name": name, "info": "A BLM recreation site. Never touch, chalk or trace the rock art."}, point(at[0], at[1])))
write("blm_ltva", out)

seen, kept = {}, []
for props, geometry in art:
    if far(seen, geometry["coordinates"][0], geometry["coordinates"][1], 1.0): kept.append((props, geometry))
write("rock_art", kept)

# OpenStreetMap: propane, hot springs, and rock art that is not in the agency lists.
propane, hot_osm, more = [], [], []
for e in rows("osm_more"):
    t = e["tags"]
    name = t.get("name") or t.get("brand") or t.get("operator") or ""
    if t.get("natural") == "hot_spring": hot_osm.append((name, e["lon"], e["lat"]))
    elif t.get("fuel:lpg") == "yes" or t.get("fuel:propane") == "yes" or t.get("shop") == "gas":
        where = "At a fuel station" if t.get("amenity") == "fuel" else "Gas and propane shop" if t.get("shop") == "gas" else "Propane sold here"
        hours = t.get("opening_hours", "")
        propane.append(({"name": name or "Propane", "info": where + (". Hours: " + hours if 0 < len(hours) < 60 else "") + ". Call ahead."}, point(e["lon"], e["lat"])))
    else:
        if far(seen, e["lon"], e["lat"], 1.0): more.append(({"name": name or "Rock art site", "info": "From OpenStreetMap. Not checked."}, point(e["lon"], e["lat"])))
write("osm_propane", propane)

hot, near = [], {}
for g in rows("thermal_springs"):
    p = g["properties"]
    at = g["geometry"]["coordinates"]
    far(near, at[0], at[1], 0)
    f = str(p.get("TempF", "")).strip()
    heat = f"{f}°F at the surface" if f.isdigit() else {"B": "Boiling", "H": "Hot", "W": "Warm"}.get(f.upper(), "Temperature not listed")
    hot.append(({"name": title(p.get("Name", "")) or "Thermal spring", "info": heat + ". From a 1980 federal list."}, point(at[0], at[1])))
for g in rows("gnis_names"):
    p = g["properties"]
    at = first(g["geometry"]["coordinates"])
    name = p.get("gaz_name", "")
    if re.search(r"hot spring|warm spring", name, re.I):
        if p.get("gaz_featureclass") == "Spring" and far(near, at[0], at[1], 1.5): hot.append(({"name": name, "info": "Named on USGS maps. Temperature not listed."}, point(at[0], at[1])))
    elif ART.search(name) and "(historical)" not in name and p.get("gaz_featureclass") not in ("Populated Place", "School", "Church", "Post Office", "Cemetery", "Building", "Census", "Civil"):
        if far(seen, at[0], at[1], 1.0): more.append(({"name": name, "info": f"A place name on USGS maps ({p.get('gaz_featureclass', 'place').lower()}). It hints at rock art nearby; not checked."}, point(at[0], at[1])))
for name, lon, lat in hot_osm:
    if far(near, lon, lat, 1.5): hot.append(({"name": name or "Hot spring", "info": "From OpenStreetMap. Temperature not listed."}, point(lon, lat)))
write("hot_springs", hot)
write("rock_art_more", more)
