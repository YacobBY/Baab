# SPDX-License-Identifier: GPL-3.0-or-later
"""Een woord moet uitklinken. Dit knipt het uit de zinnetjes van spreek.py met zijn eigen staartje eraan, en meet hoe het wegsterft. Zonder modellen.
  uitklink.py <map van spreek.py> <uitmap> [klank...]     -> <uitmap>/<klank>-<poging>.wav, en een regel per poging, wat het rustigst uitklinkt bovenaan
  uitklink.py --meet <geluid>...                          alleen meten, bijvoorbeeld een opname van het spel
Het werkt met zinnetjes waarin het woord het laatste is wat ze zegt, of waar een lange stilte achter komt (WOORD in spreek.py). Is het geluid nog niet uitgestorven als de opname ophoudt, dan valt de poging af.

Wat er staat, in ms vanaf het moment dat de laatste lettergreep zachter begint te worden: hoe lang het duurt tot hij 10, 20, 30 en 40 dB zachter is; en `val`, het meeste dat hij in 50 ms zakt (dB).
Bij mensen die een los woord of een letter zeggen is dat ongeveer 90, 170, 200 en 280 ms, met een val van 15 tot 30 dB. Een woord dat klinkt alsof het afgekapt is haalt de 40 dB al in 180 ms.
`plof`: hoe hard de laatste b loslaat (dB onder de klinker, boven de 1500 Hz) en hoe lang dat duurt. `Hz` en `zakt`: het midden van de toon, en hoeveel halve tonen hij van hoog naar laag gaat."""
import sys, os, glob, subprocess; sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HIER, os.path.dirname(HIER)]
import numpy as np, soundfile as sf
from oren import niveau, STAP
VOOROP = ("q", "p", "r", "e")                                          # bij deze zinnetjes staat het woord vooraan, met een stilte erachter

def lees(p): w = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-ar", "24000", "-ac", "1", "-f", "f32le", "-"], capture_output=True, check=True).stdout; return np.frombuffer(w, "<f4").astype("f8"), 24000

def knip(x, sr, voorop):
    """Het woord, met wat er vanzelf achteraan komt tot het helemaal stil is. None: er is niets, of het houdt op voor het uitgestorven is."""
    d = niveau(x, sr); top = np.percentile(d, 97); a = np.flatnonzero(np.diff(np.concatenate([[0], (d > top - 46).astype(int), [0]]))); S = []
    for b, e in zip(a[::2], a[1::2]):
        if S and b - S[-1][1] < .07 / STAP: S[-1][1] = e           # een dichte b is nog geen stilte
        else: S.append([b, e])
    S = [s for s in S if s[1] - s[0] > .06 / STAP and d[s[0]:s[1]].max() > top - 24]
    if len(S) != 2 and not (voorop and S): return None              # ze sloeg iets over, of zei er iets bij
    b, e = S[0] if voorop else S[-1]; erna = S[1][0] if voorop and len(S) > 1 else len(d); stil = next((i for i in range(e, erna - 6) if d[i] < top - 62), None)
    if stil is None: return None
    y = x[int(max(0, b * STAP - .035) * sr):int((stil * STAP + .03) * sr)].copy(); n, m = int(.004 * sr), int(.02 * sr); y[:n] *= np.linspace(0, 1, n); y[-m:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, m)); return y

def meet(x, sr):
    d = niveau(x, sr, .015); z = np.flatnonzero(d > np.percentile(d, 97) - 12)[-1]; a = max(0, z - int(.2 / STAP)); top = d[a:z + 1].max(); k = a + int(np.flatnonzero(d[a:z + 1] > top - 3)[-1]); r = {}
    for q in (10, 20, 30, 40): r[q] = round((np.flatnonzero(d[k:] >= top - q)[-1] + 1) * STAP * 1000)
    s = round(.05 / STAP); e = np.pad(d, (0, s), constant_values=d[-1]); r["val"] = max(float(e[i] - e[i + s]) for i in range(k, len(d)) if d[i] > top - 25); return r
def toon(x, sr):
    """Alleen waar de stem zelf klinkt, niet in het staartje: daar meet je de kamer."""
    import parselmouth; q = parselmouth.Sound(x, sr).to_pitch_ac(time_step=STAP, pitch_floor=90, pitch_ceiling=500, octave_jump_cost=.6); f, d = q.selected_array["frequency"], niveau(x, sr, .012); i = np.clip((q.xs() / STAP).astype(int), 0, len(d) - 1); f = f[(f > 0) & (d[i] > np.percentile(d, 95) - 15)]
    return (float(np.median(f)), float(12 * np.log2(np.median(f[-24:]) / np.percentile(f, 97)))) if len(f) > 30 else (0., 0.)
def regel(naam, x, sr):
    from vorm import plofje
    r, (hz, zakt), p = meet(x, sr), toon(x, sr), plofje(x, sr); return f"{naam:34} {r[10]:4}{r[20]:5}{r[30]:5}{r[40]:5}  val {r['val']:3.0f}  Hz {hz:3.0f}  zakt {zakt:5.1f}" + (f"  plof {p[1]:.0f} dB, {1000 * p[2]:.0f} ms" if p else "")
def rustig(r): return .03 * max(0, 150 - r[20]) + .02 * max(0, 190 - r[30]) + .015 * max(0, 230 - r[40]) + .12 * max(0, r["val"] - 24)

if __name__ == "__main__":
    A = sys.argv[1:]
    if A[:1] == ["--meet"]: [print(regel(os.path.basename(p), *lees(p))) for p in A[1:]]; sys.exit()
    if len(A) < 2: sys.exit(__doc__)
    van, uit, alleen = A[0], A[1], A[2:]; os.makedirs(uit, exist_ok=True)
    for m in sorted(glob.glob(van + "/*/")):
        k = os.path.basename(m[:-1]); L = []
        if alleen and k not in alleen: continue
        P = sorted(glob.glob(m + "*.wav"))
        for p in P:
            n = os.path.basename(p)[:-4]; x, sr = lees(p); y = knip(x, sr, n[0] in VOOROP)
            if y is not None: sf.write(f"{uit}/{k}-{n}.wav", y, sr); L.append((rustig(meet(y, sr)), regel(f"{k}-{n}", y, sr)))
        print(f"\n{k}: {len(L)} van {len(P)} goed geknipt"); [print("  " + r) for _, r in sorted(L)]
