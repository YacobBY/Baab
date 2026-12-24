#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat hoofdstukje 1 niet nodig heeft gaat uit index.pck, naar straks.pck:   python3 splits.py <uitvoer van de export> [map van het spel]      (pagina.sh roept hem)

Zo blijft het eerste bezoek even kort, hoeveel hoofdstukjes er ook bij komen: een kind begint met index.pck, en straks.pck komt binnen zodra het beginscherm er staat (web/straks.js,
kern/straks.gd). Wat er van straks is volgt vanzelf uit het spel, dus bij een nieuw hoofdstukje, dier of plek hoef je hier niets te doen:
  de scripts van hoofdstukje 2 en verder      in straks.json (in index.pck) staat dat ze er zijn: het spel weet dan dat het erop moet wachten
  de zinnen met "vanaf" 2 of hoger            verhaal/zinnen.json
  het Arabisch dat hoofdstukje 1 niet zegt    alles wat niet bij de letters en het woord in EERST hoort. De namen van letters die een kind per ongeluk kan schrijven blijven
  de plekken, de dieren en de lagen geluid    van wat niet in EERST staat; scripts blijven allemaal, want die zijn klein en andere scripts noemen ze
  geluidjes                                   die geen enkel script of kaartje van het begin noemt
Vergeet dit script iets, dan zit het in index.pck: dat is alleen wat groter. Zet het iets in straks.pck dat hoofdstukje 1 toch nodig heeft, dan merkt de proefspeler het:
speel.mjs --adres "straks=nee" speelt het zonder. Is er niets voor straks, dan komt er geen straks.pck."""
import hashlib, json, re, struct, sys
from pathlib import Path

EERST = {"plekken": {"kade"}, "dieren": {"konijn", "stip"}, "letters": {"baa", "alif"}, "woorden": {"baab"}}      # waar het beginscherm en hoofdstukje 1 het mee doen
PAS_LATER = ["kern/regie/bordwerk.gd", "ui/toeter.gd", "ui/eigenbord.gd", "ui/tekenbord.gd", "plekken/dak/*.gd"]      # deze scripts zitten in index.pck, maar er loopt er geen in hoofdstukje 1
KOP, RIJ = 40 + 64, 32                                            # de kop van een pck (versie 3 en later) is 104 bytes; elk bestand begint op een veelvoud van 32

def lees(pad):
    """Een pck: de kop, en {naam: (inhoud, vlaggen)}."""
    b = pad.read_bytes()
    merk, versie, _, _, _, vlaggen, begin, lijst = struct.unpack("<4s5IQQ", b[:40])
    if merk != b"GDPC" or versie < 3 or vlaggen & 1: raise SystemExit(f"SPLITS FOUT: {pad.name} is geen pck dat ik ken (versie {versie}, vlaggen {vlaggen})")
    if not vlaggen & 2: begin = 0                                # de plaatsen in de lijst tellen vanaf het begin van het bestand
    aantal, p, uit = struct.unpack("<I", b[lijst:lijst + 4])[0], lijst + 4, {}
    for _ in range(aantal):
        n = struct.unpack("<I", b[p:p + 4])[0]; naam = b[p + 4:p + 4 + n].rstrip(b"\0").decode(); p += 4 + n
        waar, groot = struct.unpack("<QQ", b[p:p + 16]); som = b[p + 16:p + 32]; vlag = struct.unpack("<I", b[p + 32:p + 36])[0]; p += 36
        inhoud = b[begin + waar:begin + waar + groot]
        if hashlib.md5(inhoud).digest() != som: raise SystemExit(f"SPLITS FOUT: {naam} in {pad.name} klopt niet: is het pck van Godot veranderd?")
        uit[naam] = (inhoud, vlag)
    return b[:KOP], uit

def schrijf(pad, kop, bestanden):
    begin, stukken, lijst, plek = KOP + -KOP % RIJ, [], [struct.pack("<I", len(bestanden))], 0
    for naam, (inhoud, vlag) in bestanden.items():
        n = naam.encode(); n += b"\0" * (-len(n) % 4)
        lijst.append(struct.pack("<I", len(n)) + n + struct.pack("<QQ", plek, len(inhoud)) + hashlib.md5(inhoud).digest() + struct.pack("<I", vlag))
        leeg = -len(inhoud) % RIJ; stukken += [inhoud, b"\0" * leeg]; plek += len(inhoud) + leeg
    kop = kop[:20] + struct.pack("<IQQ", struct.unpack("<I", kop[20:24])[0] | 2, begin, begin + plek) + kop[40:]
    pad.write_bytes(kop + b"\0" * (begin - KOP) + b"".join(stukken) + b"".join(lijst))

def hoofdstuk(naam):
    m = re.match(r"verhaal/hoofdstuk(\d+)\.", naam)
    return int(m[1]) if m else 0

def wat_later_komt(spel):
    """Een functie: is dit bestand (zoals het in spel/ heet) van straks?"""
    kaart = lambda f: json.loads((spel / f).read_text())
    zinnen = {k for k, d in kaart("verhaal/zinnen.json")["zinnen"].items() if isinstance(d, dict) and int(d.get("vanaf", 1)) > 1}
    klinkt = lambda p: kaart(f"plekken/{p}/plek.json").get("geluid", "")
    plekken = {p.name for p in (spel / "plekken").iterdir() if (p / "plek.json").exists() and p.name not in EERST["plekken"]}
    sfeer = {klinkt(p) for p in EERST["plekken"]}
    # het Arabisch van het begin
    woorden = kaart("kern/woorden.json")["woorden"]
    zegt = {f"klank_{l}" for l in EERST["letters"]} | {"naam_" + k.rsplit("_", 1)[0] for k in kaart("kern/letters.json")["letters"]}
    for w in EERST["woorden"]: zegt |= {f"woord_{w}"} | {l["zegt"] for l in woorden[w]["letters"]} | {h["klank"] for h in woorden[w]["hokjes"]}
    # de geluidjes: wat het begin noemt, met zijn hele naam of met een stuk ervan ("letter_" + letter)
    laat = {p for m in PAS_LATER for p in spel.glob(m)} | {p for p in spel.glob("verhaal/*.gd") if hoofdstuk(f"verhaal/{p.name}") > 1} | set(spel.glob("tests/**/*"))
    teksten = "\n".join(p.read_text() for p in [*spel.rglob("*.gd"), *(q for e in EERST["plekken"] for q in (spel / "plekken" / e).glob("*.json"))] if p not in laat)
    genoemd = set(re.findall(r'"([a-z_0-9]+)"', teksten))
    stukken = tuple(n for n in genoemd if n.endswith("_"))
    def geluidje(n): return n in genoemd or re.sub(r"_\d+$", "", n) in genoemd or n.startswith(stukken)
    def later(n):
        if hoofdstuk(n): return hoofdstuk(n) > 1
        if m := re.match(r"stem/nl/(.+?)(-\d+)?\.ogg", n): return m[1] in zinnen
        if m := re.match(r"stem/ar/(.+)\.ogg", n): return m[1] not in zegt
        if m := re.match(r"plekken/([^/]+)/(?!.*\.gd)", n): return m[1] in plekken
        if m := re.match(r"geluid/sfeer/(.+)\.ogg", n): return m[1] not in sfeer
        if m := re.match(r"geluid/([^/]+)\.ogg", n): return not geluidje(m[1])
        if m := re.match(r"beeld/(?:dieren|portretten)/([^/@.]+)", n): return m[1] not in EERST["dieren"]
        return n.startswith("beeld/figuren.")                      # losse stukjes van Baba, Rana en Nabil
    return later

def splits(uit, spel):
    eerst, straks = uit / "index.pck", uit / "straks.pck"
    straks.unlink(missing_ok=True)
    kop, alles = lees(eerst)
    later, van = wat_later_komt(spel), {}
    for naam, (inhoud, _) in alles.items():                      # wat Godot van een plaatje of een geluid maakte staat in .godot/imported; het .import-bestand zegt waar
        if naam.endswith(".import"):
            for m in re.findall(rb'"res://(\.godot/imported/[^"]+)"', inhoud): van[m.decode()] = naam
    kaal = lambda n: van.get(n.removeprefix("res://"), n).removeprefix("res://")
    twee = {n: v for n, v in alles.items() if later(kaal(n))}
    nummers = sorted({hoofdstuk(kaal(n)) for n in twee} - {0})
    if not nummers: return print("niets voor straks: alles zit in index.pck")
    een = {n: v for n, v in alles.items() if n not in twee}
    een["straks.json"] = (json.dumps({"hoofdstukken": nummers}).encode(), 0)
    schrijf(eerst, kop, een); schrijf(straks, kop, twee)
    if {**lees(eerst)[1], **lees(straks)[1]} != {**alles, "straks.json": een["straks.json"]}: raise SystemExit("SPLITS FOUT: er raakte iets kwijt")
    print(f"index.pck {eerst.stat().st_size / 1e6:.2f} MB in {len(een)} bestanden, straks.pck {straks.stat().st_size / 1e6:.2f} MB in {len(twee)} (hoofdstukje {', '.join(map(str, nummers))})")

if __name__ == "__main__":
    splits(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[2] / "spel")
