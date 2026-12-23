#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zoekt drie stemmen voor Stip (alleen nodig als de drie in ankers/ niet bevallen). Elke omschrijving bij `zoek` in stip.json, met een paar zaden, zegt de ankerzin.
  ontwerp.py stem [--zaden 12] [--deel 0/2]   laat het model stemmen verzinnen (WERK/ankers/<omschrijving>_<zaad>.wav)
  ontwerp.py meet [--deel 0/2]                verstaanbaar, natuurlijk, toonhoogte, tempo, ruis, hoe Nederlands
  ontwerp.py proef [--top 6] [--deel 0/2]     de beste per toonhoogte zeggen acht zinnen uit het verhaal, en rijtjes met lastige klanken (ij, ui, eu, g, sch)
  ontwerp.py kies                             van elke toonhoogte de beste, zo dat de drie ook van elkaar verschillen -> ankers/stip-1.flac tot en met stip-3.flac (die er staan worden overschreven)
Wat al gemeten is wordt overgeslagen. Zo zijn deze drie gevonden uit 252 stemmen."""
import sys, os, re, json, itertools, numpy as np, soundfile as sf
from stem import *; from ritme import *
UIT = WERK + "/ankers"; ZINNEN = json.load(open(os.environ.get("STEM_ZINNEN", WORTEL + "/spel/verhaal/zinnen.json")))["zinnen"]; PROEF = [ZINNEN[i].get("zeg", ZINNEN[i]["tekst"]) for i in STIP["luister"]]
def buiten(x, lo, hi): return max(0.0, lo - x, x - hi)
def lees_(p): return json.load(open(p)) if os.path.exists(p) else {}
def schrijf(p, d): json.dump(d, open(p + ".half", "w"), ensure_ascii=False, indent=1); os.replace(p + ".half", p)
def stem(zaden, i, n):
    werk = [(j, z) for z in range(zaden) for j in range(len(STIP["zoek"])) if not os.path.exists(f"{UIT}/{j}_{z:02}.wav")][i::n]
    if werk: S = Spreker()
    for j, z in werk: p = f"{UIT}/{j}_{z:02}.wav"; sf.write(p + ".half", S.ontwerp(STIP["zoek"][j], STIP["anker"], 1000 + z), SR, format="WAV"); os.replace(p + ".half", p)
def maten(M, w, tekst):
    """Alles wat je van een opname kunt meten. ruis = hoe hard de stilte is, in dB onder de stem."""
    a = naar16(w); t, wd, zeker = M.versta(a); hz, leeft = toonhoogte(a); d = np.sort(sterkte(w)); q = meet(M.lijn, a, spreek(tekst)); s, mis = oordeel(q, STIP["snel"])
    return a, dict(fout=fouten(tekst, t), gehoord=t, mos=round(M.natuurlijk(a), 2), hz=round(hz), leeft=round(leeft, 2), vlot=q["vlot"], letters=q["zeker"], ritme=s, mis=mis, ruis=round(float(d[max(1, len(d) // 25)]), 1), duur=round(len(w) / SR, 2))
def meet_(i, n):
    M = Meter(); p1 = f"{UIT}/ronde1-{i}.json"; R = lees_(p1); al = ronde1()
    for p in sorted(p for p in glob.glob(UIT + "/*.wav") if re.fullmatch(r"\d+_\d+", os.path.basename(p)[:-4]))[i::n]:
        nr = os.path.basename(p)[:-4]
        if nr in al: continue
        a, R[nr] = maten(M, sf.read(p, dtype="float32")[0], STIP["anker"]); R[nr]["nl"] = round(M.nederlands(a), 3); R[nr]["afdruk"] = [round(float(x), 4) for x in M.afdruk(a)]; schrijf(p1, R); print(nr, {k: v for k, v in R[nr].items() if k not in ("afdruk", "gehoord")}, flush=True)
def ronde1(): return {k: v for p in glob.glob(UIT + "/ronde1-*.json") for k, v in lees_(p).items()}
def punt1(soort, r):
    """Hoe goed past deze stem bij deze soort? Wat het ritme en het tempo betreft valt er na te helpen (strak, atempo), dus dat telt licht."""
    return r["mos"] + .15 * min(r["leeft"], 4) - 1.0 * r["fout"] - .03 * buiten(r["hz"], *STIP["stemmen"][soort]["toonhoogte"]) - .1 * min(5, r["ritme"]) - 2 * max(0, .97 - r["nl"]) + 1.0 * max(-1, r["letters"]) - .05 * max(0, r["ruis"] + 62)
def proef(top, i, n):
    R = ronde1(); keus = []
    for s in STIP["stemmen"]:                                                                                  # de soort is de toonhoogte die eruit kwam, niet de omschrijving waarmee hij gezocht werd
        k = []
        for nr in sorted(R, key=lambda x: -punt1(s, R[x])):                                                    # niet zes keer bijna dezelfde stem
            if nr not in keus and all(np.dot(R[nr]["afdruk"], R[o]["afdruk"]) < .80 for o in k): k.append(nr)
            if len(k) == top: break
        keus += k; print(s, [(nr, R[nr]["hz"], R[nr]["mos"], round(punt1(s, R[nr]), 2)) for nr in k], flush=True)
    M = Meter(); S = Spreker(); p2 = f"{UIT}/ronde2-{i}.json"; P = lees_(p2); al = ronde2()
    for nr in [k for k in keus if k not in al][i::n]:
        w = sf.read(f"{UIT}/{nr}.wav", dtype="float32")[0]; w, _ = strak(w, SR, meet(M.lijn, naar16(w), STIP["anker"]), uitloop=False); anker = f"{UIT}/{nr}_strak.wav"; sf.write(anker[:-4] + "_vol.wav", volume(w), SR); rij, af = [], []
        tempo = round(min(1.0, max(.80, STIP["snel"][1] * .92 / R[nr]["vlot"])), 2); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", anker[:-4] + "_vol.wav", "-af", f"atempo={tempo}", "-ar", str(SR), anker], check=True)      # rustiger: het model doet het tempo na
        for j, t in enumerate(PROEF + STIP["klank"]):
            w = S.zeg(spreek(t), anker, STIP["anker"], 7 + j); a, r = maten(M, w, t); r |= dict(tekst=t, tiny=fouten(t, M.tiny.versta(a))); sf.write(f"{UIT}/{nr}_p{j:02}.wav", w, SR); rij.append(r)
            if r["duur"] > .9: af.append(M.afdruk(a))
        v, k = rij[:len(PROEF)], rij[len(PROEF):]; g = lambda x, l=v: round(float(np.mean([r[x] for r in l])), 2); e = np.array(R[nr]["afdruk"])
        P[nr] = dict(tempo=tempo, anker=R[nr] | dict(afdruk=None), rij=rij, afdruk=[round(float(x), 4) for x in np.mean(af, 0)], fout=sum(r["fout"] for r in v), tiny=sum(r["tiny"] for r in v), klankfout=sum(r["fout"] + r["tiny"] for r in k) / (2 * 5 * len(k)), mos=g("mos"), leeft=g("leeft"), ritme=g("ritme"), vlot=g("vlot"), letters=g("letters", rij), hz=round(float(np.median([r["hz"] for r in v if r["hz"]]))), eigen=round(float(np.mean([x @ e for x in af])), 3))
        schrijf(p2, P); print(nr, {k: v for k, v in P[nr].items() if k not in ("anker", "rij", "afdruk")}, flush=True)
def ronde2(): return {k: v for p in glob.glob(UIT + "/ronde2-*.json") for k, v in lees_(p).items()}
def punt2(soort, p):
    s = STIP["stemmen"][soort]; return p["mos"] + .3 * p["anker"]["mos"] + .8 * p["eigen"] + .15 * min(p["leeft"], 4) - .3 * p["fout"] - .12 * p["tiny"] - 3 * p["klankfout"] - .4 * min(3, p["ritme"]) + .8 * max(-1.5, p["letters"]) - .03 * buiten(p["hz"], *s["toonhoogte"])
def kies():
    P = ronde2(); top = {s: sorted(P, key=lambda n: -punt2(s, P[n]))[:6] for s in STIP["stemmen"]}; E = {n: np.array(P[n]["afdruk"]) / np.linalg.norm(P[n]["afdruk"]) for l in top.values() for n in l}
    def samen(c): return -99 if len(set(c)) < len(c) else sum(punt2(s, P[n]) for s, n in zip(top, c)) - sum(2.0 * max(0, float(E[a] @ E[b]) - .4) + .3 * max(0, 1 - abs(12 * np.log2(P[a]["hz"] / P[b]["hz"])) / 3) for a, b in itertools.combinations(c, 2))
    for s, l in top.items():
        for n in l: p = P[n]; print(f"{s:7} {n:11} punt {punt2(s, p):.2f} {p['hz']} Hz mos {p['mos']} (anker {p['anker']['mos']}) fout {p['fout']} tiny {p['tiny']} klank {p['klankfout']:.2f} letters {p['letters']} leeft {p['leeft']} vlot {p['vlot']} ritme {p['ritme']} eigen {p['eigen']}")
    c = max(itertools.product(*top.values()), key=samen); print("gekozen:", c, "lijken op elkaar:", [round(float(E[a] @ E[b]), 2) for a, b in itertools.combinations(c, 2)]); os.makedirs(HIER + "/ankers", exist_ok=True)
    for i, n in enumerate(c): sf.write(f"{HIER}/ankers/stip-{i + 1}.flac", sf.read(f"{UIT}/{n}_strak.wav", dtype="float32")[0], SR, subtype="PCM_16")
if __name__ == "__main__":
    A = sys.argv[1:]; optie = lambda naam, anders: A[A.index(naam) + 1] if naam in A else anders; i, n = map(int, optie("--deel", "0/1").split("/")); os.makedirs(UIT, exist_ok=True)
    {"stem": lambda: stem(int(optie("--zaden", 12)), i, n), "meet": lambda: meet_(i, n), "proef": lambda: proef(int(optie("--top", 6)), i, n), "kies": kies}[A[0]]()
    print("KLAAR", flush=True)
