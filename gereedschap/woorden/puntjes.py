#!/usr/bin/env python3
"""Zoekt in woorden.tsv groepjes woorden die op elkaar lijken, en schrijft puntjes.tsv. Drie soorten:
  puntjes   precies dezelfde romp, alleen de puntjes (en soms de klinkertekens) verschillen
  klank     een letter anders, en die twee letters klinken voor een Nederlands kind bijna hetzelfde
  klinkers  dezelfde letters, alleen de klinkertekens anders
De romp wordt per plek bepaald: ن en ي lijken aan het begin en in het midden op ب, maar achteraan niet; ف en ق lijken op elkaar behalve achteraan.
  puntjes.py             -> schrijft puntjes.tsv en toont wat erin staat
  puntjes.py --romp نَوْم بُوم   -> is dit dezelfde romp?
  puntjes.py --gevaar    -> welke woorden en namen (namen.tsv) worden met andere puntjes iets grofs of naars (grof.txt)
  puntjes.py --uit بَيْت --ken "ا ب ن ر ت ي د و"   -> alles wat op die romp kan ontstaan, met alleen de letters die het kind al kent (zonder --ken: alle letters)"""
import sys, unicodedata
from collections import defaultdict
from itertools import product
from arabisch import latijn, letters, ontleed, vormen
from zoekop import HIER, kaal
OVERAL = {"ب":"TAND","ت":"TAND","ث":"TAND","ج":"HAAK","ح":"HAAK","خ":"HAAK","د":"DAAL","ذ":"DAAL","ر":"RAA","ز":"RAA","س":"SIEN","ش":"SIEN","ص":"SAAD","ض":"SAAD","ط":"TAA","ظ":"TAA","ع":"AJN","غ":"AJN",
          "ه":"HAA","ة":"HAA","ي":"JAA","ى":"JAA"}
VOORAAN_OF_MIDDEN = {"ن":"TAND","ي":"TAND","ف":"LUS","ق":"LUS"}
def romp(w):
    """de romp van elke letter op zijn plek in het woord. أ إ ؤ ئ zijn geen puntjesletters: een hamza is iets anders dan een puntje, dus die blijven zichzelf."""
    return tuple(VOORAAN_OF_MIDDEN.get(c) if v in ("begin", "midden") and c in VOORAAN_OF_MIDDEN else OVERAL.get(c, c) for c, v in vormen(w))
KLANK = [set(x) for x in ("تط", "دض", "سص", "ثس", "ثت", "ذز", "ذد", "ذظ", "زظ", "دظ", "ضظ", "حه", "حخ", "خغ", "قك", "سش", "غع", "عأ", "عإ", "هأ")]
def zonder_eind(w): return unicodedata.normalize("NFC", w).rstrip("\u064e\u064f\u0650\u0652")
def klinkers(w, eind=False): return tuple(frozenset(t) - {"\u0652"} for _, t in ontleed(w if eind else zonder_eind(w)))
# De mooiste bovenaan: groepjes die een ontwerper zou kunnen gebruiken, met waarom.
TIP = {"نَوْم":"vier woorden, een romp: slaap, uilen, dag, knoflook. Achter نَوْم en يَوْم horen dezelfde klinkers (aw); بُوم en ثُوم hebben een lange oe", "ثِيَاب":"kleren, meisjes, planten: drie keer dezelfde romp; let op de klinkers van ثِيَاب", "بَاب":"een deur met een puntje erboven is een slagtand",
       "جَبَل":"een berg, een touw en een kudde paarden", "خُبْز":"een oven vol inkt", "قِصَّة":"verhaal of zilver", "صِفْر":"een valk of een nul: ف en ق lijken hier op elkaar omdat ze in het midden staan", "كَبِير":"groot of veel: een puntje onder of drie erboven", "شَعْر":"haar of prijs", "حُرُوف":"een puntje maakt van letters een schaap: hoeroef, charoef", "قَلْب":"hart of hond: de ق komt van achter in je keel", "ثَمَر":"een schaal dadels, of toch een luipaard"}
EXTRA = [("سِعْر", "prijs", "nee"), ("زَهْر", "bloemen", "ja"), ("أَلَم", "pijn", "nee")]            # niet in woorden.tsv, wel opgezocht (Wiktionary) en goed voor een groepje
def lees():
    r = [x.split("\t") for x in (HIER / "woorden.tsv").read_text().splitlines()]; return [dict(zip(r[0], x)) for x in r[1:]]
def grof(): return {r.split("\t")[0]: r.split("\t")[1] for r in (HIER / "grof.txt").read_text().splitlines() if r.strip() and r[0] != "#"}
def broertjes(w):
    """alle schrijfwijzen zonder klinkertekens met dezelfde romp"""
    ls = letters(w); r = romp(w); vs = [v for _, v in vormen(w)]; keus = []
    for c, v, k in zip(ls, vs, r):
        s = [x for x, y in OVERAL.items() if y == k] + ([x for x, y in VOORAAN_OF_MIDDEN.items() if y == k] if v in ("begin", "midden") else [])
        keus.append(sorted(set(s) - ({"ة", "ى"} if v in ("begin", "midden") else set())) or [c])
    return {"".join(x) for x in product(*keus)} - {kaal(w)}
def namen():
    p = HIER / "namen.tsv"; return [r.split("\t")[0] for r in p.read_text().splitlines()[1:] if r.strip()] if p.exists() else []
def gevaar():
    g = grof(); ws = [(w["woord"], w["betekenis"]) for w in lees()] + [(n, "naam") for n in namen()]
    return [(w, b, x, g[x]) for w, b in ws for x in sorted(broertjes(w) & set(g))]
def uitkomsten(w, ken=None):
    """[(vorm zonder klinkertekens, woorden uit de bank met die vorm, wat grof.txt ervan zegt)]: alles wat op deze romp kan staan"""
    bank = defaultdict(list); g = grof()
    for x in lees(): bank[kaal(x["woord"])].append(x["woord"] + " " + x["betekenis"])
    return [(v, bank.get(v, []), g.get(v, "")) for v in sorted(broertjes(w) | {kaal(w)}) if ken is None or set(v) <= ken]
if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--romp"]:
        for w in a[1:]: print(w, " ".join(romp(w)))
        print("dezelfde romp" if len({romp(w) for w in a[1:]}) == 1 else "NIET dezelfde romp"); sys.exit()
    if a[:1] == ["--uit"]:
        ken = set(a[a.index("--ken") + 1].replace(" ", "")) if "--ken" in a else None
        for w in ([] if len(a) < 2 else [a[1]]):
            u = uitkomsten(w, ken); print(f"{w}: {len(u)} uitkomsten, {sum(bool(b) for _, b, _ in u)} uit de bank, {sum(bool(n) for _, _, n in u)} naar")
            for v, b, n in u: print(" ", v, "|", "; ".join(b) or "geen woord uit de bank", ("| LET OP: " + n) if n else "")
        sys.exit()
    if a[:1] == ["--gevaar"]:
        for x in gevaar(): print("{} ({}) -> {}: {}".format(*x))
        g = grof(); print("staat zelf in grof.txt:", [w["woord"] for w in lees() if kaal(w["woord"]) in g] or "geen"); sys.exit()
    ws = {w["woord"]: (w["betekenis"], w["tekenbaar"]) for w in lees()}; inlijst = set(ws); ws.update({w: (b, t) for w, b, t in EXTRA})
    rij = []; per = defaultdict(list); zelfde = defaultdict(list)
    for w in ws: per[romp(w)].append(w); zelfde[kaal(w)].append(w)
    def voeg(soort, g, wat):
        zelf = len({romp(w) for w in g}) == 1; tek = sum(ws[w][1] == "ja" for w in g); tip = next((TIP[w] for w in g if w in TIP), "")
        extra = [w for w in g if w not in inlijst]; opm = "; ".join(x for x in (tip, "niet in woorden.tsv: " + " ".join(extra) if extra else "") if x)
        rij.append([soort, " ".join(g), " ".join(latijn(w) for w in g), " / ".join(ws[w][0] for w in g), str(len(g)), "ja" if zelf else "nee", ("nee" if len({klinkers(w) for w in g}) > 1 else "ja" if len({klinkers(w, True) for w in g}) == 1 else "op de laatste na"), str(tek), wat, opm])
    for r, g in per.items():
        if len({kaal(w) for w in g}) > 1:
            pl = [" of ".join(dict.fromkeys(letters(w)[i] for w in g)) for i in range(len(r)) if len({letters(w)[i] for w in g}) > 1]; voeg("puntjes", g, ", ".join(pl))
    l = list(ws)
    for i, v in enumerate(l):
        for w in l[i+1:]:
            a1, b1 = letters(v), letters(w)
            if len(a1) != len(b1) or klinkers(v) != klinkers(w): continue
            an = [(x, y) for x, y in zip(a1, b1) if x != y]
            if len(an) == 1 and set(an[0]) in KLANK and romp(v) != romp(w): voeg("klank", [v, w], " of ".join(an[0]))
    for k, g in zelfde.items():
        if len(g) > 1: voeg("klinkers", g, "alleen de klinkertekens")
    rang = {"puntjes": 0, "klank": 1, "klinkers": 2}; rij.sort(key=lambda r: (rang[r[0]], not r[-1] or r[-1].startswith("niet"), -int(r[4]), -int(r[7])))
    kop = "soort woorden ondertitels betekenissen aantal zelfde_romp zelfde_klinkers tekenbaar verschil opmerking".split()
    (HIER / "puntjes.tsv").write_text("\n".join("\t".join(r) for r in [kop] + rij) + "\n")
    for r in rij: print(" | ".join([r[0], r[1], r[3], "romp " + r[5], "klinkers " + r[6], r[8]]))
