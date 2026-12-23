#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van vrije opnames van internet de losse klanken voor het spel, volgens recept.json.
  knip.py recept.json <map met de bronnen> <uitmap> [naam ...]      maakt <uitmap>/<naam>.ogg (24 kHz, mono, -20 LUFS); de bronnen haalt bronnen.py op
  knip.py recept.json <map met de bronnen> <uitmap> --bron [naam ...]      hetzelfde als <naam>.wav, 44,1 kHz, met een halve tel stilte eromheen: om na te doen met een andere stem, en voor keurder.py
  knip.py recept.json herkomst                                      schrijft de tabel voor HERKOMST.md: per opname de bron, de maker, de licentie en wat eraan veranderd is
Een regel in het recept:
  "naam_taa": {"bron": "alfabet", "van": 35.31, "tot": 35.74}                       begin en eind in seconden, ongeveer: hij zoekt zelf de nuldoorgang
  "stuk_baa": {..., "rek": [200.70, 200.95, 1.4]}                                   maakt alleen dit stuk 1,4 keer zo lang; toonhoogte en klank blijven (Praat, overlap-add)
  "klank_x":  {..., "uit": 0.03}                                                    een langere uitloop (anders 0,012 s); "in" doet hetzelfde aan het begin
  "naam_x":   {..., "hik": 31.535}                                                  sluit daar in 6 ms de keel: de rest klinkt nog heel zacht na (30 dB zachter, weg in 0,09 s)
  "naam_y":   {..., "erna": [{"bron": "alfabet", "van": 213.87, "tot": 214.05}]}    plakt er een stuk (of meer) van dezelfde spreker achter, midden in de klinker, trilling op trilling; "las": 0.02 = zo lang gaan ze in elkaar over
  "woord_x":  {..., "erna": [{..., "los": true}]}                                   zet het er gewoon achter: twee lettergrepen na elkaar
  "naam_z":   {..., "erna": [{..., "ruis": -22}]}                                   plakt er een klank zonder stem achter (een f), zoveel dB zachter dan wat ervoor staat; die mag van een ander zijn, want er klinkt geen stem in
  "stuk_z":   {..., "daal": true}                                                   haalt een vragend eind weg (de toon gaat dan rustig omlaag; Praat)
Er gaat geen ruis uit, en er komt geen computerstem bij. Soms krijgt een klank het eind van een andere opname van dezelfde spreker,
of wordt het midden langer: het recept zegt waar, en HERKOMST.md ook."""
import json, math, os, subprocess, sys, warnings
import numpy as np, soundfile as sf
LUFS, PIEK, UIT_SR, WERK_SR = -20.0, .80, 24000, 44100

def lees(pad):
    """mono, 44,1 kHz: stukken uit verschillende bestanden moeten aan elkaar passen"""
    from scipy.signal import resample_poly
    a, sr = sf.read(pad, dtype="float64", always_2d=True); a = a.mean(1); g = math.gcd(sr, WERK_SR)
    return (a if sr == WERK_SR else resample_poly(a, WERK_SR // g, sr // g)), WERK_SR
def nul(a, i, ver):
    """de nuldoorgang (omhoog) die het dichtst bij i ligt, hoogstens `ver` monsters weg"""
    b, e = max(1, i - ver), min(len(a), i + ver); k = np.flatnonzero((a[b - 1:e - 1] <= 0) & (a[b:e] > 0)) + b
    return int(k[np.argmin(np.abs(k - i))]) if len(k) else int(np.clip(i, 0, len(a)))
def over(a, y, i, n):
    """n monsters lang van a naar y, vanaf monster i"""
    w = .5 - .5 * np.cos(np.linspace(0, np.pi, n)); return a[i:i + n] * (1 - w) + y[i:i + n] * w
def rek(a, sr, van, tot, keer):
    """alleen tussen van en tot (seconden in a) langer of korter, met de toonhoogte zoals hij was. Daarbuiten blijft de echte opname staan: maakt Praat ook het plofje van een b na, dan klinkt het als een d"""
    import parselmouth
    from parselmouth.praat import call, run
    run("random_initializeWithSeedUnsafelyButPredictably (1)")                       # Praat gooit aan de randen een dobbelsteen; zo komt er elke keer hetzelfde uit
    m = call(parselmouth.Sound(a, sr), "To Manipulation", .01, 75, 500); d = call(m, "Extract duration tier"); s = .001
    for t, k in ((van - s, 1.0), (van, keer), (tot, keer), (tot + s, 1.0)): call(d, "Add point", t, k)
    call([m, d], "Replace duration tier"); y = call(m, "Get resynthesis (overlap-add)").values[0]
    i, j, n = int(van * sr), int(tot * sr), int(.006 * sr); d = len(y) - len(a); w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    return np.concatenate([a[:i], over(a, y, i, n), y[i + n:j + d - n], y[j + d - n:j + d] * (1 - w) + a[j - n:j] * w, a[j:]])
def daal(a, sr):
    """Haalt een vragend eind weg: wie een rijtje opleest gaat bij elke letter omhoog. De toon mag niet boven een lijn uit die rustig zakt; wat er al onder zit blijft zoals het was."""
    import parselmouth
    from parselmouth.praat import call, run
    run("random_initializeWithSeedUnsafelyButPredictably (1)"); m = call(parselmouth.Sound(a, sr), "To Manipulation", .01, 75, 450); p = call(m, "Extract pitch tier"); n = call(p, "Get number of points"); T = len(a) / sr
    q = [(call(p, "Get time from index", i), call(p, "Get value at index", i)) for i in range(1, n + 1)]; w = int(.01 * sr); hard = [float((a[max(0, int(t * sr) - w):int(t * sr) + w] ** 2).mean()) for t, _ in q]
    luid = [x for x, h in zip(q, hard) if h > max(hard) * .1]; midden = float(np.median([h for _, h in luid[:max(3, len(luid) // 2)]])); call(p, "Remove points between", 0, T)      # de toon van de klinker, niet van de b of de n ervoor
    for t, h in q: call(p, "Add point", t, min(h, midden * (1.04 - .16 * (t - luid[0][0]) / max(.1, T - luid[0][0]))))
    call([m, p], "Replace pitch tier"); y = call(m, "Get resynthesis (overlap-add)").values[0]; k = min(len(a), len(y)); a, y = a[:k], y[:k]
    e = np.convolve(np.abs(a), np.ones(int(.004 * sr)) / int(.004 * sr), "same"); i, n = int(np.argmax(e > e.max() * .5)) + int(.012 * sr), int(.012 * sr); return np.concatenate([a[:i], over(a, y, i, n), y[i + n:]])      # tot 12 ms na het openspringen de echte opname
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
    f = np.sqrt((staart ** 2).mean() / ((y[:n] ** 2).mean() + 1e-12)); y *= f
    if f > 10: raise ValueError(f"het stuk erachter is {20 * np.log10(f):.0f} dB zachter: daar zit geen stem meer in")      # meer dan 20 dB: dan plak je de kamer. Twee opnames schelen hoogstens 15
    w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    return np.concatenate([x[:-n], staart * (1 - w) + y[:n] * w, y[n:]])
def ruis(x, y, sr, dB, las=.03):
    """y (een klank zonder stem) achter x: gewoon overvloeien, en dB zachter dan x"""
    y = y * np.sqrt((x ** 2).mean() / ((y ** 2).mean() + 1e-12)) * 10 ** (dB / 20); n = int(las * sr); w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    return np.concatenate([x[:-n], x[-n:] * (1 - w) + y[:n] * w, y[n:]])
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
def erna(r): return [r["erna"]] if isinstance(r.get("erna"), dict) else r.get("erna", [])
def maak(r, bronmap, bronnen):
    x, sr = stuk(r, bronmap, bronnen)
    for e in erna(r):
        y = stuk(e, bronmap, bronnen)[0]
        if e.get("los"): n = int(.012 * sr); w = np.linspace(1, 0, n) ** 1.5; x[-n:] *= w; y[:n] *= w[::-1]; x = np.concatenate([x, y])      # gewoon erachter: twee lettergrepen na elkaar
        else: x = ruis(x, y, sr, e["ruis"]) if "ruis" in e else plak(x, y, sr, e.get("las", .025))
    if r.get("daal"): x = daal(x, sr)
    for kant, stand in (("in", .004), ("uit", .012)):
        n = max(2, int(r.get(kant, stand) * sr)); w = .5 - .5 * np.cos(np.linspace(0, np.pi, n))
        if kant == "in": x[:n] *= w
        else: x[-n:] *= w[::-1]
    return volume(x, sr), sr
def ogg(a, sr, pad):
    a = np.concatenate([np.zeros(int(.01 * sr)), a, np.zeros(int(.03 * sr))])         # een tikje stilte, zodat de speler niets afkapt
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-ar", str(UIT_SR), "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact",
                    "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", pad], input=np.asarray(a, "<f4").tobytes(), check=True)

def wav(a, sr, pad): z = np.zeros(sr // 2); sf.write(pad, np.concatenate([z, a / np.abs(a).max() * .6, z]), sr, subtype="PCM_24")

def komma(x, n=2): return f"{x:.{n}f}".replace(".", ",")
def veranderd(r, B):
    def een(q): return f"{komma(q['van'])} tot {komma(q['tot'])} s" + (f", het midden van de klank {komma(q['rek'][2]).rstrip('0').rstrip(',')} keer zo lang gemaakt" if "rek" in q else "")
    z = [f"geknipt ({een(r)})"]
    for e in erna(r):
        waar = f" uit [{B[e['bron']]['titel']}]({link(B[e['bron']]['adres'])})" if e["bron"] != r["bron"] else ""
        z.append(f"daarna {e.get('wat', 'een ander stuk van dezelfde spreker')}{waar} ({een(e)})")
    if r.get("daal"): z.append("de toon gaat aan het eind omlaag in plaats van omhoog")
    return "; ".join(z)
def link(a): return a.replace("(", "%28").replace(")", "%29")
def herkomst(recept):
    B = recept["bronnen"]
    print("| bestand | bron | maker | licentie | veranderd |\n|---|---|---|---|---|")
    for naam, r in recept["klanken"].items():
        b = [B[r["bron"]]] + [B[e["bron"]] for e in erna(r)]; uniek = lambda k: list(dict.fromkeys(k(x) for x in b))
        print(f"| `{naam}.ogg` | [{b[0]['titel']}]({link(b[0]['adres'])}) | {' en '.join(uniek(lambda x: x['maker']))} | {' en '.join(uniek(lambda x: '[' + x['licentie'] + '](' + x['licentie_adres'] + ')'))} | {veranderd(r, B)} |")

if __name__ == "__main__":
    if len(sys.argv) < 3: sys.exit(__doc__)
    recept = json.load(open(sys.argv[1], encoding="utf-8"))
    if sys.argv[2] == "herkomst": herkomst(recept); sys.exit()
    wens = [x for x in sys.argv[4:] if x != "--bron"]; na = "--bron" in sys.argv
    os.makedirs(sys.argv[3], exist_ok=True); alles = {**recept["klanken"], **({**recept.get("later", {}), **recept.get("tweede", {})} if wens or na else {})}
    for naam, r in alles.items():
        if wens and naam not in wens: continue
        a, sr = maak(r, sys.argv[2], recept["bronnen"]); (wav if na else ogg)(a, sr, os.path.join(sys.argv[3], naam.replace("*", "_dik") + (".wav" if na else ".ogg")))
        print(f"{naam:16s} {len(a) / sr:5.2f} s  piek {np.abs(a).max():.2f}  {luidheid(a, sr):6.1f} LUFS  uit {r['bron']}")
