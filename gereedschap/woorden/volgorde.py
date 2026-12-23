#!/usr/bin/env python3
"""Welke woorden kan een kind al lezen, als de letters in deze volgorde komen?
  volgorde.py "ا ب د ر | و ن ي ت | م س ك ل | ح ج خ ه | ف ق ز ذ | ش ع غ ث | ص ض ط ظ"
  volgorde.py --zoek            -> zoekt zelf drie goede volgordes van zeven stappen van vier letters (ongeveer een minuut)
  volgorde.py --zoek --klank 6  -> hetzelfde, maar klanken die het Nederlands niet heeft komen liever later (hoe hoger het getal, hoe sterker)
  volgorde.py --zoek --begin "ا ب د ر"   -> met een vaste eerste stap
  --kaal erbij: laat woorden met een bijzonder teken (ة ى ء ؤ ئ آ) weg."""
import argparse, math, random, sys
from pathlib import Path
from arabisch import ALLE, SPELLING, latijn, letters
HIER = Path(__file__).resolve().parent

# ============ keuzes die een ontwerper kan veranderen ============
# Een bijzonder teken gaat mee met deze letter, tenzij je het zelf ergens in de volgorde zet ("... | ة ء").
GAAT_MEE = {"أ":"ا", "إ":"ا", "آ":"ا", "ء":"ا", "ؤ":"و", "ئ":"ي", "ى":"ي", "ة":"ت"}
STER = set("آءؤئىة")                    # woorden hiermee krijgen een * : het kind moet nog een extra teken kennen. Een hamza op de alif (أ إ) telt niet als extra.
# Deze letters mogen nooit samen in een stap: ze lijken op elkaar in vorm (de eerste rij) of klank (de tweede rij).
VORM = ["بتثني", "جحخ", "دذ", "رز", "سش", "صض", "طظ", "عغ", "فق"]
KLANK = ["تط", "دض", "سص", "ثس", "ثذ", "ذز", "ذظ", "زظ", "ضظ", "حه", "حخ", "خغ", "قك"]
LIEVER_NIET = ["در", "رو", "زو", "كل", "عح", "زس"]      # mag, kost een beetje
MOEILIJK = "ثحخذصضطظعغق"                   # klanken die een Nederlands kind niet kent (de ch van خ en gh van غ halen veel kinderen wel). Alleen voor --klank.
ANDERS = 8                                 # zoveel letters uit de eerste drie stappen moeten ergens anders zitten voor we een gevonden volgorde echt anders noemen
DUN_STAP, DUN_LETTER = 6, 2                 # minder nieuwe tekenbare woorden per stap, of per nieuwe letter, heet "dun"
# =================================================================
MOEILIJK = "".join(c for c in MOEILIJK if c not in "خغ")

def lees(kaal=False):
    r = [x.split("\t") for x in (HIER / "woorden.tsv").read_text().splitlines()]; k = r[0]; ws = [dict(zip(k, x)) for x in r[1:]]
    for w in ws: w["l"] = letters(w["woord"]); w["ster"] = bool(STER & set(w["l"]))
    return [w for w in ws if not (kaal and w["ster"])]
def ontleed_volgorde(s):
    st = [[c for c in x if not c.isspace() and c not in "ـ،,"] for x in s.split("|")]; st = [x for x in st if x]; alles = [c for x in st for c in x]
    fout = [c for c in alles if c not in ALLE and c not in GAAT_MEE]; dubbel = {c for c in alles if alles.count(c) > 1}
    if fout or dubbel: raise SystemExit(f"Dit klopt niet in de volgorde: onbekend {' '.join(fout) or '-'}, dubbel {' '.join(dubbel) or '-'}")
    return st
def nodig(w, los): return {c if c in los or c not in GAAT_MEE else GAAT_MEE[c] for c in w["l"]}
def toon_woord(w): return f"{w['woord']}{'*' if w['ster'] else ''} {w['ondertitel']} ({w['betekenis']})"
def botsing(groep): return [g for g in VORM + KLANK if len(set(g) & set(groep)) > 1]
def verslag(st, ws, kort=False):
    los = {c for x in st for c in x if c in GAAT_MEE}; ken = set(); over = list(ws); tot = 0
    for i, x in enumerate(st, 1):
        ken |= set(x); nu = [w for w in over if nodig(w, los) <= ken]; over = [w for w in over if w not in nu]
        ja = [w for w in nu if w["tekenbaar"] == "ja"]; bijna = [w for w in nu if w["tekenbaar"] == "bijna"]; nee = [w for w in nu if w["tekenbaar"] == "nee"]; tot += len(ja)
        print(f"\nStap {i}:  {' '.join(x)}   -> {len(nu)} nieuwe woorden, {len(ja)} tekenbaar (samen nu {tot}), {len(bijna)} bijna, {len(nee)} niet")
        print("  te tekenen: " + (", ".join(map(toon_woord, ja)) or "geen"))
        if not kort:
            if bijna: print("  bijna:      " + ", ".join(map(toon_woord, bijna)))
            if nee: print("  niet:       " + ", ".join(map(toon_woord, nee)))
        dun = [f"maar {len(ja)} nieuwe tekenbare woorden"] if len(ja) < DUN_STAP else []
        for c in x:
            n = sum(c in nodig(w, los) for w in ja)
            if n < DUN_LETTER: dun.append(f"{c} zit in {'geen' if not n else 'maar ' + str(n)} nieuw tekenbaar woord")
        if dun: print("  DUN: " + "; ".join(dun))
        if botsing(x): print("  LET OP: lijken op elkaar en komen samen: " + ", ".join(" ".join(c for c in x if c in g) for g in botsing(x)))
    mist = [c for c in ALLE if c not in ken]
    if mist: print(f"\nNog niet aan de beurt: {' '.join(mist)}. Daardoor vallen {len(over)} woorden af.")
    return tot

def zoek(ws, klank=0, begin=None, hoeveel=3, keren=5, stappen=50000, zaad=1):
    """Begint met een willekeurige verdeling en ruilt steeds twee letters om; slechtere ruilen mogen eerst wel, later niet meer. Elke volgende volgorde moet aan het begin genoeg verschillen van de vorige (ANDERS)."""
    rng = random.Random(zaad); nr = {c: i for i, c in enumerate(ALLE)}
    wl = [([nr[c] for c in nodig(w, set())], 0.5 if w["ster"] else 1.0) for w in ws if w["tekenbaar"] == "ja"]
    vast = {nr[c] for c in begin or []}; bij = [[w for w in range(len(wl)) if l in wl[w][0]] for l in range(28)]
    nooit = {(nr[a], nr[b]) for g in VORM + KLANK for a in g for b in g if a != b}; soms = {(nr[a], nr[b]) for g in LIEVER_NIET for a in g for b in g if a != b}
    gekozen = []
    def punten(p):
        n = [0.0] * 7; per = [0] * 28
        for l, g in wl:
            st = max([p[x] for x in l]); n[st] += g
            for x in l:
                if p[x] == st: per[x] += 1
        s = sum(n[i] * (6 - i) for i in range(7)) - sum(4 * max(0, DUN_STAP - n[i]) ** 1.5 for i in range(7))      # vroeg veel, en nergens een kale stap
        s -= 6 * sum(max(0, DUN_LETTER - x) for x in per)                                                           # elke nieuwe letter meteen in een paar woorden
        groep = [[] for _ in range(7)]
        for l in range(28): groep[p[l]].append(l)
        for g in groep:
            for a in g:
                for b in g:
                    if a < b: s -= 200 * ((a, b) in nooit) + 4 * ((a, b) in soms)
        if klank: s -= klank * sum(6 - p[nr[c]] for c in MOEILIJK)
        for _, q in gekozen: s -= 40 * max(0, ANDERS - sum(x != y and min(x, y) < 3 for x, y in zip(p, q)))
        return s
    for _ in range(hoeveel):
        top = None
        for _ in range(keren):
            rest = [l for l in range(28) if l not in vast]; rng.shuffle(rest); p = [0] * 28
            for i, l in enumerate(list(vast) + rest): p[l] = i // 4
            nu = punten(p); best = (nu, p[:])
            for t in range(stappen):
                warm = 14 * (1 - t / stappen) ** 2 + 0.05; a, b = rng.choice(rest), rng.choice(rest)
                if p[a] == p[b]: continue
                p[a], p[b] = p[b], p[a]; s = punten(p)
                if s >= nu or rng.random() < math.exp((s - nu) / warm):
                    nu = s
                    if s > best[0]: best = (s, p[:])
                else: p[a], p[b] = p[b], p[a]
            if not top or best[0] > top[0]: top = best
        gekozen.append(top)
    vaak = lambda l, st, p: -sum(1 for w in bij[l] if max(p[x] for x in wl[w][0]) == st)
    return [(s, [[ALLE[l] for l in sorted((l for l in range(28) if p[l] == st), key=lambda l: vaak(l, st, p))] for st in range(7)]) for s, p in gekozen]

if __name__ == "__main__":
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("volgorde", nargs="?"); a.add_argument("--zoek", action="store_true"); a.add_argument("--klank", type=float, default=0); a.add_argument("--begin")
    a.add_argument("--kaal", action="store_true"); a.add_argument("--kort", action="store_true", help="alleen de tekenbare woorden"); a.add_argument("--hoeveel", type=int, default=3); a.add_argument("--zaad", type=int, default=1)
    o = a.parse_args(); ws = lees(o.kaal)
    if o.zoek:
        begin = [c for x in ontleed_volgorde(o.begin or "") for c in x]
        if any(c not in ALLE for c in begin) or len(begin) > 28: raise SystemExit("--begin: alleen de gewone 28 letters, dus ا en niet أ")
        if len(begin) % 4: raise SystemExit("--begin: geef hele stappen van vier letters")
        for i, (s, st) in enumerate(zoek(ws, o.klank, begin, o.hoeveel, zaad=o.zaad), 1):
            print(f"\n{'=' * 20} Volgorde {i} ({s:.0f} punten)\n" + " | ".join(" ".join(x) for x in st)); verslag(st, ws, True)
    elif o.volgorde and o.volgorde.strip(" |"): verslag(ontleed_volgorde(o.volgorde), ws, o.kort)
    else: a.print_help()
