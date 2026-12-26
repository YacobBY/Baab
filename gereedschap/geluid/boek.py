# SPDX-License-Identifier: GPL-3.0-or-later
"""Het grote boek en je boekje van verhaal 3 (spel/kern/regie/boek.gd): papier dat omslaat. Hoe het boek openvalt staat bij de leeszaal. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, tikje

def vel_(r, d, van, tot, knisper=60, sterk=0.4):
    """Een vel papier dat beweegt: lucht die mee omhoog gaat, en fijn geknisper."""
    x = ruisglij(d, r, glij(d, (0, van), (0.6, tot), (1, van * 1.3)), 0.9) * bol(d, 0.45, 0.4)
    for _ in range(int(knisper * d)): l = r.uniform(0.002, 0.006); leg(x, ruis(l, r, 1500, 7000, -1) * omhul(l, 0.0005), r.uniform(0.0, d * 0.88), r.uniform(0.1, sterk))
    return x

@klank("bladzijde", "ding", "een grote bladzijde slaat om: ze gaat omhoog, en valt aan de andere kant neer", keer=3)
def _(r, i):
    d = (0.44, 0.5, 0.4)[i]
    neer = ruis(0.09, r, 180, 2400, -3) * omhul(0.09, 0.002, 0.3)
    return galm(rij(d + 0.18, (vel_(r, d, (460, 420, 520)[i], (1500, 1350, 1700)[i]), 0, 0.8), (neer, d - 0.05, 0.9)), 0.08, 0.3)
@klank("boekje_open", "ding", "een klein schrift klapt open")
def _(r): return rij(0.34, (tikje(r, 0.008, 500, 3500), 0, 0.5), (vel_(r, 0.2, 900, 2300, 80, 0.35), 0.01, 0.7), (tikje(r, 0.01, 350, 2500), 0.2, 0.45))
@klank("boekje_dicht", "ding", "en klap, dicht")
def _(r): return rij(0.3, (vel_(r, 0.11, 1500, 800, 60, 0.3), 0, 0.5), (ruis(0.06, r, 160, 2200, -3) * omhul(0.06, 0.0015, 0.25), 0.1, 1.0), (tikje(r, 0.008, 300, 1800), 0.1, 0.6))
