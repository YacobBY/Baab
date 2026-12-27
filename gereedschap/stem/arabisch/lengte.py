#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Is een lange klinker lang? Meet het in het geluid: een luisteraar die Arabisch schrift schrijft hoort het verschil niet.
  lengte.py spel/stem/ar/woord_sjaaj.ogg ...        per klinker: hoe lang hij klinkt in ms, en van waar tot waar
Een klinker telt zolang hij binnen 14 dB van de top is (120-900 Hz) en ook boven de 700 Hz klinkt: een n, m, l, r of b ernaast is daar veel zachter. Een j of w die er vloeiend achteraan komt (sjaaj, mawz) telt mee: kijk dan naar het plaatje, waar de aa ophoudt.
Lang is minstens 1,6 keer zo lang als een korte klinker van dezelfde stem: ongeveer 100 tot 150 ms tegen 200 ms en meer."""
import sys, os, subprocess; sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HIER, os.path.dirname(HIER)]
from scipy.signal import butter, sosfiltfilt
from oren import niveau, STAP
from uitklink import lees
def klinkers(x, sr, db=14):
    band = lambda a, b: niveau(sosfiltfilt(butter(4, [a, b], "band", fs=sr, output="sos"), x), sr, .012); s, h = band(120, 900), band(700, 4500); aan = (s > s.max() - db) & (h > h.max() - db - 8); R, i = [], 0
    while i < len(aan):
        j = i
        while j < len(aan) and aan[j]: j += 1
        if (j - i) * STAP > .03: R.append((round(i * STAP * 1000), round(j * STAP * 1000)))
        i = j + 1
    return R
if __name__ == "__main__":
    if len(sys.argv) < 2: sys.exit(__doc__)
    for p in sys.argv[1:]: print(os.path.basename(p)[:-4].ljust(26), *(f"{b - a} ({a}-{b})" for a, b in klinkers(*lees(p))))
