# SPDX-License-Identifier: GPL-3.0-or-later
"""De knikkerbaan van verhaal 4 (docs/VERHAAL-4.md, "Zo gaat de knikkerbaan"): een glazen knikker op zacht hout. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank
from effecten import hout_
from huis import blik_

def glas_(f, d, r): return staven(d, ((f, 1.0, 0.16), (f * 2.76, 0.5, 0.07), (f * 5.4, 0.22, 0.03))) + 0.12 * np.pad(ruis(0.006, r, 2500, 9000) * omhul(0.006, 0.0004), (0, n_(d) - n_(0.006)))

@klank("knikker_rolt", "ding", "een knikker rolt door een houten goot, steeds iets harder")
def _(r):
    d = 1.7; t = np.arange(n_(d)) / HZ; toer = 2 * np.pi * np.cumsum(np.linspace(7, 15, n_(d))) / HZ      # zoveel keer per tel draait hij om
    x = ruis(d, r, 180, 1500, -3) * (0.6 + 0.4 * np.sin(toer)) * lijn(d, (0, 0), (0.08, 0.6), (0.7, 1), (1, 0))
    for k in range(26): leg(x, hout_(r.uniform(420, 700), 0.03, r), 0.06 + 1.5 * (k / 26) ** 0.85, r.uniform(0.06, 0.22))
    return x
@klank("knikker_ting", "deun", "de knikker wipt in het gaatje: ting!")
def _(r): return galm(rij(0.75, (glas_(1318.5, 0.7, r), 0, 1.0), (hout_(520, 0.06, r), 0.0, 0.5)), 0.12, 0.5)
@klank("knikker_tok", "ding", "de knikker valt in de koperen pan: tok, en nog een klein tikje")
def _(r): return galm(rij(0.7, (blik_(392, 0.3, 0), 0.004, 0.8), (hout_(300, 0.09), 0, 0.9), (blik_(410, 0.16, 1), 0.16, 0.28), (blik_(400, 0.1, 1), 0.26, 0.12)), 0.1, 0.35)
@klank("knikker_gaatje", "ding", "er springt een gaatje in zacht hout: knap")
def _(r): return rij(0.2, (hout_(760, 0.07, r), 0, 1.0), (ruis(0.05, r, 900, 5200, -2) * omhul(0.05, 0.001), 0.004, 0.5))
