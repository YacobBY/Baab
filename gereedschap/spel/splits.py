#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat hoofdstukje 1 niet nodig heeft gaat uit index.pck, naar straks.pck en verhaal2.pck:   python3 splits.py <uitvoer van de export> [map van het spel]      (pagina.sh roept hem)

Zo blijft het eerste bezoek even kort, hoeveel hoofdstukjes er ook bij komen: een kind begint met index.pck. Staat het beginscherm er, dan komt straks.pck binnen (de rest van verhaal 1),
en daarna verhaal2.pck (web/straks.js, kern/straks.gd). Wat er van straks is volgt vanzelf uit het spel, dus bij een nieuw hoofdstukje hoef je hier niets te doen:
  de scripts van hoofdstukje 2 en verder      in straks.json (in index.pck) staat welke in welk pakket zitten: het spel weet dan dat het erop moet wachten
  de zinnen met "vanaf" 2 of hoger            verhaal/zinnen.json
  het Arabisch dat hoofdstukje 1 niet zegt    alles wat niet bij de letters en het woord in EERST hoort. De namen van letters die een kind per ongeluk kan schrijven blijven
  de plekken, de dieren en de lagen geluid    van wat niet in EERST staat; scripts blijven, want die zijn klein en andere scripts noemen ze
  geluidjes                                   die geen enkel script of kaartje van het begin noemt
In verhaal2.pck zit wat pas vanaf hoofdstukje 6 nodig is: wat hieronder in TWEEDE staat, de zinnen vanaf 6, de letters en woorden van verhaal 2 (TABEL in gereedschap/woorden/spel.py),
en de geluidjes en vellen van dieren die niets van verhaal 1 noemt. Een script zit er alleen in als geen ander script zijn klasse bij naam noemt: anders laadt dat niet zonder.
Vergeet dit script iets, dan zit het in een eerder pakket: dat is alleen wat groter. Zet het iets in een later pakket dan het nodig is, dan merkt de proefspeler het:
speel.mjs --adres "straks=nee" speelt hoofdstukje 1 zonder allebei, en "verhaal2=nee" verhaal 1 zonder het laatste. Is er niets voor straks, dan komt er geen straks.pck."""
import hashlib, json, re, struct, sys
from pathlib import Path

EERST = {"plekken": {"kade"}, "dieren": {"konijn", "stip"}, "letters": {"baa", "alif"}, "woorden": {"baab"}}      # waar het beginscherm en hoofdstukje 1 het mee doen
TWEEDE = {"plekken": {"heuvel", "tuin", "tuinhuis"}, "dieren": {"noera", "yara", "tuinman", "rana@handdoeken", "nabil@bankje", "nabil@pakje", "baba@verf"}, "vellen": ("bootjes2.", "figuren2.", "licht2.", "spul2."),
          "scripts": ["kern/regie/tuin*.gd", "ui/tekenvlak_kind.gd", "ui/damp*", "ui/letterplant.gd", "ui/druppels.gd", "ui/kleintje.gd", "plekken/heuvel/*.gd", "plekken/tuin/*.gd", "plekken/tuinhuis/*.gd"]}      # alleen van verhaal 2
TWEEDE_VANAF = 6
PAS_LATER = ["kern/regie/bordwerk.gd", "kern/regie/meekijkers.gd", "ui/toeter.gd", "ui/eigenbord.gd", "ui/tekenbord.gd", "plekken/dak/*.gd"]      # deze scripts zitten in index.pck, maar er loopt er geen in hoofdstukje 1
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
    m = re.match(r"verhaal/hoofdstuk(\d+)[._]", naam)
    return int(m[1]) if m else 0

def wat_later_komt(spel):
    """Een functie: in welk pakket hoort dit bestand (zoals het in spel/ heet)? 0 = index.pck, 1 = straks.pck, 2 = verhaal2.pck"""
    kaart = lambda f: json.loads((spel / f).read_text())
    vanaf = {k: int(d.get("vanaf", 1)) for k, d in kaart("verhaal/zinnen.json")["zinnen"].items() if isinstance(d, dict)}
    klinkt = lambda p: kaart(f"plekken/{p}/plek.json").get("geluid", "")
    plekken = {p.name for p in (spel / "plekken").iterdir() if (p / "plek.json").exists()}
    sfeer = {klinkt(p) for p in EERST["plekken"]}; sfeer_1 = {klinkt(p) for p in plekken - TWEEDE["plekken"]} | {"nacht"}
    # het Arabisch van het begin
    woorden = kaart("kern/woorden.json")["woorden"]
    van_woorden = lambda ws: {x for w in ws for x in {f"woord_{w}"} | {l["zegt"] for l in woorden[w]["letters"]} | {h["klank"] for h in woorden[w]["hokjes"]}}
    zegt = {f"klank_{l}" for l in EERST["letters"]} | {"naam_" + k.rsplit("_", 1)[0] for k in kaart("kern/letters.json")["letters"]} | van_woorden(EERST["woorden"])
    # de scripts die alleen van verhaal 2 zijn. Noemt een ander script de klasse van een van hen, dan blijft die bij de rest
    kaal = lambda p: re.sub(r"#.*", "", p.read_text())
    gd = {p: p.relative_to(spel).as_posix() for p in spel.rglob("*.gd") if "tests" not in p.parts and ".godot" not in p.parts}
    twee = {p for p, n in gd.items() if hoofdstuk(n) >= TWEEDE_VANAF or any(p in set(spel.glob(m)) for m in TWEEDE["scripts"])}
    while True:
        rest = "\n".join(kaal(p) for p in gd if p not in twee)
        genoemd_ = {p for p in twee if (m := re.search(r"^class_name (\w+)", p.read_text(), re.M)) and re.search(rf"\b{m[1]}\b", rest)}
        if not genoemd_: break
        twee -= genoemd_
    scripts_2 = {gd[p] for p in twee} | {p.relative_to(spel).as_posix() for m in TWEEDE["scripts"] for p in spel.glob(m) if p.suffix == ".gdshader"}
    # de letters en woorden van verhaal 2, en wat die zeggen
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "woorden")); import spel as tabel
    ws = {n: {tabel.latijn(w) for r in tabel.TABEL if r[0][0] == n for w in r[3].split()} for n in "12"}
    letters_2 = {tabel.wie(c) for r in tabel.TABEL if r[0][0] == "2" for c in r[1].split()}
    een = van_woorden(ws["1"]) | {f"stuk_{l}{a}" for l in "bnr" for a in ("a", "aa")}      # de toeter van hoofdstukje 4
    def arabisch_2(n): return n not in een and (n in van_woorden(ws["2"]) or n.startswith("stuk_") or n in {f"klank_{l}" for l in letters_2} or n.startswith("groet_") and n.endswith(("_zusjes", "_noera", "_yara", "_tuinman")))
    tuin = Path(__file__).resolve().parents[1] / "geluid/tuin.py"      # daar staan de geluidjes van verhaal 2 in (een houding kan net zo heten: jojo)
    geluid_2 = set(re.findall(r"^@\w+\(['\"](\w+)['\"]", tuin.read_text(), re.M)) if tuin.exists() else set()
    # de geluidjes: wat het begin noemt, met zijn hele naam of met een stuk ervan ("letter_" + letter)
    def wat_noemen(laat, ook):
        t = "\n".join(p.read_text() for p in [*gd, *(q for e in ook for q in (spel / "plekken" / e).glob("*.json"))] if p not in laat)
        genoemd = set(re.findall(r'"([a-z_0-9@]+)"', t)); stukken = tuple(n for n in genoemd if n.endswith("_"))
        return lambda n: n in genoemd or re.sub(r"_\d+$", "", n) in genoemd or n.startswith(stukken)
    laat = {p for m in PAS_LATER for p in spel.glob(m)} | {p for p, n in gd.items() if hoofdstuk(n) > 1} | twee
    in_1, in_verhaal_1 = wat_noemen(laat, EERST["plekken"]), wat_noemen(twee, plekken - TWEEDE["plekken"])
    def wanneer(n):
        if hoofdstuk(n): return 0 if hoofdstuk(n) == 1 else 1 if hoofdstuk(n) < TWEEDE_VANAF else 2
        if n.removesuffix("c").removesuffix(".remap").removesuffix("c") in scripts_2: return 2
        if m := re.match(r"stem/nl/(.+?)(-\d+)?\.ogg", n): return sum(vanaf.get(m[1], 1) >= v for v in (2, TWEEDE_VANAF))
        if m := re.match(r"stem/ar/(.+)\.ogg", n): return 0 if m[1] in zegt else 2 if arabisch_2(m[1]) else 1
        if m := re.match(r"plekken/([^/]+)/(?!.*\.gd)", n): return 0 if m[1] in EERST["plekken"] or m[1] not in plekken else 2 if m[1] in TWEEDE["plekken"] else 1
        if m := re.match(r"geluid/sfeer/(.+)\.ogg", n): return 0 if m[1] in sfeer else 1 if m[1] in sfeer_1 else 2
        if m := re.match(r"geluid/letter_(.+)\.ogg", n): return 2 if m[1] in letters_2 else 0
        if m := re.match(r"geluid/(.+?)(_\d+)?\.ogg", n): return 2 if m[1] in geluid_2 else 0 if in_1(m[1]) else 1 if in_verhaal_1(m[1]) else 2
        if m := re.match(r"beeld/(?:dieren|portretten)/([^/@.]+)(@\w+)?", n):
            if m[1] in EERST["dieren"]: return 0
            return 2 if {m[1], m[1] + (m[2] or "")} & TWEEDE["dieren"] or m[1][-1] == "2" else 1      # rana2 = houdingen die er later bij kwamen
        if n.startswith(tuple("beeld/" + v for v in TWEEDE["vellen"])): return 2
        return int(n.startswith("beeld/figuren."))                 # losse stukjes van Baba, Rana en Nabil
    return wanneer

def splits(uit, spel):
    eerst, namen = uit / "index.pck", ["straks.pck", "verhaal2.pck"]
    for n in namen: (uit / n).unlink(missing_ok=True)
    kop, alles = lees(eerst)
    wanneer, van = wat_later_komt(spel), {}
    for naam, (inhoud, _) in alles.items():                      # wat Godot van een plaatje of een geluid maakte staat in .godot/imported; het .import-bestand zegt waar
        if naam.endswith(".import"):
            for m in re.findall(rb'"res://(\.godot/imported/[^"]+)"', inhoud): van[m.decode()] = naam
    kaal = lambda n: van.get(n.removeprefix("res://"), n).removeprefix("res://")
    waar = {n: wanneer(kaal(n)) for n in alles}
    nummers = [sorted({hoofdstuk(kaal(n)) for n, w in waar.items() if w == nr} - {0}) for nr in (1, 2)]
    if not nummers[1]: waar = {n: min(w, 1) for n, w in waar.items()}; nummers.pop()      # van verhaal 2 is er nog geen hoofdstukje: dan geen pakket erbij
    if not nummers[0]: return print("niets voor straks: alles zit in index.pck")
    delen = [{n: v for n, v in alles.items() if waar[n] == nr} for nr in range(len(nummers) + 1)]
    delen[0]["straks.json"] = (json.dumps({"pakketten": nummers}).encode(), 0)
    for pad, deel in zip([eerst, *(uit / n for n in namen)], delen): schrijf(pad, kop, deel)
    samen = {}
    for pad, _ in zip([eerst, *(uit / n for n in namen)], delen): samen |= lees(pad)[1]
    if samen != {**alles, "straks.json": delen[0]["straks.json"]}: raise SystemExit("SPLITS FOUT: er raakte iets kwijt")
    maat = lambda pad: f"{pad.stat().st_size / 1e6:.2f} MB"
    print(f"index.pck {maat(eerst)} in {len(delen[0])} bestanden" + "".join(f", {n} {maat(uit / n)} in {len(d)} (hoofdstukje {', '.join(map(str, h))})" for n, d, h in zip(namen, delen[1:], nummers)))

if __name__ == "__main__":
    splits(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[2] / "spel")
