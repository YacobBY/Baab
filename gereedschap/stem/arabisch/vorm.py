# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van de geknipte stukjes in bron/ de Arabische geluiden van het spel: hoe elke klank eindigt, een heel lichte kamer eromheen, en allemaal even hard. Zonder modellen, en steeds hetzelfde.
  vorm.py <uitmap> [klank...]        wav's om te beluisteren         vorm.py --spel [klank...]      naar spel/stem/ar/*.ogg         vorm.py --gelijk      zit dit precies zo in het spel?
Waarom zo: een letter die meteen helemaal stil is klinkt afgeknipt. Bij mensen is "baa'" na een hamza 20 dB zachter in ongeveer 50 ms en 35 dB in 125 ms, en dan hoor je de kamer nog even. En de klinker
blijft zoveel mogelijk zoals ze hem zei: wie hem rekt of rechttrekt haalt het leven eruit, en dan klinkt ze als een robot. Wat er per klank gebeurt staat in keus.json:
  einde: eigen      het einde is al goed. Zo gaat elk woord: het was het laatste wat ze zei, en stierf zelf uit
         hamza      alleen het wegzakken, de laatste 35 ms, duurt `trager` keer zo lang; de keel is `stil` s dicht, en laat dan heel zacht los (`tik` dB). Daarvoor klinkt het geluid zelf
         nastoot    na een d of b gaat de mond open; dat nastootje sterft uit (`tau` s)
         kort       ba, na, ra en de losse b en r: het begin van een lange lettergreep. Na `lang` s loopt de klinker weg, eerst langzaam en dan sneller: na nog eens `weg` s is hij 20 dB zachter.
                    `klinker`: welke klinker, geteld vanaf 0; -1 is de laatste, voor een woord dat op een korte klinker eindigt (anta).
                    Staat er `tau` in plaats van `weg`, dan sterft hij meteen uit (`tau` s): voor een bron waar de keel al vlug dichtgaat, want een open einde dat daar tegenaan loopt klinkt als "raq"
  van               zoveel s later beginnen: ze houdt een j vooraan soms zo lang aan dat je er een ie voor hoort ("ieja"). De andere tijden tellen vanaf dat nieuwe begin
  tot               alleen het stuk tot hier, met een zacht einde: de losse m is het begin van mi, tot waar de i begint
  los               de b aan het eind laat zo hard los (dB onder de klinker, boven de 1500 Hz). Uit zichzelf doet ze dat zo zacht dat je hem uit een klein speakertje niet hoort, en dan klinkt "naab" als "naa"
  afloop            de laatste zoveel s lopen net zo weg als bij `kort`: voor de losse n, die anders te plotseling ophoudt
  volmond           alleen voor Rana met haar mond vol dadels: boven zoveel Hz blijft er weinig over
  aanloop           [tot, dB], of [van, tot, dB] midden in een woord: de lucht voor de klinker (een th) zoveel harder. Uit zichzelf is hij soms zo zacht dat je op een telefoon alleen "aa" hoort
  leef              staat er alleen waar het moest. Leeg: wat te diep zakt wordt begrensd. `toon`: zoveel halve tonen hoger. `rek`: van, tot, en hoeveel keer zo lang. Haar eigen toonbeweging blijft; zie leef.py
  kamer, galm       zoveel dB onder de stem klinkt de kamer na, en zo lang (s). Achter een woord iets meer dan achter een letter: een letter eindigt met een dichte keel, een woord loopt open weg
De rest vertelt waar het vandaan komt: `zin` is wat ze zei, `keer` de hoeveelste keer daarin, `zaad` welke beurt, `voorbeeld` welke Stip ze nadeed, `uit` van welke klank dit een stukje is."""
import sys, os, json; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HIER, os.path.dirname(HIER)]
import numpy as np, soundfile as sf
from oren import STAP, niveau, dal, klinkers, rek, randen
from stem import volume
from leef import leef
KWALITEIT = 4                                                      # Ogg Vorbis, -q:a

def einde(x, sr, r, tijd=lambda t: t):
    e = r["einde"]; a, b = map(tijd, r.get("sluit", (0, 0)))
    if e == "hamza":
        t, _ = dal(x, sr, a - .02, b + .05); d = niveau(x, sr); i = j = min(int(t / STAP), len(d) - 2); top = np.percentile(d[max(0, i - 60):i], 80)
        while j < len(d) - 1 and (d[j] < top - 14 or j < i + 4): j += 1                                    # hier laat de keel los
        s = int((j * STAP - .004) * sr); los = np.array(x[s:s + int(.045 * sr)]); n = int(.005 * sr); los[:n] *= np.linspace(0, 1, n); los *= np.exp(-np.arange(len(los)) / (.013 * sr)) * 10 ** (r["tik"] / 20)
        van, tot = max(.05, t - .032), t + .003; y = np.array(rek(x[:int((t + .03) * sr)], sr, van, tot, r["trager"])[:int((t + (tot - van) * (r["trager"] - 1) + .012) * sr)]); n = int(.03 * sr); y[-n:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, n))
        p, n = int(max(0, van - .03) * sr), int(.012 * sr); h = .5 - .5 * np.cos(np.linspace(0, np.pi, n)); y[p:p + n] = x[p:p + n] * (1 - h) + y[p:p + n] * h; y[:p] = x[:p]                                 # tot vlak voor het wegzakken blijft het het geluid zelf
        return randen(np.concatenate([y, np.zeros(int(r["stil"] * sr)), los]), sr, .004, .002)
    if e == "nastoot":
        d = niveau(x, sr, .012, 300); i = min(int(max(0, a) / STAP), len(d) - 12); q = d[i:max(i + 12, int((b + .05) / STAP) + 4)]; t = (i + int(np.argmax(q[4:] - q[:-4]))) * STAP
        return randen(sterf(x, sr, t + .014, r["tau"], t + .16), sr, .004, .03)
    if e == "kort":
        S = klinkers(x, sr)[r.get("klinker", 0)]; v = max(S[0], min(tijd(r["na"]), S[1] - .03) - .04) + r["lang"]
        if "weg" in r: return randen(weg(x, sr, v, r["weg"])[:int(min(S[1] + .012, v + 2.2 * r["weg"]) * sr)], sr, .003, .02)
        return randen(sterf(x, sr, v, r["tau"], v + (.13 if r["lang"] > .1 else .12)), sr, .003, .03)
    if "afloop" in r: x = weg(x, sr, len(x) / sr - r["afloop"], r["afloop"])
    return loslaten(x, sr, r["los"]) if "los" in r else x
def sterf(x, sr, van, tau, tot):
    y = np.array(x[:int(tot * sr)]); s = int(van * sr); y[s:] *= np.exp(-np.arange(len(y) - s) / (tau * sr)); return y
def weg(x, sr, van, duur):
    """Vanaf `van` loopt het weg zoals een klinker die je zelf laat ophouden: eerst langzaam en dan sneller, en na `duur` s 20 dB zachter."""
    return x * 10 ** -np.clip((np.arange(len(x)) / sr - van) / duur, 0, 3) ** 1.6
def plofje(x, sr):
    """Waar laat de laatste b los, hoe hard, en hoe lang? Na de laatste klinker, waar het boven de 1500 Hz het verst opspringt. -> (s, dB onder de klinker, s tot het 12 dB zachter is), of None"""
    h = niveau(x, sr, .006, 1500); q = h[int(klinkers(x, sr)[-1][1] / STAP) + 8:]
    if len(q) < 12: return None
    op = q[4:] - np.array([q[max(0, i - 6):i + 1].min() for i in range(len(q) - 4)]); i = int(np.argmax(op)); top = q[i:i + 8].max(); n = i + int(np.argmax(q[i:i + 8]))
    if op[i] <= 8: return None
    return (len(h) - len(q) + i + 1) * STAP, float(top - np.percentile(h, 95)), (next((j for j in range(n, len(q)) if q[j] < top - 12), len(q)) - i - 1) * STAP
def loslaten(x, sr, doel):
    """Het plofje van de laatste b wordt zo hard als `doel`; alles ervoor blijft zoals ze het zei."""
    p = plofje(x, sr)
    if not p: raise SystemExit("er is geen plofje te vinden: deze b laat niet los")
    return x * 10 ** (np.interp(np.arange(len(x)) / sr, [p[0] - .010, p[0] - .002], [0, doel - p[1]]) / 20)

def volmond(x, sr, hz):
    """Met een mond vol dadels: de wangen bol en de lippen bijna dicht. Boven `hz` blijft er weinig over, en rond de 300 Hz komt er wat bij. Je verstaat het nog."""
    from scipy.signal import butter, sosfiltfilt
    f = lambda soort, g: sosfiltfilt(butter(3, g, soort, fs=sr, output="sos"), x); laag = f("low", hz); return laag + (x - laag) * 10 ** (-17 / 20) + .7 * f("band", [180, 480])

def kamer(w, sr, onder, galm=.34):
    """De klank zelf blijft; erachteraan klinkt heel zacht een gewone kamer na, en dan gaat het rustig naar stil."""
    from scipy.signal import butter, sosfiltfilt, fftconvolve
    n = int(galm * 1.1 * sr); t = np.arange(n) / sr; r = np.random.default_rng(3).normal(0, 1, n) * 10 ** (-3 * t / galm) * np.clip((t - .004) / .006, 0, 1); r = sosfiltfilt(butter(2, [260, 4800], "band", fs=sr, output="sos"), r); r /= np.sqrt((r ** 2).sum())
    w = np.concatenate([w, np.zeros(n)]); y = w + fftconvolve(w, r)[:len(w)] * 10 ** (-onder / 20); n = int(.01 * sr); e = np.array([np.sqrt((y[i:i + n] ** 2).mean()) for i in range(0, len(y) - n, n)]); y = y[:min(len(y), (np.flatnonzero(e > e.max() * 10 ** (-52 / 20))[-1] + 2) * n)]
    f = min(len(y) // 3, int(.08 * sr)); y[-f:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, f)); return y

def maak(k, r, bron=HIER + "/bron"):
    x, sr = sf.read(f"{bron}/{k}.flac"); tijd = lambda t: t
    if "tot" in r: x = randen(x[:int(r["tot"] * sr)], sr, .001, .05)
    if "van" in r: x = randen(x[int(r["van"] * sr):], sr, .02, .001)
    if "aanloop" in r: u, v, g = ([-1] + r["aanloop"])[-3:]; x = x * 10 ** (np.interp(np.arange(len(x)) / sr, [u, u + .012, v - .012, v], [0, g, g, 0]) / 20)
    if "leef" in r: x, tijd = leef(x, sr, eind=r["sluit"][1] if "sluit" in r else r.get("na", 99) + .1, **r["leef"])
    y = einde(x, sr, r, tijd)
    if "volmond" in r: y = volmond(np.asarray(y, "f8"), sr, r["volmond"])
    y = kamer(np.asarray(y, "f8"), sr, r["kamer"], r.get("galm", .34)) if "kamer" in r else np.asarray(y, "f8")      # ElevenLabs klinkt zelf uit: daar hoeft geen kamer bij
    return np.clip(volume(y), -.98, .98), sr

if __name__ == "__main__":
    from stem import ogg; import tempfile, filecmp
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
