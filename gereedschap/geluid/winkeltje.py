# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 4, bij het winkeltje (hoofdstukje 18): Zayn de bij. De knikker staat in knikker.py; de toeter en de ketel komen uit huis.py. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank

@klank("bij_zoemt", "dier", "Zayn zoemt langs je oor en blijft hangen: zzz, laag en rond, en aan het eind even omhoog")
def _(r):
    d = 1.3; t = np.arange(n_(d)) / HZ; f = glij(d, (0, 196), (0.35, 233), (0.7, 214), (1, 262)) * (1 + 0.014 * np.sin(2 * np.pi * 8.5 * t))
    x = toon(f, (0.4, 0.6, 0.7, 0.55, 0.42, 0.3, 0.2, 0.13, 0.08)) * (0.75 + 0.25 * np.sin(2 * np.pi * 5.1 * t + 1)) + 0.12 * ruis(d, r, 900, 4200, -3)
    return x * bol(d, 0.3, 0.35)
