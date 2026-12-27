# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 4, in het hutje van de beer (hoofdstukje 17): drie uilen in zijn bed, zijn tong op het ijsje, en hoe hij snurkt met zijn tong tussen zijn tanden. Het luikje komt van de grote trap
(trap.py). Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank

@klank("uil_oehoe", "dier", "een uil roept rond en vrolijk: oe-hoeoe?", keer=3)
def _(r, i):
    f = (415.3, 466.2, 523.3)[i]; uit = np.zeros(n_(0.95))                          # drie uilen, drie stemmen
    for t, d, a, b in ((0.0, 0.16, 0.94, 1.0), (0.24, 0.5, 1.0, 1.06)):            # het tweede stukje gaat wat omhoog, als een vraag
        x = toon(glij(d, (0, f * a), (0.3, f * b), (1, f * b * 0.98)) * (1 + 0.006 * np.sin(2 * np.pi * 6 * np.arange(n_(d)) / HZ)), (1, 0.34, 0.12, 0.05)) * bol(d, 0.2, 0.45)
        leg(uit, x, t, 0.5); leg(uit, ruis(d, r, f * 0.8, f * 2.4, -4) * bol(d, 0.15, 0.5), t, 0.22)
    return galm(uit, 0.14, 0.4)
@klank("ijs_lik", "grap", "een grote tong likt aan een ijsje: slurp, en nog een smakje")
def _(r):
    uit = np.zeros(n_(0.62)); d = 0.32
    leg(uit, ruisglij(d, r, glij(d, (0, 700), (0.7, 1700), (1, 2300)), 0.45) * bol(d, 0.5, 0.2) * np.clip(1 + 0.5 * np.sin(2 * np.pi * 34 * np.arange(n_(d)) / HZ), 0, 2), 0, 0.8)      # een natte tong slipt een beetje
    leg(uit, toon(glij(0.07, 420, 900), (1, 0.2)) * omhul(0.07, 0.004), 0.31, 0.5)
    leg(uit, toon(glij(0.06, 340, 620), (1, 0.3)) * omhul(0.06, 0.004), 0.47, 0.4); leg(uit, ruis(0.03, r, 700, 3000, -2) * omhul(0.03, 0.002), 0.47, 0.4)
    return uit
@klank("snurk_th", "dier", "de beer snurkt met zijn tong tussen zijn tanden: grom naar binnen, thhhh naar buiten")
def _(r):
    uit = np.zeros(n_(2.9)); d = 1.05
    p = glij(d, (0, 62), (0.5, 70), (1, 60)) * (1 + 0.05 * uniform_filter1d(r.normal(size=n_(d)), 900) * 30)
    klap = np.clip(np.sin(2 * np.pi * np.cumsum(p) / HZ), 0, 1) ** 3                  # een keel die klappert, nooit gelijk
    leg(uit, (ruis(d, r, 220, 1700, -4) * klap * 1.6) * bol(d, 0.45, 0.3), 0, 1.0)
    d = 1.35
    leg(uit, ruis(d, r, 1300, 6500, -1.5) * lijn(d, (0, 0), (0.15, 1), (0.55, 0.75), (1, 0)), 1.3, 0.55)      # de lucht langs zijn tong: precies de klank van Thaa
    return galm(uit, 0.08, 0.25)
