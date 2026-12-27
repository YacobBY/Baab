# SPDX-License-Identifier: GPL-3.0-or-later
"""De bakplaat van verhaal 5 (docs/VERHAAL-5.md, "Zo gaat strooien" en "Zo gaat schrijven in het deeg"): bolletjes, deeg, de oven, en wat eruit springt. Zoals in effecten.py."""
from klank import *
from effecten import klank
from effecten import hout_
from huis import blik_
from stad import letter_
from tuin import LETTER as TAA

def bolletje_(f, r): return staven(0.22, ((f, 1.0, 0.13), (f * 2.0, 0.35, 0.07), (f * 3.01, 0.15, 0.04)))
def piep_(*hz): return lambda d, op=0.2: toon(glij(d, *hz), (1, 0.35, 0.18, 0.06)) * bol(d, op, 0.4)

@klank("deeg_tik", "deun", "een bolletje licht valt op deeg: tik", 3)
def _(r): f = r.choice([1046.5, 1174.7, 1318.5]); return rij(0.3, (bolletje_(f, r), 0.012, 0.8), (hout_(210, 0.07, r), 0, 0.7))
@klank("potje_rrrt", "ding", "een bolletje rolt terug in het potje: rrrt")
def _(r):
    x = np.zeros(n_(0.45))
    for k in range(9): leg(x, bolletje_(1500 + 40 * k, r)[:n_(0.06)] * omhul(0.06), 0.27 * (k / 9) ** 1.4, 0.25 + 0.04 * k)
    leg(x, bolletje_(1760, r), 0.27, 0.8); return x
@klank("schep_over", "ding", "de bakplaat schuift over steen de oven in")
def _(r): d = 0.6; return ruis(d, r, 250, 2400, -4) * lijn(d, (0, 0), (0.1, 1), (0.75, 0.7), (1, 0)) + rij(d, (blik_(330, 0.2, 0), 0.42, 0.7))
@klank("oven_gloeit", "ding", "het vuur gromt op, en er wordt iets dik en bruin")
def _(r):
    d = 1.6; x = ruis(d, r, 60, 700, -5) * bol(d, 0.35, 0.4) * 1.4
    for k in range(14): leg(x, ruis(0.012, r, 1200, 6000) * omhul(0.012, 0.0005), r.uniform(0.1, 1.45), r.uniform(0.1, 0.45))
    return x + 0.25 * toon(glij(d, 110, 175), (1, 0.4, 0.2)) * bol(d, 0.5, 0.3)
@klank("ovendeur_open", "ding", "de ijzeren deur gaat open: klong, en er komt warme lucht uit")
def _(r): return rij(0.7, (blik_(260, 0.35, 1), 0, 0.9), (ruis(0.5, r, 200, 2600, -4) * bol(0.5, 0.2, 0.7), 0.06, 0.5))
@klank("brood_plof", "ding", "een brood springt uit de oven: plof!", 2)
def _(r): return rij(0.36, (toon(glij(0.17, 330, 990), (1, 0.4, 0.15)) * omhul(0.17, 0.004), 0, 0.9), (ruis(0.12, r, 600, 3500, -2) * omhul(0.12, 0.002), 0, 0.6), (hout_(420, 0.09, r), 0.2, 0.5))
@klank("brood_krab", "ding", "een krab van brood: klik klik, piep")
def _(r): return rij(0.55, (hout_(1500, 0.03, r), 0, 0.8), (hout_(1700, 0.03, r), 0.1, 0.8), (piep_(880, 1318)(0.16), 0.22, 0.6), (hout_(1500, 0.03, r), 0.4, 0.6))
@klank("brood_vis", "ding", "een vis van brood: blub, blub")
def _(r): return rij(0.5, (piep_(300, 760)(0.11, 0.1), 0, 0.9), (piep_(360, 900)(0.11, 0.1), 0.17, 0.8), (piep_(420, 1040)(0.09, 0.1), 0.31, 0.6))
@klank("brood_schildpad", "ding", "een schildpad van brood: heel traag oe-ie")
def _(r): return rij(0.75, (piep_((0, 262), (0.45, 247), (0.7, 392), (1, 370))(0.7), 0, 0.9))
@klank("brood_gans", "ding", "een gans van brood: gak gak")
def _(r):
    gak = lambda f, d: toon(glij(d, (0, f), (0.3, f * 1.25), (1, f * 0.9)), (1, 0.8, 0.9, 0.6, 0.5, 0.3, 0.2)) * bol(d, 0.12, 0.4)
    return rij(0.5, (gak(370, 0.14), 0, 0.6), (gak(415, 0.18), 0.2, 0.7))
@klank("deeg_plets", "ding", "een lap deeg valt op tafel: plets")
def _(r): return rij(0.3, (hout_(380, 0.12, r), 0, 0.9), (ruis(0.1, r, 500, 2600, -2) * omhul(0.1, 0.002), 0, 0.8))
@klank("streepje_pof", "ding", "een sliertje stof waait weg: pof")
def _(r): d = 0.4; return ruisglij(d, r, glij(d, 900, 2600), 1.2) * lijn(d, (0, 0), (0.08, 1), (0.3, 0.5), (1, 0))
@klank("borden_klik", "ding", "twee stukken plank passen in elkaar: klik")
def _(r): return rij(0.4, (hout_(640, 0.09, r), 0, 1.0), (hout_(980, 0.05, r), 0.03, 0.7), (hout_(320, 0.12, r), 0.0, 0.6))
@klank("marboeta_snurkt", "ding", "een klein snurkje, met een fluitje: chrr, fieuw")
def _(r):
    d = 1.0; t = np.arange(n_(d)) / HZ
    x = np.zeros(n_(d)); chr_ = ruis(0.42, r, 350, 2200, -3) * (0.55 + 0.45 * np.tanh(2.0 * np.sin(2 * np.pi * 24 * np.arange(n_(0.42)) / HZ))) * bol(0.42, 0.4, 0.3)
    leg(x, chr_, 0, 0.9); leg(x, toon(glij(0.42, 1250, 1720, 1100), (1, 0.12)) * bol(0.42, 0.3, 0.5), 0.5, 0.5)
    return x
@klank("letter_marboeta", "deun", "de toon van de opgerolde Taa: die van Taa, maar lager en slaperig, met een klein fluitje erachter")
def _(r):
    x = letter_(TAA['taa'] - 12, r, lang=1.2)
    leg(x, toon(glij(0.4, 1250, 1600, 1150), (1, 0.12)) * bol(0.4, 0.3, 0.5), 0.55, 0.1); return x
