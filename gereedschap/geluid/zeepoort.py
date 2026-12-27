# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 6, bij de zeepoort (hoofdstukje 26): een warme zucht op koud koper, een lap die wrijft, de haak die losspringt, een golf onder de poort door, een kar die kraakt, en een familie bijen. En de laag van
de plek: een stille, koude ochtend, met water dat onder een houten poort klotst. Een recept werkt zoals in effecten.py, de laag zoals in sfeer.py."""
from klank import *
from effecten import klank, hout_, tikje, druppel_
from sfeer import laag, traag, golven

def klots_(r, sterk=1.0):
    """Water dat tegen hout slaat, van onderen: dof, met een paar druppels."""
    uit = np.zeros(n_(0.9)); leg(uit, ruisglij(0.5, r, glij(0.5, (0, 260), (0.4, 620), (1, 300)), 0.8) * bol(0.5, 0.3, 0.6), 0, 0.8 * sterk); leg(uit, hout_(r.uniform(88, 110), 0.2, r), 0.16, 0.35 * sterk)
    for i in range(int(r.integers(1, 4))): leg(uit, druppel_(r.uniform(300, 640), 0.07), 0.3 + r.uniform(0, 0.4), 0.16 * sterk)
    return uit

@laag("zeepoort", "de zeepoort: een koude ochtend zonder wind; onder de poort klotst het water, en de zee is ver weg", 16.0, 3.0)
def _(r, D):
    uit = 0.5 * filter_(golven(r, D), 'low', 620, 1) + 0.12 * ruis(D, r, 260, 1100, -4) * traag(r, D, 0.6, 1, 2.2); t = 0.5
    while t < D - 1.0: leg(uit, filter_(klots_(r), 'low', 1500, 1), t, r.uniform(0.25, 0.7)); t += 1.1 + r.exponential(1.0)
    return uit

@klank("haak_zucht", "dier", "een warme zucht op koud koper: hhhh, diep uit de keel", keer=2)
def _(r, i):
    d = (0.85, 1.0)[i]; f = (1.0, 0.94)[i]
    uit = ruisglij(d, r, glij(d, (0, 900 * f), (0.3, 1500 * f), (1, 1000 * f)), 0.5) * bol(d, 0.22, 0.6) + 0.5 * ruis(d, r, 500 * f, 2600 * f, -3) * bol(d, 0.25, 0.6)
    return galm(uit * (1 + 0.18 * np.sin(2 * np.pi * 27 * np.arange(len(uit)) / HZ)), 0.06, 0.15, donker=2400)
def koper_(hz, d, sterk=1.0): return staven(d, [(hz, sterk, d * 0.6), (hz * 2.02, 0.5 * sterk, d * 0.45), (hz * 3.4, 0.25 * sterk, d * 0.25), (hz * 5.1, 0.1 * sterk, d * 0.15)])
@klank("haak_tik", "ding", "een tik op de grote koperen haak: hij zit vast, en klinkt dof")
def _(r): return galm(rij(0.4, (koper_(233, 0.24, 0.8), 0), (hout_(150, 0.14, r), 0.01, 0.8), (tikje(r), 0, 0.3)), 0.1, 0.25)
@klank("lap_wrijft", "ding", "een lap wrijft over koper, heen en weer")
def _(r):
    uit = np.zeros(n_(0.95))
    for i in range(5): d = 0.17; leg(uit, ruisglij(d, r, glij(d, *((900, 1700) if i % 2 == 0 else (1600, 950))), 0.7) * bol(d, 0.4, 0.4), i * 0.175, 0.8 - 0.08 * i)
    leg(uit, toon(glij(0.12, 640, 820), (0.6, 0.3)) * bol(0.12, 0.4, 0.5), 0.72, 0.1)                                # en aan het eind piept hij even: hij is schoon
    return galm(uit, 0.06, 0.2)
@klank("haak_springt", "ding", "de koperen haak springt los: tik, en hij zwaait nog even na")
def _(r):
    uit = np.zeros(n_(1.0)); leg(uit, tikje(r), 0, 0.6); leg(uit, koper_(349, 0.7), 0.005, 1); leg(uit, hout_(174, 0.16, r), 0.16, 0.7)
    for i, t in enumerate((0.30, 0.44, 0.56)): leg(uit, koper_(262, 0.2), t, 0.34 * 0.6 ** i); leg(uit, hout_(180, 0.08, r), t, 0.3 * 0.6 ** i)
    return galm(uit, 0.14, 0.35)
@klank("golf_poort", "natuur", "een golf spoelt onder de poort door, over de stenen, en trekt weer terug")
def _(r):
    d = 1.5; uit = ruisglij(d, r, glij(d, (0, 420), (0.35, 1250), (1, 520)), 1.0) * lijn(d, (0, 0), (0.3, 1), (0.55, 0.55), (1, 0)); leg(uit, hout_(98, 0.24, r), 0.2, 0.5)
    for i in range(9): leg(uit, druppel_(r.uniform(420, 1300), 0.05), 0.5 + r.uniform(0, 0.8), r.uniform(0.05, 0.16))
    return galm(uit, 0.12, 0.35)
@klank("kar_kraakt", "ding", "een houten kar rijdt kreunend voorbij, en zakt dan door zijn wielen")
def _(r):
    uit = np.zeros(n_(1.6))
    for i in range(6):
        d = 0.16; t = i * 0.21; h = 118 * (1.1 if i % 2 else 1.0)
        leg(uit, toon(glij(d, (0, h), (0.6, h * 1.25), (1, h * 1.1)) * (1 + 0.05 * r.uniform(-1, 1)), (1, 0.7, 0.6, 0.4, 0.3, 0.15)) * bol(d, 0.4, 0.4) * (0.6 + 0.4 * np.tanh(2.2 * np.sin(2 * np.pi * 37 * np.arange(n_(d)) / HZ))), t, 0.35); leg(uit, hout_(135 + 14 * (i % 3), 0.1, r), t + 0.1, 0.45)
    leg(uit, hout_(92, 0.26, r), 1.3, 1)
    return galm(uit, 0.1, 0.3, 2200)
@klank("bijen_zeven", "dier", "zeven kleine bijen komen aangevlogen en draaien rondjes: elk zijn eigen toon")
def _(r):
    d = 2.6; uit = np.zeros(n_(d + 0.2))
    for k in range(7):
        n = n_(d - 0.12 * k); t = np.arange(n) / HZ; f = (196, 208, 220, 233, 247, 262, 277)[k] * (1 + 0.035 * np.sin(2 * np.pi * (0.9 + 0.17 * k) * t + k))
        leg(uit, toon(f, [1 / (1 + (j / 3.0) ** 2) for j in range(1, 14)]) * lijn(len(t) / HZ, (0, 0), (0.45, 0.8), (0.7, 1), (1, 0)) * (0.65 + 0.35 * np.sin(2 * np.pi * (1.1 + 0.13 * k) * t + 2 * k)), 0.12 * k, 0.3)
    return galm(filter_(uit, 'low', 2600, 1), 0.12, 0.3)
