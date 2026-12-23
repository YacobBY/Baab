#!/usr/bin/env python3
"""Haalt de brontekst van de bladzijden van het Engelstalige Wiktionary op, rustig: veertig bladzijden per vraag, tien tellen ertussen, en minuten wachten als de site "te veel" zegt (429).
  zoekop.py kandidaten.tsv          -> alle woorden uit de eerste kolom
  zoekop.py --woorden بيض لبن ...   -> losse woorden
  zoekop.py --lijsten               -> de lijsten met grove woorden per streektaal
Wat er al is wordt niet opnieuw opgehaald. Elke bladzijde wordt een bestand in cache_wiktionary/ (onbetrouwbare tekst van buiten: alleen lezen, nooit uitvoeren). Bestaat een bladzijde niet, dan staat er {"mist": true}."""
import json, sys, time, unicodedata
from pathlib import Path
import requests
HIER = Path(__file__).resolve().parent; CACHE = HIER / "cache_wiktionary"
API = "https://en.wiktionary.org/w/api.php"; KOP = {"User-Agent": "wordlist-checker/1.0 (python; low rate)"}
PAUZE, PER_KEER = 10, 40
TALEN = "Arabic,Egyptian Arabic,Moroccan Arabic,Algerian Arabic,Tunisian Arabic,Libyan Arabic,Gulf Arabic,Iraqi Arabic,South Levantine Arabic,North Levantine Arabic,Hijazi Arabic,Najdi Arabic,Sudanese Arabic".split(",")
def kaal(w):
    """zonder klinkertekens, zoals de titel van een bladzijde; ٱ wordt ا"""
    return "".join(c for c in unicodedata.normalize("NFC", w) if not unicodedata.combining(c) and c != "ـ").replace("ٱ", "ا").strip()
def pad(titel): return CACHE / ("-".join(f"{ord(c):04x}" for c in titel) + ".json")
def vraag(**p):
    for keer in range(8):
        r = requests.get(API, headers=KOP, timeout=60, params=dict(p, format="json", formatversion=2, maxlag=5))
        if r.status_code in (429, 503) or '"maxlag"' in r.text[:300]:
            w = r.headers.get("Retry-After", ""); w = max(90 * (keer + 1), int(w) if w.isdigit() else 0)
            print(f"te veel gevraagd ({r.status_code}), {w} tellen wachten", flush=True); time.sleep(w); continue
        r.raise_for_status(); time.sleep(PAUZE); return r.json()
    raise SystemExit("de site blijft nee zeggen; later verder")
def haal(titels):
    todo = [t for t in dict.fromkeys(titels) if not pad(t).exists()]
    for i in range(0, len(todo), PER_KEER):
        d = vraag(action="query", prop="revisions", rvprop="content", rvslots="main", titles="|".join(todo[i:i+PER_KEER]))
        if "continue" in d: print("let op: antwoord was niet compleet", d["continue"])
        for p in d["query"]["pages"]:
            if p.get("missing"): uit = {"titel": p["title"], "mist": True}
            elif "revisions" in p: uit = {"titel": p["title"], "tekst": p["revisions"][0]["slots"]["main"]["content"]}
            else: continue
            pad(p["title"]).write_text(json.dumps(uit, ensure_ascii=False))
        print(min(i + PER_KEER, len(todo)), "van", len(todo), flush=True)
def lijsten():
    uit = {}
    for taal in TALEN:
        for soort in ("vulgarities", "offensive terms", "derogatory terms", "slang", "euphemisms"):
            d = vraag(action="query", list="categorymembers", cmlimit=500, cmtype="page", cmtitle=f"Category:{taal} {soort}")
            uit[f"{taal} {soort}"] = [x["title"] for x in d["query"]["categorymembers"]]
    (HIER / "cache_wiktionary" / "lijsten.json").write_text(json.dumps(uit, ensure_ascii=False, indent=1)); print(sum(map(len, uit.values())), "woorden in", len(uit), "lijsten")
if __name__ == "__main__":
    CACHE.mkdir(exist_ok=True); a = sys.argv[1:]
    if a[0] == "--lijsten": lijsten(); sys.exit()
    if a[0] == "--woorden": ws = a[1:]
    else: ws = [r.split("\t")[0] for f in a for r in Path(f).read_text().splitlines() if r.strip() and not r.startswith("#")]
    ts = list(dict.fromkeys(map(kaal, ws))); haal(ts)
    print("klaar:", len(ts), "bladzijden; niet gevonden:", " ".join(t for t in ts if not pad(t).exists() or json.loads(pad(t).read_text()).get("mist")) or "geen")
