# SPDX-License-Identifier: GPL-3.0-or-later
"""Hoe loopt een zin? Waar wordt er gewacht, hoe lang, en hoe vlot gaat elk zinsdeel. Uit Leesspel (gereedschap/stemmen/ritme.py), met rustiger grenzen: dit is uitleg voor een kind van zes.
    q = meet(Lijn(), geluid16k, "Zie je die boot? Tik erop!"); oordeel(q, [3.0, 4.4])  ->  (strafpunten, ["pauze 0.80 na boot?"])
Een luisteraar met letters (wav2vec2, Apache-2.0) legt de bekende tekst op het geluid; de stiltes komen uit het geluid zelf."""
import os, re, glob, json, numpy as np
from tekst import *
MODEL = "jonatasgrosman/wav2vec2-large-xlsr-53-dutch"; ST = .01
ZINSDEEL = set("en maar want of dus dat die toen als om zodat terwijl zoals dan met voor van in op aan bij door uit over onder naar tot zonder tegen achter tussen na wie wat waar hoe".split())
GEWOON = 4.5                                            # lettergrepen per seconde van een gewone voorlezer, zonder de pauzes
DUUR = (.0968, .0456, .0264, .1782)                     # wat een lettergreep, een medeklinker, een lange klank en het uitklinken kosten (gepast op 623 stukjes luisterboek, in Leesspel)
PAUZE = .10                                             # korter is geen pauze: zo lang duurt ook de stille tik van een k, p of t
MAG = dict(punt=(.20, .60), komma=(.0, .35), zinsdeel=(.0, .17), niets=(.0, .12)); DOEL = dict(punt=.42, komma=.22, zinsdeel=.12, niets=.08); REK, WISSEL = 2.6, 1.9
def soort_grens(woord, volgende):
    t = re.sub(r"[\"'’”)\]]+$", "", woord)
    return "punt" if re.search(r"[.!?…]$", t) else "komma" if re.search(r"[,;:]$", t) else "zinsdeel" if norm(volgende) in ZINSDEEL else "niets"
def verwacht(t):
    """Hoe lang een gewone voorlezer over dit zinsdeel doet, in seconden."""
    s = "".join(norm(t).split()); m = re.sub(r"([^aeiou])\1", r"\1", s.replace("ch", "g").replace("ng", "n").replace("sj", "s"))
    return float(np.dot([lettergrepen(t), len(re.findall(r"[^aeiouyëïéè]", m)), len(re.findall(r"aai|ooi|oei|eeu|ieu|aa|ee|oo|uu|ie|oe|eu|ui|ei|ij|ou|au", s)), 1], DUUR))
class Lijn:
    """Legt een bekende tekst op het geluid: per woord [begin, eind] in seconden, en hoe zeker elke letter er staat (0 = vast, lager = twijfel)."""
    def __init__(s, apparaat=None):
        import torch; from transformers import Wav2Vec2ForCTC
        s.torch = torch; s.ap = apparaat or ("cuda" if torch.cuda.is_available() else "cpu"); p = glob.glob(f"{WERK}/hf/hub/models--{MODEL.replace('/', '--')}/snapshots/*")[0]
        s.m = Wav2Vec2ForCTC.from_pretrained(p, dtype=torch.float32).eval().to(s.ap); s.v = json.load(open(p + "/vocab.json"))
    def __call__(s, a16, tekst):
        x = np.asarray(a16, np.float32); x = (x - x.mean()) / (x.std() + 1e-7); echt = len(x); x = np.pad(x, (0, -echt % 32000))
        with s.torch.no_grad(): e = s.m(s.torch.tensor(x)[None].to(s.ap)).logits[0].float().log_softmax(-1).cpu().numpy()[:max(1, echt // 320)]
        W = [re.sub(r"[^a-zéëïóöü]", "", w.lower().replace("è", "e").replace("í", "i")) for w in tekst.split()]; doel, van = [], []
        for i, w in enumerate(W):
            if w and doel: doel.append(s.v["|"]); van.append(-1)
            for c in w: doel.append(s.v[c]); van.append(i)
        T, L = len(e), len(doel); n = 2 * L + 1                                        # Viterbi over leeg, letter, leeg, letter, ...
        st = np.zeros(n, int); st[1::2] = doel; E = e[:, st]; D = np.full(n, -1e9); D[:2] = E[0, :2]; B = np.zeros((T, n), np.int8)
        spring = np.zeros(n, bool); spring[3::2] = [doel[k] != doel[k - 1] for k in range(1, L)]
        for t in range(1, T):
            a = np.stack([D, np.concatenate([[-1e9], D[:-1]]), np.where(spring, np.concatenate([[-1e9, -1e9], D[:-2]]), -1e9)]); B[t] = a.argmax(0); D = a.max(0) + E[t]
        k = n - 1 if D[n - 1] >= D[n - 2] else n - 2; pad = []
        for t in range(T - 1, -1, -1): pad.append(k); k -= int(B[t, k])
        pad = pad[::-1]; h = .02; uit = [None] * len(W); raak = {}
        for t, k in enumerate(pad):
            if k % 2 and van[k // 2] >= 0:
                i = van[k // 2]; uit[i] = [uit[i][0] if uit[i] else t * h, (t + 1) * h]; raak[k // 2] = max(raak.get(k // 2, -99), float(e[t, st[k]]))
        return uit, float(np.mean(list(raak.values()))) if raak else -99.0
def sterkte(w, sr=48000, stap=.01):
    """Sterkte per 10 ms in dB onder de luidste 10 ms."""
    n = int(stap * sr); k = len(w) // n; r = np.sqrt(np.mean(np.asarray(w[:k * n], np.float64).reshape(k, n) ** 2, 1) + 1e-12); return 20 * np.log10(r / r.max())
def omhullende(a16):
    """dB per 10 ms (venster 20 ms) onder het gewone spraakniveau."""
    a = np.asarray(a16, np.float64); k = len(a) // 160; e = np.convolve(a[:k * 160] ** 2, np.ones(320) / 320, "same")[80::160][:k]; d = 10 * np.log10(e + 1e-12); return d - np.percentile(d, 90)
def meet(lijn, a16, tekst, drempel=-27.0):
    """-> dict, tijden in seconden. vlot = lettergrepen per seconde zonder de pauzes, omgerekend naar een gewone zin: 4,5 is zo vlot als een gewone voorlezer."""
    w = tekst.split(); tijd, zeker = lijn(a16, tekst); i_ = [i for i, t in enumerate(tijd) if t]; w = [w[i] for i in i_]; t = [tijd[i] for i in i_]
    d = omhullende(a16); stil = d < drempel; aan = np.flatnonzero(~stil); begin, eind = aan[0] * ST, (aan[-1] + 1) * ST; begin = max(begin, t[0][0] - .25); eind = min(eind, t[-1][1] + .45); P = []
    for i in range(len(w) - 1):                                                           # de langste stilte rond de grens tussen twee woorden
        a, b = int(max(t[i][0] + .04, t[i][1] - .05) / ST), int(np.ceil((t[i + 1][0] + .06) / ST)); r = beste = 0; plek = a
        for j in range(a, min(b + 1, len(stil))):
            r = r + 1 if stil[j] else 0
            if r > beste: beste, plek = r, j - r + 1
        P.append(dict(soort=soort_grens(w[i], w[i + 1]), duur=round(beste * ST, 2), begin=plek * ST))
    lg = [lettergrepen(x) for x in w]; deel, v = [], 0; b0 = begin
    for i, p in enumerate(P):
        if p["duur"] >= PAUZE or p["soort"] in ("punt", "komma"):
            e0 = p["begin"] if p["duur"] else (t[i][1] + t[i + 1][0]) / 2; deel.append([v, i + 1, b0, e0]); v = i + 1; b0 = e0 + p["duur"]
    deel.append([v, len(w), b0, eind]); D = [dict(tekst=" ".join(w[a:b]), lg=sum(lg[a:b]), duur=max(.05, y - x)) for a, b, x, y in deel]; spraak = sum(x["duur"] for x in D); n = sum(lg)
    for x in D: x["snel"] = round(GEWOON * verwacht(x["tekst"]) / x["duur"], 2)
    kan = [x for x in D if x["lg"] >= 4]; _, _, x, y = deel[-1]; e = y - max(x, t[-1][0] - .04); rek = None; voor_lg, voor_d = n - lg[-1], spraak - e
    if voor_lg >= 4 and voor_d > 0: rek = round((e / lg[-1]) / (voor_d / voor_lg), 2)      # laatste woord: tijd per lettergreep tegen de rest van de zin
    return dict(vlot=round(GEWOON * sum(verwacht(x["tekst"]) for x in D) / spraak, 2), lg=n, begin=round(begin, 2), eind=round(eind, 2), pauzes=[[w[i], p["soort"], p["duur"]] for i, p in enumerate(P)], delen=[[x["tekst"], x["snel"]] for x in D],
        wissel=round(max(x["snel"] for x in kan) / min(x["snel"] for x in kan), 2) if len(kan) > 1 else None, rek=rek, zeker=round(zeker, 2), woorden=[[w[i], round(t[i][0], 2), round(t[i][1], 2)] for i in range(len(w))], plekken=[[p["soort"], p["begin"], p["duur"]] for p in P])
def oordeel(q, snel):
    """(strafpunten, [wat er mis is]). `snel` = [van, tot] zoals `vlot`. 0 = zoals een goede voorlezer."""
    s, mis = 0.0, []
    for w, soort, d in q["pauzes"]:
        lo, hi = MAG[soort]; s += 5 * max(0, d - hi) + 3 * max(0, lo - d)
        if d > hi + .04: mis.append(f"pauze {d:.2f} na {w}")
        elif soort == "punt" and d < .15: mis.append(f"geen pauze na {w}")
    lo, hi = snel; n = q["lg"]; ruim = .4 if n >= 8 else .8 if n >= 5 else 1.4             # een kort zinnetje zegt weinig over het tempo
    v = q["vlot"]; x = max(lo - v, v - hi, 0); s += .8 * x * min(1, n / 8)
    if x > ruim: mis.append(f"{'traag' if v < lo else 'gejaagd'} {v:.1f}")
    if q["wissel"] and q["wissel"] > WISSEL: s += .8 * (q["wissel"] - WISSEL); mis += ["wisselt van snelheid"] if q["wissel"] > WISSEL + .35 else []
    if q["rek"] and q["rek"] > REK: s += .6 * (q["rek"] - REK); mis += [f"laatste woord gerekt {q['rek']}"] if q["rek"] > REK + .6 else []
    return round(s, 2), mis
def strak(w, sr, q, voor=.02, na=.07, uitloop=True):
    """Haalt de aanloop en het naklinken weg en kort te lange pauzes in, in het stilste stuk van de pauze. Aan de spraak zelf verandert niets. -> (geluid, ingekorte seconden)"""
    w = np.asarray(w, np.float64); n = int(.005 * sr); k = len(w) // n; d = 10 * np.log10(np.mean(w[:k * n].reshape(k, n) ** 2, 1) + 1e-12); d -= np.percentile(d, 90)
    a = int(q["begin"] / .005); laagst = max(0, a - 24)
    while a > laagst and d[min(a, k - 1) - 1] > -40: a -= 1                                          # een zachte h, v of z aan het begin blijft heel
    b = min(k - 1, int(q["eind"] / .005)); na_ = np.flatnonzero(d[b:min(k, b + 52)] > -46); b += int(na_[-1]) if len(na_) else 0      # de losse plof van een p, t of k komt pas na een stilte van een tiende tel: die hoort erbij
    a, b = max(0, int(a * n - voor * sr)), min(len(w), int(b * n + na * sr)); uit, p, weg = [], a, 0.0
    for soort, plek, duur in q["plekken"]:
        te = duur - DOEL[soort]
        if te < .03: continue
        x, y = int((plek + .03) / .005), int((plek + duur - .03) / .005); m = int(te / .005); y = min(y, k)
        if y - x <= m: continue
        som = np.convolve(10 ** (d[x:y] / 10), np.ones(m), "valid"); r = np.flatnonzero(som <= som.min() * 1.3 + 1e-9); i = x + int(r[len(r) // 2]); uit.append(w[p:i * n]); p = (i + m) * n; weg += m * .005
    uit.append(w[p:b]); f = int(.006 * sr)
    for i, x in enumerate(uit):
        x = uit[i] = np.array(x)
        if i: x[:f] *= np.linspace(0, 1, f)
        if i < len(uit) - 1: x[-f:] *= np.linspace(1, 0, f)
    uit = np.concatenate(uit); f = int(.01 * sr); uit[:f] *= np.linspace(0, 1, f); uit[-3 * f:] *= np.linspace(1, 0, 3 * f)
    if not uitloop: return uit, round(weg, 2)                                                       # het ankerfragment: daar praat het model op door
    tekort = na - (len(uit) / sr - (np.flatnonzero(sterkte(uit, sr) > -42)[-1] + 1) * .01)                  # soms houdt het model meteen na de laatste klank op: toch een gewone uitloop
    return np.concatenate([uit, np.zeros(max(0, int(tekort * sr)))]), round(weg, 2)
def plof(w, sr, tekst):
    """Eindigt de zin op een p, t of k: hoe hard is het plofje na de dichte mond, in dB onder de stem? -99 = niet te horen, None = de zin eindigt anders."""
    if not re.search(r"(p|t|k|d)$", norm(tekst)): return None
    n = int(.005 * sr); k = len(w) // n; d = 10 * np.log10(np.mean(np.asarray(w[:k * n], np.float64).reshape(k, n) ** 2, 1) + 1e-12); d -= np.percentile(d, 90); d = d[np.flatnonzero(d > -14)[-1]:]
    dicht = [i for i in range(2, len(d) - 1) if d[i - 2:i + 1].max() < -40]; top = float(d[dicht[0]:].max()) if dicht else -99.0; return round(top, 1) if top > -46 else -99.0
