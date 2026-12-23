#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van vrije opnames van internet de losse klanken voor het spel, volgens recept.json.
  knip.py recept.json <map met de bronnen> <uitmap> [naam ...]      maakt <uitmap>/<naam>.ogg (24 kHz, mono, -20 LUFS); de bronnen haalt bronnen.py op
  knip.py recept.json herkomst                                      schrijft de tabel voor HERKOMST.md: per opname de bron, de maker, de licentie en wat eraan veranderd is
Een regel in het recept:
  "naam_taa": {"bron": "alfabet", "van": 35.31, "tot": 35.74}                       begin en eind in seconden, ongeveer: hij zoekt zelf de nuldoorgang
  "stuk_baa": {..., "rek": [200.70, 200.95, 1.4]}                                   maakt alleen dit stuk 1,4 keer zo lang; toonhoogte en klank blijven (Praat, overlap-add)
  "klank_x":  {..., "uit": 0.03}                                                    een langere uitloop (anders 0,012 s); "in" doet hetzelfde aan het begin
  "naam_x":   {..., "hik": 31.535}                                                  sluit daar in 6 ms de keel: de rest klinkt nog heel zacht na (30 dB zachter, weg in 0,09 s)
  "naam_y":   {..., "erna": {"bron": "alfabet", "van": 213.87, "tot": 214.05}}      plakt er een stuk van dezelfde spreker achter, midden in de klinker, trilling op trilling
Er gaat geen ruis uit, de toon blijft zoals hij is, en er komt geen computerstem bij. Soms krijgt een klank het eind van een andere opname van dezelfde spreker,
of wordt het midden langer: het recept zegt waar, en HERKOMST.md ook."""
import json, os, subprocess, sys, warnings
import numpy as np, soundfile as sf
LUFS, PIEK, UIT_SR = -20.0, .80, 24000

def lees(pad):
    a, sr = sf.read(pad, dtype="float64", always_2d=True); return a.mean(1), sr
def nul(a, i, ver):
    """de nuldoorgang (omhoog) die het dichtst bij i ligt, hoogstens `ver` monsters weg"""
    b, e = max(1, i - ver), min(len(a), i + ver); k = np.flatnonzero((a[b - 1:e - 1] <= 0) & (a[b:e] > 0)) + b
    return int(k[np.argmin(np.abs(k - i))]) if len(k) else int(np.clip(i, 0, len(a)))
def rek(a, sr, van, tot, keer):
    """alleen tussen van en tot (seconden in a) langer of korter, met de toonhoogte zoals hij was"""
    import parselmouth
    from parselmouth.praat import call, run
    run("random_initializeWithSeedUnsafelyButPredictably (1)")                       # Praat gooit aan de randen een dobbelsteen; zo komt er elke keer hetzelfde uit
    m = call(parselmouth.Sound(a, sr), "To Manipulation", .01, 75, 500); d = call(m, "Extract duration tier"); s = .001
    for t, k in ((van - s, 1.0), (van, keer), (tot, keer), (tot + s, 1.0)): call(d, "Add point", t, k)
    call([m, d], "Replace duration tier"); return call(m, "Get resynthesis (overlap-add)").values[0]
def luidheid(a, sr):
    import pyloudnorm
    if len(a) < 1.2 * sr: a = np.tile(a, int(np.ceil(1.2 * sr / len(a))))              # een korte klank een paar keer achter elkaar, anders valt er niets te meten
    with warnings.catch_warnings(): warnings.simplefilter("ignore"); return pyloudnorm.Meter(sr).integrated_loudness(a)
def volume(a, sr):
    """overal even hard; een te hoge piek zakt zacht even weg in plaats van alles zachter te maken (zoals bij de Nederlandse stemmen)"""
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    for _ in range(4):
        a = a * 10 ** ((LUFS - luidheid(a, sr)) / 20); m = maximum_filter1d(np.abs(a), int(.01 * sr))
        if m.max() <= PIEK: break
        a = a * uniform_filter1d(np.minimum(1, PIEK / np.maximum(m, 1e-9)), int(.008 * sr))
    return np.clip(a, -.89, .89)
def plak(x, y, sr, las=.025):
    """y achter x, met een overvloeier van `las` seconden; y schuift hoogstens een trilling op tot de golven gelijk lopen, en wordt even hard gemaakt"""
    n = int(las * sr); staart = x[-n:]; d = max(range(int(.006 * sr)), key=lambda i: float(np.dot(staart, y[i:i + n])) / (np.linalg.norm(y[i:i + n]) + 1e-9)); y = y[d:].copy()
    y *= np.sqrt((staart ** 2).mean() / ((y[:n] ** 2).mean() + 1e-12)); w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    return np.concatenate([x[:-n], staart * (1 - w) + y[:n] * w, y[n:]])
def stuk(r, bronmap, bronnen):
    a, sr = lees(os.path.join(bronmap, bronnen[r["bron"]].get("bestand", r["bron"] + ".wav"))); ver = int(.006 * sr)
    b, e = nul(a, int(r["van"] * sr), ver), nul(a, int(r["tot"] * sr), ver); om = min(int(.1 * sr), b, len(a) - e); x = a[b - om:e + om]      # met wat er vlak voor en na klinkt: filteren en rekken hebben dat nodig
    from scipy.signal import butter, sosfiltfilt
    x = sosfiltfilt(butter(2, 60, "high", fs=sr, output="sos"), x)                    # onder de 60 Hz zit geen stem, alleen gebrom en adem
    if "rek" in r: v, t, k = r["rek"]; x = rek(x, sr, v - (b - om) / sr, t - (b - om) / sr, k)
    x = x[om:len(x) - om]
    if "hik" in r:
        t = np.arange(len(x)) / sr - (r["hik"] - b / sr); x = x[t < .09]; t = t[t < .09]
        x = x * 10 ** (np.interp(t, [0, .006, .09], [0, -30, -60]) / 20)
    return x, sr
def maak(r, bronmap, bronnen):
    x, sr = stuk(r, bronmap, bronnen)
    if "erna" in r: x = plak(x, stuk(r["erna"], bronmap, bronnen)[0], sr)
    for kant, stand in (("in", .004), ("uit", .012)):
        n = max(2, int(r.get(kant, stand) * sr)); w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
        if kant == "in": x[:n] *= w
        else: x[-n:] *= w[::-1]
    return volume(x, sr), sr
def ogg(a, sr, pad):
    a = np.concatenate([np.zeros(int(.01 * sr)), a, np.zeros(int(.03 * sr))])         # een tikje stilte, zodat de speler niets afkapt
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-ar", str(UIT_SR), "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact",
                    "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", pad], input=np.asarray(a, "<f4").tobytes(), check=True)

def veranderd(r):
    s = lambda x: f"{x:.2f}".replace(".", ",")
    z = [f"geknipt ({s(r['van'])} tot {s(r['tot'])} s)"]
    if "rek" in r: z.append(f"het midden van de klank {s(r['rek'][2]).rstrip('0').rstrip(',')} keer zo lang gemaakt")
    if "erna" in r: z.append(f"het eind (met het hikje) komt uit een andere letternaam van dezelfde spreker ({s(r['erna']['van'])} tot {s(r['erna']['tot'])} s)")
    return "; ".join(z)
def herkomst(recept):
    B = recept["bronnen"]
    print("| bestand | bron | maker | licentie | veranderd |\n|---|---|---|---|---|")
    for naam, r in recept["klanken"].items():
        b = B[r["bron"]]; print(f"| `{naam}.ogg` | [{b['titel']}]({b['adres'].replace('(', '%28').replace(')', '%29')}) | {b['maker']} | [{b['licentie']}]({b['licentie_adres']}) | {veranderd(r)} |")

if __name__ == "__main__":
    if len(sys.argv) < 3: sys.exit(__doc__)
    recept = json.load(open(sys.argv[1], encoding="utf-8"))
    if sys.argv[2] == "herkomst": herkomst(recept); sys.exit()
    os.makedirs(sys.argv[3], exist_ok=True); alles = {**recept["klanken"], **(recept.get("later", {}) if len(sys.argv) > 4 else {})}
    for naam, r in alles.items():
        if len(sys.argv) > 4 and naam not in sys.argv[4:]: continue
        a, sr = maak(r, sys.argv[2], recept["bronnen"]); ogg(a, sr, os.path.join(sys.argv[3], naam.replace("*", "_dik") + ".ogg"))
        print(f"{naam:16s} {len(a) / sr:5.2f} s  piek {np.abs(a).max():.2f}  {luidheid(a, sr):6.1f} LUFS  uit {r['bron']}")
