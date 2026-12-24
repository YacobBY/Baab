#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zoekt stemmen voor een dier: voor een nieuw dier, of als de stemmen in ankers/ niet bevallen. Elke omschrijving bij `zoek` in stemmen.json, met een paar zaden, zegt de ankerzin van dat dier.
  ontwerp.py stem baba [--zaden 12] [--deel 0/2]   laat het model stemmen verzinnen (WERK/ankers/baba/<omschrijving>_<zaad>.wav). --van 8 = alleen de omschrijvingen vanaf nummer 8, als je er later bij zet
  ontwerp.py meet baba [--deel 0/2]                verstaanbaar, natuurlijk, toonhoogte, tempo, ruis, hoe Nederlands
  ontwerp.py proef baba [--top 6] [--deel 0/2]     de beste per toonhoogte zeggen de zinnen bij `proef`, en rijtjes met lastige klanken (ij, ui, eu, g, sch). Met nummers erachter (0_03 5_07): precies die
  ontwerp.py kies baba [nr nr nr]                  van elke toonhoogte de beste, zo dat ze van elkaar en van de andere dieren verschillen -> ankers/baba-1.flac tot en met baba-3.flac. Of zet deze drie neer
Meer dieren mag ook: ontwerp.py stem baba nabil rana. Wat al gemaakt of gemeten is wordt overgeslagen. Zo zijn Stips drie gevonden uit 252 stemmen, die van Baba uit 84, van Nabil uit 120 en van Rana uit 288."""
import sys, os, re, json, glob, itertools, subprocess, queue, concurrent.futures as cf, numpy as np, soundfile as sf
from stem import *; from ritme import *
ZINNEN = json.load(open(os.environ.get("STEM_ZINNEN", WORTEL + "/spel/verhaal/zinnen.json")))["zinnen"]; MAP = lambda wie: f"{WERK}/ankers/{wie}"
def proefzinnen(wie): return [ZINNEN[i]["tekst"] for i in WIE[wie]["proef"]]
def buiten(x, lo, hi): return max(0.0, lo - x, x - hi)
def lees_(p): return json.load(open(p)) if os.path.exists(p) else {}
def ronde(wie, n): return {k: v for p in glob.glob(f"{MAP(wie)}/ronde{n}-*.json") for k, v in lees_(p).items()}
def schrijf(p, d): json.dump(d, open(p + ".half", "w"), ensure_ascii=False, indent=1, default=float); os.replace(p + ".half", p)
def midden(wie): return float(np.exp(np.mean([np.log(x) for s in WIE[wie]["stemmen"].values() for x in s["toonhoogte"]])))      # rond welke toon we hem zoeken
def stem(wie, zaden, van, i, n):
    werk = [(w, j, z) for w in wie for z in range(zaden) for j in range(van, len(WIE[w]["zoek"])) if not os.path.exists(f"{MAP(w)}/{j}_{z:02}.wav")][i::n]
    if werk: S = Spreker()
    for w, j, z in werk: p = f"{MAP(w)}/{j}_{z:02}.wav"; sf.write(p + ".half", S.ontwerp(WIE[w]["zoek"][j], WIE[w]["anker"], 1000 + z), SR, format="WAV"); os.replace(p + ".half", p)
def maten(M, w, tekst, wie):
    """Alles wat je van een opname kunt meten. ruis = hoe hard de stilte is, in dB onder de stem."""
    a = naar16(w); t, wd, zeker = M.versta(a); hz, leeft = toonhoogte(a, midden(wie)); d = np.sort(sterkte(w)); q = meet(M.lijn, a, spreek(tekst)); s, mis = oordeel(q, WIE[wie]["snel"])
    return a, dict(fout=fouten(tekst, t), gehoord=t, mos=round(M.natuurlijk(a), 2), hz=round(hz), leeft=round(leeft, 2), vlot=q["vlot"], letters=q["zeker"], ritme=s, mis=mis, ruis=round(float(d[max(1, len(d) // 25)]), 1), duur=round(len(w) / SR, 2))
def meet_(wie, i, n):
    M = Meter()
    for w in wie:
        p1 = f"{MAP(w)}/ronde1-{i}.json"; R = lees_(p1); al = ronde(w, 1)
        for p in sorted(p for p in glob.glob(MAP(w) + "/*.wav") if re.fullmatch(r"\d+_\d+", os.path.basename(p)[:-4]))[i::n]:
            nr = os.path.basename(p)[:-4]
            if nr in al: continue
            a, R[nr] = maten(M, sf.read(p, dtype="float32")[0], WIE[w]["anker"], w); R[nr]["nl"] = round(M.nederlands(a), 3); R[nr]["afdruk"] = [round(float(x), 4) for x in M.afdruk(a)]; schrijf(p1, R); print(w, nr, {k: v for k, v in R[nr].items() if k not in ("afdruk", "gehoord")}, flush=True)
def punt1(soort, r):
    """Hoe goed past deze stem bij deze soort? Wat het ritme en het tempo betreft valt er na te helpen (strak, atempo), dus dat telt licht. De toon telt in halve tonen: 10 Hz is bij een olifant veel, bij een poesje niets."""
    return r["mos"] + .15 * min(r["leeft"], 4) - 1.0 * r["fout"] - .5 * hoever(r["hz"], soort) - .1 * min(5, r["ritme"]) - 2 * max(0, .97 - r["nl"]) + 1.0 * max(-1, r["letters"]) - .05 * max(0, r["ruis"] + 62)
def hoever(hz, soort): lo, hi = STEM[soort]["toonhoogte"]; t = 12 * np.log2(max(30, hz)); return buiten(t, 12 * np.log2(lo), 12 * np.log2(hi))
def proef(wie, top, i, n, zelf=()):
    keus = [(wie[0], nr) for nr in zelf]
    for w in wie if not zelf else ():
        R = ronde(w, 1)
        for s in WIE[w]["stemmen"]:                                                                            # de soort is de toonhoogte die eruit kwam, niet de omschrijving waarmee hij gezocht werd
            k = []
            for nr in sorted(R, key=lambda x: -punt1(s, R[x])):                                                # niet zes keer bijna dezelfde stem
                if (w, nr) not in keus and all(np.dot(R[nr]["afdruk"], R[o]["afdruk"]) < .80 for o in k): k.append(nr)
                if len(k) == top: break
            keus += [(w, nr) for nr in k]; print(s, [(nr, R[nr]["hz"], R[nr]["mos"], round(punt1(s, R[nr]), 2)) for nr in k], flush=True)
    M = Meter(); S = Spreker(); OREN = queue.Queue(); [OREN.put(x) for x in [M.tiny] + [TinyAsr() for _ in range(5)]]; pool = cf.ThreadPoolExecutor(6)       # tinyasr rekent op de processor, en doet er langer over dan de rest samen
    def tiny(a):
        o = OREN.get()
        try: return o.versta(a)
        finally: OREN.put(o)
    for w, nr in [k for k in keus if k[1] not in ronde(k[0], 2)][i::n]:
        D, R, V = MAP(w), ronde(w, 1), WIE[w]; p2 = f"{D}/ronde2-{i}.json"; P = lees_(p2); PROEF = proefzinnen(w)
        x = sf.read(f"{D}/{nr}.wav", dtype="float32")[0]; x, _ = strak(x, SR, meet(M.lijn, naar16(x), V["anker"]), uitloop=False); anker = f"{D}/{nr}_strak.wav"; sf.write(anker[:-4] + "_vol.wav", volume(x), SR); rij, af = [], []
        tempo = round(min(1.0, max(.80, V["snel"][1] * .92 / R[nr]["vlot"])), 2); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", anker[:-4] + "_vol.wav", "-af", ("highpass=f=140," if midden(w) > 250 else "") + f"atempo={tempo}", "-ar", str(SR), anker], check=True)      # rustiger: het model doet het tempo na. En het doet ook het gebrom na dat onder een hoge stem zit
        for j, t in enumerate(PROEF + STEMMEN["klank"]):
            x = S.zeg(spreek(t), anker, V["anker"], 7 + j); a, r = maten(M, x, t, w); r |= dict(tekst=t, tiny=pool.submit(tiny, a)); sf.write(f"{D}/{nr}_p{j:02}.wav", x, SR); rij.append(r)
            if r["duur"] > .9: af.append(M.afdruk(a))
        for r in rij: r["tiny"] = fouten(r["tekst"], r["tiny"].result())
        v, k = rij[:len(PROEF)], rij[len(PROEF):]; g = lambda x, l=v: round(float(np.mean([r[x] for r in l])), 2); e = np.array(R[nr]["afdruk"])
        P[nr] = dict(tempo=tempo, anker=R[nr] | dict(afdruk=None), rij=rij, afdruk=[round(float(x), 4) for x in np.mean(af, 0)], fout=sum(r["fout"] for r in v), tiny=sum(r["tiny"] for r in v), klankfout=sum(r["fout"] + r["tiny"] for r in k) / (2 * 5 * len(k)), mos=g("mos"), leeft=g("leeft"), ritme=g("ritme"), vlot=g("vlot"), letters=g("letters", rij), hz=round(float(np.median([r["hz"] for r in v if r["hz"]]))), eigen=round(float(np.mean([x @ e for x in af])), 3))
        schrijf(p2, P); print(w, nr, {k: v for k, v in P[nr].items() if k not in ("anker", "rij", "afdruk")}, flush=True)
def punt2(soort, p): return p["mos"] + .3 * p["anker"]["mos"] + .8 * p["eigen"] + .15 * min(p["leeft"], 4) - .3 * p["fout"] - .12 * p["tiny"] - 3 * p["klankfout"] - .4 * min(3, p["ritme"]) + .8 * max(-1.5, p["letters"]) - .5 * hoever(p["hz"], soort)
def kies(wie, zelf=()):
    P = ronde(wie, 2); S = list(WIE[wie]["stemmen"]); top = {s: sorted(P, key=lambda n: -punt2(s, P[n]))[:6] for s in S}; een = lambda v: np.array(v) / np.linalg.norm(v); E = {n: een(P[n]["afdruk"]) for n in P}
    afdruk = Afdruk(); ander = {s: afdruk(naar16(sf.read(f"{HIER}/ankers/{s}.flac", dtype="float32")[0])) for w, d in WIE.items() if w != wie for s in [d["gekozen"]] if s}                       # de dieren die al een stem hebben
    apart = lambda n: sum(2.0 * max(0, float(E[n] @ a) - .4) + .3 * max(0, 1 - abs(12 * np.log2(P[n]["hz"] / STEM[s]["hz"])) / 3) for s, a in ander.items())
    def samen(c): return -99 if len(set(c)) < len(c) else sum(punt2(s, P[n]) - apart(n) for s, n in zip(top, c)) - sum(2.0 * max(0, float(E[a] @ E[b]) - .4) + .3 * max(0, 1 - abs(12 * np.log2(P[a]["hz"] / P[b]["hz"])) / 3) for a, b in itertools.combinations(c, 2))
    for s, l in top.items():
        for n in l: p = P[n]; print(f"{s:7} {n:6} punt {punt2(s, p):.2f} {p['hz']} Hz mos {p['mos']} (anker {p['anker']['mos']}) fout {p['fout']} tiny {p['tiny']} klank {p['klankfout']:.2f} letters {p['letters']} leeft {p['leeft']} vlot {p['vlot']} ritme {p['ritme']} eigen {p['eigen']} lijkt op", {o: round(float(E[n] @ a), 2) for o, a in ander.items()})
    c = tuple(zelf) or max(itertools.product(*top.values()), key=samen); print("gekozen:", c, "lijken op elkaar:", [round(float(E[a] @ E[b]), 2) for a, b in itertools.combinations(c, 2)]); os.makedirs(HIER + "/ankers", exist_ok=True)
    for s, n in zip(S, c):
        j, z = map(int, n.split("_")); sf.write(f"{HIER}/ankers/{s}.flac", sf.read(f"{MAP(wie)}/{n}_strak.wav", dtype="float32")[0], SR, subtype="PCM_16")
        print("zet in stemmen.json:", json.dumps({s: dict(wat="", hz=P[n]["hz"], toonhoogte=STEM[s]["toonhoogte"], omschrijving=WIE[wie]["zoek"][j], zaad=1000 + z, tempo=P[n]["tempo"])}))
if __name__ == "__main__":
    A = sys.argv[1:]; optie = lambda naam, anders: (A.pop(A.index(naam) + 1), A.remove(naam))[0] if naam in A else anders; i, n = map(int, optie("--deel", "0/1").split("/")); zaden, van, top = int(optie("--zaden", 12)), int(optie("--van", 0)), int(optie("--top", 6)); wat, rest = A[0], A[1:]; wie = [x for x in rest if x in WIE]; zelf = [x for x in rest if x not in WIE]
    if not wie: sys.exit(__doc__)
    [os.makedirs(MAP(w), exist_ok=True) for w in wie]; {"stem": lambda: stem(wie, zaden, van, i, n), "meet": lambda: meet_(wie, i, n), "proef": lambda: proef(wie, top, i, n, zelf), "kies": lambda: kies(wie[0], zelf)}[wat]()
    print("KLAAR", flush=True)
