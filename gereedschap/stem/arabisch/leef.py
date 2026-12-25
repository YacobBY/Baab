# SPDX-License-Identifier: GPL-3.0-or-later
"""Verschuift of rekt een klank, en laat hem leven. Praat doet dat door trillingen te herhalen: dan wordt de adem een zoemtoon en staat de klank stil, en dat hoor je als een robot.
Hier is elke trilling van de stem twee dingen bij elkaar: wat hij gemeen heeft met zijn buren (de klank, die rustig verandert) en wat alleen van hem is (adem, een tikje harder, een tikje later).
  * de klank volgt de tijdlijn: rekken maakt hem trager, en verder niets
  * het eigene komt steeds van een andere echte trilling uit de buurt, nooit twee keer achter elkaar van dezelfde
  * de toon beweegt zoals hij bewoog. Alleen het midden schuift, en een diepe val wordt zacht begrensd
  * is er veel gerekt, dan dwaalt en rilt de toon een beetje mee, zoveel als bij mensen gemeten is (`leven`)
Zonder modellen, en met hetzelfde zaad steeds hetzelfde geluid."""
import numpy as np
from scipy.signal import resample_poly, butter, sosfiltfilt
from scipy.ndimage import gaussian_filter1d
OP = 4                                                             # vier keer zo fijn: een trilling die een halve stap te vroeg komt is zelf al een rimpel

def merken(x, sr, laag=110, hoog=550, gat=1.65):
    """Waar zit elke trilling van de stem (Praat)? En in wat geen stem heeft elke 4 ms een merk. -> tijden, en per stukje ertussen of er stem is"""
    import parselmouth; from parselmouth.praat import call
    s = parselmouth.Sound(x, sr); q = call(s, "To Pitch (cc)", .0025, laag, 15, "no", .03, .45, .01, .35, .14, hoog); pp = call([s, q], "To PointProcess (cc)"); p = np.array([call(pp, "Get time from index", i) for i in range(1, call(pp, "Get number of points") + 1)]); D = len(x) / sr; M, V = [0.], []
    if len(p) < 4: n = max(1, int(D / .004)); return np.linspace(0, D, n + 1), np.zeros(n, bool)
    d = np.diff(p); m = np.array([np.median(d[max(0, i - 4):i + 5]) for i in range(len(d))]); stem = (d < gat * m) & (d < .0125) & (d > m / gat)
    def vul(a, b): n = max(1, int(round((b - a) / .004))); M.extend(a + (b - a) * i / n for i in range(1, n + 1)); V.extend([False] * n)
    if p[0] > 1e-4: vul(0, p[0])
    for i, t in enumerate(p[1:]): (M.append(t), V.append(True)) if stem[i] else vul(p[i], t)
    if D - M[-1] > 1e-4: vul(M[-1], D)
    return np.array(M), np.array(V)
def stukken(V):
    """de stukken achter elkaar met stem: [(eerste, laatste + 1), ...]"""
    r = np.flatnonzero(np.diff(np.concatenate([[0], V.astype(int), [0]]))); return list(zip(r[::2], r[1::2]))
def dwaal(rng, n, laag, hoog):
    """langzaam, onregelmatig dwalen: ruis tussen laag en hoog Hz, een waarde per ms, spreiding 1"""
    m = max(n, 3000); f = np.fft.rfftfreq(m, .001); y = np.fft.irfft((rng.normal(size=len(f)) + 1j * rng.normal(size=len(f))) * np.where((f >= laag) & (f <= hoog), 1 / np.maximum(f, laag) ** .8, 0), m); a = rng.integers(0, m - n + 1); return y[a:a + n] / y.std()
def zacht(v, op, tot):
    """een val dieper dan `op` halve tonen onder het midden wordt rustig afgeremd en komt nooit onder `tot`; omhoog mag tot 5,5"""
    o = np.where(v < -op, -(op + (tot - op) * np.tanh((-v - op) / (tot - op) * .8)), v); return np.where(o > 4, 4 + 1.5 * np.tanh((o - 4) / 1.5), o)

def leef(x, sr, toon=0., val=(2.8, 4.8), rek=(), leven=0., zaad=1, eind=99.):
    """toon = zoveel halve tonen hoger.   val = (op, tot), zie zacht().   rek = [(van, tot, keer), ...]: dit stuk duurt zoveel keer zo lang.   leven = 0 (alleen wat er was) tot 1 (dwaalt en rilt erbij als een mens)
    eind = tot hier telt de klank mee voor het midden van de toon (erachter zit soms nog een staartje).   -> geluid, en een functie: waar ligt moment t nu?"""
    x = np.asarray(x, "f8"); M, V = merken(x, sr); T = np.diff(M); N = len(M); c = (M[1:] + M[:-1]) / 2; ix = np.arange(N); G = T.copy(); s = np.ones(N - 1); rng = np.random.default_rng(zaad)
    for a, b in stukken(V): G[a:b] = np.exp(gaussian_filter1d(np.log(T[a:b]), min(3., max(.5, (b - a) / 6)), mode="nearest")) if b - a > 2 else T[a:b]                        # de gewone lengte van een trilling, naast de echte
    for van, tot, keer in rek:
        w = np.clip(np.minimum(c - van, tot - c) / (.22 * (tot - van)), 0, 1); w = .5 - .5 * np.cos(np.pi * w); d = (w * T).sum(); s = s * (1 + (keer - 1) * (tot - van) / d * w) if d > 0 else s
    S = np.concatenate([[0], np.cumsum(T * s)]); f = 1 / G; m = V & (c < eind); f0 = float(np.exp(np.median(np.repeat(np.log(f[m]), np.maximum(1, np.round(s[m] * 4).astype(int)))))) if m.any() else 250.
    F = f0 * 2 ** ((zacht(12 * np.log2(f / f0), *val) + toon) / 12); n = int(S[-1] / .001) + 600; meer = np.clip((np.interp(np.arange(n) * .001, S, np.append(s, 1.)) - 1) / .6, 0, 1) * .65 + .35                 # wat niet gerekt is krijgt er minder bij
    DT, DS = .28 * dwaal(rng, n, .7, 3.5), .35 * dwaal(rng, n, .7, 6.); DM, DH = .015 * dwaal(rng, n, .9, 6.), .9 * dwaal(rng, n, .7, 6.) + 1.2 * dwaal(rng, n, .9, 7.); DT = DT + (.12 * dwaal(rng, n, 3., 12.) + .08 * dwaal(rng, n, 12., 30.)) * meer      # toon (halve tonen), sterkte (dB), mond (zoveel wijder), helderheid (dB)
    fs = sr * OP; X = resample_poly(x, OP, 1); XH = sosfiltfilt(butter(1, 1800, "high", fs=fs, output="sos"), X) if leven else None; E = gaussian_filter1d([10 * np.log10((x[int(a * sr):max(int(a * sr) + 8, int(b * sr))] ** 2).mean() + 1e-12) for a, b in zip(M[:-1], M[1:])], 2., mode="nearest"); E = np.interp(ix - .5, ix[:-1], E)
    L = int((S[-1] * 1.25 + .2) * fs); Y, W, um = np.zeros(L), np.zeros(L), np.full(N, np.nan)
    def leg(z, u, l, r, g=1.):
        """een trilling neerleggen op tijd u, met een zachte rand van l s links en r s rechts"""
        m = len(z) // 2; nl, nr = (min(m, max(1, int(round(q * fs)))) for q in (l, r)); w = np.concatenate([.5 - .5 * np.cos(np.pi * np.arange(nl) / nl), .5 + .5 * np.cos(np.pi * np.arange(nr) / nr)]); p = int(round(u * fs)) - nl; k, q = max(0, -p), min(nl + nr, L - p)
        if q > k: Y[p + k:p + q] += z[m - nl + k:m - nl + q] * w[k:q] * g; W[p + k:p + q] += w[k:q]
    def pak(B, j, H): i = int(round(M[j] * fs)); v = np.zeros(2 * H); a, b = max(0, i - H), min(len(B), i + H); v[a - i + H:b - i + H] = B[a:b]; return v
    j, u, vorig = 0, 0., 0.                                        # het merk waar we zijn, de tijd daarvan in het nieuwe geluid, en hoe ver het vorige merk nu weg ligt
    while j < N - 1:
        if not V[j]:                                               # geen stem
            e = j + 1; H = int(.02 * fs)
            if s[j] <= 1.02: um[j] = u; leg(pak(X, j, H), u, vorig, T[j]); u += T[j]; vorig = T[j]; j = e; continue
            while e < N - 1 and not V[e] and s[e] > 1.02: e += 1                                                                          # gekraak of ruis die langer moet: even dicht op elkaar, om en om van de plek zelf en van zijn buren
            u0, laatst = u, -1; um[j:e] = u0 + S[j:e] - S[j]
            while (p := float(np.interp(S[j] + u - u0, S, ix))) < min(e - .5, N - 1.5):
                q = int(np.clip(round(p), j, e - 1)); q = q if q != laatst else (q + 1 if q + 1 < e and p >= q else max(j, q - 1)); q = q if q != laatst else min(e - 1, q + 1); leg(pak(X, q, H), u, vorig, T[q]); u += T[q]; vorig = T[q]; laatst = q
            j = e; continue
        e = next(b for a, b in stukken(V) if a <= j < b); H = int(1.4 * T[j:e].max() * fs); K = np.array([pak(X, q, H) for q in range(j, e + 1)]); nb = min(1.4, (e - j) / 5); gem = lambda B: gaussian_filter1d(B, nb, axis=0, mode="nearest") if nb > .4 else B; A = gem(K); EIG = K - A       # dit stuk heeft stem: wat ze gemeen hebben, en het eigene
        w0 = gaussian_filter1d(np.eye(21), max(nb, .01))[10]; vm = (w0 ** 2).sum(); vol = np.sqrt(max(1e-3, 1 - vm) / max(1e-3, 1 - 2 * w0[10] + vm)) if nb > .4 else 1.; AH = gem(np.array([pak(XH, q, H) for q in range(j, e + 1)])) if leven else None
        p, q, r, u0 = float(j), j, 1, u; ver, terug = rng.uniform(6, 14), rng.uniform(3, 8); P, U = [], []
        while True:
            i = int(np.clip(p, j, e - 1)); al = p - i; k = min(n - 1, int(u / .001)); in_ = min(1., u / .05) * leven; gerekt = s[i] > 1.15; z = (1 - al) * A[i - j] + al * A[i + 1 - j]; z = z + EIG[q - j] * (1 - .2 * leven) * (1. if q == p and not gerekt else vol) * 10 ** (np.clip(np.interp(p, ix, E) - E[q], -9, 6) / 20)
            if leven: z = z + (10 ** (DH[k] * in_ / 20) - 1) * ((1 - al) * AH[i - j] + al * AH[i + 1 - j]); w = np.arange(2 * H) - H; z = np.interp(w * (1 + DM[k] * in_), w, z)
            if p >= e - 1e-9: um[e] = u; break                     # het laatste merk: rechts ervan is geen stem meer
            v = int(np.clip(q if r > 0 else q - 1, j, e - 1)); t = float(np.clip(T[v] / G[v], .95, 1.05)) * (1 + .003 * leven * rng.normal() * (1. if gerekt else .35)) / (np.interp(p + .5, np.arange(j, e) + .5, F[j:e]) * 2 ** (DT[k] * in_ / 12))
            leg(z, u, min(vorig, 1.15 * T[max(i - 1, 0)]) if P else vorig, min(t, 1.15 * T[i]), 10 ** (DS[k] * in_ / 20) * (1 + .01 * leven * rng.normal())); P.append(p); U.append(u); u += t; vorig = t; pn = max(p + .05, float(np.interp(S[j] + u - u0, S, ix))); p = float(e) if pn > e - .5 else pn
            a, b = (ver, terug) if gerekt else (1.5, 1.)           # het eigene leest een eind vooruit en een stukje terug
            if r > 0 and q + 1 - p > a: r = -1; ver = rng.uniform(6, 14)
            elif r < 0 and p - q + 1 > b: r = 1; terug = rng.uniform(3, 8)
            q += r
            if not j <= q <= e: q, r = (e - 1, -1) if q > e else (j + 1, 1)
            if r > 0 and q < p - 1.5: q = int(round(p))
            if p >= e - 1e-9: q = e
        r = T[e] * s[e] if e < N - 1 else 0.; leg(pak(X, e, H), u, min(vorig, 1.15 * T[e - 1]), r or .0001); u += r; vorig = r; w = np.arange(int(min(P)), e); um[w] = np.where(np.isnan(um[w]), np.interp(w, P, U), um[w]); j = e + 1 if r else N - 1
    um[N - 1] = u; ok = np.isfinite(um); um = np.interp(ix, ix[ok], um[ok]); return resample_poly(Y / np.maximum(W, .35), 1, OP)[:int(u * sr)], lambda t: float(np.interp(t, M, um))
