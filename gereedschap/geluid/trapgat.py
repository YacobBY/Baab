# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, het trapgat van de toren (hoofdstukje 31 tot en met 33): twee lagen (de holle stilte van een hoge toren, en dezelfde toren met regen op het raam), en wat er gebeurt: *tik* op het glas en *tok* op
de trommel (dun en dik, en dat moet je meteen horen), een raam dat klappert en dichtslaat, een golf die naar binnen komt, warme lucht door het luikje, en een slak die kijkt. Hoe het gat terugpraat staat in
torenspel.py. Een recept werkt zoals in effecten.py, een laag zoals in sfeer.py."""
from klank import *
from effecten import klank, hout_, tikje, druppel_
from sfeer import laag, traag, strooi

def hol_(r, D): return 0.34 * ruisglij(D, r, np.exp(traag(r, D, np.log(150), np.log(230), 3.0)), 0.5) * traag(r, D, 0.6, 1, 2.6) + 0.05 * ruis(D, r, 400, 1100, -3) * traag(r, D, 0.3, 1, 2.0)
def drup_(r):                                                # een druppel ver weg in het donker, met de toren eromheen
    x = np.zeros(n_(1.5)); leg(x, druppel_(r.uniform(620, 980), 0.09, 1.6), 0, 1.0); return galm(x, 0.55, 1.3, donker=1900)

@laag("trapgat", "in de toren: hol en stil, en heel hoog valt er een druppel", 16.0, 3.0)
def _(r, D): return strooi(hol_(r, D), r, 0.17, lambda: drup_(r), 0.05, 0.13)
@laag("trapgat_regen", "in de toren met het raam open: regen, en druppels op de vloer", 16.0, 1.5)
def _(r, D):
    regen = 0.42 * ruis(D, r, 700, 4200, -3) * traag(r, D, 0.7, 1, 1.2) + 0.12 * ruis(D, r, 250, 800, -3) * traag(r, D, 0.5, 1, 2.0)
    return strooi(0.7 * hol_(r, D) + regen, r, 2.6, lambda: druppel_(r.uniform(700, 1500), 0.05, 1.7), 0.02, 0.09)

@klank("tik_glas", "ding", "een druppeltje op het glas: tik! dun, hoog en kort")
def _(r):
    x = np.zeros(n_(0.42)); leg(x, staven(0.4, ((2093, 1, 0.16), (5180, 0.35, 0.07)), 0.002), 0.012, 0.9); leg(x, tikje(r, 0.004, 3000, 9000), 0.012, 0.35); leg(x, druppel_(1900, 0.04, 1.5), 0.02, 0.25)
    return galm(x, 0.08, 0.3)
@klank("tok_groot", "ding", "een druppel op de trommel: tok! dik, laag en rond")
def _(r):
    d = 0.8; x = np.zeros(n_(d)); leg(x, toon(glij(d, (0, 178), (0.05, 126), (1, 116)), (1, 0.45, 0.18)) * omhul(d, 0.002, 0.26), 0, 1.1)
    leg(x, hout_(294, 0.12, r), 0, 0.8); leg(x, hout_(520, 0.05, r), 0, 0.3); leg(x, ruis(0.05, r, 150, 900, -2) * omhul(0.05, 0.001), 0, 0.45); return galm(x, 0.26, 0.9, donker=2200)
@klank("slak_kijkt", "dier", "een slak draait zijn ogen, eerst het ene en dan het andere: iep, iep, heel klein")
def _(r): return rij(0.62, *((toon(glij(0.16, (0, a), (0.6, a * 1.35), (1, a * 1.28)), (1, 0.2)) * bol(0.16, 0.35, 0.5), t, 0.6) for a, t in ((620, 0.02), (520, 0.36))))
@klank("ruit_tikt", "ding", "een vinger tegen de ruit: tik tik")
def _(r): return rij(0.42, (staven(0.2, ((1240, 1, 0.07), (3100, 0.4, 0.04)), 0.0008), 0, 0.8), (staven(0.2, ((1180, 1, 0.07), (2950, 0.4, 0.04)), 0.0008), 0.15, 0.6))
@klank("plets", "ding", "met je poten in een plas: plets")
def _(r):
    x = np.zeros(n_(0.6)); leg(x, ruisglij(0.24, r, glij(0.24, (0, 500), (0.2, 1700), (1, 800)), 1.0) * bol(0.24, 0.12, 0.7), 0, 1.0)
    for _ in range(9): leg(x, druppel_(r.uniform(600, 1500), r.uniform(0.04, 0.07), 1.7), r.uniform(0.05, 0.42), r.uniform(0.08, 0.22))
    return x
def klap_(r, s=1.0): return rij(0.3, (hout_(210, 0.14, r), 0, s), (staven(0.2, ((880, 1, 0.08), (2300, 0.4, 0.05)), 0.001), 0.004, 0.22 * s), (ruis(0.05, r, 200, 1800, -2) * omhul(0.05, 0.001), 0, 0.5 * s))
@klank("raam_klappert", "ding", "de wind heeft het raam te pakken: klap, klap, piep")
def _(r):
    x = np.zeros(n_(1.0))
    for t, s in ((0.02, 0.6), (0.24, 1.0), (0.50, 0.5)): leg(x, klap_(r, s), t)
    leg(x, toon(glij(0.24, (0, 520), (0.5, 690), (1, 610)), (0.4, 0.3, 0.2)) * bol(0.24, 0.3, 0.4), 0.62, 0.16); return galm(x, 0.14, 0.5)
@klank("raam_klap", "ding", "klap: het raam is dicht, en dan is het stil")
def _(r):
    x = np.zeros(n_(1.3)); leg(x, klap_(r, 1.2), 0); leg(x, toon(glij(0.4, (0, 130), (1, 82)), (1, 0.3)) * omhul(0.4, 0.002, 0.16), 0, 0.8); leg(x, tikje(r, 0.012, 500, 3500), 0.13, 0.35)
    return galm(x, 0.34, 1.1, donker=2000)
@klank("golf_raam", "ding", "een windvlaag, en een hele golf door het raam: woesj, pletsj")
def _(r):
    x = np.zeros(n_(1.7)); leg(x, ruisglij(0.8, r, glij(0.8, (0, 300), (0.7, 1300), (1, 900)), 0.9) * bol(0.8, 0.7, 0.3), 0, 0.7)
    leg(x, ruisglij(0.7, r, glij(0.7, (0, 1800), (0.3, 1100), (1, 420)), 1.1) * lijn(0.7, (0, 0), (0.05, 1), (1, 0)), 0.6, 1.0)
    for _ in range(16): leg(x, druppel_(r.uniform(500, 1500), r.uniform(0.04, 0.07), 1.7), r.uniform(0.75, 1.55), r.uniform(0.06, 0.18))
    return galm(x, 0.12, 0.5)
@klank("warm_puf", "ding", "warme lucht blaast onder een luikje door: poef, en het kleppert")
def _(r): return rij(0.8, (ruisglij(0.55, r, glij(0.55, (0, 260), (0.3, 620), (1, 340)), 0.7) * bol(0.55, 0.25, 0.6), 0, 0.9), (hout_(247, 0.09, r), 0.1, 0.5), (hout_(220, 0.09, r), 0.34, 0.35))
@klank("warm_zoemt", "ding", "warme lucht uit het luikje, zacht en rond: hoeoeoe")
def _(r):
    d = 1.6; t = np.arange(n_(d)) / HZ
    return ruisglij(d, r, glij(d, (0, 260), (0.4, 480), (1, 300)), 0.5) * bol(d, 0.3, 0.6) + 0.14 * toon(147 * (1 + 0.01 * np.sin(2 * np.pi * 3 * t)), (1, 0.4, 0.2)) * bol(d, 0.3, 0.6)
