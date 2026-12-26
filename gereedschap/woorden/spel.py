#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt spel/kern/woorden.json: de letters, de borden en de groeten van het spel (het formaat staat in docs/BOUW.md).
  spel.py            -> schrijft het bestand, en zegt welke opnames de borden en de dieren kunnen vragen
Een letter of een bord erbij: in de tabel hieronder, nooit in het json-bestand. Een groet erbij: in GROETEN.md, bij "In het spel", met bron. Het stopt als een woord niet in
woorden.tsv of namen.tsv staat, als het kind er een letter of een klinkerteken in tegenkomt dat nog niet aan de beurt was, of als er een klinkerteken mist."""
import json, re, sys, unicodedata
from pathlib import Path
from arabisch import A, AN, DIK, DOLK, I, IN, NAAM, SJ, SPELLING, SU, TEKENS, U, UN, hokjes, lamalif, latijn, letters, mist, ontleed, vormen
HIER = Path(__file__).resolve().parent
UIT = HIER / "../../spel/kern/woorden.json"

# ============ DE TABEL: wat komt waar ============
# Verhaal.hoofdstukje, nieuwe letters, nieuwe klinkertekens, borden die het kind hier voor het eerst leest, en borden die dof blijven (dan alleen om letters op te wekken).
# Een klinkerteken heet zoals het klinkt: a i oe (kort), aa ie "lange oe" (met Alif, Jaa of Waaw erachter), stil (rondje), dubbel, an.
TABEL = [
    ("1.1", "ب ا", ["aa"], "بَاب", "مَنَارَة"),                                                                  # de poort; het stadsbord
    ("1.2", "ن", [], "نَاب", "مَاء خُبْز نَافِذَة"),                                                                # de deur van Baba; de fontein, de bakker, het raam
    ("1.3", "ر", [], "نَار", "كِتَاب بَحْر قَارِب فِنْجَان مِصْبَاح سَرِير نَهْر دُكَّان"),                              # het fornuis; de wand
    ("1.4", "", ["a"], "رَنَا بَابَا", ""),                                                                      # de hut; het roepbord
    ("2.1", "ت و", ["oe", "lange oe"], "تُوت", ""),                                                             # de tuindeur, en in 2.2 de moerbeiboom
    ("2.2", "", [], "بَنَات نَبَات", ""),                                                                        # het bloembed
    ("2.3", "د", [], "دَار نُورَا", ""),                                                                         # het tuinhuis, het bordje van Noera
    ("2.4", "ي", ["i", "ie"], "يَد يَارَا بَرِيد وَيَارَا", ""),                                                   # de wegwijzer, het bordje van Yara, de brievenbus, het kaartje aan het pakje (en Yara)
    ("2.5", "", [], "نُور", ""),                                                                                # de lantaarn
    ("3.1", "ك", [], "كِتَاب", ""),                                                                              # de boekdeur, en het etiket van het grote boek; stond in 1.3 dof op de wand
    ("3.2", "ل", ["stil"], "لَا لَيْل", ""),                                                                     # de koektrommel, het gordijn
    ("3.3", "م س", [], "يَوْم نَمِر تَمْر سَمَك مَا", ""),                                                        # de haan, de dadelkraam, de viskraam, de dichte mand
    ("3.4", "أ", [], "اِسْم مَنْ أَنْتَ أَنْتِ أَنْتُمْ أَنَا أَرْنَب دِيك نَبِيل أَسَد", "ضَوْء"),                     # het grote boek, het bord van de leeuw, jouw bord; en het woord van het briefje, waar alleen Waaw wakker is
    ("3.5", "", [], "يَمِين يَسَار أَوْ سَرِير", ""),                                                             # de wijzer, het ronde bordje, de wand van Baba
]
# Twee woorden op een bord: waar het kind het voor het eerst leest, wat er staat (elk woord ervan staat ook los in de tabel), wat dat is, en het plaatje van licht erboven.
SAMEN = [
    ("3.4", "مَنْ أَنْتَ", "wie ben jij?", "vraagteken"),                                                         # het bord van de leeuw
    ("3.4", "مَنْ أَنْتِ", "wie ben jij? (tegen een meisje)", "vraagteken"),                                       # hetzelfde bord, als het kind het laatste streepje onder zet
    ("3.4", "مَنْ أَنْتُمْ", "wie zijn jullie?", "dieren"),                                                        # en met Miem erachter
    ("3.4", "أَنَا أَرْنَب", "ik ben een konijn", "konijn"),                                                      # jouw bord
]
# De naam van een dier dat een letter is, op een bordje van licht naast dat dier (r.naambordje): vanaf welk hoofdstukje, en hoe hij heet. Het verhaal wacht er nooit op.
NAMEN = [
    ("2.3", "دَانَا"),                                        # Dana, de dolfijn van Daal
    ("3.3", "مُنِير"),                                        # Moenier, de muis van Miem
    ("3.5", "يَاسَمِين"),                                      # Yasmin, de eend van Jaa: pas als Sien en Miem er zijn
]
LATER = "ث ز ذ ش"                                           # letters die nu alleen even om de hoek kijken
# het plaatje van licht (beeld/licht en licht2) bij een woord, als dat anders heet dan wat het betekent
PLAATJE = {"نَار": "vlam", "رَنَا": "rana", "بَابَا": "baba", "تُوت": "moerbeien", "نُورَا": "noera", "يَارَا": "yara", "وَيَارَا": "yara", "نُور": "lantaarn",
           "لَيْل": "maan", "يَوْم": "zon", "نَمِر": "luipaard", "مَا": "vraagteken", "اِسْم": "kaartje", "مَنْ": "vraagteken", "أَنْتَ": "vraagteken", "أَنْتِ": "vraagteken", "أَنْتُمْ": "dieren", "أَنَا": "konijn",
           "أَرْنَب": "konijn", "نَبِيل": "nabil", "يَمِين": "pijl_jamien", "يَسَار": "pijl_jasaar", "أَوْ": "pijlen"}
# =================================================

VOGEL = "أ"                                                 # Alif met het vogeltje. Op een bord is dat gewoon Alif, en is het vogeltje (met zijn streepje erop) wat het kind erbij schrijft
ANDERS = {"ء": "hamza", "ة": "marboeta", VOGEL: "alif_vogel"}      # geen van de 28, wel op een bord
PUNTJES = {c: (n, waar) for waar, n, cs in (("onder", 1, "بج"), ("onder", 2, "ي"), ("boven", 1, "نخذزضظغف"), ("boven", 2, "تقة"), ("boven", 3, "ثش")) for c in cs}
HEET = {A: "a", I: "i", U: "oe", AN: "an", IN: "in", UN: "oen", SU: "stil", SJ: "dubbel", DOLK: "aa"}
LANG = {"a": "aa", "i": "ie", "oe": "lange oe"}
KLINKER = {A: "streepje", U: "krul", I: "istreepje", SU: "rondje"}      # zo heten de tekens die het kind schrijft (docs/BOUW.md); en het vogeltje, van VOGEL
MAAKT_LANG = {"ا": ("klank_alif", "aa"), "ى": ("klank_alif", "aa"), "ي": ("stuk_ie", "ie"), "و": ("stuk_oeoe", "oe")}      # wat hij dan zelf zegt: de opname, en hoe je het leest

def wie(c):
    """de naam van een letter in het spel: baa. Van twee letters die in het Nederlands (bijna) hetzelfde heten krijgt de dikke er _dik achter: haa (ه) en haa_dik (ح). Saad, daad en ajn
    heten al anders dan alle andere. Zo heten ook hun opname (spel/stem/ar/naam_<naam>.ogg) en hun kaartje voor het oor (oor/kaartjes.json)"""
    return ANDERS.get(c) or NAAM[c].replace("*", "" if c in "صضع" else "_dik")
def _lang(d, i):
    """maakt deze letter alleen de klank van zijn buurman lang?"""
    return i > 0 and d[i][0] in "اوىي" and not d[i][1] and bool(d[i-1][1] & {A, I, U})
def tekens(w):
    """welke klinkertekens het kind in dit woord tegenkomt, met de namen van de tabel"""
    d = ontleed(w); uit = set()
    for i, (_, t) in enumerate(d):
        for x in t: uit.add(LANG.get(HEET[x], HEET[x]) if i + 1 < len(d) and _lang(d, i + 1) else HEET[x])
    return uit
def klank(c, t, tekst, lang_oe=False):
    """de opname van een letter met zijn tekens: klank_baa (alleen b) of stuk_baa (baa). Een lange oe lees je als een korte (toe), maar het is een andere opname: stuk_toeoe.
    Een dikke letter schrijf je in het hokje hetzelfde als zijn dunne broer, maar het is ook een andere klank: stuk_sa (س) en stuk_sa_dik (ص)"""
    return f"stuk_{tekst}{'oe' * lang_oe}{'_dik' * (c in DIK)}" if t - {SU} else f"klank_{wie(c)}"
def bord(w, nl, leesbaar):
    """alles wat het spel van een woord moet weten"""
    w = unicodedata.normalize("NFC", w); d = ontleed(w); vs = vormen(w); la = lamalif(w); groep = []
    for c in w:
        if c in TEKENS: groep[-1] += c
        else: groep.append(c)
    groep = [g + "ـ" * (v in ("begin", "midden") and i not in la) for i, (g, (_, v)) in enumerate(zip(groep, vs))]      # de لا blijft een teken
    ls = []
    for i, (g, (c, v)) in enumerate(zip(groep, vs)):
        van = sum(map(len, groep[:i])); ls.append({"wie": "alif" if c == VOGEL else wie(c), "vorm": v, "van": van, "tot": van + len(g) - 1})
        if leesbaar:                                         # wat hij hier zelf zegt, met zijn teken: de opname, en hoe je het leest. En welk teken het kind erbij schrijft
            zegt, lees = MAAKT_LANG[c] if _lang(d, i) else (klank(c, d[i][1], latijn(g)), latijn(g))
            ls[-1] |= {"zegt": zegt, "tekst": lees, "klinker": "vogeltje" if c == VOGEL else next((KLINKER[t] for t in KLINKER if t in d[i][1]), "")}
    return {"ar": w, "teken": "".join(groep), "latijn": latijn(w), "nl": nl, "leesbaar": leesbaar, "letters": ls,
            "hokjes": [{"tekst": t, "letters": n, "klank": klank(*d[n[0]], t, any(d[i][0] == "و" and _lang(d, i) for i in n)), "dik": dik} for t, n, dik in hokjes(w)] if leesbaar else []} | ({"plaatje": PLAATJE.get(w, nl)} if leesbaar else {})
def naast(w, nl, plaatje):
    """twee woorden op een bord: alles van allebei achter elkaar, met een spatie ertussen. `woorden` zegt welke letters en welke hokjes van welk woord zijn"""
    uit = {"id": id_van(latijn(w)), "ar": unicodedata.normalize("NFC", w), "teken": "", "latijn": latijn(w), "nl": nl, "leesbaar": True, "letters": [], "hokjes": [], "plaatje": plaatje, "woorden": []}
    for x in (bord(x, "", True) for x in w.split()):
        n, t, h = len(uit["letters"]), len(uit["teken"]) + bool(uit["teken"]), len(uit["hokjes"])
        uit["teken"] += " " * bool(uit["teken"]) + x["teken"]; uit["letters"] += [l | {"van": l["van"] + t, "tot": l["tot"] + t} for l in x["letters"]]
        uit["hokjes"] += [k | {"letters": [i + n for i in k["letters"]]} for k in x["hokjes"]]
        uit["woorden"].append({"woord": x["latijn"], "letters": [i + n for i in range(len(x["letters"]))], "hokjes": [i + h for i in range(len(x["hokjes"]))]})
    return uit
def bank():
    """woord -> wat het betekent; een naam betekent zichzelf"""
    lees = lambda f: [r.split("\t") for r in (HIER / f).read_text().splitlines()[1:] if r.strip()]
    return {unicodedata.normalize("NFC", r[0]): r[n] for f, n in (("woorden.tsv", 4), ("namen.tsv", 2)) for r in lees(f)}
EN = "و" + A                                                # en: die schrijf je altijd vast aan het woord erna, dus zo staat hij ook op een bord
def betekent(w, b):
    """wat er op dit bord staat, in het Nederlands; None = het staat niet in de bank. وَيَارَا is "en Yara": daarvoor moeten وَ en يَارَا er allebei in staan"""
    return b.get(w) or (f"{b[EN]} {b[w[2:]]}" if w.startswith(EN) and EN in b and w[2:] in b else None)
def groeten(tekst=None):
    """wat de dieren in het Arabisch zeggen, uit de tabel "In het spel" van GROETEN.md: (id -> {ar, latijn, nl}, wat er niet klopt). Het kind leest ze niet: elke letter mag"""
    tekst = tekst or (HIER / "GROETEN.md").read_text().split("## In het spel")[1].split("\n## ")[0]; uit = {}; fout = []
    for r in [[c.strip() for c in r.strip("| ").split(" | ")] for r in tekst.splitlines() if r.startswith("| ")][1:]:
        w, zeg, nl, _, bron = (r + [""] * 5)[:5]; w = unicodedata.normalize("NFC", w); l = latijn(w)
        fout += [f"groet {w} ({l}): letter {n} ({c}): {x}" for n, c, x in mist(w)] + [f"groet {w}: zo zeg je hem niet: {zeg}, maar {l}"] * (zeg != l) + [f"groet {w} ({l}): hier staat geen bron bij"] * (not bron)
        uit[id_van(l)] = {"ar": w, "latijn": l, "nl": nl}
    return uit, fout
def id_van(l): return re.sub("[^a-z]+", "_", l).strip("_")      # "man hoewa?" heet man_hoewa
def maak(tabel=TABEL, later=LATER, namen=NAMEN):
    """(wat er in het json-bestand komt, wat er niet klopt)"""
    b = bank(); ken = set(); kent = set(); fout = []; opname = {}; uit = {"letters": {}, "woorden": {}, "groeten": {}}; uit["groeten"], mis = groeten(); fout += mis
    for waar, nieuw, teken, lees, dof in tabel:
        ken |= set(nieuw.split()); kent |= set(teken)
        naam = [w for v, w in namen if v == waar]
        for w, leesbaar in [(x, True) for x in lees.split() + naam] + [(x, False) for x in dof.split()]:
            w = unicodedata.normalize("NFC", w); mis = [f"letter {n} ({c}): {r}" for n, c, r in mist(w)]
            if not betekent(w, b): mis.append("staat niet in woorden.tsv of namen.tsv; zoek het eerst op en zet het erbij, met bron")
            mis += [f"{c} heeft nog geen naam; zet hem in ANDERS" for c in letters(w) if c not in NAAM and c not in ANDERS]
            if leesbaar:
                mis += [f"de letter {wie(c)} ({c}) is dan nog niet aan de beurt geweest" for c in dict.fromkeys(letters(w)) if c not in ken and (c in NAAM or c in ANDERS)]
                mis += [f"het klinkerteken '{t}' is dan nog niet aan de beurt geweest" for t in sorted(tekens(w) - kent)]
            if mis: fout += [f"{waar} {w} ({latijn(w)}): {m}" for m in mis]; continue
            uit["woorden"][latijn(w)] = x = bord(w, betekent(w, b), leesbaar)
            if w in naam: del x["plaatje"]; x["naam"] = True      # het dier staat er zelf naast
            for h in x["hokjes"]:                            # haa met een ه en haa met een ح zijn twee opnames
                van = x["letters"][h["letters"][0]]["wie"]
                if opname.setdefault(h["klank"], van) != van: fout.append(f"{waar} {w} ({latijn(w)}): de opname {h['klank']} is al van {opname[h['klank']]}, en dit is {van}")
    for waar, w, nl, plaatje in [s for s in SAMEN if s[0] in {r[0] for r in tabel}]:      # elk van de twee moet dan zelf al gelezen kunnen worden: dat rekende de tabel na
        al = {unicodedata.normalize("NFC", x) for r in tabel if r[0] <= waar for x in r[3].split()}; los = [x for x in unicodedata.normalize("NFC", w).split() if x not in al]
        if los: fout += [f"{waar} {w} ({latijn(w)}): {x} staat dan nog niet zelf in de tabel" for x in los]
        else: uit["woorden"][id_van(latijn(w))] = naast(w, nl, plaatje)
    for c in [c for r in tabel for c in r[1].split()] + later.split():
        n, waar = PUNTJES.get(c, (0, "")); uit["letters"][wie(c)] = {"ar": c, "naam": NAAM.get(c, NAAM["ا"] if c == VOGEL else wie(c)).strip("*"), "hokje": "" if c in ANDERS else SPELLING.get(c, "aa"), "puntjes": n, "waar": waar}
    return uit, fout
def opnames(uit):
    """alles wat een bord of een dier aan Geluid.stem vraagt, zonder ar/ ervoor"""
    ws = [(k, w) for k, w in uit["woorden"].items() if w["leesbaar"]]
    return sorted({"groet_" + k for k in uit["groeten"]} | {"naam_" + k for k in uit["letters"] if k not in ANDERS.values()} | {l["zegt"] for _, w in ws for l in w["letters"]} | {h["klank"] for _, w in ws for h in w["hokjes"]} | {"woord_" + k for k, _ in ws})
def tekst(uit):
    """een regel per letter, per woord en per groet: zo zie je in git wat er veranderde"""
    return "{\n" + ",\n".join(f' "{k}": {{\n' + ",\n".join(f"  {json.dumps(n)}: {json.dumps(x, ensure_ascii=False)}" for n, x in v.items()) + "\n }" for k, v in uit.items()) + "\n}\n"

if __name__ == "__main__":
    uit, fout = maak()
    if fout: sys.exit("\n".join(fout))
    UIT.write_text(tekst(uit)); o = opnames(uit)
    print(f"{len(uit['letters'])} letters, {len(uit['woorden'])} borden ({sum(w['leesbaar'] for w in uit['woorden'].values())} om te lezen), {len(uit['groeten'])} groeten; {len(o)} opnames:", *o)
