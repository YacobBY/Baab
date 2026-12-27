# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 4, op het strand (hoofdstukje 19): iemand puft in een warme hut (de klank van Haa), en de deurtjes van de kleedhokjes. De was, de plons en de parasol zijn er al. Een recept werkt zoals in
effecten.py."""
from klank import *
from effecten import klank, hout_

@klank("hut_puft", "dier", "iemand puft het uit in de hut, het is er warm: h, h, h", keer=2)
def _(r, i):
    uit = np.zeros(n_(1.3))
    for k, (t, s) in enumerate(((0.0, 0.8), (0.38, 1.0), (0.78, 0.7))):
        d = 0.27; f = (1.0, 1.1)[i] * (1, 1.06, 0.95)[k]
        leg(uit, ruis(d, r, 450 * f, 2700 * f, -3) * bol(d, 0.2, 0.65), t, s); leg(uit, ruisglij(d, r, glij(d, 1150 * f, 720 * f), 0.4) * bol(d, 0.2, 0.65), t, 0.6 * s)
    return galm(uit, 0.1, 0.2, donker=1800)                                         # het klinkt dof: er hangen handdoeken omheen
@klank("hokje_open", "ding", "het deurtje van een kleedhokje vliegt open: een korte piep, en het tikt tegen de wand")
def _(r):
    uit = np.zeros(n_(0.6)); d = 0.17
    leg(uit, toon(glij(d, (0, 620), (0.6, 790), (1, 740)) * (1 + 0.02 * np.sin(2 * np.pi * 46 * np.arange(n_(d)) / HZ)), (1, 0.4, 0.2)) * bol(d, 0.3, 0.4), 0, 0.16)
    leg(uit, ruisglij(0.16, r, glij(0.16, 500, 1100), 0.7) * bol(0.16, 0.6, 0.3), 0.04, 0.4)
    leg(uit, hout_(230, 0.13, r), 0.21, 0.8); leg(uit, hout_(245, 0.09, r), 0.36, 0.25)
    return galm(uit, 0.08, 0.25)
@klank("hokje_dicht", "ding", "het deurtje van een kleedhokje klapt dicht, en het haakje valt erin")
def _(r):
    uit = np.zeros(n_(0.5))
    leg(uit, ruisglij(0.12, r, glij(0.12, 1000, 500), 0.7) * bol(0.12, 0.7, 0.2), 0, 0.4)
    leg(uit, hout_(200, 0.15, r), 0.11, 0.9); leg(uit, hout_(212, 0.1, r), 0.2, 0.22); leg(uit, staven(0.09, ((1400, 1, 0.05), (2230, 0.4, 0.03))), 0.3, 0.12)
    return galm(uit, 0.08, 0.25)
