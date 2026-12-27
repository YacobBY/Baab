# SPDX-License-Identifier: GPL-3.0-or-later
"""Een Nederlandse stem zegt Arabisch: Baba, Nabil, Rana, Noera en Yara midden in een zin (maak.py). En een losse klank uit een Arabisch zinnetje knippen en keuren (arabisch/LEESMIJ.md). Hoe je een woord schrijft staat in arabisch.json, of het goed klonk zeggen de oren (oren.py).
Het stemprogramma krijgt het Arabisch met klinkertekens te lezen, en praat dan ook met een Arabische mond. Zes dingen doet het niet vanzelf:
  een hamza aan het eind (baa')   laat het weg. Daarom zegt het baa'an, waar je de hamza wel hoort. Het staartje "an" gaat eraf waar de keel dicht zit; alleen het tikje waarmee de keel weer loslaat blijft, heel zacht
  een l aan het eind (Nabil)      maakt het dik, zoals in het Nederlands; de luisteraars horen dan een r of een j. Ook daar komt eerst een staartje achter (nabielun), en dat gaat er weer af
  een b of d aan het eind (baab)  verliest zijn stem halverwege. Midden in baabun houdt hij die wel; van het staartje blijft dan 35 ms staan, zacht: dat is het nastootje (qalqala) dat er hoort
  een f aan het eind (Alif)       zegt het zo zacht dat je "ali" hoort: rond 35 dB onder de klinker, bij mensen 22 tot 28. Die wordt harder gemaakt
  lang en kort                    zijn soms te weinig verschillend. Een lange klinker die korter is dan `lang` wordt langer gemaakt, trilling voor trilling
  een woord alleen                zegt het slordig. Losse klanken worden daarom in een zinnetje gezegd (`om`) en eruit geknipt"""
import os, re, json, numpy as np
from tekst import *; from oren import *
AR = json.load(open(HIER + "/arabisch.json", encoding="utf-8")); RE_NAAM = re.compile("|".join((r"(?<=[a-z,] )" if n in AR["ook_nederlands"] else r"\b") + n + r"\b" for n in sorted(AR["woorden"], key=len, reverse=True))); LANG_ZIN, LANG_LOS = .24, .38
NL_HOORT = ("n wordt", "b wordt")                                  # in een naam midden in een Nederlandse zin: of het een b of een n is horen de Nederlandse luisteraars, die de hele zin verstaan ("papa" telt als fout). Bij een kinderstem horen de Arabische er vaak een d of een m in
def begin(O, a16, K): return O.begin(a16, K) if K[0] not in ("b", "n") else len(NAAM)      # hoort elke luisteraar de eerste letter op haar eigen toon? Zo ook: een b of n niet, de r van Rana wel

def staart(ar): return re.sub("ءْ$", "ء" + AN, re.sub("([لبدجطق])ْ$", r"\1" + UN, ar))      # na een hamza -an: het tikje waarmee hij loslaat krijgt dan de kleur van de aa. Met -un horen Nederlanders "baal"
def namen(tekst):
    """De Arabische namen in een zin: [(naam, Arabisch zoals het gezegd wordt, met staartje?), ...]. Een staartje kan alleen als er daarna even gewacht wordt."""
    uit = []
    for m in RE_NAAM.finditer(tekst): ar = AR["woorden"][m[0]]; s = staart(ar) != ar and bool(re.match(r"\s*([.,!?:…]|$)", tekst[m.end():])); uit.append((m[0], staart(ar) if s else ar, s))
    return uit
def schrijf(tekst, voor):
    """De zin met de namen anders geschreven. voor = "model": in het Arabisch. voor = "lijn": zoals een Nederlander het opschrijft, met het staartje als los woord."""
    n = iter(namen(tekst)); return RE_NAAM.sub(lambda m: (lambda q: q[1] if voor == "model" else m[0] + ((" an" if q[1].endswith(AN) else " oen") if q[2] else ""))(next(n)), tekst)

def plekken(tekst): return [len(tekst[:m.start()].split()) for m in RE_NAAM.finditer(tekst)]      # het hoeveelste woord elke naam is. Uit de hele zin: Daal is alleen na een ander woord een naam

def lengtes(w, sr, K, P, lang, hz=286):
    """Maakt elke lange klinker van K minstens `lang` s. P = waar elke klank zit (ook die erna). -> (geluid, [duur van elke lange klinker], P verschoven)"""
    P = [list(p) for p in P]; D = []
    for i, k in enumerate(K):
        if k not in TERUG: continue
        m = (P[i][0] + P[i][1]) / 2; s = [x for x in klinkers(w, sr) if x[0] - .03 <= m <= x[1] + .03]
        if not s: continue
        van, tot = max(s[0][0], P[i - 1][1] - .02 if i else 0), min(s[0][1], P[i + 1][0] + .02 if i + 1 < len(P) else 99)          # tot de klank ervoor en erna: een n of l klinkt gewoon door
        duur = tot - van
        if .05 < duur < lang: a, b = van + .3 * duur, van + .8 * duur; f = min(3., 1 + (lang - duur) / (b - a)); n = len(w); w = rek(w, sr, a, b, f, hz); d = (len(w) - n) / sr; P = [[x + d if x >= b else x for x in p] for p in P]; duur += d
        D.append(round(duur, 3))
    return w, D, P
LICHT = 1.92                                                       # F2/F1 van "baa" bij juffen met een nette uitspraak: 1,92 tot 2,70. Een Nederlandse aa van Stip: 1,61 tot 1,77; een donkere aa: 1,5 tot 1,7
def kleur(w, sr, K, P=None, hz=286):
    """F1 en F2 van de (eerste) lange aa. aa = hoort die licht te zijn? Naast een r, q, ch of w mag hij donkerder."""
    S = klinkers(w, sr); m = next(((p[0] + p[1]) / 2 for k, p in zip(K, P) if k == "aa"), None) if P else None; S = [s for s in S if m is None or s[0] - .03 <= m <= s[1] + .03]
    if "aa" not in K or not S: return {}
    F = tonen(w, sr, *max(S, key=lambda s: s[1] - s[0]), hz); return dict(F1=F[0], F2=F[1], aa=not (DONKER | {"w"}) & set(K))
def licht(q): return q["F2"] / q["F1"] if q.get("F1") and q.get("aa") else LICHT
def af(K, n): return K[:n] + ["Q"] * (K[n - 1] in STOOT)             # de klanken die er na het knippen overblijven
def knip_staart(w, sr, K, n, P, hz=286):
    """Haalt het staartje (alles na de eerste n klanken) eraf. -> (geluid, wat er gemeten is)"""
    if K[n - 1] == "'":                                              # zoals mensen het doen: de keel dicht, 0,09 s niets, en dan laat hij heel zacht los (een tikje, ruim 20 dB onder de klinker). Zonder dat tikje hoort niemand de hamza
        t, diep = dal(w, sr, P[n - 1][0] - .02, P[n][0] + .05); d = niveau(w, sr); i = j = min(int(t / STAP), len(d) - 2); top = np.percentile(d[max(0, i - 60):i], 80)
        while j < len(d) - 1 and (d[j] < top - 14 or j < i + 4): j += 1
        if t < .05: raise ValueError("de keel zit meteen dicht: daar is niets van te knippen")
        tik = randen(w[int((j * STAP - .003) * sr):int((j * STAP + .025) * sr)], sr, .002, .018); return np.concatenate([randen(w[:int((t + .008) * sr)], sr, .001, .010), np.zeros(int(.085 * sr)), tik * 10 ** (-12 / 20)]), dict(dal=round(diep))
    d = niveau(w, sr, .012, 300); a = min(int(max(0, P[n - 1][0]) / STAP), len(d) - 12); d = d[a:max(a + 12, int((P[n][0] + .05) / STAP) + 4)]; t = (a + int(np.argmax(d[4:] - d[:-4]))) * STAP; v = min(max(P[n - 1][0], t - .06), t - .02)      # t: hier gaat de mond weer open
    if K[n - 1] in STOOT: return randen(w[:int((t + .045) * sr)], sr, .001, .035), {}
    return randen(rek(w[:int(t * sr)], sr, v, t - .004, max(1., min(3., .1 / max(.02, t - v))), hz), sr, .001, .035), {}
def harder(w, sr, K, tot=None):
    """Een te zachte f aan het eind wordt harder, tot 26 dB onder de klinker (hoogstens 14 dB erbij). tot = waar hij ophoudt (s), als er nog iets na komt."""
    S = [s for s in klinkers(w, sr) if s[1] < (tot or 99)]
    if K[-1] != "f" or not S: return w
    h = niveau(w, sr, .01, 1500); a, e = int(S[-1][1] / STAP) + 6, min(len(h), int((tot or len(w) / sr) / STAP))
    if e - a < 12: return w
    f = min(14, max(0, np.percentile(niveau(w, sr), 95) - 26 - np.percentile(h[a:e], 75))); g = np.interp(np.arange(len(w)) / sr, [a * STAP - .012, a * STAP + .012, e * STAP - .012, e * STAP + .012], [0, f, f, 0 if tot else f]); return w * 10 ** (g / 20)
def _erna(W, i):
    """Begint het woord na nummer i met een klinker? Dan hoor je de hamza ervoor ("Baa is"). -> die klinker, op zijn Arabisch, of None"""
    return dict(a="a", e="i", i="i", o="u", u="u").get((W[i + 1:] or ["-"])[0][0].lower())
def in_zin(w, sr, tekst, M, O, hz):
    """Keurt elke Arabische naam in een ingesproken zin, maakt lang lang, en haalt de staartjes weg. -> (geluid, [oordeel per naam])"""
    from stem import naar16
    N = namen(tekst); L = schrijf(tekst, "lijn"); W = L.split(); plek = plekken(L); uit = []
    for (naam, ar, s), i in reversed(list(zip(N, plek))):                                                  # van achter naar voren: dan verschuift er niets dat nog moet
        tijd, _ = M.lijn(naar16(w, sr), " ".join(W)); K = klanken(ar); n = len(K) - 2 * s; erna = _erna(W, i) if K[-1] == "'" else "s" if re.search(r"['’]s\b", W[i]) else None      # Rana's zusjes: de s hoort erbij, maar niet bij de naam
        van, tot = max(0., tijd[i][0] - .08), min(len(w) / sr, tijd[i + s][1] + (.12 if not erna else .16)); K += [erna] if erna else []
        x = np.array(w[int(van * sr):int(tot * sr)]); x, D, P = lengtes(x, sr, K[:n], O.plek(naar16(x, sr), K, hz), LANG_ZIN, hz); q = O.keur(naar16(x, sr), K, hz, n, laat=NL_HOORT) | dict(naam=naam, lang=D); rest = np.zeros(0)
        if s: x, m = knip_staart(x, sr, K, n, P, hz); q |= m | dict(dicht=dicht(x, sr), keel=O.keel(x, sr, K[:n], hz)) if m else O.keur(naar16(x, sr), af(K, n), hz, laat=NL_HOORT); rest = np.zeros(int(.05 * sr)); W[i + 1:i + 2] = []      # een l of b is zonder zijn staartje opnieuw te keuren, een hamza niet
        x = harder(x, sr, K[:n], P[n - 1][1] + .05); q |= kleur(x, sr, K[:n], P, hz) | dict(begin=begin(O, naar16(x, sr), K[:n]), zacht=round(float(np.percentile(niveau(w, sr), 90) - np.percentile(niveau(x, sr), 90)), 1))      # zacht: zoveel dB onder de rest van de zin
        w = np.concatenate([w[:int(van * sr)], x, rest, w[int(tot * sr):]]); uit.insert(0, q)
    return w, uit
_NAMEN = {norm(n) for n in AR["woorden"]}
def _letters_anders(a, b):
    r = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        s = [i]
        for j, y in enumerate(b, 1): s.append(min(s[-1] + 1, r[j] + 1, r[j - 1] + (x != y)))
        r = s
    return r[-1]
def nl_fouten(doel, gehoord):
    """Wat een Nederlandse luisteraar anders verstond. Een Arabische naam schrijft hij op zijn eigen manier op ("Elif", "ba", "Ranna"): een letter anders is niet mis. Een heel ander woord wel ("elf", "Alice", "papa"), en ook een andere naam uit het spel ("Raa" voor Baa)."""
    n = 0
    for x, y in verschil(doel, gehoord):
        X, Y = x.split(), y.split(); naam = X and not set(X) - _NAMEN and len(X) == len(Y)
        if not (naam and all(a == b or _letters_anders(a, b) <= 1 and b not in _NAMEN for a, b in zip(X, Y))): n += max(len(X), len(Y))
    return n
def geen_hikje(q): return q.get("dicht", 0) > 45 or "keel" in q and hamza(q["keel"]) < 1                # er hoort een hamza aan het eind, maar het geluid loopt door, of geen luisteraar hoort hem
def goed_gezegd(q): return q["goed"] >= 2 and q["marge"] > 0 and q.get("begin", 3) >= 2 and q.get("dal", 99) >= 12 and not geen_hikje(q)
def erbij(q):
    """Wat er bij de punten van een zin komt voor een naam: op haar eigen toon een duidelijke eerste letter, en niet weggemompeld."""
    return .8 * q.get("begin", 0) - .3 * max(0, q.get("zacht", 0) - 4)
def mooi_gezegd(q): return q.get("begin", 3) >= 2 and q["goed"] == len(NAAM) and licht(q) > LICHT - .15 and ("keel" not in q or hamza(q["keel"]) >= 2)                             # zo zoeken we door: alle luisteraars, en lichter dan de Nederlandse aa van Stip
def na_zin(w, sr, tekst, M, O, hz):
    """Keurt de Arabische namen in een zin zoals hij in het spel zit: het staartje is er dan al af, dus de hamza aan het eind is alleen nog te meten."""
    from stem import naar16
    if not namen(tekst): return []
    W = tekst.split(); a16 = naar16(w, sr); tijd, _ = M.lijn(a16, tekst); uit = []
    for (naam, ar, s), i in zip(namen(tekst), plekken(tekst)):
        K = klanken(AR["woorden"][naam]); n = len(K); hamza_eind = K[-1] == "'"; K = K + ["s"] if re.search(r"['’]s\b", W[i]) else K; K, n = (K + [_erna(W, i)], n) if hamza_eind and not s and _erna(W, i) else (K[:-1], n - 1) if hamza_eind else (K, n)
        x = w[int(max(0, tijd[i][0] - .08) * sr):int((tijd[i][1] + (.22 if hamza_eind and s else .14)) * sr)]; q = O.keur(naar16(x, sr), K, hz, n, 3, NL_HOORT) | dict(naam=naam, begin=begin(O, naar16(x, sr), K[:n])) | kleur(x, sr, K, None, hz); uit.append(q | ({"dicht": dicht(x, sr), "keel": O.keel(x, sr, K[:n] + ["'"], hz)} if hamza_eind and s else {}))
    return uit

def los(id_):
    """Een losse klank: wat er gezegd wordt, en welke klanken er overblijven. -> dict"""
    r = {"zeg": AR["los"][id_]} if isinstance(AR["los"][id_], str) else dict(AR["los"][id_]); r["ar"] = r["zeg"]; r["zeg"] = staart(r["zeg"]); r["staart"] = r["zeg"] != r["ar"]; r.setdefault("lang", LANG_LOS); return r
def knip_los(w, sr, om, r, O, hz):
    """Haalt de losse klank uit het zinnetje, keurt hem, en geeft hem zijn vorm. -> (geluid, oordeel) of None als hij er niet los in staat"""
    from stem import naar16
    voor = om.split("{}")[0]; K = klanken(om.format(r["zeg"])); i = len(klanken(voor)); k = klanken(r["zeg"]); P = O.plek(naar16(w, sr), K, hz); d = niveau(w, sr, .02); d = d - np.percentile(d, 95)
    if not P[i] or not P[i + len(k) - 1]: return None
    a, b = int(max(0, P[i][0]) / STAP), min(len(d) - 1, int(P[i + len(k) - 1][1] / STAP)); grens = min(a, len(d) - 1)
    while grens > 0 and not (d[max(0, grens - 12):grens] < -38).all():                                         # terug tot het 30 ms stil is; dat moet vlak ervoor zijn
        grens -= 1
        if a - grens > .16 / STAP: return None
    while b < len(d) - 1 and not (d[b:b + 12] < -42).all(): b += 1
    x = np.array(w[int(grens * STAP * sr):int(b * STAP * sr)])
    if len(x) < .06 * sr: return None
    n = r.get("houd", len(k) - 2 * r["staart"]); Q = O.plek(naar16(x, sr), k, hz); S = klinkers(x, sr)
    if not S: return None
    heel = "van" not in r and "houd" not in r; x, D, Q = lengtes(x, sr, k[:n], Q, r["lang"], hz) if heel else (x, [], Q); q = O.keur(naar16(x, sr), k, hz, n if n < len(k) else None) | ({"lang": D, "te_kort": any(y < .85 * r["lang"] for y in D)} if heel else {}); q["raak"] = raak(q["hoort"], k)
    if "van" in r:                                                                                         # alleen de laatste klank, bijvoorbeeld de n van noen, en die houden we aan
        x = x[int((Q[r["van"]][0] + .02) * sr):int(len(x) - .03 * sr)]; D = len(x) / sr
        if D < .05: return None
        x = rek(x, sr, .15 * D, .85 * D, max(1., min(3.5, (r["lang"] - .3 * D) / (.7 * D))), hz); return randen(x, sr, .015, .05), q | dict(duur=round(len(x) / sr, 2))
    if "houd" in r:                                                                                        # een korte klinker, tot de lippen of de tong weer dichtgaan
        d = niveau(x, sr, .008, 300); v = max(S[0][0], min(Q[n - 1][0], S[0][1] - .03) - .04); i = int((v + .03) / STAP); val = d[i + 5:] - d[i:-5]; D = (i + 2 + int(np.argmin(val[:max(6, int((S[0][1] + .04) / STAP) - i)]))) * STAP - v; x = x[:int((v + min(D, r.get("tot", 9))) * sr)]
        if D < .04: return None                                                                            # daar hoor je geen klinker in
        x = rek(x, sr, v + .25 * D, v + .8 * D, min(2.5, 1 + (r["kort"] - D) / (.55 * D)), hz) if D < r.get("kort", 0) else x; return randen(x, sr, .003, .02 if "tot" in r else .012), q | dict(duur=round(len(x) / sr, 2), klinker=round(max(D, r.get("kort", 0)) if "tot" not in r else r["tot"], 2))
    if r["staart"]: x, m = knip_staart(x, sr, k, n, Q, hz); q |= m | dict(dicht=dicht(x, sr), keel=O.keel(x, sr, k[:n], hz)) if m else O.keur(naar16(x, sr), af(k, n), hz)
    x = randen(harder(x, sr, k[:n]), sr, .003, .001 if r["staart"] else .02); q |= kleur(x, sr, k[:n], None, hz) | ({"sis": sis(x, sr) + [q["raak"]]} if k[0] in ("th", "dh") else {}); return x, q | dict(duur=round(len(x) / sr, 2), begin=O.begin(naar16(x, sr), k[:n]))

# ------------------------------------------------------------------ een losse klank kiezen. q = het oordeel van knip_los, met erbij: eigen (lijkt het op de stem?), mos (hoe natuurlijk) en hz (de toon)
def zacht(q):
    """Is een th of dh echt zacht en breed, en geen s, z of f? (sis: dB, breed, hoog, hoeveel luisteraars hem zo opschrijven)"""
    s = q.get("sis"); return not s or s[0] <= -12 and s[1] >= 2200 and s[2] >= 5800 and s[3] >= 1
def voldoet(q): return q["goed"] >= 2 and q["marge"] > 0 and q.get("begin", 3) >= 2 and not q.get("te_kort") and q["eigen"] >= .6 and q.get("dicht", 0) <= 40 and q.get("dal", 99) >= 15 and zacht(q) and ("keel" not in q or hamza(q["keel"]) >= 1)
def schoon(q): return voldoet(q) and licht(q) > LICHT - .12 and ("keel" not in q or hamza(q["keel"]) >= 2)
def keelpunt(q): return .3 * sum(max(-4, min(4, v + 3 * (n == "ua"))) for n, v in q["keel"].items()) if "keel" in q else 0
def punt(q, hz):
    """Welke van de goede wordt het? Eerst wat de oren zeggen, dan een lichte aa (F2 bijna twee keer F1), dan hoe natuurlijk en hoe eigen de stem is, en niet te ver van haar gewone toon: dan passen de losse klanken bij elkaar."""
    toon = max(0, abs(12 * np.log2(max(60, q["hz"]) / hz)) - 2); return keelpunt(q) + .8 * q.get("begin", 3) + 2 * q["goed"] + (1 if "sis" in q else .3) * q["raak"] + .5 * q["marge"] + 5 * min(0, licht(q) - LICHT) + .5 * q["mos"] - 2 * max(0, 3.4 - q["mos"]) + 1.5 * q["eigen"] - .4 * toon - .03 * max(0, q.get("dicht", 0) - 25)
def na_los(w, sr, id_, O, hz):
    """Keurt een losse klank zoals hij in het spel zit. Een heel kort stukje (ba, b) of een losse n kan geen luisteraar keuren, ook niet van een mens: die zijn in hun hele woord al gekeurd."""
    from stem import naar16
    r = los(id_); K = klanken(r["ar"]); e = K[-1] == "'"; K = K[:-1] if e else K; S = max(klinkers(w, sr), key=lambda s: s[1] - s[0], default=None); F = tonen(w, sr, *S, hz) if S else (0, 0)
    q = dict(goed=0, marge=0, hoort={}, fout={}, begin=3) if "van" in r or "houd" in r else O.keur(naar16(w, sr), K, hz, None, 3) | dict(begin=O.begin(naar16(w, sr), K))
    return q | dict(klinker=round(S[1] - S[0], 2) if S else 0, F1=F[0], F2=F[1], **({"dicht": dicht(w, sr), "keel": O.keel(w, sr, K + ["'"], hz)} if e else {}), **({"sis": sis(w, sr) + [raak(q["hoort"], K)]} if K[0] in ("th", "dh") else {}))
if __name__ == "__main__":                                         # mond.py      kijkt zonder modellen of arabisch.json klopt: alle klinkertekens staan er, en het Arabisch zegt wat de Nederlandse schrijfwijze zegt
    import sys, csv; sys.path.insert(0, WORTEL + "/gereedschap/woorden"); import arabisch as A, spel as S
    kaal = lambda w: w[:-1] if w.endswith("\u0652") else w; B = {r["in de ballon"]: r["naam"] for r in csv.DictReader(open(WORTEL + "/gereedschap/woorden/namen.tsv", encoding="utf-8"), delimiter="\t")} | {"Baba": "بَابَا"}
    mis = [f"{n}: {w} is niet {B.get(n, 'wat er staat')}" for n, w in AR["woorden"].items() if (kaal(w) != B[n] if n in B else A.latijn(w).strip("'") != n.lower())]
    mis += [f"{w}: {A.mist(w)}" for w in [*AR["woorden"].values(), *(los(i)["ar"] for i in AR["los"])] if A.mist(w)] + [f"{i}: {los(i)['ar']} is niet {A.latijn(los(i)['ar'])}" for i in AR["los"] if i.startswith(("naam_", "woord_")) and (S.id_van_woord(kaal(los(i)["ar"])) != i[6:] if i.startswith("woord_") else S.id_van(A.latijn(los(i)["ar"])) != i.split("_")[1])]      # zoals in spel.py: woord_man_anta, woord_ma_a, en woord_maa_hamza (water)
    print("\n".join(mis) or f"{len(AR['woorden'])} namen en {len(AR['los'])} losse klanken, alles klopt"); sys.exit(bool(mis))
