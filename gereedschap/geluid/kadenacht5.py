# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 5, de kade in de nacht (hoofdstukje 25): lantaarntjes aan een lijn, het goud dat over de daken loopt, elk bord met zijn eigen toon, het kleine gouden belletje, en iets dat tegen een deur klotst.
Een recept werkt zoals in effecten.py. bord_aan en lampion_wip zijn een toon die het spel hoger of lager zet (Geluid.toon)."""
from klank import *
from effecten import klank, bel_, hout_, druppel_

@klank("lampion_wip", "licht", "een papieren lantaarntje wipt op aan de lijn")
def _(r): return galm(rij(0.4, (bel_(784, 0.26, 0.6), 0, 0.8), (ruis(0.05, r, 900, 4200, -3) * bol(0.05, 0.3, 0.5), 0, 0.3)), 0.12)
@klank("lampion_uit", "licht", "iemand blaast een lantaarntje uit: pff")
def _(r): return ruisglij(0.26, r, glij(0.26, (0, 1500), (1, 500)), 0.7) * bol(0.26, 0.15, 0.7)
@klank("bord_aan", "licht", "een bord ver weg gaat aan: een zachte toon die lang blijft hangen")
def _(r): return galm(rij(1.1, (bel_(392.0, 1.1), 0), (bel_(784.0, 0.8), 0, 0.45), (bel_(196.0, 1.1), 0, 0.25)), 0.4, 1.0, 3200)
@klank("goud_loopt", "licht", "het goud loopt over de daken: het zwelt aan, en wordt dan heel stil")
def _(r):
    d = 5.2; uit = np.zeros(n_(d))
    for f, s in ((98.0, 0.5), (196.0, 0.8), (246.9, 0.5), (293.7, 0.5), (392.0, 0.35), (587.3, 0.16)):        # g-groot, heel zacht, met een langzame zwelling
        t = np.arange(n_(d)) / HZ; uit += s * toon(np.full(n_(d), f) * (1 + 0.0016 * np.sin(2 * np.pi * (0.21 + f / 4000) * t)), (1, 0.22, 0.06))
    uit *= lijn(d, (0, 0), (0.5, 0.85), (0.72, 1), (1, 0)) ** 1.4
    leg(uit, ruisglij(d, r, glij(d, (0, 500), (0.7, 2600), (1, 3400)), 0.5) * lijn(d, (0, 0), (0.7, 1), (1, 0)), 0, 0.35)
    return galm(uit, 0.3, 0.8)
@klank("belletje_klein", "licht", "een heel klein gouden belletje: djing")
def _(r): return galm(rij(0.8, (bel_(2093.0, 0.6, 0.6), 0, 0.8), (bel_(2637.0, 0.4, 0.4), 0.05, 0.5), (bel_(2093.0, 0.4, 0.4), 0.19, 0.4)), 0.2, 0.5)
@klank("deur_klotst", "ding", "er klotst iets tegen een houten deur, van de andere kant: bonk, en water")
def _(r):
    uit = np.zeros(n_(2.4))
    for t, s in ((0.1, 1), (1.15, 0.7)):
        leg(uit, ruisglij(0.7, r, glij(0.7, (0, 300), (0.4, 700), (1, 350)), 0.8) * bol(0.7, 0.35, 0.5), t, 0.7 * s); leg(uit, hout_(131, 0.22, r), t + 0.24, 0.9 * s)
        for i in range(3): leg(uit, druppel_(r.uniform(320, 620), 0.08), t + 0.36 + i * 0.09, 0.2 * s)
    return galm(uit, 0.25, 0.6, 2400)
