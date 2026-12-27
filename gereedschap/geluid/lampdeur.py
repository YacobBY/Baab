# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, bij de deur van de lamp (hoofdstukje 34, en het begin van 35): de stilte boven in de toren, een hommel die de trap op komt, een streep die oplicht, krijt dat van de muur valt, en een deur van koper
die eerst bonkt en later opengaat zonder een piepje. Een recept werkt zoals in effecten.py, een laag zoals in sfeer.py."""
from klank import *
from effecten import klank, tikje
from sfeer import laag, traag
from torenspel import belletje_
from stad import hz, G4, B4, D5, G5, B5, D6

@laag("lampdeur", "boven in de toren: heel stil, en de wind gaat zacht langs het dak", 16.0, 3.5)
def _(r, D): return 0.30 * ruisglij(D, r, np.exp(traag(r, D, np.log(260), np.log(460), 2.4)), 0.35) * traag(r, D, 0.25, 1, 2.2) + 0.16 * ruis(D, r, 90, 240, -3) * traag(r, D, 0.6, 1, 3.0)

def gong_(f, d, s=1.0): return staven(d, ((f, 1, d * 0.6), (f * 1.52, 0.6, d * 0.5), (f * 2.31, 0.4, d * 0.35), (f * 3.7, 0.2, d * 0.2)), 0.003) * s
@klank("koper_bonk", "ding", "een vuist op een deur van koper: bonk, en daarachter galmt iets heel groots")
def _(r):
    x = np.zeros(n_(2.4)); leg(x, gong_(147, 1.8), 0, 0.7); leg(x, gong_(440, 1.1), 0, 0.55); leg(x, gong_(660, 0.7), 0, 0.3); leg(x, tikje(r, 0.02, 120, 900), 0, 0.7); leg(x, gong_(330, 1.2), 0.34, 0.25); return galm(x, 0.4, 1.6, donker=1500)
@klank("koper_open", "ding", "de koperen deur draait open, zonder een piepje: alleen lucht, en een toon die opgaat")
def _(r):
    d = 1.9; x = ruisglij(d, r, glij(d, (0, 180), (0.6, 620), (1, 420)), 0.6) * bol(d, 0.5, 0.45) * 0.6
    for k, m in enumerate((G4, B4, D5, G5)): leg(x, belletje_(hz(m), 1.0, 0.6), 0.35 + 0.28 * k, 0.30)
    return galm(x, 0.3, 1.2)
@klank("krijt_brokkelt", "ding", "een woord van krijt valt van de muur, in stukjes")
def _(r):
    x = np.zeros(n_(0.9))
    for k in range(22): leg(x, tikje(r, r.uniform(0.004, 0.012), 900, 5200), 0.02 + 0.6 * (k / 22) ** 1.2 + r.uniform(0, 0.05), r.uniform(0.15, 0.6))
    leg(x, ruis(0.5, r, 1500, 5000, -3) * bol(0.5, 0.3, 0.6), 0.1, 0.12); return x
@klank("krijt_glimt", "ding", "een rij woorden licht op")
def _(r): return rij(0.7, (belletje_(hz(D5), 0.6, 0.3), 0, 0.5), (belletje_(hz(G5), 0.6, 0.3), 0.06, 0.35), (ruis(0.3, r, 2500, 6000, -3) * bol(0.3, 0.3, 0.6), 0, 0.08))
@klank("lijn_glim", "ding", "een streep op de muur licht even op")
def _(r): return ruisglij(0.5, r, glij(0.5, (0, 900), (1, 2600)), 0.4) * bol(0.5, 0.3, 0.6) * 0.3 + rij(0.5, (belletje_(hz(G5), 0.45, 0.25), 0.02, 0.5), (belletje_(hz(B5), 0.4, 0.2), 0.12, 0.35))
@klank("lijn_loopt", "ding", "de gele streep loopt met de trap mee naar boven, tot je hem niet meer hoort")
def _(r):
    x = np.zeros(n_(2.2)); leg(x, ruisglij(1.8, r, glij(1.8, (0, 500), (1, 2400)), 0.4) * lijn(1.8, (0, 0), (0.15, 1), (1, 0)), 0, 0.22)
    for k, m in enumerate((G4, B4, D5, G5, B5, D6)): leg(x, belletje_(hz(m), 0.7, 0.35), 0.05 + 0.27 * k, 0.55 - 0.06 * k)
    return galm(x, 0.2, 0.9)
@klank("bord_schijnt", "deun", "het oudste bord van de stad gaat zelf schijnen")
def _(r):
    x = np.zeros(n_(2.4)); leg(x, gong_(hz(G4) / 2, 1.8), 0, 0.35)
    for k, m in enumerate((G4, B4, D5, G5, B5, D6)): leg(x, belletje_(hz(m), 1.3, 0.7), 0.04 + 0.07 * k, 0.42)
    return galm(x, 0.25, 1.2)
@klank("hommel_ver", "dier", "een hommel zoemt de trap op, laag en rond, steeds dichterbij")
def _(r):
    d = 2.1; t = np.arange(n_(d)) / HZ; f = glij(d, (0, 104), (0.5, 128), (0.85, 118), (1, 112)) * (1 + 0.025 * np.sin(2 * np.pi * 6.3 * t))
    x = toon(f, (1, 0.7, 0.45, 0.3, 0.16, 0.08)) * lijn(d, (0, 0), (0.15, 0.25), (0.7, 1), (0.9, 0.8), (1, 0)) * (0.86 + 0.14 * np.sin(2 * np.pi * 21 * t)); return galm(x, 0.16, 0.6, donker=2400)
