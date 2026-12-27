# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat er op de steiger klinkt (verhaal 6, hoofdstukje 27 en 28): een snavel die klappert, dichtbij en van ver; een bonk tegen een mast; een boot die het water in glijdt; een mand met iemand erin, een hondje;
een kist die rommelt, een slot, een sleutel; en de laag `steiger`. Een recept werkt zoals in effecten.py. De snavel is uitgerekend, en geen opname van een echte ooievaar."""
from klank import *
from effecten import klank, druppel_
from sfeer import laag, golven, traag, strooi
from huis import ongelijk_

def hout_dof(r, f, d=0.09, s=1.0):
    return s * (staven(d, [(f, 0.75, d * 1.1), (f * 1.83, 0.6, d * 0.7), (f * 2.9, 0.5, d * 0.5), (f * 4.3, 0.3, d * 0.35)]) + 0.6 * ruis(d, r, 260, 2000, -2) * omhul(d, 0.001, d * 0.5))

def snavel(r, d, per_s=(9, 17, 12), f=760.0):
    """Klep-klep-klep: twee lange harde helften tegen elkaar. Elke tik is droog en hol, en het gaat steeds iets vlugger en dan weer trager."""
    uit = np.zeros(n_(d + 0.12)); t = 0.006
    while t < d:
        u = t / d; v = np.interp(u, [0, 0.55, 1], per_s); g = f * (1 + 0.16 * u) * r.uniform(0.95, 1.05)
        tik = staven(0.055, [(g, 1, 0.045), (g * 1.62, 0.6, 0.03), (g * 2.45, 0.22, 0.018)], 0.003) + 0.35 * ruis(0.055, r, 700, 2600, -3) * omhul(0.055, 0.003, 0.012)
        leg(uit, tik, t, (0.55 + 0.45 * np.sin(np.pi * min(1, 0.18 + 0.75 * u))) * r.uniform(0.8, 1.0)); t += r.uniform(0.92, 1.08) / v
    return uit

@klank("klepper", "dier", "Qamar klappert met haar snavel: klep-klep-klep-klep", keer=2)
def _(r, i): return galm(snavel(r, (0.95, 1.25)[i], ((9, 17, 12), (8, 19, 10))[i], (760.0, 720.0)[i]), 0.08, 0.2)
@klank("klepper_kort", "dier", "twee keer, precies in de maat: klep-klep")
def _(r):
    uit = np.zeros(n_(0.42))
    for t in (0.0, 0.2): leg(uit, snavel(r, 0.05, (18, 18, 18)), t, 1.0)
    return galm(uit, 0.08, 0.2)
@klank("klepper_ver", "ver", "heel ver weg, over het water: klep-klep-klep")
def _(r): return galm(filter_(snavel(r, 1.1), 'low', 1500, 2), 0.45, 1.2, donker=1500)
@klank("mast_bonk", "grap", "ze vliegt tegen de mast: bonk, hol en rond; de mast trilt na, en er tinkelen twee sterretjes")
def _(r):
    uit = np.zeros(n_(1.5)); t = np.arange(n_(0.7)) / HZ
    leg(uit, toon(glij(0.22, (0, 190), (0.3, 128), (1, 112)), (1, 0.7, 0.5, 0.3)) * omhul(0.22, 0.003, 0.2), 0, 0.7); leg(uit, hout_dof(r, 270.0, 0.16), 0, 1.1)
    leg(uit, toon(np.full(n_(0.7), 118.0), (1, 0.4, 0.2)) * (0.5 + 0.5 * np.sin(2 * np.pi * 17 * t)) * omhul(0.7, 0.03, 0.6), 0.07, 0.35)
    for k, (t0, f) in enumerate(((0.42, 1568.0), (0.58, 1976.0), (0.76, 1568.0), (0.92, 1976.0))): leg(uit, staven(0.4, [(f, 1, 0.3), (f * 2.76, 0.16, 0.12)], 0.004), t0, 0.17 - 0.025 * k)
    return galm(uit, 0.14, 0.4)
@klank("boot_klopt", "ding", "je klopt op de boot: hol hout, met een beetje water eronder")
def _(r):
    uit = np.zeros(n_(0.7))
    for t, s in ((0.0, 0.8), (0.18, 1.0)): leg(uit, hout_dof(r, 205.0, 0.15), t, s)
    leg(uit, druppel_(r.uniform(420, 560), 0.09, 1.2), 0.4, 0.12); return galm(uit, 0.16, 0.35)
@klank("boot_glijdt", "ding", "de boot glijdt van het blok: hout schuurt over hout, steeds vlugger, en dan een grote plons die uitrolt")
def _(r):
    uit = np.zeros(n_(2.7)); d = 0.95
    schuur = ruisglij(d, r, glij(d, 330, 820), 0.7) * lijn(d, (0, 0), (0.2, 0.4), (0.95, 1), (1, 0.2)) * np.clip(0.7 + 0.45 * ongelijk_(r, d, 45), 0.1, 1.5)
    leg(uit, schuur, 0, 0.55); leg(uit, toon(glij(d, (0, 88), (1, 150)) * (1 + 0.05 * ongelijk_(r, d, 30)), (1, 0.7, 0.4, 0.2)) * bol(d, 0.4, 0.2), 0, 0.10)
    leg(uit, ruis(1.4, r, 160, 2600, -4) * lijn(1.4, (0, 0), (0.03, 1), (0.22, 0.55), (1, 0)), d - 0.04, 1.3); leg(uit, toon(glij(0.3, 150, 62), (1, 0.3)) * omhul(0.3, 0.008, 0.28), d - 0.04, 0.7)
    for i in range(16): leg(uit, druppel_(r.uniform(420, 1100), r.uniform(0.04, 0.09)), d + 0.25 + 1.2 * r.random() ** 1.3, r.uniform(0.04, 0.16))
    return galm(uit, 0.12, 0.4)
@klank("mand_zucht", "dier", "er slaapt iemand in de mand: een heel klein zuchtje door zijn neus, en het riet kraakt")
def _(r):
    uit = np.zeros(n_(1.15)); d = 0.7
    leg(uit, ruisglij(0.3, r, glij(0.3, 900, 1500), 0.5) * bol(0.3, 0.6, 0.3), 0, 0.22); leg(uit, ruisglij(d, r, glij(d, (0, 1400), (0.3, 1100), (1, 620)), 0.6) * bol(d, 0.15, 0.7), 0.34, 0.5)
    leg(uit, toon(glij(0.34, (0, 470), (0.3, 520), (1, 380)), (1, 0.25)) * bol(0.34, 0.3, 0.6), 0.36, 0.05)
    for i in range(9): leg(uit, ruis(0.014, r, 700, 2600, -2) * omhul(0.014, 0.001), 0.3 + 0.6 * r.random(), r.uniform(0.05, 0.2))
    return uit
@klank("mand_om", "grap", "de mand wipt om: het riet kraakt, en er rolt iets zachts over de planken")
def _(r):
    uit = np.zeros(n_(1.1))
    for i in range(22): leg(uit, ruis(0.016, r, 600, 2600, -2) * omhul(0.016, 0.001), 0.22 * r.random(), r.uniform(0.2, 0.7))
    leg(uit, hout_dof(r, 170.0, 0.14), 0.24, 0.9)
    for k in range(5): leg(uit, ruis(0.11, r, 140, 800, -4) * bol(0.11, 0.3, 0.6) + 0.3 * hout_dof(r, 150.0 + 8 * k, 0.11), 0.38 + 0.12 * k + 0.01 * k * k, 0.55 - 0.08 * k)
    return galm(uit, 0.08, 0.2)
@klank("hond_blaft", "dier", "het kleine bruine hondje: een blaf, helder en blij", keer=2)
def _(r, i):
    d = 0.17; f = (1.0, 1.1)[i]; uit = np.zeros(n_(0.4))
    x = stem(glij(d, (0, 330 * f), (0.25, 560 * f), (1, 300 * f)), [(0, (520, 1200, 2500)), (0.35, (860, 1500, 2700)), (1, (480, 1000, 2400))], schor=0.45, r=r, val=-8) * omhul(d, 0.008, 0.15)
    leg(uit, x / (np.std(x) + 1e-9) * 0.12, 0.01); leg(uit, ruis(0.05, r, 500, 2400, -3) * omhul(0.05, 0.003, 0.045), 0, 0.3); return galm(uit, 0.1, 0.25)
@klank("kist_rommelt", "ding", "er rommelt iets groots in de kist: hout tegen hout, dof, en het deksel wipt")
def _(r):
    uit = np.zeros(n_(1.3)); t = 0.0
    for i in range(9): leg(uit, hout_dof(r, r.uniform(135, 230), 0.14), t, r.uniform(0.4, 1.0)); t += r.uniform(0.07, 0.15)
    leg(uit, ruis(1.0, r, 200, 900, -3) * bol(1.0, 0.2, 0.5), 0, 0.3)
    for t0 in (0.42, 0.95): leg(uit, staven(0.07, [(980, 1, 0.05), (1510, 0.4, 0.03)]), t0, 0.16)      # het slot rinkelt mee
    return galm(uit, 0.18, 0.4, donker=2400)
@klank("sleutel_rinkelt", "ding", "de sleutel aan de haak: ijzer tegen koper, een paar keer, en het zwaait uit")
def _(r):
    uit = np.zeros(n_(1.0))
    for k, t in enumerate((0.0, 0.13, 0.27, 0.44, 0.64)):
        f = (1240.0, 1420.0, 1300.0, 1480.0, 1350.0)[k]; leg(uit, staven(0.35, [(f, 1, 0.22), (f * 1.51, 0.5, 0.12), (f * 2.27, 0.16, 0.06)]), t, 0.36 * 0.8 ** k)
    return galm(uit, 0.12, 0.3)
@klank("slot_krak", "ding", "de sleutel draait in het slot: iets stroefs, krak, en het springt open")
def _(r):
    uit = np.zeros(n_(0.95))
    for i in range(11): leg(uit, ruis(0.03, r, 600, 2600, -2) * omhul(0.03, 0.001, 0.012) + staven(0.03, [(720, 0.5, 0.02)]), 0.034 * i + r.uniform(0, 0.01), 0.18 + 0.02 * i)
    leg(uit, hout_dof(r, 300.0, 0.09), 0.45, 0.9); leg(uit, staven(0.24, [(860, 1, 0.12), (1390, 0.5, 0.07), (2050, 0.2, 0.04)]), 0.45, 0.45); leg(uit, staven(0.2, [(1120, 1, 0.08), (1760, 0.3, 0.05)]), 0.58, 0.2)
    return galm(uit, 0.12, 0.3)
@klank("touwkist_open", "ding", "het zware deksel gaat omhoog: het scharnier kreunt, en het hout komt tegen de achterkant")
def _(r):
    uit = np.zeros(n_(1.45)); d = 0.9
    leg(uit, toon(glij(d, (0, 150), (0.35, 208), (0.7, 176), (1, 236)) * (1 + 0.02 * ongelijk_(r, d, 60)), (1, 0.75, 0.5, 0.35, 0.2, 0.1)) * bol(d, 0.3, 0.3) * np.clip(0.6 + 0.6 * ongelijk_(r, d, 70), 0, 1.4), 0, 0.16)
    leg(uit, ruis(d, r, 250, 1300, -4) * bol(d, 0.3, 0.4), 0, 0.2); leg(uit, hout_dof(r, 118.0, 0.24), d + 0.02, 1.1); leg(uit, hout_dof(r, 140.0, 0.18), d + 0.17, 0.3)
    return galm(uit, 0.16, 0.4)
@klank("touw_rolt", "ding", "het touw rolt uit over de planken: frrrt, en het eind tikt")
def _(r):
    d = 0.8; uit = np.zeros(n_(1.05)); t = np.arange(n_(d)) / HZ
    leg(uit, ruisglij(d, r, glij(d, (0, 520), (0.5, 980), (1, 640)), 0.8) * bol(d, 0.2, 0.35) * (0.6 + 0.4 * np.sin(2 * np.pi * np.cumsum(glij(d, 13, 27, 15)) / HZ)), 0, 0.8); leg(uit, hout_dof(r, 190.0, 0.09), d + 0.03, 0.5)
    return uit
@klank("krijt", "ding", "een lijn van krijt over de planken, om de kist heen")
def _(r):
    d = 1.0; return ruisglij(d, r, glij(d, (0, 1300), (0.5, 1750), (1, 1250)), 0.6) * bol(d, 0.12, 0.2) * np.clip(0.75 + 0.6 * ongelijk_(r, d, 55), 0.05, 1.6)
@klank("kaart_wappert", "ding", "een kaartje aan een touwtje draait om en om")
def _(r):
    uit = np.zeros(n_(0.6))
    for k in range(5): leg(uit, ruis(0.05, r, 700, 3200, -2.5) * bol(0.05, 0.2, 0.7), 0.0 + 0.085 * k + 0.008 * k * k, 0.7 - 0.12 * k)
    return uit

@laag("steiger", "op de steiger: het water klotst zacht onder de planken en tegen de boot, een touw kraakt, en in de nevel is de zee ver weg", 16.0, 2.0)
def _(r, D):
    uit = 0.42 * filter_(golven(r, D), 'low', 700, 1) + 0.10 * ruis(D, r, 260, 900, -3) * traag(r, D, 0.5, 1, 2.4)
    def klots():
        d = r.uniform(0.22, 0.42); f = r.uniform(230, 420)
        return ruisglij(d, r, glij(d, (0, f * 0.8), (0.4, f * 1.7), (1, f)), 0.7) * bol(d, 0.35, 0.55) + 0.25 * np.pad(druppel_(f * 1.4, 0.07, 1.1), (0, max(0, n_(d) - len(druppel_(f * 1.4, 0.07, 1.1)))))[:n_(d)]
    strooi(uit, r, 0.85, klots, 0.10, 0.34)
    def kraak():
        d = 0.5; x = np.zeros(n_(d)); t = 0.0
        while t < d - 0.05: leg(x, filter_(ruis(0.03, r, 260, 1300), 'band', [330, 820], 1) * omhul(0.03, 0.002), t, r.uniform(0.3, 1)); t += r.uniform(0.02, 0.06)
        return x
    return strooi(uit, r, 0.14, kraak, 0.05, 0.12)
