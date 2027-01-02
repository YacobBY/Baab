#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Een woord met iets ervoor of erachter (de tweede deur en verder): بَابٌ een deur, اَلْبَابُ de deur, قِطَّتَانِ twee poezen, كِتَابِي mijn boek.
Zo'n vorm staat niet los in de woordenbank. Hij wordt hier gemaakt uit het grondwoord, volgens een vaste regel, en nagekeken:
  vormen.py                     -> kijkt vormen.tsv na: klopt elke vorm met zijn regel, staat het grondwoord in de bank, zijn alle tekens er, en wat zegt het woordenboek (hij of zij, en krijgt het wel een -oen)
  vormen.py de شَمْس een قِطّ     -> laat zien wat een regel van een woord maakt
vormen.tsv: vorm, grondwoord, regel, wat het betekent. Een vorm erbij: zet hem erin, en draai dit. spel.py leest het bestand mee."""
import json, re, sys, unicodedata
from pathlib import Path
from arabisch import A, AN, I, IN, SJ, SU, U, UN, ZON, latijn, mist, ontleed
HIER = Path(__file__).resolve().parent
N = lambda w: unicodedata.normalize("NFC", w)
TEKEN = {A, I, U, AN, IN, UN, SJ, SU}

def _kaal_eind(w):
    """het woord zonder wat er op zijn laatste letter staat dat bij de uitgang hoort: een rondje. Het dubbel-teken blijft"""
    w = N(w)
    while w and w[-1] in (SU, A, I, U, AN, IN, UN): w = w[:-1]
    return w
def _kan(w):
    laatste = [c for c in N(w) if c not in TEKEN and not unicodedata.combining(c)][-1]
    if laatste in "ىاي" and not (laatste == "ي" and SJ in N(w)[-2:]): raise ValueError(f"{w}: eindigt op een lange klinker; daar gaat de uitgang anders, doe het met de hand en zet er een bron bij")
def _uitgang(w, teken): _kan(w); return N(_kaal_eind(w) + teken)
def _lidwoord(w):
    w = N(w); eerste = w[0]
    if eerste in "اٱ": raise ValueError(f"{w}: begint met een Alif die alleen vooraan klinkt; doe het met de hand")
    if eerste in ZON:
        rest = w[1:]; t = ""
        while rest and rest[0] in TEKEN: t += rest[0]; rest = rest[1:]
        return N("اَل" + eerste + SJ + t + rest)
    return N("اَلْ" + w)
def _vast(w):
    """het woord klaar om er iets achter te schrijven: de opgerolde Taa wordt een gewone"""
    w = _kaal_eind(w); return w[:-1] + "ت" if w.endswith("ة") else w
def _zij_deed(w):
    """van "hij deed" naar "zij deed": Taa met een rondje erachter. Alleen voor een doe-woord dat op een medeklinker met een a-streepje eindigt (فَتَحَ, قَالَ, جَاءَ); eindigt het op een lange klinker (دَعَا, مَشَى), dan gaat het anders"""
    w = N(w)
    if not w.endswith(A): raise ValueError(f"{w}: eindigt niet op een a-streepje; doe het met de hand en zet er een bron bij")
    return N(w + "ت" + SU)
REGELS = {
    "een": lambda w: _uitgang(w, UN),                       # بَابٌ: een deur (wie of wat het is)
    "een_i": lambda w: _uitgang(w, IN),                     # بَابٍ: na een klein woord
    "de": lambda w: _uitgang(_lidwoord(w), U),              # اَلْبَابُ
    "de_i": lambda w: _uitgang(_lidwoord(w), I),            # اَلْبَابِ: na een klein woord
    "de_a": lambda w: _uitgang(_lidwoord(w), A),            # اَلْبَابَ: met wie het gebeurt
    "dan_de_i": lambda w: N(_uitgang(_lidwoord(w), I).replace("اَل", "ال", 1)),      # فِي الْبَيْتِ: in een zin, na een klein woord. De Alif is dan stil en krijgt geen teken
    "dan_de": lambda w: N(_uitgang(_lidwoord(w), U).replace("اَل", "ال", 1)),
    "dan_de_a": lambda w: N(_uitgang(_lidwoord(w), A).replace("اَل", "ال", 1)),      # فَتَحَ الْبَابَ: in een zin, na een doe-woord: daar gebeurt het mee
    "zij_deed": lambda w: _zij_deed(w),                     # فَتَحَ hij deed open -> فَتَحَتْ zij deed open
    "en_de": lambda w: N("وَ" + _uitgang(_lidwoord(w), U)[0] + _uitgang(_lidwoord(w), U)[2:]),      # وَالْقَمَرُ: de Alif is stil en krijgt geen teken
    "zij": lambda w: N(_kaal_eind(w) + A + "ة"),            # قِطَّة: een poes
    "twee": lambda w: N(_vast(w) + A + "انِ"),               # بَابَانِ, قِطَّتَانِ
    "mijn": lambda w: N(_vast(w) + I + "ي"),                # كِتَابِي
    "jouw": lambda w: N(_vast(w) + U + "كَ"),                # كِتَابُكَ (tegen een jongen)
    "jouw_zij": lambda w: N(_vast(w) + U + "كِ"),            # كِتَابُكِ (tegen een meisje)
    "zijn": lambda w: N(_vast(w) + U + "هُ"),                # كِتَابُهُ
    "haar": lambda w: N(_vast(w) + U + "هَا"),               # كِتَابُهَا
    "ons": lambda w: N(_vast(w) + U + "نَا"),                # كِتَابُنَا
}
def maak(grond, regel):
    """De vorm die deze regel van dit woord maakt. Twee regels na elkaar met een plus: zij+een = قِطَّةٌ"""
    w = N(grond)
    for r in regel.split("+"): w = REGELS[r](w)
    return w

def lees():
    """[(vorm, grondwoord, regel, nl)]"""
    f = HIER / "vormen.tsv"
    return [tuple(N(x) for x in r.split("\t")[:4]) for r in f.read_text().splitlines()[1:] if r.strip() and not r.startswith("#")] if f.exists() else []
def _bank(): return {N(r.split("\t")[0]): r.split("\t") for f in ("woorden.tsv", "namen.tsv") for r in (HIER / f).read_text().splitlines()[1:] if r.strip()}
def woordenboek(w):
    """wat de bladzijde van dit woord zegt: {"geslacht": "m" of "f" of "", "tweeval": bool (krijgt geen -oen)}; None = de bladzijde is er niet"""
    from zoekop import kaal, pad
    p = pad(kaal(w))
    if not p.exists(): return None
    t = json.loads(p.read_text()).get("tekst", "")
    if "==Arabic==" not in t: return None
    ar = re.split(r"\n==[^=]", t.split("==Arabic==", 1)[1])[0]
    kop = [k for k in re.findall(r"\{\{ar-(?:noun|coll-noun|sing-noun|adj|proper noun)\|([^{}]*)\}\}", ar) if N(k.split("|")[0].split(":")[0].split("<")[0]) == N(w)] or re.findall(r"\{\{ar-(?:noun|coll-noun|sing-noun|adj)\|([^{}]*)\}\}", ar)
    g = ""
    for k in kop:
        d = k.split("|")
        g = g or next((x for x in d[1:] if x in ("m", "f", "m-p", "f-p", "mf", "mfbysense")), "")
    return {"geslacht": g[:1] if g in ("m", "f") else g, "tweeval": bool(re.search(r"ar-decl-(?:noun|adj)\|[^{}|]*:di", ar)) or "<di>" in ar}
def kijk_na():
    bank = _bank(); fout = []; n = 0
    for vorm, grond, regel, nl in lees():
        n += 1
        if grond not in bank: fout.append(f"{vorm}: het grondwoord {grond} staat niet in woorden.tsv of namen.tsv"); continue
        try: hoort = maak(grond, regel)
        except (KeyError, ValueError) as e: fout.append(f"{vorm}: {e}"); continue
        if hoort != vorm: fout.append(f"{vorm} ({latijn(vorm)}): de regel '{regel}' maakt van {grond}: {hoort} ({latijn(hoort)})")
        fout += [f"{vorm} ({latijn(vorm)}): letter {k} ({c}): {r}" for k, c, r in mist(vorm)]
        if not nl: fout.append(f"{vorm}: er staat niet bij wat het betekent")
        wb = woordenboek(grond)
        if wb and wb["tweeval"] and any(r in regel.split("+") for r in ("een", "een_i")): fout.append(f"{vorm}: {grond} krijgt volgens het woordenboek geen -oen (twee uitgangen)")
    return n, fout
if __name__ == "__main__":
    a = sys.argv[1:]
    if a:
        for regel, w in zip(a[::2], a[1::2]): v = maak(w, regel); print(regel, w, "->", v, latijn(v), woordenboek(w))
        sys.exit()
    n, fout = kijk_na()
    if fout: sys.exit("\n".join(fout))
    print(n, "vormen, allemaal volgens hun regel")
