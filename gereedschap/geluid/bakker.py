# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 5: de tonen van de vier nieuwe letters; en voor de bakker (hoofdstukje 21) een deur en een hap die kraken als een korst, rook, meel, het bord aan de haak, de bakker die snurkt met een ch erin, en de laag `bakker`. Een recept werkt zoals in effecten.py.

Alle zestien plekken van de oude ladder (g a b d e) zijn op. Deze vier halen de c en de fis erbij, de twee noten die het liedje van de stad nog niet had. In de volgorde chaa djiem dhaal faa, zoals
hun bootjes 's nachts op zee liggen, zijn ze het vijfde stukje:

    chaa c5   djiem c6   dhaal fis5   faa fis4          (LETTER)          na   sjien g6   zaaj b3   thaa a3   haa g3

Het blijft hangen op de fis, een halve stap onder de g: dat wil naar huis, en daar is het nog niet. Verhaal 6 mag het afmaken.
"""
from klank import *
from effecten import klank
from stad import letter_, klokspel, tijd, hz, FIS4, FIS5
C5, C6 = 72, 84

LETTER = {'chaa': C5, 'djiem': C6, 'dhaal': FIS5, 'faa': FIS4}
LIEDJE = [(C5, 1), (C6, 0.5), (FIS5, 0.5), (FIS4, 2)]                # chaa djiem dhaal faa

@klank("letter_chaa", "deun", "de toon van Chaa: een klein slaperig snurkje van achter uit de keel")
def _(r):
    x = letter_(LETTER['chaa'], r); d = 0.62; t = np.arange(n_(d)) / HZ
    leg(x, ruis(d, r, 700, 2800, -3) * lijn(d, (0, 0), (0.25, 1), (0.6, 0.7), (1, 0)) * (0.7 + 0.3 * np.sin(2 * np.pi * 21 * t)), 0.1, 0.13); return x
@klank("letter_djiem", "deun", "de toon van Djiem: een bel, die twee keer zwaait")
def _(r):
    x = letter_(LETTER['djiem'], r)
    for t, s in ((0.0, 0.3), (0.34, 0.16)): leg(x, klokspel(LETTER['djiem'], 0.9, 1.0, r), t, s)
    return x
@klank("letter_dhaal", "deun", "de toon van Dhaal: hij zoemt, lager dan de bij van Zaaj")
def _(r):
    x = letter_(LETTER['dhaal'], r); d = 0.75; t = np.arange(n_(d)) / HZ
    leg(x, toon(np.full(n_(d), hz(FIS4 - 12)) * (1 + 0.006 * np.sin(2 * np.pi * 5.0 * t)), (0.35, 0.6, 0.5, 0.35, 0.22, 0.12)) * bol(d, 0.3, 0.4), 0.08, 0.17); return x
@klank("letter_faa", "deun", "de toon van Faa: een slurf die lang en zacht blaast")
def _(r):
    x = letter_(LETTER['faa'], r, lang=1.2); d = 0.8
    leg(x, ruis(d, r, 900, 9000, -2) * lijn(d, (0, 0), (0.12, 1), (0.7, 0.8), (1, 0)), 0.06, 0.12); return x

# ================================================================== voor de bakker (hoofdstukje 21)
from sfeer import laag, golven, traag
from huis import ongelijk_, tikje

@klank("korst_kraakt", "ding", "je duwt tegen de bolle deur: ze kraakt als de korst van een vers brood")
def _(r):
    d = 0.55; uit = ruis(d, r, 300, 1500, -4) * bol(d, 0.4, 0.5) * 0.10
    for i in range(46):                                                            # een korst kraakt in heel veel kleine tikjes, dicht op elkaar en dan minder
        t = d * 0.86 * r.beta(1.5, 2.2); leg(uit, ruis(0.012, r, 700, 3600, -2) * omhul(0.012, 0.0008), t, r.uniform(0.15, 0.9))
    return galm(uit, 0.08, 0.15)
@klank("korst_open", "ding", "de bolle deur gaat open: de korst kraakt lang, het scharnier bromt, en er komt warme lucht mee")
def _(r):
    d = 1.15; uit = np.zeros(n_(d + 0.1))
    for i in range(80): t = 0.75 * r.beta(1.3, 1.6); leg(uit, ruis(0.013, r, 600, 3300, -2) * omhul(0.013, 0.0008), t, r.uniform(0.12, 0.8))
    leg(uit, toon(glij(0.7, (0, 165), (0.5, 210), (1, 182)), (1, 0.6, 0.4, 0.25, 0.12)) * bol(0.7, 0.4, 0.4), 0.1, 0.10)
    leg(uit, ruisglij(0.8, r, glij(0.8, (0, 380), (0.5, 720), (1, 420)), 0.8) * bol(0.8, 0.4, 0.5), 0.34, 0.5)
    return galm(uit, 0.1, 0.25)
@klank("hap_korst", "grap", "een hap uit een brood met een harde korst: krak, en twee keer kauwen")
def _(r):
    uit = np.zeros(n_(0.95))
    for i in range(26): leg(uit, ruis(0.012, r, 700, 4200, -1.8) * omhul(0.012, 0.0008), 0.13 * r.random() ** 1.4, r.uniform(0.3, 1.1))
    leg(uit, ruis(0.12, r, 260, 1500, -4) * omhul(0.12, 0.004, 0.1), 0.02, 0.5)
    for k, t0 in enumerate((0.33, 0.62)):
        leg(uit, ruis(0.15, r, 350, 2300, -3) * bol(0.15, 0.3, 0.6), t0, 0.34 - 0.08 * k)
        for i in range(9): leg(uit, ruis(0.009, r, 700, 3000, -2) * omhul(0.009, 0.0008), t0 + 0.12 * r.random(), r.uniform(0.1, 0.4))
    return uit
@klank("rook_plof", "ding", "de schoorsteen puft een ring: poeff, rond en zacht")
def _(r):
    uit = np.zeros(n_(0.7))
    leg(uit, toon(glij(0.2, (0, 190), (0.4, 330), (1, 240)), (1, 0.4, 0.15)) * omhul(0.2, 0.012, 0.16), 0, 0.5)
    leg(uit, ruisglij(0.6, r, glij(0.6, (0, 520), (0.25, 1250), (1, 600)), 0.8) * lijn(0.6, (0, 0), (0.1, 1), (0.35, 0.5), (1, 0)), 0.02, 0.6)
    return galm(uit, 0.12, 0.3)
@klank("meel_pof", "grap", "je tikt op de zak meel: pof, en het stuift")
def _(r):
    uit = np.zeros(n_(0.75))
    leg(uit, ruis(0.12, r, 160, 1100, -4) * omhul(0.12, 0.005, 0.1), 0, 1.2); leg(uit, toon(glij(0.1, 260, 150), (1, 0.3)) * omhul(0.1, 0.005, 0.09), 0, 0.4)
    leg(uit, ruis(0.66, r, 900, 5200, -2.5) * lijn(0.66, (0, 0), (0.14, 1), (0.4, 0.45), (1, 0)), 0.05, 0.4)
    return uit
@klank("bord_hangt", "ding", "het bord gaat aan de haak: twee tikjes ijzer, en het hout tikt tegen de muur")
def _(r):
    uit = np.zeros(n_(0.7))
    for t, f in ((0.0, 1180.0), (0.13, 1320.0)): leg(uit, staven(0.24, [(f, 1, 0.09), (f * 1.52, 0.35, 0.05)]), t, 0.35)
    for t, s in ((0.3, 0.9), (0.47, 0.4)): leg(uit, ruis(0.05, r, 240, 1500, -3) * omhul(0.05, 0.002, 0.05) + toon(glij(0.05, 330, 280), (1, 0.4)) * omhul(0.05, 0.002, 0.05), t, s)
    return galm(uit, 0.1, 0.25)
@klank("snurk_ch", "slaap", "de bakker snurkt, met een ch erin: chhh naar binnen, en een lang zacht pfff")
def _(r):
    uit = np.zeros(n_(2.5)); d = 0.95
    klap = 0.62 + 0.38 * np.clip(np.sin(2 * np.pi * np.cumsum(25 * (1 + 0.25 * ongelijk_(r, d, 1200))) / HZ), -1, 1)      # achter in haar keel, zoals Chaa, en nooit gelijk
    leg(uit, ruis(d, r, 650, 2700, -3) * klap * lijn(d, (0, 0), (0.35, 0.8), (0.7, 1), (1, 0)), 0, 0.9)
    leg(uit, ruisglij(1.1, r, glij(1.1, (0, 1500), (1, 700)), 0.6) * lijn(1.1, (0, 0), (0.12, 0.8), (0.5, 0.5), (1, 0)), 1.15, 0.45)
    return galm(uit, 0.08, 0.25)

@laag("bakker", "het plein in de nacht, voor de bakker: achter het luik bromt de oven en knapt een houtje, en heel ver weg is de zee", 16.0, 4.0)
def _(r, D):
    uit = 0.55 * filter_(golven(r, D), 'low', 650, 1) + 0.30 * ruis(D, r, 130, 420, -3) * traag(r, D, 0.75, 1, 2.2)
    t = r.exponential(1.2)
    while t < D - 0.2:                                                             # een houtje dat knapt, door het luik heen
        leg(uit, filter_(ruis(0.03, r, 300, 1900) * omhul(0.03, 0.002), 'low', 1500, 1), t, r.uniform(0.05, 0.22)); t += r.exponential(1.1)
    return uit
