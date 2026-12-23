#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Vrije opnames van Arabische letters en woorden op Wikimedia Commons: eerst de lijst van een categorie, dan alleen de bestanden die je kiest.
  commons.py lijst "Category:Lingua Libre pronunciation-ara" lijst.json     alle titels in een categorie (500 per verzoek)
  commons.py haal keuze.txt uitmap                                          per regel een titel (File:...); haalt het geluid en schrijft herkomst.json
Zoals Wikimedia het van een script vraagt: het zegt eerlijk dat het een script is (niet doen alsof je een browser bent), een verzoek tegelijk met een paar tellen
ertussen (WACHT=60 voor geluid: sneller mag een script zonder account niet), wachten zolang Commons vraagt, en stoppen als het dan nog niet mag."""
import gzip, json, os, re, sys, time, urllib.error, urllib.parse, urllib.request
API = "https://commons.wikimedia.org/w/api.php"
KOP = {"User-Agent": "word-audio-bot/1.0 (small slow fetch of freely licensed pronunciation files) python-urllib/3", "Accept-Encoding": "gzip"}
WACHT = float(os.environ.get("WACHT", "3"))

def open_(u):
    for keer in range(2):
        try:
            r = urllib.request.urlopen(urllib.request.Request(u, headers=KOP), timeout=60); b = r.read()
            return gzip.decompress(b) if r.headers.get("Content-Encoding") == "gzip" else b
        except urllib.error.HTTPError as e:
            if e.code != 429 or keer == 1: raise
            s = int(e.headers.get("Retry-After") or 60); print(f"  te snel: {s} tellen wachten", flush=True); time.sleep(s + 5)
def api(**q): return json.loads(open_(API + "?" + urllib.parse.urlencode({**q, "format": "json", "formatversion": 2, "maxlag": 5})))

def lijst(categorie, uit):
    rij, verder = [], {}
    while True:
        d = api(action="query", list="categorymembers", cmtitle=categorie, cmlimit=500, cmtype="file|subcat", **verder)
        rij += [m["title"] for m in d["query"]["categorymembers"]]; print(len(rij), flush=True)
        if "continue" not in d: break
        verder = d["continue"]; time.sleep(WACHT)
    json.dump(rij, open(uit, "w"), ensure_ascii=False, indent=0)

schoon = lambda t: re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", t or "")).strip()
def haal(keuze, uit):
    os.makedirs(uit, exist_ok=True); boek = os.path.join(uit, "herkomst.json")
    oud = {r["titel"]: r for r in json.load(open(boek))} if os.path.exists(boek) else {}
    wens = [t for t in (r.strip() for r in open(keuze)) if t]; nieuw = [t for t in wens if t not in oud]
    def leg_vast(): json.dump(list(oud.values()), open(boek, "w"), ensure_ascii=False, indent=1)
    for i in range(0, len(nieuw), 40):
        d = api(action="query", titles="|".join(nieuw[i:i + 40]), prop="imageinfo", iiprop="url|size|mediatype|extmetadata", iiextmetadatafilter="LicenseShortName|LicenseUrl|Artist|Credit|DateTimeOriginal|ImageDescription")
        for p in d["query"]["pages"]:
            if "imageinfo" not in p: print("  niet gevonden:", p["title"]); continue
            q = p["imageinfo"][0]; m = {k: schoon(v.get("value")) for k, v in q.get("extmetadata", {}).items()}
            oud[p["title"]] = {"titel": p["title"], "bestand": f"{len(oud):04d}" + os.path.splitext(q["url"].split("?")[0])[1], "adres": q["descriptionurl"], "geluid": q["url"].split("?")[0],
                               "licentie": m.get("LicenseShortName"), "licentie_adres": m.get("LicenseUrl"), "maker": m.get("Artist"), "bron": m.get("Credit"), "datum": m.get("DateTimeOriginal"), "s": q.get("duration"), "bytes": q.get("size")}
        leg_vast(); time.sleep(WACHT)
    gehaald = 0
    for t in wens:                               # in de volgorde van de keuze: het belangrijkste eerst
        r = oud.get(t); pad = r and os.path.join(uit, r["bestand"])
        if not r or (os.path.exists(pad) and os.path.getsize(pad) == r["bytes"]): continue      # al heel binnen
        try: b = open_(r["geluid"])
        except urllib.error.HTTPError as e: print("stop:", e.code, t); break
        open(pad, "wb").write(b); gehaald += 1; print(gehaald, r["bestand"], t, flush=True); time.sleep(WACHT)
    print(sum(os.path.exists(os.path.join(uit, r["bestand"])) for r in oud.values()), "van", len(oud), "in", uit)

if __name__ == "__main__":
    if len(sys.argv) != 4 or sys.argv[1] not in ("lijst", "haal"): sys.exit(__doc__)
    {"lijst": lijst, "haal": haal}[sys.argv[1]](*sys.argv[2:])
