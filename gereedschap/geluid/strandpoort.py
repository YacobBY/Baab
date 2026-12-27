# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 4: de tonen van de vier nieuwe letters, en wat er bij de strandpoort klinkt (hoofdstukje 16): de pan die geen s meer zegt maar sj, water dat kookt, parasols die openklappen, en iemand die
heel diep zucht. De lege pan (pan_sist) komt van de markt, de druppel (druppel) uit de tuin. Een recept werkt zoals in effecten.py.

De tonen zitten weer in de ladder van het liedje van de stad (g a b d e). In de volgorde sjien zaaj thaa haa, zoals hun bootjes 's nachts op zee liggen, zijn ze het vierde stukje:

    sjien g6   zaaj b3   thaa a3   haa g3          (LETTER)          na   sien e6   laam d6   kaaf e4   miem d4

Het derde stukje bleef hangen op de d; dit daalt trap voor trap, en komt weer thuis op de g.
"""
from klank import *
from effecten import klank
from stad import letter_, tijd, G3, A3, B3, G6
from effecten import druppel_
from huis import ongelijk_

LETTER = {'sjien': G6, 'zaaj': B3, 'thaa': A3, 'haa': G3}
LIEDJE = [(G6, 1), (B3, 0.5), (A3, 0.5), (G3, 2)]                    # sjien zaaj thaa haa

@klank("letter_sjien", "deun", "de toon van Sjien: drie druppels op een hete pan, en dan een zachte sj")
def _(r):
    x = letter_(LETTER['sjien'], r, tik=((0.1, 0.14), (0.2, 0.11))) * 0.8; d = 0.75
    leg(x, ruis(d, r, 1900, 5200, -2) * lijn(d, (0, 0), (0.18, 1), (0.55, 0.6), (1, 0)), 0.02, 0.16); return x
@klank("letter_zaaj", "deun", "de toon van Zaaj: er zoemt een bij mee")
def _(r):
    x = letter_(LETTER['zaaj'], r); d = 0.8; t = np.arange(n_(d)) / HZ
    leg(x, toon(np.full(n_(d), 246.9) * (1 + 0.012 * np.sin(2 * np.pi * 7.5 * t)), (0.3, 0.5, 0.6, 0.5, 0.4, 0.3, 0.2, 0.14)) * bol(d, 0.25, 0.45), 0.05, 0.2); return x
@klank("letter_thaa", "deun", "de toon van Thaa: er waait een beetje lucht langs, heel zacht")
def _(r):
    x = letter_(LETTER['thaa'], r); d = 0.6
    leg(x, ruis(d, r, 1200, 7500, -1) * lijn(d, (0, 0), (0.25, 1), (0.6, 0.7), (1, 0)), 0.08, 0.1); return x
@klank("letter_haa", "deun", "de toon van Haa: hij puft twee keer, warm en kort")
def _(r):
    x = letter_(LETTER['haa'], r, lang=1.15)
    for t, s in ((0.03, 0.16), (0.36, 0.1)): leg(x, ruis(0.22, r, 500, 2600, -3) * bol(0.22, 0.25, 0.6), t, s)
    return x

# ================================================================== de strandpoort
@klank("pan_sj", "ding", "er dansen druppels op de hete pan: het sissen wordt lager en ronder, van s naar sjjjj")
def _(r):
    d = 1.7; w = lijn(d, (0, 0), (0.12, 0.1), (0.3, 1), (1, 1))                     # eerst nog s, dan sj
    hoog = ruis(d, r, 3600, 8200, -2) * (1 - w); laag = ruis(d, r, 1250, 3900, -3.5) * w
    uit = (hoog * 0.8 + laag) * lijn(d, (0, 0), (0.05, 1), (0.6, 0.8), (1, 0)) * np.clip(1 + 0.2 * ongelijk_(r, d, 90), 0.3, 1.8)
    for i in range(9): leg(uit, druppel_(r.uniform(700, 1500), 0.035), 0.12 + 0.15 * i + r.uniform(0, 0.05), 0.1 * (1 - 0.07 * i))      # drie druppels die stuiteren
    return uit
@klank("pan_kookt", "ding", "het water gaat erbij, en het kookt: blub, blub, met damp")
def _(r):
    d = 2.0; uit = ruis(d, r, 300, 2600, -4) * bol(d, 0.35, 0.45) * 0.3
    t = 0.12
    while t < d - 0.35:
        f = r.uniform(170, 390); l = r.uniform(0.05, 0.1)
        leg(uit, toon(glij(l, f, f * 1.9), (1, 0.18)) * omhul(l, 0.006, l * 0.9), t, r.uniform(0.25, 0.6) * min(1, t / 0.5)); t += r.uniform(0.06, 0.15)
    return galm(uit, 0.08, 0.25)
@klank("parasol_open", "ding", "op het strand klapt een parasol open: plop, en het doek slaat bol", keer=3)
def _(r, i):
    f = (1.0, 1.12, 0.9)[i]; uit = np.zeros(n_(0.55))
    leg(uit, ruisglij(0.13, r, glij(0.13, 500 * f, 1300 * f), 0.6) * bol(0.13, 0.7, 0.2), 0, 0.5)
    leg(uit, toon(glij(0.13, (0, 210 * f), (0.6, 480 * f), (1, 560 * f)), (1, 0.2)) * omhul(0.13, 0.004, 0.16), 0.1, 0.9)
    leg(uit, ruis(0.17, r, 130, 1500, -4) * omhul(0.17, 0.006, 0.17), 0.11, 1.3); leg(uit, ruis(0.12, r, 200, 1100, -4) * bol(0.12, 0.3, 0.6), 0.29, 0.35)      # het doek, en het veert na
    return galm(uit, 0.14, 0.4)
@klank("zucht_diep", "dier", "iemand groots zucht, ver weg in zijn hutje: hij haalt adem, en dan haaaaah")
def _(r):
    uit = np.zeros(n_(3.2)); d = 2.0
    leg(uit, ruisglij(0.8, r, glij(0.8, 420, 760), 0.6) * bol(0.8, 0.7, 0.2), 0, 0.3)
    x = stem(glij(d, (0, 128), (0.2, 136), (1, 82)), [(0, (560, 980, 2300)), (0.4, (500, 860, 2200)), (1, (330, 680, 2100))], schor=0.35, r=r, tril=0.015, hz=4.0, val=-13) * bol(d, 0.12, 0.75)
    leg(uit, x / (np.std(x) + 1e-9) * 0.09, 0.92); leg(uit, ruisglij(d, r, glij(d, (0, 900), (0.3, 700), (1, 300)), 0.8) * bol(d, 0.12, 0.8), 0.92, 0.75)
    return galm(uit, 0.2, 0.6, donker=1800)
