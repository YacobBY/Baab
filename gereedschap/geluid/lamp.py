# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, de lamp boven in de toren (hoofdstukje 35): twee lagen (heel hoog en heel stil, en dezelfde stilte met een lamp die draait), de olie, het vlammetje, het wiel, het glas dat de vlam oppakt en
groot maakt, en de bootjes die trommelend en zoemend binnenkomen. De tonen van de letters staan in dik.py, en wat er in het spelletje klinkt in torenspel.py. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, druppel_, tikje
from huis import ongelijk_
from sfeer import laag, traag, strooi, golven
from zeespel import belletje_
from stad import hz, harp, bas, G3, D4, G4, B4, D5, G5, B5, D6

RONDJE = 17.45          # s: zo lang doet de lamp over een heel rondje (DRAAIT in spel/plekken/lamp/lamplicht.gd); er komen dan twee banen langs

def tijd_(d): return np.arange(n_(d)) / HZ
def koper_(f, d, s=1.0): return staven(d, ((f, 1, d * 0.5), (f * 2.41, 0.4, d * 0.3), (f * 5.1, 0.14, d * 0.12)), 0.001) * s

def stil_(r, D):
    """Zo hoog dat je de zee bijna niet meer hoort: wind die langs het glas strijkt, en heel ver beneden een golf."""
    wind = ruisglij(D, r, np.exp(traag(r, D, np.log(320), np.log(620), 3.6)), 0.35) * traag(r, D, 0.12, 0.8, 3.0)
    return 0.42 * wind + 0.14 * filter_(golven(r, D), 'low', 420, 1)

@laag("lamp", "boven in de toren, in het donker: de grootste stilte van het spel. Wat wind langs het glas, en heel ver beneden de zee", 18.0, 4.0)
def _(r, D): return strooi(stil_(r, D), r, 0.07, lambda: hout_(r.uniform(170, 230), 0.09, r), 0.02, 0.05)
@laag("lamp_draait", "de lamp brandt en draait: een warme, lage toon die aanzwelt als er een baan langskomt, en het tikken van het wiel", RONDJE, 2.0)
def _(r, D):
    t = tijd_(D); zwelt = 0.5 - 0.5 * np.cos(2 * np.pi * 2 * t / RONDJE)
    heel = lambda f: np.round(f * RONDJE) / RONDJE                     # een heel aantal golven per ronde: dan past het eind aan het begin
    x = stil_(r, D) * 0.8
    for m, s in ((1, 0.10), (1.5, 0.05), (2, 0.05), (3, 0.016)): x += s * np.sin(2 * np.pi * heel(98 * m) * t) * (0.45 + 0.55 * zwelt)
    for k in range(28): leg(x, koper_(900 + 60 * (k % 2), 0.06), k * RONDJE / 28 + 0.05, 0.006)
    return x

@klank("glas_tik", "ding", "een nagel tegen heel dik glas: ting, en het zingt even na")
def _(r):
    x = np.zeros(n_(0.9)); leg(x, belletje_(1175, 0.85, 0.35), 0, 0.8); leg(x, belletje_(1175 * 1.51, 0.5, 0.18), 0, 0.2); leg(x, tikje(r, 0.006, 1800, 7000), 0, 0.4)
    return galm(x, 0.2, 0.8)
@klank("wiel_kraakt", "ding", "een wiel dat heel lang stilstond komt los: krrr... en dan een klik")
def _(r):
    d = 0.9; x = np.zeros(n_(1.1)); top = 0.0
    while top < 0.78:
        leg(x, hout_(r.uniform(210, 300) * (1 + 0.3 * top), 0.045, r), top, 0.35 + 0.4 * top); top += 0.075 - 0.055 * top + r.uniform(0, 0.012)
    leg(x, koper_(620, 0.3), 0.84, 0.9); leg(x, hout_(190, 0.12, r), 0.84, 0.8)
    return galm(x, 0.14, 0.6)
@klank("wiel_ratelt", "ding", "het wiel krijgt een zwieper: tikken die steeds langzamer gaan")
def _(r):
    x = np.zeros(n_(1.6)); top, stap = 0.0, 0.045
    while top < 1.4: leg(x, koper_(1180 + 70 * r.uniform(-1, 1), 0.12), top, 0.55 * (1 - top / 1.9)); leg(x, hout_(480, 0.035, r), top, 0.3); top += stap; stap *= 1.14
    return galm(x, 0.12, 0.5)
@klank("olie_klotst", "ding", "een halfvolle kan met olie: klots, dik en rond")
def _(r): return rij(0.6, (druppel_(190, 0.16, 1.5), 0.02, 0.9), (druppel_(260, 0.13, 1.5), 0.17, 0.6), (koper_(620, 0.35), 0, 0.7), (druppel_(520, 0.1, 1.6), 0.09, 0.5), (druppel_(640, 0.08, 1.6), 0.26, 0.4), (druppel_(220, 0.12, 1.4), 0.31, 0.3))
@klank("olie_giet", "ding", "olie uit een lange tuit: gloe, gloe, gloe, steeds hoger, en een laatste druppel")
def _(r):
    d = 2.1; x = np.zeros(n_(d + 0.5)); leg(x, ruisglij(d, r, glij(d, (0, 420), (1, 760)), 0.5) * bol(d, 0.08, 0.15), 0, 0.22)
    for k in range(15): leg(x, druppel_(170 + 13 * k + r.uniform(-8, 8), 0.13, 1.6), 0.1 + 0.128 * k, 0.75 - 0.02 * k)
    leg(x, druppel_(520, 0.09, 1.8), d + 0.22, 0.5)
    return galm(x, 0.12, 0.4, donker=2400)
@klank("vlammetje", "ding", "een pit vat vlam: pfff, heel zacht")
def _(r):
    d = 0.7; x = ruisglij(d, r, glij(d, (0, 700), (0.2, 1500), (1, 600)), 0.9) * bol(d, 0.12, 0.7)
    for k in range(6): leg(x, tikje(r, 0.006, 1200, 6000), r.uniform(0.15, 0.6), 0.16)
    leg(x, belletje_(hz(G5), 0.5, 0.25), 0.1, 0.10)
    return x
@klank("lamp_gaat_aan", "deun", "het glas pakt het vlammetje op en maakt het groot, en groter: een warme klank die opengaat, tot over de hele zee")
def _(r):
    d = 5.0; x = np.zeros(n_(d + 1.2)); t = tijd_(d)
    leg(x, ruisglij(d, r, glij(d, (0, 180), (0.45, 1300), (1, 500)), 0.8) * lijn(d, (0, 0), (0.42, 1), (0.6, 0.45), (1, 0)), 0, 0.30)
    for k, m in enumerate((G3, D4, G4, B4, D5, G5)):
        f = hz(m); op = lijn(d, (0, 0), (0.10 + 0.05 * k, 0.05), (0.46, 1), (0.7, 0.7), (1, 0))
        leg(x, (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.002 * t) + 0.12 * np.sin(2 * np.pi * f * 3.003 * t)) * op, 0, 0.11 / (1 + 0.25 * k))
    leg(x, bas(G3, 2.0, 0.7, r), 2.1, 0.8)
    for k, m in enumerate((G4, B4, D5, G5, B5, D6)): leg(x, harp(m, 1, 0.5, r), 2.1 + 0.07 * k)
    return galm(x, 0.26, 1.6)
@klank("leuning_ting", "ding", "een tik op een lange koperen leuning: hij zingt de hele trap af, steeds lager")
def _(r):
    x = np.zeros(n_(1.7)); leg(x, koper_(740, 0.5), 0, 0.9)
    for k in range(1, 7): leg(x, koper_(740 * 0.93 ** k, 0.4), 0.15 * k, 0.55 * 0.72 ** k)
    x[:n_(0.004)] *= np.linspace(0, 1, n_(0.004)); return np.pad(galm(x, 0.34, 1.4, donker=2600), (n_(0.004), 0))
@klank("bootje_trommelt", "ding", "het bootje van de dikke Taa komt trommelend binnen: tok, tok, tok, over het water")
def _(r):
    x = np.zeros(n_(3.2))
    for k, (top, s) in enumerate(((0.05, 0.7), (0.55, 0.75), (1.05, 0.8), (1.30, 0.5), (1.55, 0.9), (2.05, 0.8), (2.55, 1.0))):
        d = 0.4; f = 185 if k % 3 else 165
        leg(x, toon(glij(d, (0, f * 1.35), (0.08, f), (1, f * 0.97)), (1, 0.4, 0.15)) * omhul(d, 0.002, 0.16), top, s); leg(x, hout_(330, 0.05, r), top, 0.4 * s)
    return galm(x, 0.24, 1.0, donker=2400)
@klank("bootje_zoemt", "ding", "het bootje van Zaa zoemt binnen, laag en dik, en de lampionnen tinkelen")
def _(r):
    d = 3.0; x = np.zeros(n_(d + 0.4)); f = glij(d, (0, 104), (0.3, 122), (0.7, 116), (1, 98)) * (1 + 0.02 * ongelijk_(r, d, 6000))
    z = toon(f, (1, 0.7, 0.5, 0.36, 0.26, 0.18, 0.12)) * (0.72 + 0.28 * np.sin(2 * np.pi * 21 * tijd_(d))) * bol(d, 0.3, 0.35)
    leg(x, filter_(z, 'low', 900, 1), 0, 0.7)
    for k, m in enumerate((G5, D5, B5, G5, D6)): leg(x, belletje_(hz(m), 0.6, 0.3), 0.5 + 0.48 * k, 0.12)
    return galm(x, 0.2, 0.8)
