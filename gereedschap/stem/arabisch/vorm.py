# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van de geknipte stukjes in bron/ de Arabische geluiden van het spel: hoe elke letter eindigt, zijn toon, een heel lichte kamer eromheen, en allemaal even hard. Zonder modellen, en steeds hetzelfde.
  vorm.py <uitmap> [klank...]        wav's om te beluisteren         vorm.py --spel [klank...]      naar spel/stem/ar/*.ogg         vorm.py --gelijk      zit dit precies zo in het spel?
Waarom zo: een letter die meteen helemaal stil is klinkt afgeknipt. Bij mensen is "baa'" na een hamza 20 dB zachter in ongeveer 50 ms en 35 dB in 125 ms, en dan hoor je de kamer nog even. Wat er per klank gebeurt staat in keus.json:
  hamza     de stem zakt weg in `trager` keer zoveel tijd als het programma deed, de keel is `stil` s dicht, en laat dan heel zacht los (`tik` dB)
  nastoot   na een d of b gaat de mond open; dat nastootje sterft uit (`tau` s)
  kort      ba, na, ra en de losse b en r: de klinker duurt `lang` s en sterft dan uit
  houd      een n die je aanhoudt       trager   alleen het wegzakken langer       eigen   het einde is al goed
  toon      het midden gaat naar zoveel Hz, en de val aan het eind wordt kleiner: een daal die negen halve tonen zakte klonk somber       kamer   zoveel dB onder de stem klinkt de kamer na"""
import sys, os, json; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(HIER))
import numpy as np, soundfile as sf
from oren import STAP, niveau, dal, klinkers, rek, randen
from stem import volume
KWALITEIT = 4                                                      # Ogg Vorbis, -q:a
SPAN = .6                                                          # van elke val blijft zoveel over

def einde(x, sr, r):
    e = r["einde"]
    if e == "hamza":
        a, b = r["sluit"]; t, _ = dal(x, sr, a - .02, b + .05); d = niveau(x, sr); i = j = min(int(t / STAP), len(d) - 2); top = np.percentile(d[max(0, i - 60):i], 80)
        while j < len(d) - 1 and (d[j] < top - 14 or j < i + 4): j += 1                                    # hier laat de keel los
        s = int((j * STAP - .004) * sr); los = np.array(x[s:s + int(.045 * sr)]); n = int(.005 * sr); los[:n] *= np.linspace(0, 1, n); los *= np.exp(-np.arange(len(los)) / (.013 * sr)) * 10 ** (r["tik"] / 20)
        van, tot = max(.05, t - .032), t + .003; y = np.array(rek(x[:int((t + .03) * sr)], sr, van, tot, r["trager"])[:int((t + (tot - van) * (r["trager"] - 1) + .012) * sr)]); n = int(.03 * sr); y[-n:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, n))
        return randen(harder(np.concatenate([y, np.zeros(int(r["stil"] * sr)), los]), sr, r.get("f")), sr, .004, .002)
    if e == "nastoot":
        a, b = r["sluit"]; d = niveau(x, sr, .012, 300); i = min(int(max(0, a) / STAP), len(d) - 12); q = d[i:max(i + 12, int((b + .05) / STAP) + 4)]; t = (i + int(np.argmax(q[4:] - q[:-4]))) * STAP
        return randen(sterf(x, sr, t + .014, r["tau"], t + .16), sr, .004, .03)
    if e == "kort": S = klinkers(x, sr)[0]; v = max(S[0], min(r["na"], S[1] - .03) - .04) + r["lang"]; return randen(sterf(x, sr, v, r["tau"], v + (.13 if r["lang"] > .1 else .12)), sr, .003, .03)
    if e == "houd": y = np.array(rek(x, sr, .05, len(x) / sr - .03, r["keer"])); n = int(r["uit"] * sr); y[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2; return y
    if e == "trager":
        d = niveau(x, sr); top = np.percentile(d, 90); S = max(klinkers(x, sr), key=lambda s: s[1] - s[0]); i = int(S[1] / STAP) - 12
        while i < len(d) - 1 and d[i] > top - 20: i += 1
        return rek(x, sr, i * STAP - .032, i * STAP + .002, r["trager"])
    return x

def sterf(x, sr, van, tau, tot):
    y = np.array(x[:int(tot * sr)]); s = int(van * sr); y[s:] *= np.exp(-np.arange(len(y) - s) / (tau * sr)); return y
def harder(y, sr, f):
    if not f: return y
    import mond; return mond.harder(y, sr, ["f"])

def toon(w, sr, hz):
    """Het midden van de toon naar hz, en de val aan het eind kleiner; trilling voor trilling (Praat), de klank blijft."""
    import parselmouth; from parselmouth.praat import call
    s = parselmouth.Sound(w, sr); f = call(s, "To Pitch (cc)", .005, 120, 15, "no", .03, .45, .01, .35, .14, 550).selected_array["frequency"]; g = f[f > 0]
    if len(g) < 12: return w
    m = float(np.median(g)); d = max(-3.2, min(3.2, 12 * np.log2(hz / m))); M = call(s, "To Manipulation", .005, 120, 550); t = call(M, "Extract pitch tier")
    P = [(call(t, "Get time from index", i), call(t, "Get value at index", i)) for i in range(1, call(t, "Get number of points") + 1)]; call(t, "Remove points between", 0, s.duration)
    for x, v in P:
        v = 12 * np.log2(v / m)
        if abs(v) < 9.5: call(t, "Add point", x, m * 2 ** ((v * (SPAN if v < 0 else .8) + d) / 12))
    call([M, t], "Replace pitch tier"); y = call(M, "Get resynthesis (overlap-add)").values[0][:len(w)]; y = np.pad(y, (0, len(w) - len(y))); return np.clip(y * np.sqrt((w ** 2).mean() / max(1e-9, (y ** 2).mean())), -.98, .98)

def kamer(w, sr, onder, galm=.34):
    """De klank zelf blijft; erachteraan klinkt heel zacht een gewone kamer na, en dan gaat het rustig naar stil."""
    from scipy.signal import butter, sosfiltfilt, fftconvolve
    n = int(galm * 1.1 * sr); t = np.arange(n) / sr; r = np.random.default_rng(3).normal(0, 1, n) * 10 ** (-3 * t / galm) * np.clip((t - .004) / .006, 0, 1); r = sosfiltfilt(butter(2, [260, 4800], "band", fs=sr, output="sos"), r); r /= np.sqrt((r ** 2).sum())
    w = np.concatenate([w, np.zeros(n)]); y = w + fftconvolve(w, r)[:len(w)] * 10 ** (-onder / 20); n = int(.01 * sr); e = np.array([np.sqrt((y[i:i + n] ** 2).mean()) for i in range(0, len(y) - n, n)]); y = y[:min(len(y), (np.flatnonzero(e > e.max() * 10 ** (-52 / 20))[-1] + 2) * n)]
    f = min(len(y) // 3, int(.08 * sr)); y[-f:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, f)); return y

def maak(k, r):
    x, sr = sf.read(f"{HIER}/bron/{k}.flac"); y = einde(x, sr, r)
    if r["einde"] in ("hamza", "nastoot"): y = volume(y.astype("f4"))
    if "toon" in r: y = toon(np.asarray(volume(y.astype("f4")) if r["einde"] == "kort" and k.startswith("stuk") else y, "f8"), sr, r["toon"]) if not (r["einde"] == "kort" and k.startswith("klank")) else y
    return np.clip(volume(kamer(np.asarray(y, "f8"), sr, r["kamer"], r.get("galm", .34))), -.98, .98), sr

if __name__ == "__main__":
    from stem import ogg; import subprocess, tempfile, filecmp
    A = sys.argv[1:]; doe = A.pop(0) if A else "--gelijk"; K = json.load(open(HIER + "/keus.json", encoding="utf-8")); SPEL = HIER + "/../../../spel/stem/ar"; mis = [k for k in A if k not in K]
    if mis: raise SystemExit("staat niet in keus.json: " + " ".join(mis))
    if not doe.startswith("--"): os.makedirs(doe, exist_ok=True)
    with tempfile.TemporaryDirectory() as T:
        for k in A or K:
            y, sr = maak(k, K[k])
            if doe == "--spel": ogg(y, f"{SPEL}/{k}.ogg", KWALITEIT, sr)
            elif doe == "--gelijk":
                ogg(y, f"{T}/{k}.ogg", KWALITEIT, sr); gelijk = os.path.exists(f"{SPEL}/{k}.ogg") and filecmp.cmp(f"{T}/{k}.ogg", f"{SPEL}/{k}.ogg", False)
                if not gelijk: mis.append(k)
            else: sf.write(f"{doe}/{k}.wav", y, sr)
    print(f"{len(A or K)} klanken" + ("" if doe != "--gelijk" else ", allemaal gelijk aan het spel" if not mis else "; anders dan in het spel: " + " ".join(mis))); sys.exit(bool(mis))
