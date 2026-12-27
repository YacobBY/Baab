# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 6, de avond en de nacht (hoofdstukje 30): de pijp van de fontein die gorgelt, de kettingen van de plank boven de haven, en hoe twee van de bootjes binnenkomen. De straal van de fontein is van het
spelstuk (zeespel.py). Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, druppel_, tikje

@klank("fontein_gorgel", "ding", "ghhh, doet de pijp van een droge fontein: lucht en een beetje water, heel diep", keer=2)
def _(r, i):
    d = (0.95, 1.1)[i]; t = np.arange(n_(d)) / HZ; klop = 0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(glij(d, (0, 19), (0.6, 26), (1, 15))) / HZ)
    uit = ruisglij(d, r, glij(d, (0, 420), (0.5, 760), (1, 380)), 0.7) * klop * bol(d, 0.2, 0.4) + 0.5 * toon(glij(d, (0, 86), (0.5, 104), (1, 78)), (1, 0.7, 0.5, 0.3, 0.2)) * klop ** 2 * bol(d, 0.2, 0.4)
    for _ in range(6): leg(uit, druppel_(r.uniform(180, 420), 0.08, 1.7), r.uniform(0.1, d - 0.2), 0.3)
    return galm(uit, 0.22, 0.4, 1800)
def schakel_(r, s=1.0): h = r.uniform(900, 1500); return staven(0.09, [(h, s, 0.05), (h * 1.63, 0.5 * s, 0.035), (h * 2.4, 0.25 * s, 0.02)])
@klank("ketting", "ding", "twee kettingen lopen over een balk: rink, rink, rink, en de plank hangt stil")
def _(r):
    uit = np.zeros(n_(1.5))
    for i in range(15): leg(uit, filter_(schakel_(r), 'low', 2300, 1), 0.075 * i + r.uniform(0, 0.02), r.uniform(0.35, 0.8))
    leg(uit, hout_(140, 0.22, r), 1.14, 0.9); leg(uit, schakel_(r), 1.2, 0.3)
    return galm(uit, 0.16, 0.4)
@klank("plank_piept", "ding", "een plank schommelt aan zijn kettingen, en die piepen zacht")
def _(r):
    uit = np.zeros(n_(1.1))
    for i, (a, b) in enumerate(((430, 560), (540, 420), (420, 520))):
        d = 0.26; leg(uit, (toon(glij(d, a, b), (0.6, 0.4, 0.25, 0.12)) * (0.6 + 0.4 * np.sin(2 * np.pi * 33 * np.arange(n_(d)) / HZ)) + 0.3 * ruis(d, r, 700, 2400)) * bol(d, 0.35, 0.45), i * 0.31, 0.5 - 0.1 * i); leg(uit, schakel_(r, 0.5), i * 0.31 + 0.2, 0.3)
    return galm(uit, 0.2, 0.4)
@klank("bootje_klept", "dier", "het zeil van een bootje klappert: klep, klep, klep, klep")
def _(r):
    uit = np.zeros(n_(1.1))
    for i in range(8): leg(uit, hout_(520 + 26 * (i % 2), 0.05, r), 0.105 * i, 0.9 - 0.06 * i); leg(uit, ruis(0.03, r, 500, 2400) * omhul(0.03, 0.002), 0.105 * i, 0.4)
    return galm(uit, 0.2, 0.5)
@klank("bootje_gorgelt", "dier", "een bootje gorgelt, en spuit een straaltje omhoog")
def _(r):
    d = 0.8; klop = 0.5 + 0.5 * np.sin(2 * np.pi * 24 * np.arange(n_(d)) / HZ); uit = np.zeros(n_(1.7))
    leg(uit, (toon(glij(d, (0, 150), (0.5, 196), (1, 165)), (1, 0.6, 0.4, 0.2)) + 0.7 * ruisglij(d, r, glij(d, 500, 900), 0.6)) * klop * bol(d, 0.2, 0.35), 0, 0.8)
    leg(uit, ruisglij(0.6, r, glij(0.6, (0, 700), (0.4, 1900), (1, 900)), 0.7) * bol(0.6, 0.2, 0.6), 0.72, 0.6)
    for i in range(8): leg(uit, druppel_(r.uniform(600, 1500), 0.05), 0.95 + r.uniform(0, 0.6), 0.16)
    return galm(uit, 0.18, 0.4)
