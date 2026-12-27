# SPDX-License-Identifier: GPL-3.0-or-later
"""De spelletjes van verhaal 7 (docs/VERHAAL-7.md): het lampje, druppels vangen, en het trapgat dat terugpraat. Een recept werkt zoals in effecten.py.

Bij het vangen klinkt elke letter op zijn eigen toon: `druppel_glas` is de a5 van Taa, `druppel_trommel` dezelfde noot een octaaf lager; het spel schuift ze met Geluid.toon naar de andere drie."""
from klank import *
from effecten import klank, druppel_, tikje, hout_
from zeespel import belletje_
from stad import hz, harp, klokspel, speeldoos, bas, G3, D4, G4, A4, B4, D5, G5, A5, B5, D6, G6

def koper_(f, d, s=1.0): return staven(d, ((f, 1, d * 0.5), (f * 2.4, 0.4, d * 0.3), (f * 5.1, 0.15, d * 0.12)), 0.001) * s

# ================================================================== het lampje
@klank("ruit_tik", "ding", "het wiel gaat een ruitje verder: een zacht tikje van koper")
def _(r): return rij(0.16, (koper_(1250, 0.15), 0, 0.7), (hout_(520, 0.04, r), 0.004, 0.4))
@klank("ruit_dicht", "ding", "een luikje voor een ruitje: tok, en het licht is even weg")
def _(r): return rij(0.2, (hout_(620, 0.06, r), 0, 0.9), (koper_(880, 0.12), 0.03, 0.4), (hout_(410, 0.06, r), 0.055, 0.6))
@klank("ruit_open", "ding", "het luikje weer open: tik")
def _(r): return rij(0.18, (hout_(520, 0.05, r), 0, 0.6), (koper_(1320, 0.14), 0.035, 0.6))
@klank("ruit_donker", "ding", "een tik op een donker ruitje: dof glas, en daarbinnen knippert er iemand")
def _(r): return rij(0.42, (belletje_(523, 0.3, 0.1), 0, 0.8), (hout_(330, 0.05, r), 0, 0.5), (belletje_(1318, 0.1, 0.05), 0.19, 0.14), (belletje_(1568, 0.1, 0.05), 0.29, 0.14))
@klank("lamp_vlam", "ding", "de vlam wordt even groot: woef, met een glinstering")
def _(r):
    x = ruisglij(0.7, r, glij(0.7, (0, 260), (0.25, 900), (1, 380)), 0.9) * bol(0.7, 0.2, 0.7); leg(x, toon(glij(0.4, (0, 120), (0.4, 210), (1, 150)), (1, 0.4, 0.2)) * bol(0.4, 0.2, 0.6), 0, 0.25)
    for k, m in enumerate((G5, B5, D6)): leg(x, belletje_(hz(m), 0.35, 0.2), 0.12 + 0.06 * k, 0.16)
    return x
@klank("lamp_feest", "deun", "de lamp brandt: het liedje is thuis, en alles in de haven klinkt mee")
def _(r):
    x = np.zeros(n_(3.4))
    for m in (G3, D4, G4): leg(x, bas(m, 1.2, 0.5, r), 0.02)
    for k, m in enumerate((G4, B4, D5, G5, B5, D6, G6)): leg(x, harp(m, 1, 0.55, r), 0.05 * k); leg(x, klokspel(m, 1, 0.22, r), 0.05 * k + 0.01)
    for k in range(18): leg(x, speeldoos(r.choice([G5, B5, D6, G6]), 1, 0.10, r), 0.5 + 1.9 * (k / 18) ** 0.9)
    return galm(x, 0.22, 1.2)

# ================================================================== druppels vangen
@klank("druppel_hangt", "natuur", "een druppel komt uit het donker, en blijft aan een draadje hangen: bloe-ing")
def _(r): return rij(0.42, (toon(glij(0.2, (0, 420), (0.5, 640), (1, 560)), (1, 0.2)) * bol(0.2, 0.3, 0.6), 0, 0.7), (toon(560 * (1 + 0.03 * np.sin(2 * np.pi * 17 * np.arange(n_(0.26)) / HZ)), (1, 0.15)) * omhul(0.26, 0.01, 0.16), 0.15, 0.4))
@klank("druppel_valt", "natuur", "hij laat los: tjoeh, naar beneden")
def _(r): return toon(glij(0.26, (0, 900), (1, 380)), (1, 0.15)) * bol(0.26, 0.25, 0.6)
@klank("druppel_glas", "deun", "op het glas: tik! dun en hoog (a5)")
def _(r):
    x = np.zeros(n_(1.0)); leg(x, belletje_(hz(A5), 0.95, 0.5), 0, 1.0); leg(x, belletje_(hz(A5) * 2, 0.4, 0.2), 0, 0.25); leg(x, tikje(r, 0.008, 1500, 6000), 0, 0.3)
    for k in range(3): leg(x, druppel_(r.uniform(1200, 2100), 0.04), 0.05 + 0.05 * k, 0.14)
    return galm(x, 0.14, 0.5)
@klank("druppel_trommel", "deun", "op de trommel: tok! dik en rond (a4)")
def _(r):
    d = 0.95; f = hz(A4); x = np.zeros(n_(d))
    leg(x, toon(glij(d, (0, f * 1.18), (0.04, f * 1.01), (1, f)), (0.8, 0.12)) * omhul(d, 0.002, 0.34), 0, 0.9)
    leg(x, toon(glij(d, (0, f * 0.62), (0.06, f * 0.505), (1, f * 0.5)), (1, 0.5, 0.2)) * omhul(d, 0.002, 0.30), 0, 0.9)
    leg(x, hout_(300, 0.07, r), 0, 0.7); leg(x, ruis(0.05, r, 200, 1500, -2) * omhul(0.05, 0.001), 0, 0.4)
    return galm(x, 0.2, 0.7)
@klank("letter_zwelt", "grap", "een dunne letter wordt dik: oewoep")
def _(r): return toon(glij(0.34, (0, 420), (0.45, 210), (0.75, 300), (1, 240)), (1, 0.5, 0.25, 0.1)) * bol(0.34, 0.25, 0.5)
@klank("letter_krimpt", "grap", "een dikke letter wordt dun: oewiep")
def _(r): return toon(glij(0.3, (0, 300), (0.6, 950), (1, 820)), (1, 0.25)) * bol(0.3, 0.3, 0.5)
@klank("plank_rijdt", "ding", "een plank op wieltjes rijdt een stukje")
def _(r):
    x = np.zeros(n_(0.4))
    for k in range(11): leg(x, hout_(r.uniform(420, 620), 0.03, r), 0.033 * k, 0.5 * np.sin(np.pi * (k + 1) / 12))
    return x + 0.25 * ruis(0.4, r, 250, 1400, -2) * bol(0.4, 0.2, 0.5)

# ================================================================== het trapgat
@klank("gat_roep", "natuur", "een letter vliegt het donker in, rond en rond naar boven")
def _(r):
    d = 0.9; t = np.arange(n_(d)) / HZ
    return ruisglij(d, r, glij(d, (0, 500), (1, 1900)), 0.6) * bol(d, 0.15, 0.7) * (0.65 + 0.35 * np.sin(2 * np.pi * (5 + 6 * t) * t)) + 0.12 * toon(glij(d, (0, 330), (1, 880))) * bol(d, 0.2, 0.7)
@klank("gat_galm", "natuur", "er is geen antwoord: alleen een zachte galm, hoog in de toren")
def _(r):
    x = np.zeros(n_(1.9))
    for k in range(5): leg(x, toon(glij(0.5, (0, 330), (0.4, 349), (1, 311)), (1, 0.6, 0.35, 0.15)) * bol(0.5, 0.35, 0.6), 0.27 * k, 0.6 * 0.55 ** k)
    return galm(x + 0.1 * ruis(1.9, r, 150, 700, -3) * bol(1.9, 0.2, 0.7), 0.4, 1.5)
@klank("snuit_plat", "ding", "een tik op de platte snuit: tik")
def _(r): return rij(0.2, (hout_(980, 0.07, r), 0, 1.0), (hout_(1300, 0.05, r), 0.05, 0.25))
@klank("snuit_hol", "ding", "een tik op de holle snuit: tok, met een ei erin")
def _(r): return rij(0.24, (hout_(330, 0.07, r), 0, 1.0), (toon(glij(0.18, 230, 190), (1, 0.3)) * omhul(0.18, 0.004, 0.09), 0.004, 0.6))
