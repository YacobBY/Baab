# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 5, in de bakkerij (hoofdstukje 24): het vuur in de oven, het ijzeren deurtje, de schep over de stenen, de kist waar iemand in blaast, meel en deeg, en hoe Taa slaapt. De bolletjes en de broden die
eruit springen zijn van het strooien (strooien.py). Een recept werkt zoals in effecten.py, de laag zoals in sfeer.py."""
from klank import *
from effecten import klank, tikje, hout_
from sfeer import laag, traag

@laag("bakkerij", "de bakkerij: een vuur dat achter een deurtje zacht bromt en af en toe knapt", 16.0, 1.5)
def _(r, D):
    uit = 0.30 * ruis(D, r, 120, 420, -3) * traag(r, D, 0.55, 1, 1.1) + 0.07 * ruis(D, r, 500, 2200, -3) * traag(r, D, 0.3, 1, 0.8); t = r.exponential(0.6)
    while t < D - 0.3:                                       # een blok dat knapt, dof: er zit een deurtje voor
        leg(uit, filter_(ruis(0.02, r, 300, 2400) * omhul(0.02, 0.002), 'low', 1700, 1), t, r.uniform(0.25, 0.8))
        for _ in range(int(r.integers(1, 5))): leg(uit, filter_(ruis(0.005, r, 700, 4200) * omhul(0.005, 0.0005), 'low', 2400, 1), t + r.exponential(0.06), r.uniform(0.15, 0.6))
        t += 0.35 + r.exponential(0.9)
    return uit

def ijzer_(hz, d, sterk=1.0): return staven(d, [(hz, sterk, d * 0.5), (hz * 1.51, 0.6 * sterk, d * 0.4), (hz * 2.73, 0.3 * sterk, d * 0.2)])

@klank("vuur_gloeit", "ding", "het vuur in de oven krijgt lucht: hoeoef, en het gloeit op")
def _(r):
    d = 1.1; uit = ruisglij(d, r, glij(d, (0, 220), (0.35, 640), (1, 260)), 0.8) * bol(d, 0.3, 0.6)
    for i in range(7): leg(uit, ruis(0.006, r, 900, 5200) * omhul(0.006, 0.0005), 0.2 + r.uniform(0, 0.7), r.uniform(0.2, 0.5))
    return galm(uit, 0.1, 0.3)
@klank("oven_open", "ding", "het ijzeren deurtje van de oven piept open, en je hoort het vuur")
def _(r):
    uit = np.zeros(n_(0.95)); leg(uit, ijzer_(420, 0.18, 0.7), 0, 0.7); d = 0.34
    leg(uit, toon(glij(d, (0, 390), (0.5, 520), (1, 470)) * (1 + 0.02 * np.sin(2 * np.pi * 31 * np.arange(n_(d)) / HZ)), (0.5, 0.4, 0.3, 0.15)) * bol(d, 0.3, 0.4), 0.07, 0.28)
    leg(uit, ruisglij(0.6, r, glij(0.6, (0, 260), (0.3, 620), (1, 340)), 0.8) * bol(0.6, 0.25, 0.6), 0.3, 0.8)
    return galm(uit, 0.1, 0.3)
@klank("oven_dicht", "ding", "het deurtje van de oven valt dicht: klonk")
def _(r): return galm(rij(0.55, (ijzer_(262, 0.4), 0, 0.9), (tikje(r, 0.012, 300, 2600), 0, 0.8), (ijzer_(392, 0.16, 0.5), 0.09, 0.5)), 0.14, 0.4)
@klank("schep_steen", "ding", "een houten schep schuift over de stenen van de oven")
def _(r):
    d = 0.6; x = ruis(d, r, 350, 2600, -3) * lijn(d, (0, 0), (0.1, 0.8), (0.7, 1), (1, 0)) * np.clip(1 + 0.35 * np.sin(2 * np.pi * 27 * np.arange(n_(d)) / HZ), 0, 2)
    leg(x, hout_(240, 0.12, r), 0.46, 0.6); return x
@klank("bakplaat", "ding", "een bakplaat schuift een stukje over tafel")
def _(r): return rij(0.5, (ruis(0.22, r, 500, 3000, -3) * bol(0.22, 0.4, 0.4), 0, 0.5), (ijzer_(587, 0.3, 0.6), 0.17, 0.5), (tikje(r, 0.008, 700, 3000), 0.17, 0.5))
@klank("deeg_rolt", "ding", "een deegrol rolt over het deeg, heen en weer")
def _(r):
    uit = np.zeros(n_(1.0))
    for t, s in ((0, 1), (0.42, 0.8)):
        d = 0.42; leg(uit, ruisglij(d, r, glij(d, (0, 240), (0.5, 420), (1, 260)), 0.7) * bol(d, 0.4, 0.4), t, 0.9 * s); leg(uit, hout_(196, 0.08, r), t + 0.02, 0.28 * s)
    return uit
@klank("kist_wipt", "grap", "het deksel van een houten kist wipt op en valt terug: klep, klep")
def _(r): return galm(rij(0.5, (hout_(210, 0.14, r), 0.02, 1), (hout_(233, 0.1, r), 0.2, 0.6), (hout_(196, 0.1, r), 0.31, 0.3)), 0.08, 0.2)
@klank("kist_open", "ding", "het zware deksel van de kist kraakt open en leunt tegen de muur")
def _(r):
    uit = np.zeros(n_(1.0)); d = 0.55
    for i in range(13): leg(uit, hout_(r.uniform(150, 210) + i * 7, 0.03, r), 0.03 + i * 0.038 + r.uniform(0, 0.012), 0.22 + 0.02 * i)
    leg(uit, hout_(165, 0.2, r), d, 1.0); leg(uit, hout_(180, 0.12, r), d + 0.13, 0.35); return galm(uit, 0.1, 0.25)
@klank("slurf_fff", "dier", "een slurf blaast op iets heets: fffffff", keer=2)
def _(r, i):
    d = (1.2, 0.9)[i]
    x = ruis(d, r, 900, 6200, -2.5) * lijn(d, (0, 0), (0.1, 1), (0.7, 0.8), (1, 0)) * np.clip(1 + 0.12 * np.sin(2 * np.pi * 13 * np.arange(n_(d)) / HZ), 0, 2)      # precies de klank van Faa
    leg(x, ruisglij(d, r, glij(d, 420, 640), 0.7) * bol(d, 0.2, 0.4), 0, 0.5); return galm(x, 0.06, 0.2)
@klank("kurk", "grap", "plop: Nabil schiet uit de kist als een kurk")
def _(r): return galm(rij(0.75, (ruisglij(0.12, r, glij(0.12, 300, 900), 0.6) * bol(0.12, 0.8, 0.1), 0, 0.3), (toon(glij(0.14, (0, 180), (0.4, 520), (1, 760)), (1, 0.3)) * omhul(0.14, 0.003, 0.16), 0.11, 1.2), (tikje(r, 0.01, 400, 3000), 0.11, 0.9), (hout_(147, 0.16, r), 0.42, 0.8)), 0.14, 0.35)
@klank("taa_snurkt", "dier", "een heel klein snurkje, met een fluitje erachteraan")
def _(r):
    uit = np.zeros(n_(1.7)); d = 0.55
    klap = np.clip(np.sin(2 * np.pi * np.cumsum(glij(d, 58, 66)) / HZ), 0, 1) ** 2
    leg(uit, ruis(d, r, 500, 2300, -3) * klap * bol(d, 0.5, 0.3), 0, 0.7)
    d = 0.62; leg(uit, toon(glij(d, (0, 1046), (0.3, 1244), (1, 880)), (1, 0.06)) * bol(d, 0.3, 0.55), 0.78, 0.22); leg(uit, ruis(d, r, 1200, 3600, -3) * bol(d, 0.3, 0.5), 0.78, 0.18)
    return uit
