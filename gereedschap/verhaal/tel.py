#!/usr/bin/env python3
"""Telt wat er in docs/VERHAAL.md staat, zodat de tabellen achterin kloppen:  python3 tel.py
  tel.py VERHAAL-2.md      telt een ander verhaal in docs/ (VERHAAL-3.md tot en met VERHAAL-7.md ook). Zegt dan ook hoe lang een hoofdstukje ongeveer duurt, vanaf verhaal 3 hoe lang een kind achter elkaar alleen maar toekijkt, en legt de tabellen achterin zelf naast de tekst (dat kan ook met VERHAAL.md erachter)
Per hoofdstukje: hoe vaak het kind iets hardop zegt (naar soort) en schrijft (per letter, vorm en hulp), en hoeveel Nederlandse zinnen er klinken en van wie.
Meldt ook elke zin van meer dan negen woorden, en of de aantallen in de koppen van de lijsten kloppen."""
import re, sys
from collections import Counter, defaultdict
from pathlib import Path
from types import SimpleNamespace
DOCS = Path(__file__).resolve().parents[2] / "docs"
LETTERS = "Baa Alif Noen Raa Taa Waaw Daal Jaa Kaaf Laam Miem Sien Sjien Thaa Zaaj Haa".split(); TEKENS = ["a-streepje", "oe-krul", "i-streepje", "rondje", "vogeltje", "dubbel-teken"]
LETTERS += "Chaa Djiem Dhaal Faa".split(); TEKENS += ["rol-Taa"]                    # verhaal 5: de opgerolde Taa (ة) heet in [schrijven] de rol-Taa
LETTERS += "diepe-Haa Qaaf Ajn Ghajn".split(); TEKENS += ["an-streepjes"]           # verhaal 6; de diepe Haa heet met een streepje, anders telt hij bij de lichte
LETTERS += "Saad dikke-Taa Zaa Daad kale-Jaa".split()                               # verhaal 7; een dikke letter heet anders dan zijn dunne broer, en kale-Jaa is Jaa zonder lichtjes (ى)
SOORT = ["nazeggen", "roepen na schrijven", "roepen", "lezen"]; VORMEN = "los vooraan midden achteraan boven onder samen gleuf pijlen hoofd".split()
DUURT = {"zin": 2.1, "letter": 14, "teken": 7, "puntjes": 15, "nazeggen": 5, "roepen na schrijven": 3, "roepen": 7, "lezen": 14, "tik": 4, "antwoorden": 6, "streepje": 9, "hand": 4, "verder": 25}      # tellen: een zin is gemiddeld 1,6 s stem en even stil; de rest is geschat voor een kind dat rustig aan doet
DUURT["spelen"] = 30                            # een spelletje naast het schrijven (vanaf verhaal 5), zolang het in de les zit. Geschat; vrij spelen telt niet mee
DUURT["naam"] = 30                              # verhaal 7: je eigen naam schrijven, wat er ook staat

def toekijken(stuk):
    """(tellen, waar): het langste stuk waarin er gepraat wordt en het kind niets doet. Alleen wat er klinkt telt mee: een zin 2,1 en iets in het Arabisch 1,3. Reken voor lopen en kijken nog een paar tellen erbij"""
    tellen = 0; meest = (0, "")
    for m in re.finditer(r"\*\*\[[^\]]+\]\*\*|«([^»]*)»|\*Arabisch", stuk):
        if m.group(0).startswith("**"): tellen = 0; continue
        tellen += DUURT["zin"] if m.group(1) else 1.3; meest = max(meest, (round(tellen, 1), m.group(1) or "Arabisch"))
    return meest
def tel(naam):
    """alles wat er in docs/<naam> te tellen is"""
    t = SimpleNamespace(tekst=(DOCS / naam).read_text(), hardop={}, geschreven=Counter(), zelf=Counter(), doet=defaultdict(Counter), kijkt={}, zinnen=Counter(), wie=Counter(), lang=[], alle=[])
    def tel_zinnen(stuk, waar):
        spreker = "Stip"                               # hints en vaste zinnen zijn van Stip; elke regel begint weer bij haar
        for m in re.finditer(r"(\n)|\*\*([A-Z][a-z]+)(?::\*\*|\*\*(?: \([^)]*\))?:)|«([^»]*)»", stuk):
            if m.group(1): spreker = "Stip"; continue
            if m.group(2): spreker = m.group(2); continue
            t.zinnen[waar] += 1; t.wie[spreker] += 1; t.alle.append(m.group(3))
            if len(m.group(3).split()) > 9: t.lang.append(m.group(3))
    for d in re.split(r"^## ", t.tekst, flags=re.M):
        kop = d.split("\n", 1)[0]
        if kop.startswith("Hoofdstukje"):
            nr = kop.split(".")[0].split()[1]; t.hardop[nr] = Counter(re.findall(r"\*\*\[(nazeggen|roepen na schrijven|roepen|lezen)\]\*\*", d))
            t.zelf.update(re.findall(r"\*\*\[roepen\]\*\* \"(\w+)\"", d))
            schrijft = re.findall(r"\*\*\[schrijven\]\*\* (?:het |de )?([\w-]+), (\w+), \*(\w+)\*", d)
            assert len(re.findall(r"\*\*\[schrijven\]\*\*", d)) == len(schrijft), "een [schrijven] zonder letter, vorm en hulp in hoofdstukje " + nr
            for l, v, h in schrijft:
                assert l in LETTERS + TEKENS and {v, h} <= set(VORMEN), f"dit ken ik niet, in hoofdstukje {nr}: {l}, {v}, {h}"
                t.doet[nr]["teken" if l in TEKENS else "letter"] += 1
                for wat in (v, h, "samen"): t.geschreven[(l, wat)] += 1
            for w in ("tik", "puntjes", "antwoorden", "streepje", "hand", "naam", "spelen"): t.doet[nr][w] = len(re.findall(rf"\*\*\[{w}\]\*\*", d))
            verhaal = re.split(r"^### (?:Waar alles is|Als het anders loopt|Hints)", d, flags=re.M)[0]
            tik = re.search(r"^### Waar je op kunt tikken.*?(?=^### )", verhaal, flags=re.M | re.S)
            t.kijkt[nr] = toekijken(verhaal.replace(tik.group(0), "") if tik else verhaal)
            tel_zinnen(verhaal.replace(tik.group(0), "") if tik else verhaal, "verhaal " + nr); tel_zinnen(d.replace(verhaal, "") + (tik.group(0) if tik else ""), "tikken, hints en anders " + nr)
        elif kop.startswith("Zo lees je dit"): tel_zinnen(re.sub(r"«Zo»", "", d), "vaste zinnen")
    t.keer = sum(sum(c.values()) for c in t.hardop.values()); t.woord = sum(c["lezen"] for c in t.hardop.values())
    return t
def wat_het_doet(t, nr): return Counter(zin=t.zinnen["verhaal " + nr], **t.doet[nr]) + t.hardop[nr]
def duur(t, nr): return (DUURT["verder"] + sum(DUURT[k] * x for k, x in wat_het_doet(t, nr).items())) / 60
def nummer(naam): return int((re.findall(r"\d+", naam) or [1])[0])
def vorige(naam):
    """de verhalen die voor dit verhaal komen, het laatste achteraan; VERHAAL.md vergelijkt zich met zichzelf"""
    nr = nummer(naam); return [tel(f) for n in range(1, max(nr, 2)) if (DOCS / (f := "VERHAAL.md" if n == 1 else f"VERHAAL-{n}.md")).exists()]
def samen(t, wat): return sum(t.geschreven[(l, "samen")] for l in wat)

def lijsten(t):
    """[(kop, geteld, wat er in de kop staat)]"""
    uit = [(kop, len(re.sub(r"\([^)]*\)", "", rest).rstrip(".").split(";")), int(n)) for kop, n, rest in re.findall(r"^(In de tas|In de wereld) \((\d+)\): (.*)$", t.tekst, flags=re.M)]
    m = re.search(r"### Arabische opnames \((\d+)\)(.*?)^De toeter", t.tekst, flags=re.M | re.S)
    return uit + [("Arabische opnames", sum(int(x) for x in re.findall(r"\| (\d+) \|$", m.group(2), flags=re.M)), int(m.group(1)))]

def achterin(t, eerdere):
    """waar de tabellen en de getallen achterin iets anders zeggen dan de tekst. eerdere = de verhalen ervoor: met verhaal 1 vergelijkt elk ander verhaal zich"""
    eerste = eerdere[0]
    fout = []; gezien = set(); nrs = list(t.hardop); klein = lambda c: {k.lower(): n for k, n in c.items()}
    getallen = lambda s: [float(x.replace(",", ".")) if "," in x else int(x) for x in re.findall(r"\d+(?:,\d+)?", s)]      # "47 (48)" is 47 en 48, "4,5 minuten" is 4.5
    namen = lambda s: {w.lower(): int(n) for w, n in re.findall(r"(\w+) (\d+)", s)}                                       # "Stip 156, de tuinman 26"
    def zie(waar, staat, geteld):
        if staat != geteld: fout.append(f"{waar}: er staat {staat}, geteld {geteld}")
    def zin(waar, zoek, geteld, lees=getallen):
        m = re.search(zoek, t.tekst, flags=re.M); zie(waar, lees(" ".join(m.groups())) if m else "daar geen zin over", geteld)
    # de tabellen: aan een woord in de kop zie je welke het is
    hardop = lambda nr: [t.hardop[nr][s] for s in SOORT]
    alles = lambda nr: [t.zinnen["verhaal " + nr], eerste.zinnen["verhaal " + nr], t.doet[nr]["letter"], t.doet[nr]["teken"], sum(t.hardop[nr].values()), round(duur(t, nr), 1)]
    stuk = re.search(r"^## [^\n]*, geteld\n(.*?)^## ", t.tekst, flags=re.M | re.S).group(1)
    for blok in re.findall(r"(?:^\|.*\n)+", stuk, flags=re.M):
        kop, _, *rijen = [[c.strip() for c in r.strip().strip("|").split("|")] for r in blok.splitlines()]
        for eerste_vak, *r in rijen:
            wie = (eerste_vak.split() or ["?"])[-1]                      # "het a-streepje" is a-streepje
            if "gleuf" in kop: gezien.add(wie); zie("geschreven, " + wie, [int(x or 0) for x in r], [t.geschreven[(wie, v)] for v in kop[1:]])
            for naam, f in (("nagezegd", hardop), ("ongeveer", alles)):
                if naam in kop: gezien.add(f"{naam} {wie}"); zie(f"tabel met {naam}, {wie}", getallen(" ".join(r)), f(wie) if wie in nrs else [round(sum(x), 1) for x in zip(*map(f, nrs))])
    hoort = [l for l in LETTERS + TEKENS if t.geschreven[(l, "samen")]] + [f"{naam} {wie}" for naam in ("nagezegd", "ongeveer")[:1 if t.tekst == eerste.tekst else 2] for wie in nrs + ["samen"]]
    fout += [f"{x}: staat in geen tabel" for x in hoort if x not in gezien]
    # en de zinnen eromheen
    zin("hardop", r"Van de (\d+) keer hardop gaan er (\d+) over", [t.keer, t.keer - t.woord])
    zin("zelf herkend", r"Zelf herkend, per letter: ([^.]*)\.", klein(t.zelf), namen)
    zin("zinnen per stem", r"^\d+, hints en grapjes meegeteld: ([^.]*)\.", klein(t.wie), namen)
    per = [t.zinnen["verhaal " + nr] for nr in nrs]; zin("zinnen", r"^(\d+), hints en grapjes meegeteld.* klinken er (\d+): ([\d, en]+) per hoofdstukje", [sum(t.zinnen.values()), sum(per), *per])
    if t.tekst != eerste.tekst:
        zin("zinnen die er al zijn", r"Daarvan zijn er (\d+) al van verhaal 1", [sum(any(z in e.alle for e in eerdere) for z in t.alle)])
        zin("de tijd van verhaal 1", r"hoofdstukje 1 van verhaal 1 op (\d+,\d) minuten", [round(duur(eerste, "1"), 1)])
    return fout

if __name__ == "__main__":
    ander = sys.argv[1:]; t = tel(ander[0] if ander else "VERHAAL.md")
    print("HARDOP    " + "  ".join(f"{s:>20}" for s in SOORT))
    for nr, c in t.hardop.items(): print(f"  {nr}       " + "  ".join(f"{c[s]:>20}" for s in SOORT))
    print("  samen   " + "  ".join(f"{sum(c[s] for c in t.hardop.values()):>20}" for s in SOORT))
    print(f"  {t.keer} keer hardop, waarvan {t.keer - t.woord} een losse letter. Zelf herkend per letter: {dict(t.zelf)}")
    print("GESCHREVEN")
    vormen = [v for v in VORMEN if any(t.geschreven[(l, v)] for l in LETTERS + TEKENS)]
    for l in LETTERS + TEKENS:
        if t.geschreven[(l, "samen")]: print(f"  {l:11}" + "  ".join(f"{k} {t.geschreven[(l, k)]}" for k in vormen))
    print("  letters:", samen(t, LETTERS), " streepjes en krullen:" if ander else " streepjes:", samen(t, TEKENS))
    print("ZINNEN   ", sum(t.zinnen.values()), "samen"); [print(f"  {k}: {v}") for k, v in sorted(t.zinnen.items())]; print("  per stem:", dict(t.wie))
    print("  langer dan negen woorden:", t.lang or "geen")
    if ander:
        print("HOE LANG, geschat")
        for nr in t.hardop: n = wat_het_doet(t, nr); print(f"  {nr}: {duur(t, nr):.1f} minuten  " + "  ".join(f"{k} {n[k]}" for k in ("zin", "letter", "teken", "puntjes", "tik", "spelen")) + f"  hardop {sum(t.hardop[nr].values())}")
    if ander and nummer(ander[0]) > 2:              # van 1 en 2 is het al gemeten, in het spel zelf (de proeven _echt)
        print("KIJKT, het langste stuk praten zonder dat het kind iets doet"); [print(f"  {nr}: {s} tellen, tot en met: {waar}") for nr, (s, waar) in t.kijkt.items()]
    for kop, k, n in lijsten(t): print(f"LIJST     {kop}: {k} geteld, {n} in de kop")
    mis = achterin(t, vorige(ander[0])) if ander else []
    if ander: print("ACHTERIN  " + ("\n          ".join(mis) or "de tabellen en de getallen kloppen met de tekst"))
    sys.exit(1 if t.lang or mis or any(k != n for _, k, n in lijsten(t)) else 0)
