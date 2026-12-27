# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, op de rots onder de toren (hoofdstukje 31, en de nacht van 35): een laag die bijna niets is (mist: het water hoor je alleen, dof en ver weg, en er drupt iets van de toren), een deur die
na jaren weer opengaat, nat zeewier, een walvis die blaast, een boot die op het zand vastloopt, en een touw over een katrol. De krab is die van zeespel.py (krab_klik). Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, druppel_
from huis import ongelijk_
from sfeer import laag, traag, strooi, golven

@laag("rots", "op de rots in de mist: de zee is er wel, maar dof en ver weg, en er vallen druppels van de toren in een plas", 16.0, 4.0)
def _(r, D):
    x = 0.8 * filter_(golven(r, D), 'low', 620, 1) + 0.2 * ruis(D, r, 260, 900, -4) * traag(r, D, 0.5, 1, 2.4)
    return x + strooi(np.zeros(n_(D)), r, 0.4, lambda: galm(druppel_(r.uniform(760, 1300), 0.08, 1.5), 0.3, 0.7), 0.01, 0.035)

@klank("deur_kraakt", "ding", "aan de torendeur duwen: hij kraakt, en geeft niet mee")
def _(r):
    uit = np.zeros(n_(0.9)); t = 0.0
    for i in range(9):
        t += 0.05 * (1 - i / 22); leg(uit, hout_(150 + 9 * i, 0.07, r), t, 0.35 + 0.05 * (i % 3)); leg(uit, ruisglij(0.04, r, glij(0.04, 560 + 30 * i, 420), 0.4) * bol(0.04, 0.2, 0.6), t, 0.3)
    leg(uit, ruis(0.16, r, 80, 500, -3) * omhul(0.16, 0.004), 0.5, 0.9); return galm(uit, 0.12, 0.5, donker=2000)
@klank("torendeur_open", "ding", "de torendeur gaat open na al die jaren: het knarst heel lang, met een galm erachter")
def _(r):
    d = 2.7; uit = np.zeros(n_(d + 1.0)); t = 0.05; i = 0
    while t < d - 0.25:                                                    # schokjes die steeds vlugger komen
        u = t / d; f = 118 + 74 * u + 12 * np.sin(i * 1.3)
        leg(uit, hout_(f, 0.08, r), t, 0.30 + 0.2 * u); leg(uit, ruisglij(0.05, r, glij(0.05, 420 + 300 * u, 330 + 260 * u), 0.35) * bol(0.05, 0.2, 0.6), t, 0.42)
        t += (0.085 - 0.045 * u) * r.uniform(0.8, 1.2); i += 1
    leg(uit, toon(glij(d - 0.4, (0, 146), (0.5, 185), (0.8, 174), (1, 220)), (1, 0.6, 0.35, 0.2, 0.1)) * bol(d - 0.4, 0.3, 0.3) * (1 + 0.35 * ongelijk_(r, d - 0.4, 60)), 0.2, 0.10)
    leg(uit, ruis(0.3, r, 60, 420, -3) * omhul(0.3, 0.005), d, 1.0); leg(uit, hout_(96, 0.2, r), d, 0.7); return galm(uit, 0.26, 1.2, donker=1900)
@klank("wier_plets", "ding", "een pluk nat zeewier valt op een steen: plets", keer=2)
def _(r, i):
    uit = np.zeros(n_(0.45)); f = (1.0, 0.86)[i]
    leg(uit, ruisglij(0.12, r, glij(0.12, 1500 * f, 520 * f), 0.8) * omhul(0.12, 0.003), 0.02, 1.0); leg(uit, toon(glij(0.09, 190 * f, 90)) * omhul(0.09, 0.003), 0.02, 0.6)
    for _ in range(5): leg(uit, druppel_(r.uniform(700, 1500), 0.04, 1.4), r.uniform(0.08, 0.32), r.uniform(0.05, 0.14))
    return uit
@klank("wier_plof", "ding", "iemand valt in een grote hoop zeewier: zacht, nat, en het veert na")
def _(r):
    uit = np.zeros(n_(0.9)); leg(uit, ruisglij(0.3, r, glij(0.3, 900, 260), 0.9) * omhul(0.3, 0.008), 0, 1.0); leg(uit, toon(glij(0.2, 130, 58)) * omhul(0.2, 0.004), 0, 1.0)
    for t, s in ((0.24, 0.4), (0.42, 0.22)): leg(uit, ruisglij(0.14, r, glij(0.14, 700, 1100, 500), 0.8) * bol(0.14, 0.4, 0.5), t, s)
    for _ in range(8): leg(uit, druppel_(r.uniform(500, 1200), 0.05, 1.4), r.uniform(0.1, 0.7), r.uniform(0.04, 0.12))
    return uit
@klank("walvis_pfff", "dier", "de walvis blaast: pfff, en het water valt als een buitje terug")
def _(r):
    uit = np.zeros(n_(1.7)); d = 0.75
    leg(uit, ruisglij(d, r, glij(d, (0, 700), (0.12, 1500), (1, 520)), 0.9) * lijn(d, (0, 0), (0.05, 1), (0.35, 0.6), (1, 0)), 0, 1.0); leg(uit, toon(glij(0.3, 110, 74), (1, 0.4)) * bol(0.3, 0.1, 0.7), 0, 0.2)
    for _ in range(18): leg(uit, druppel_(r.uniform(700, 1700), r.uniform(0.03, 0.05), 1.4), r.uniform(0.55, 1.45), r.uniform(0.04, 0.12))
    return galm(uit, 0.1, 0.4, donker=2600)
@klank("boot_schuurt", "ding", "de boot krijgt nog een zet, schuurt over het natte zand, en zit vast: bonk")
def _(r):
    d = 1.25; uit = np.zeros(n_(d + 0.7)); leg(uit, ruisglij(0.5, r, glij(0.5, 420, 800, 520), 0.8) * bol(0.5, 0.3, 0.6), 0, 0.5)
    leg(uit, ruis(d, r, 260, 2100, -3) * lijn(d, (0, 0), (0.12, 1), (0.7, 0.6), (1, 0)) * np.clip(1 + 0.5 * ongelijk_(r, d, 120), 0.2, 2), 0.25, 0.7)
    leg(uit, hout_(112, 0.2, r), 1.42, 1.0); leg(uit, ruis(0.18, r, 70, 420, -3) * omhul(0.18, 0.004), 1.42, 0.8); leg(uit, hout_(165, 0.1, r), 1.55, 0.35); return uit
@klank("touw_hijst", "ding", "een ruk aan het touw: het loopt over een houten wieltje, en dat piept een beetje", keer=2)
def _(r, i):
    d = 0.42; uit = np.zeros(n_(0.6)); f = (1.0, 1.09)[i]
    for k in range(8): leg(uit, ruisglij(0.035, r, glij(0.035, 760 + 40 * k, 560), 0.4) * bol(0.035, 0.2, 0.6), 0.045 * k, 0.4)
    leg(uit, toon(glij(d, (0, 520 * f), (0.5, 690 * f), (1, 610 * f)), (1, 0.3, 0.12)) * bol(d, 0.3, 0.5) * (1 + 0.4 * np.sin(2 * np.pi * 19 * np.arange(n_(d)) / HZ)), 0.02, 0.07)
    leg(uit, hout_(210 * f, 0.09, r), 0.38, 0.35); return galm(uit, 0.14, 0.5, donker=2400)
