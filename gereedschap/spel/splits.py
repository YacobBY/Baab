#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat hoofdstukje 1 niet nodig heeft gaat uit index.pck, naar straks.pck en verhaal2.pck tot en met verhaal7.pck:   python3 splits.py <uitvoer van de export> [map van het spel]      (pagina.sh roept hem)

Zo blijft het eerste bezoek even kort, hoeveel hoofdstukjes er ook bij komen: een kind begint met index.pck. Staat het beginscherm er, dan komt straks.pck binnen (de rest van verhaal 1),
en daarna een pakket per verhaal (web/straks.js, kern/straks.gd). Wat er van straks is volgt vanzelf uit het spel, dus bij een nieuw hoofdstukje hoef je hier niets te doen:
  de scripts van hoofdstukje 2 en verder      in straks.json (in index.pck) staat welke in welk pakket zitten: het spel weet dan dat het erop moet wachten
  de zinnen met "vanaf" 2 of hoger            verhaal/zinnen.json
  het Arabisch dat hoofdstukje 1 niet zegt    alles wat niet bij de letters en het woord in EERST hoort. De namen van letters die een kind per ongeluk kan schrijven blijven
  de plekken, de dieren en de lagen geluid    van wat niet in EERST staat; scripts blijven, want die zijn klein en andere scripts noemen ze
  geluidjes                                   die geen enkel script of kaartje van het begin noemt
In verhaal2.pck zit wat pas vanaf hoofdstukje 6 nodig is, in verhaal3.pck wat pas vanaf 11 nodig is, in verhaal4.pck wat pas vanaf 16 nodig is, in verhaal5.pck wat pas vanaf 21 nodig is, in verhaal6.pck wat pas vanaf 26 nodig is, en in verhaal7.pck wat pas vanaf 31 nodig is: wat hieronder in VERHALEN staat, de zinnen vanaf dat hoofdstukje, de letters en
woorden van dat verhaal (TABEL in gereedschap/woorden/spel.py), en de geluidjes en vellen van dieren die niets van eerder noemt. Een script zit er alleen in als geen script van eerder zijn
klasse bij naam noemt: anders laadt dat niet zonder. Is er van een verhaal nog geen hoofdstukje, dan komt er geen pakket: wat van verhaal 7 is zit dan nergens in, en het spel is net zo
groot als ervoor. Wat van verhaal 2 is blijft dan bij straks.
Vergeet dit script iets, dan zit het in een eerder pakket: dat is alleen wat groter. Zet het iets in een later pakket dan het nodig is, dan merkt de proefspeler het:
speel.mjs --adres "straks=nee" speelt hoofdstukje 1 zonder alle andere, "verhaal2=nee" verhaal 1 zonder alles erna, "verhaal3=nee" verhaal 2, "verhaal4=nee" verhaal 3, "verhaal5=nee" verhaal 4, "verhaal6=nee" verhaal 5, en "verhaal7=nee" verhaal 6. Is er niets voor
straks, dan komt er geen straks.pck."""
import hashlib, json, re, struct, sys
from pathlib import Path

PROFIEL = {"baba", "nabil", "leeuw", "haan", "beer", "wasbeer", "bakker", "wachter"}      # ui/spelerplaatje.gd, PORTRET
EERST = {"plekken": {"kade"}, "dieren": {"konijn", "stip"}, "letters": {"baa", "alif"}, "woorden": {"baab"}}      # waar het beginscherm en hoofdstukje 1 het mee doen
VERHALEN = {      # wat alleen van een later verhaal is
    2: {"plekken": {"heuvel", "tuin", "tuinhuis"}, "dieren": {"noera", "yara", "tuinman", "rana@handdoeken", "nabil@bankje", "nabil@pakje", "baba@verf"}, "vellen": ("bootjes2.", "figuren2.", "licht2.", "spul2."), "tweede": "2",
        "stemmen": ("_zusjes", "_noera", "_yara", "_tuinman"), "geluid": ["tuin"], "namen": "",
        "scripts": ["kern/regie/tuin*.gd", "ui/tekenvlak_kind.gd", "ui/damp*", "ui/letterplant.gd", "ui/druppels.gd", "ui/kleintje.gd", "plekken/heuvel/*.gd", "plekken/tuin/*.gd", "plekken/tuinhuis/*.gd"]},
    3: {"plekken": {"grotetrap", "leeszaal", "markt"}, "dieren": {"leeuw", "haan", "nabil@kist", "nabil@kaartje", "rana@vol", "rana@zak", "baba@plank"}, "vellen": tuple(f"{v}{n}." for v in ("bootjes", "figuren", "licht", "spul") for n in "345"), "tweede": "3", "bestanden": ("plekken/werkplaats/avond.", "plekken/werkplaats/boven_avond.", "plekken/werkplaats/dingen3.", "plekken/dak/dingen3."),      # bestanden = wat er op een oude plek bij kwam; rana3 = houdingen die er in verhaal 3 bij kwamen
        "stemmen": ("_leeuw", "_haan", "_vol_rana", "anaa_nabiel_nabil"), "geluid": ["trap", "leeszaal", "markt", "boek"], "namen": "ش",      # geluid = de bestanden in gereedschap/geluid; namen = letters die hier alleen langskomen
        "scripts": ["kern/regie/boek.gd", "ui/boek*.gd", "ui/grootboek.gd", "kern/regie/tweewoorden.gd", "kern/regie/wijzerwerk.gd", "kern/regie/jij.gd", "kern/regie/uitdetas.gd", "plekken/werkplaats/bed.gd", "plekken/dak/daknacht.gd", "plekken/dak/torenraam.gd", "plekken/grotetrap/*.gd*", "plekken/leeszaal/*.gd*", "plekken/markt/*.gd*"]},
    4: {"plekken": {"strandpoort", "beerhut", "winkeltje", "strand"}, "dieren": {"beer", "wasbeer", "zayn", "nabil@parasol", "baba@zwem", "baba@nat", "baba@kussens", "rana@zwem"}, "vellen": tuple(f"{v}{n}." for v in ("bootjes", "figuren", "licht", "spul") for n in "6789"), "tweede": "4", "bestanden": ("plekken/werkplaats/dingen4.", "plekken/dak/dingen4."),      # baba@iets dat alleen hier is: zet het bij dieren
        "stemmen": ("_beer", "_wasbeer", "sabaahoe_l_chajr_baba", "sabaahoe_n_noer_nabil", "man_hoewa_rana"), "geluid": ["strandpoort", "knikker", "beerhut", "winkeltje", "strand"], "namen": "", "al": "ثز",      # al = letters die in verhaal 1 al kunnen langskomen: hun naam zit in het eerste pakket
        "scripts": ["kern/regie/knikkerbaan.gd", "kern/regie/puntwerk.gd", "kern/regie/snuit.gd", "ui/knikker*.gd*", "ui/zayn.gd*", "plekken/strandpoort/*.gd*", "plekken/beerhut/*.gd*", "plekken/winkeltje/*.gd*", "plekken/strand/*.gd*", "plekken/dak/daknacht4.gd", "plekken/dak/torenzwaai.gd", "plekken/dak/dakrand.gd", "plekken/werkplaats/werknacht4.gd"]},
    5: {"plekken": {"bakker", "brug", "berg", "goudsmid", "bakkerij"}, "dieren": {"bakker", "goudsmid", "nabil@zwart", "nabil@broodkist", "nabil@lantaarn", "rana@broodmand", "rana@hoopje", "rana@roetsj", "baba@kopjes", "stip@meel", "konijn@spons"}, "vellen": tuple(f"{v}{n}." for v in ("bootjes", "figuren", "licht", "spul") for n in range(10, 15)), "tweede": "5",
        "bestanden": ("plekken/kade/dingen5.", "plekken/kade/kadenacht5.", "plekken/kade/stadgoud.", "plekken/kade/torenpoot."), "stemmen": ("_bakker", "_goudsmid", "ladhiedh_nabil", "manaara_baba"), "geluid": ["bakken", "bakker", "brug", "berg", "goudsmid", "bakkerij", "luiden", "strooien", "kadenacht5"], "namen": "ق", "al": "ذ",      # bakker@iets en goudsmid@iets gaan vanzelf mee
        "scripts": ["kern/regie/luiden.gd", "kern/regie/echo.gd", "kern/regie/strooien.gd", "kern/regie/bakken.gd", "kern/regie/bordjes5.gd", "ui/bakvlak.gd*", "spelletjes/bakkerij.gd", "ui/bakbeeld.gd*", "ui/luid*.gd*", "ui/strooi*.gd*", "ui/deeg*.gd*", "plekken/bakker/*.gd*", "plekken/brug/*.gd*", "plekken/berg/*.gd*", "plekken/goudsmid/*.gd*", "plekken/bakkerij/*.gd*", "plekken/kade/kadenacht5.gd", "plekken/kade/torenpoot.gd", "plekken/kade/stadgoud.gd*"]},
    6: {"plekken": {"zeepoort", "steiger", "zee"}, "dieren": {"ooievaar", "walvis", "hondje", "schaap", "nabil@lijst", "baba@haak", "baba@fontein", "baba@druipt", "baba@rand", "rana@zeil", "rana@mast", "stip@zwemvest", "konijn@zwemvest"}, "vellen": tuple(f"{v}{n}." for v in ("bootjes", "figuren", "licht", "spul") for n in range(15, 20)), "tweede": "6",
        "bestanden": ("plekken/plein/avond.", "plekken/plein/boven_avond.", "plekken/plein/dingen6.", "plekken/plein/pleinavond.", "plekken/kade/dingen6.", "plekken/kade/kadenacht6."), "stemmen": ("_ooievaar",), "geluid": ["zeepoort", "steiger", "zee", "zeespel", "schelpen", "sleep", "keel", "pleinavond", "kadenacht6"], "namen": "",      # ooievaar@iets en walvis@iets gaan vanzelf mee
        "scripts": ["kern/regie/zeespel.gd", "kern/regie/lichtjelos.gd", "kern/regie/schelpen.gd", "kern/regie/sleep.gd", "kern/regie/straal.gd", "ui/straal*.gd*", "ui/schelp*.gd*", "ui/sleep*.gd*", "ui/keel*.gd*", "ui/parel*.gd*", "plekken/zeepoort/*.gd*", "plekken/steiger/*.gd*", "plekken/zee/*.gd*", "plekken/plein/pleinavond.gd", "plekken/kade/kadenacht6.gd"]},
    7: {"plekken": {"rots", "trapgat", "wachterskamer", "lampdeur", "lamp"}, "dieren": {"wachter", "oma", "slak", "zafir", "trommel", "stip@bordje", "stip@snoep", "stip@leuning", "konijn@leuning", "nabil@touw", "hondje@touw", "baba@zwemvest", "baba@dicht", "baba@bol", "baba@dun", "baba@wachter", "baba@trommel", "baba@leuning", "baba@deur", "leeuw@raam"}, "vellen": tuple(f"{v}{n}." for v in ("bootjes", "figuren", "licht", "spul") for n in range(20, 27)), "tweede": "7",
        "bestanden": ("plekken/kade/dingen7.", "plekken/kade/kadenacht7.", "plekken/kade/schaduwdans.", "plekken/werkplaats/dingen7.", "plekken/werkplaats/werknacht7.", "plekken/werkplaats/havenraam."), "stemmen": ("_wachter", "toesbihoena_baba", "bichajr_baba"), "geluid": ["dik", "rots", "trapgat", "wachterskamer", "lampdeur", "lamp", "torenspel", "kadenacht7"], "namen": "",      # wachter@iets gaat vanzelf mee
        "scripts": ["kern/regie/lampje.gd", "kern/regie/druppels.gd", "kern/regie/trapgat.gd", "kern/regie/torenwerk.gd", "kern/regie/tweesnuiten.gd", "kern/regie/eigennaam.gd", "ui/tweesnuit.gd*", "ui/eigennaam.gd*", "ui/lampvlak.gd*", "ui/lampbeeld.gd*", "ui/lampzee.gd*", "ui/druppelvang.gd*", "ui/torenwerk*.gd*", "ui/druppelbeeld.gd*", "ui/gatvlak.gd*", "plekken/rots/*.gd*", "plekken/trapgat/*.gd*", "plekken/wachterskamer/*.gd*", "plekken/lampdeur/*.gd*", "plekken/lamp/*.gd*", "plekken/kade/kadenacht7.gd", "plekken/kade/schaduwdans.gd", "plekken/werkplaats/werknacht7.gd", "plekken/werkplaats/havenraam.gd"]},
}
# De tweede deur (docs/REEKS.md): verhaal 8 en verder spelen in de stad die er al is, met de dieren die er al zijn. Nieuw is alleen het kunstje, de zinnen en het Arabisch
VERHALEN[8] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "8", "stemmen": (), "geluid": [], "namen": "", "scripts": ["kern/regie/kopstaart.gd"]}
for _v in (9, 10): VERHALEN[_v] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": []}      # de rest van de tweede deur: nog niet gebouwd
VERHALEN[11] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": ["kern/regie/waar.gd"]}      # de derde deur; ui/waarbeeld.gd en ui/hangbeeld.gd zitten in het eerste pakket: de vierde deur gebruikt ze ook
for _v in (12, 13): VERHALEN[_v] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": []}      # de rest van de derde deur: nog niet gebouwd
VERHALEN[14] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": ["kern/regie/doe.gd", "ui/doebeeld.gd"]}      # de vierde deur
for _v in (15, 16): VERHALEN[_v] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": []}      # de rest van de vierde deur: nog niet gebouwd
VERHALEN[17] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": ["kern/regie/wortel.gd"]}      # de vijfde deur
for _v in (18, 19): VERHALEN[_v] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": []}      # de rest van de vijfde deur: nog niet gebouwd
VERHALEN[20] = {"plekken": set(), "dieren": set(), "vellen": (), "tweede": "~", "stemmen": (), "geluid": [], "namen": "", "scripts": ["kern/regie/zinlezen.gd", "kern/regie/tekst.gd", "ui/blad.gd"]}      # de zesde deur
PER_VERHAAL = 5                                                   # zoveel hoofdstukjes heeft een verhaal (kern/staat.gd)
PAKKETTEN = ["straks.pck"] + [f"verhaal{v}.pck" for v in VERHALEN]
PAS_LATER = ["kern/regie/bordwerk.gd", "kern/regie/meekijkers.gd", "ui/toeter.gd", "ui/eigenbord.gd", "ui/tekenbord.gd", "plekken/dak/*.gd", "spelletjes/*.gd", "schermen/spel/*.gd", "schermen/spelletjes/*.gd", "schermen/mijnletters/*.gd", "ui/spelbeeld.gd"]      # deze scripts zitten in index.pck, maar er loopt er geen in hoofdstukje 1
GELUID_LATER = {"papier"}                                         # de balk noemt dit geluidje, maar pas als je je boekje hebt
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
def pakket_van(nr): return 0 if nr < 2 else 1 + (nr - 1) // PER_VERHAAL      # 2 tot en met 5 zitten in straks.pck (1), 6 tot en met 10 in verhaal2.pck (2), 11 tot en met 15 in verhaal3.pck (3), en zo verder

def wat_later_komt(spel):
    """Een functie: in welk pakket hoort dit bestand (zoals het in spel/ heet)? 0 = index.pck, 1 = straks.pck, 2 = verhaal2.pck, 3 = verhaal3.pck, 4 = verhaal4.pck, 5 = verhaal5.pck, 6 = verhaal6.pck, 7 = verhaal7.pck"""
    kaart = lambda f: json.loads((spel / f).read_text())
    vanaf = {k: int(d.get("vanaf", 1)) for k, d in kaart("verhaal/zinnen.json")["zinnen"].items() if isinstance(d, dict)}
    klinkt = lambda p: kaart(f"plekken/{p}/plek.json").get("geluid", "")
    plekken = {p.name for p in (spel / "plekken").iterdir() if (p / "plek.json").exists()}
    van_plek = {p: next((v for v, q in VERHALEN.items() if p in q["plekken"]), 0 if p in EERST["plekken"] else 1) for p in plekken}
    sfeer = {}                                                   # een laag geluid hoort bij het eerste pakket met een plek waar hij klinkt
    for p, nr in van_plek.items(): sfeer[klinkt(p)] = min(nr, sfeer.get(klinkt(p), 9))
    sfeer["nacht"] = min(1, sfeer.get("nacht", 9))
    sfeer |= {"straal": 6, "vaart": 6, "feest": 7}                        # de spelletjes van verhaal 6 (kern/regie/straal.gd en sleep.gd) klinken over de laag van de plek heen
    van_sfeer = lambda n: sfeer.get(n, next((nr for p, nr in van_plek.items() if n.startswith(p + "_")), 2))      # markt_open: de markt, als hij open is
    # het Arabisch van het begin
    woorden = kaart("kern/woorden.json")["woorden"]
    van_woorden = lambda ws: {x for w in ws for x in {f"woord_{w}"} | {l["zegt"] for l in woorden[w]["letters"]} | {h["klank"] for h in woorden[w]["hokjes"]}}
    zegt = {f"klank_{l}" for l in EERST["letters"]} | {"naam_" + k.rsplit("_", 1)[0] for k in kaart("kern/letters.json")["letters"]} | van_woorden(EERST["woorden"])
    # de scripts die alleen van een later verhaal zijn. Noemt een script van eerder de klasse van een van hen, dan blijft die bij de rest
    kaal = lambda p: re.sub(r"#.*", "", p.read_text())
    gd = {p: p.relative_to(spel).as_posix() for p in spel.rglob("*.gd") if "tests" not in p.parts and ".godot" not in p.parts}
    van_script, laat = {}, set()                                 # {script: verhaal}; laat = alles van dit verhaal of van een later
    for v in sorted(VERHALEN, reverse=True):
        hier = {p for m in VERHALEN[v]["scripts"] for p in spel.glob(m)}
        mijn = {p for p, n in gd.items() if p not in laat and (pakket_van(hoofdstuk(n)) == v or p in hier)}
        while True:
            rest = "\n".join(kaal(p) for p in gd if p not in mijn | laat)
            genoemd_ = {p for p in mijn if (m := re.search(r"^class_name (\w+)", p.read_text(), re.M)) and re.search(rf"\b{m[1]}\b", rest)}
            if not genoemd_: break
            mijn -= genoemd_
        van_script |= {gd[p]: v for p in mijn} | {p.relative_to(spel).as_posix(): v for p in hier if p.suffix == ".gdshader"}; laat |= mijn
    # de letters en woorden van elk verhaal, en wat die zeggen
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "woorden")); import spel as tabel
    ws = {v: {tabel.id_van_woord(w) for r in tabel.TABEL if r[0].split(".")[0] == str(v) for w in r[3].split()} | {tabel.id_van(tabel.latijn(tabel.gezegd(r[1]))) for r in tabel.SAMEN if r[0].split(".")[0] == str(v)} for v in (1, *VERHALEN)}
    zelf = {f"woord_{tabel.id_van_woord(w)}": int(r[0].split(".")[0]) for r in tabel.TABEL for w in r[4].split() if w in tabel.ZEGT_ZELF} | {f"qamar_kriebel_{i}": 6 for i in (1, 2)}      # een bord dat het kind niet leest, maar dat zichzelf een keer zegt
    letters = {v: {tabel.wie(c) for r in tabel.TABEL if r[0].split(".")[0] == str(v) for c in r[1].split()} for v in VERHALEN}
    namen = {tabel.wie(c): v for v in reversed(VERHALEN) for c in VERHALEN[v]["namen"]}      # letters die eerder al even langskomen: dan is alleen hun naam eerder nodig
    al = {tabel.wie(c) for q in VERHALEN.values() for c in q.get("al", "")}
    een = van_woorden(ws[1]) | {f"stuk_{l}{a}" for l in "bnr" for a in ("a", "aa")}      # de toeter van hoofdstukje 4
    hokje = {l: woord["hokje"] for l, woord in kaart("kern/woorden.json")["letters"].items()}
    achter = {tabel.wie(c): a for v in VERHALEN for r in tabel.TABEL if r[0].split(".")[0] == str(v) for c in r[1].split() if (a := tabel.ACHTER.get(c, "_dik" if c in tabel.DIK else ""))}      # stuk_ha_dik, stuk_a_ajn
    apart = {v: {f"stuk_{hokje[l].strip(chr(39))}{k}{achter[l]}" for l in letters[v] if l in achter for k in ("a", "aa", "i", "ie", "oe", "oeoe", "an")} for v in VERHALEN}
    toetert = {v: "|".join([*("bnr" if v == 2 else ""), *(hokje[l] for l in letters[v] if hokje[l] and l not in achter)]) for v in VERHALEN}      # de toeter van elk verhaal: elke letter die het kind er leert, met alle drie de tekens. Sinds verhaal 3 ook Alif vooraan: a, i, oe
    def arabisch(n):
        if n in een: return 1
        if n in zelf: return zelf[n]
        if n.startswith("bel_"): return 5                         # de paren voor de bel van verhaal 5
        if n.startswith("naam_") and n[5:] in namen: return namen[n[5:]]
        if n.startswith(("klank_", "naam_")): return next((v for v in VERHALEN if n.split("_", 1)[1] in letters[v]), 1)
        for v in VERHALEN:
            if n in van_woorden(ws[v]) or n.startswith("groet_") and n.endswith(VERHALEN[v]["stemmen"]): return v
            if n in apart[v]: return v
            if re.fullmatch(rf"stuk_(?:(?:{toetert[v]})(?:aa?|ie?|(?:oe)+){({2: '|oeoe|ie', 3: '|a|i|oe', 6: '|[a-z]*an'}.get(v, ''))})", n): return v
        if n.startswith("woord_") and n[6:] in woorden: return max([1, *(v for v in VERHALEN if any(l["wie"] in letters[v] for l in woorden[n[6:]]["letters"]))])      # een naam die in geen rij staat (Sabir, Zafir): van het verhaal van zijn laatste letter
        return max(VERHALEN) if n.startswith("stuk_") else 1
    # de geluidjes van een verhaal staan in hun eigen bestand (een houding kan net zo heten: jojo)
    geluid = {n: v for v in VERHALEN for f in VERHALEN[v]["geluid"] if (p := Path(__file__).resolve().parents[1] / f"geluid/{f}.py").exists() for n in re.findall(r"^@\w+\(['\"](\w+)['\"]", p.read_text(), re.M)}
    # en de andere: wat het begin noemt, met zijn hele naam of met een stuk ervan ("letter_" + letter)
    def wat_noemen(zonder, ook):
        t = "\n".join(p.read_text() for p in [*gd, *(q for e in ook for q in (spel / "plekken" / e).glob("*.json"))] if p not in zonder)
        genoemd = set(re.findall(r'"([a-z_0-9@]+)"', t)); stukken = tuple(n for n in genoemd if n.endswith("_"))
        return lambda n: n in genoemd or re.sub(r"_\d+$", "", n) in genoemd or n.startswith(stukken)
    scripts = lambda v: {p for p, n in gd.items() if van_script.get(n, 0) >= v}      # alles vanaf dit verhaal
    noemt = [wat_noemen({p for m in PAS_LATER for p in spel.glob(m)} | {p for p, n in gd.items() if hoofdstuk(n) > 1} | scripts(2), EERST["plekken"])] + [
        wat_noemen(scripts(v), {p for p, nr in van_plek.items() if nr < v}) for v in VERHALEN]
    def wanneer(n):
        if hoofdstuk(n): return pakket_van(hoofdstuk(n))
        if v := van_script.get(n.removesuffix("c").removesuffix(".remap").removesuffix("c")): return v
        if m := re.match(r"stem/nl/(.+?)(-\d+)?\.ogg", n): return pakket_van(vanaf.get(m[1], 1))
        if m := re.match(r"stem/ar/(.+)\.ogg", n): return 0 if m[1] in zegt - {f"naam_{l}" for v in VERHALEN if v > 2 for l in letters[v] - al} - {f"naam_{l}" for l in namen} else arabisch(m[1])
        if v := next((v for v, q in VERHALEN.items() if n.startswith(q.get("bestanden", ()) or "/")), 0): return v
        if m := re.match(r"plekken/([^/]+)/(?!.*\.gd)", n): return van_plek.get(m[1], 0)
        if m := re.match(r"geluid/sfeer/(.+)\.ogg", n): return van_sfeer(m[1])
        if m := re.match(r"geluid/letter_(.+)\.ogg", n): return next((v for v in VERHALEN if m[1] in letters[v]), geluid.get("letter_" + m[1], 0))      # de opgerolde Taa en het losse vogeltje zijn geen letter, maar hebben wel een toon
        if m := re.match(r"geluid/(.+?)(_\d+)?\.ogg", n): return geluid.get(m[1]) or int(m[1] in GELUID_LATER) or next((nr for nr, f in enumerate(noemt) if f(m[1])), 2)
        if (m := re.match(r"beeld/portretten/([^/@.]+)\.", n)) and m[1] in PROFIEL: return 0      # de koppen waaruit een profiel kiest: het beginscherm heeft ze meteen nodig
        if m := re.match(r"beeld/(?:dieren|portretten)/([^/@.]+)(@\w+)?", n):
            if m[1] in EERST["dieren"]: return next((v for v, q in VERHALEN.items() if m[2] and m[1] + m[2] in q["dieren"]), 0)      # jij en Stip zijn er meteen, maar hun zwemvest is van verhaal 6
            if m[2] and (v := next((v for v, q in VERHALEN.items() if m[1] + m[2] in q["dieren"]), 0)): return v      # leeuw@raam is van 7, de leeuw zelf van 3
            return next((v for v, q in VERHALEN.items() if {m[1], m[1] + (m[2] or "")} & q["dieren"] or m[1][-1] == q["tweede"]), 1)      # rana2 = houdingen die er later bij kwamen
        if v := next((v for v, q in VERHALEN.items() if n.startswith(tuple("beeld/" + b for b in q["vellen"]))), 0): return v
        return int(n.startswith("beeld/figuren."))                 # losse stukjes van Baba, Rana en Nabil
    return wanneer

def splits(uit, spel):
    eerst = uit / "index.pck"
    for n in PAKKETTEN: (uit / n).unlink(missing_ok=True)
    kop, alles = lees(eerst)
    wanneer, van = wat_later_komt(spel), {}
    for naam, (inhoud, _) in alles.items():                      # wat Godot van een plaatje of een geluid maakte staat in .godot/imported; het .import-bestand zegt waar
        if naam.endswith(".import"):
            for m in re.findall(rb'"res://(\.godot/imported/[^"]+)"', inhoud): van[m.decode()] = naam
    kaal = lambda n: van.get(n.removeprefix("res://"), n).removeprefix("res://")
    waar = {n: wanneer(kaal(n)) for n in alles}
    nummers = [sorted({hoofdstuk(kaal(n)) for n, w in waar.items() if w == nr} - {0}) for nr in range(1, len(PAKKETTEN) + 1)]
    weg = {}                                                     # van een verhaal is er nog geen hoofdstukje: dan geen pakket erbij
    while len(nummers) > 1 and not nummers[-1]:
        nr = len(nummers); nummers.pop()
        if nr > 2: weg |= {n: v for n, v in alles.items() if waar[n] == nr}
        else: waar = {n: min(w, nr - 1) for n, w in waar.items()}
    alles = {n: v for n, v in alles.items() if n not in weg}
    if weg and (z := "verhaal/zinnen.json") in alles:            # de lijst met zinnen zit in het eerste pakket: zonder die van een verhaal dat er nog niet is
        d = json.loads(alles[z][0]); d["zinnen"] = {k: q for k, q in d["zinnen"].items() if pakket_van(int(q.get("vanaf", 1))) <= len(nummers)}
        alles[z] = (json.dumps(d, ensure_ascii=False, indent=0).encode(), alles[z][1])
    if not nummers[0]: return print("niets voor straks: alles zit in index.pck")
    if not all(nummers[:7]): raise SystemExit(f"SPLITS FOUT: er is een verhaal overgeslagen: {nummers}")
    # Achter een latere deur (docs/REEKS.md) mag een verhaal nog ontbreken: verhaal 11 is er voor 9 en 10. Dan komt er van die twee geen pakket, en wat daar toch van was gaat mee met het eerste pakket erna.
    # Het spel en de pagina tellen alleen de pakketten die er zijn, op volgorde (kern/straks.gd, web/straks.js).
    er = [nr for nr in range(1, len(nummers) + 1) if nummers[nr - 1]]
    naar = {nr: next(q for q in er if q >= nr) for nr in range(1, len(nummers) + 1)}
    waar = {n: naar.get(w, w) for n, w in waar.items()}
    delen = [{n: v for n, v in alles.items() if waar[n] == nr} for nr in [0, *er]]
    namen_ = [PAKKETTEN[nr - 1] for nr in er]; nummers = [nummers[nr - 1] for nr in er]
    delen[0]["straks.json"] = (json.dumps({"pakketten": nummers}).encode(), 0)
    for pad, deel in zip([eerst, *(uit / n for n in namen_)], delen): schrijf(pad, kop, deel)
    samen = {}
    for pad, _ in zip([eerst, *(uit / n for n in namen_)], delen): samen |= lees(pad)[1]
    if samen != {**alles, "straks.json": delen[0]["straks.json"]}: raise SystemExit("SPLITS FOUT: er raakte iets kwijt")
    maat = lambda pad: f"{pad.stat().st_size / 1e6:.2f} MB"
    print(f"index.pck {maat(eerst)} in {len(delen[0])} bestanden" + "".join(f", {n} {maat(uit / n)} in {len(d)} (hoofdstukje {', '.join(map(str, h))})" for n, d, h in zip(namen_, delen[1:], nummers)))
    if weg: print(f"  nog niet erin, want het verhaal is er nog niet: {len(weg)} bestanden, {sum(len(v[0]) for v in weg.values()) / 1e6:.2f} MB: " + ", ".join(sorted({"/".join(kaal(n).split("/")[:2 if not kaal(n).startswith("beeld") else 3]) for n in weg})))

if __name__ == "__main__":
    splits(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[2] / "spel")
