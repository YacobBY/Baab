# SPDX-License-Identifier: GPL-3.0-or-later
"""Letterbroden bakken (docs/VERHAAL-5.md, "Zo gaat letterbroden bakken"): de bel van de oven, een brood dat sist, over de toonbank glijdt, en een klant die blij is. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, tikje
from zeespel import belletje_
from huis import blik_
from stad import hz, harp, klokspel, D5, G5, B5, D6, G6

@klank("oven_ting", "deun", "de bel van de oven: ting! helder, zodat je hem ook hoort als je schrijft")
def _(r):
    x = np.zeros(n_(1.5))
    for t, h in ((0, 1.0), (0.17, 0.8)):
        leg(x, belletje_(hz(D6), 1.2, 0.6), t, 0.9 * h); leg(x, belletje_(hz(D6) * 2.01, 0.6, 0.3), t, 0.28 * h); leg(x, belletje_(hz(G5), 0.9, 0.4), t, 0.35 * h); leg(x, tikje(r, 0.006, 1500, 5000), t, 0.25 * h)
    return galm(x, 0.12, 0.6)
@klank("brood_sist", "ding", "het brood wordt te heet: tsss, en het wordt steeds harder")
def _(r):
    d = 2.0; x = ruis(d, r, 1400, 4600, -3) * lijn(d, (0, 0.05), (0.3, 0.35), (0.85, 1), (1, 0)) * 0.7
    for k in range(20): leg(x, ruis(0.012, r, 900, 3800) * omhul(0.012, 0.0005), 1.9 * (k / 20) ** 0.7, r.uniform(0.2, 0.6))
    return x
@klank("oven_puf", "ding", "het deurtje kiert: klik, pfff, een wolkje warme lucht")
def _(r): return rij(0.6, (blik_(420, 0.12, 0), 0, 0.7), (ruis(0.42, r, 260, 2200, -4) * bol(0.42, 0.15, 0.7), 0.05, 0.8), (blik_(300, 0.14, 1), 0.42, 0.5))
@klank("brood_glijdt", "ding", "een brood glijdt over de houten toonbank: sjoef")
def _(r): d = 0.55; return ruis(d, r, 300, 1900, -4) * lijn(d, (0, 0), (0.12, 1), (0.7, 0.4), (1, 0)) + rij(d, (hout_(330, 0.08, r), 0.44, 0.5))
@klank("deeg_klapt", "ding", "het deeg klapt om tot een broodje: floep, plof")
def _(r): return rij(0.42, (toon(glij(0.2, (0, 260), (0.6, 560), (1, 420)), (1, 0.4, 0.15)) * bol(0.2, 0.3, 0.5), 0, 0.8), (hout_(240, 0.12, r), 0.17, 0.9), (ruis(0.12, r, 400, 2400, -2) * omhul(0.12, 0.002), 0.17, 0.5))
@klank("bord_neer", "ding", "een houten bordje op de toonbank: tok, tok")
def _(r): return rij(0.3, (hout_(520, 0.08, r), 0, 0.9), (hout_(610, 0.05, r), 0.09, 0.45))
@klank("klant_blij", "deun", "een klant met een warm brood: drie tonen omhoog, met een glinstering")
def _(r):
    x = np.zeros(n_(1.2))
    for k, m in enumerate((G5, B5, D6)): leg(x, harp(m, 0.8, 0.6, r), 0.08 * k); leg(x, klokspel(m, 0.7, 0.2, r), 0.08 * k + 0.01)
    leg(x, klokspel(G6, 0.7, 0.18, r), 0.3); return galm(x, 0.15, 0.7)
