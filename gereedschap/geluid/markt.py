# SPDX-License-Identifier: GPL-3.0-or-later
"""De markt van verhaal 3: luiken, een zonnescherm, gegrom onder een doek, een pan die sist, een pit die rolt, en een muis die "mmm" zegt. Een recept werkt zoals in effecten.py.
De twee lagen, `markt` (dicht) en `markt_open`, staan in sfeer.py.

Ook de vier letters van verhaal 3 hebben hier hun eigen toon in de ladder van het liedje van de stad (g a b d e). In de volgorde sien laam kaaf miem zijn ze het derde stukje:

    sien e6   laam d6   kaaf e4   miem d4          (LETTER)          na   taa a5   jaa b5   waaw a4   daal g4

Het tweede stukje kwam thuis op de g; dit begint hoog, zakt, en blijft hangen op de d: er komt nog iets.
"""
from klank import *
from effecten import klank, hout_, tikje
from huis import ongelijk_
from stad import hm_, letter_, tijd, D4, E4, D6, E6

LETTER = {'kaaf': E4, 'laam': D6, 'miem': D4, 'sien': E6}
LIEDJE = [(E6, 1), (D6, 0.5), (E4, 0.5), (D4, 2)]                    # sien laam kaaf miem

# ================================================================== de letters
@klank("letter_kaaf", "deun", "de toon van Kaaf: hij sjouwt, met een wiel dat over de stenen hobbelt")
def _(r):
    x = letter_(LETTER['kaaf'], r, lang=1.15)
    for t, s in ((0.0, 0.34), (0.1, 0.2), (0.21, 0.3), (0.3, 0.16), (0.41, 0.2)): leg(x, hout_(r.uniform(430, 560), 0.05, r), t, s)
    return x
@klank("letter_laam", "deun", "de toon van Laam: op zijn tenen, tip tip, en dan staat hij")
def _(r):
    uit = np.zeros(n_(1.35))
    for t, s in ((0.0, 0.16), (0.09, 0.2)): leg(uit, hout_(1500, 0.03, r), t, s)
    leg(uit, letter_(LETTER['laam'], r) * 0.9, 0.18); return uit
@klank("letter_miem", "deun", "de toon van Miem: hij neuriet met zijn mond dicht")
def _(r):
    x = letter_(LETTER['miem'], r, 1 + 0.005 * np.clip((tijd - 0.15) / 0.2, 0, 1) * np.sin(2 * np.pi * 4.6 * tijd))
    leg(x, hm_(r, 1.05, [(0.04, 0.95, D4)], (260, 900, 2100)), 0, 0.4); return x
@klank("letter_sien", "deun", "de toon van Sien: helder, en er sist iets mee")
def _(r):
    x = letter_(LETTER['sien'], r) * 0.9; d = 0.6
    leg(x, ruis(d, r, 3200, 9000, -2) * lijn(d, (0, 0), (0.12, 1), (0.5, 0.5), (1, 0)), 0.02, 0.14); return x

# ================================================================== luiken
def klap_(r, h=210.0, d=0.3):
    """Een houten luik slaat tegen de muur: laag en droog, met een tik van het scharnier."""
    return rij(d, (staven(d, [(h, 1, 0.16), (h * 1.72, 0.7, 0.11), (h * 2.9, 0.42, 0.07), (h * 4.7, 0.2, 0.04)]), 0, 1.0), (ruis(0.05, r, 200, 2400, -3) * omhul(0.05, 0.001), 0, 1.3), (tikje(r, 0.008, 900, 4500), 0.012, 0.35))
def piep_(r, d, van, tot):
    """Een scharnier: korte tikjes die sneller gaan, door een smal gat."""
    n = n_(d); tempo = np.interp(np.linspace(0, 1, n), [0, 1], [van, tot]) * (1 + 0.12 * ongelijk_(r, d, 1500))
    puls = np.diff(np.floor(np.cumsum(tempo) / HZ), prepend=0) * r.uniform(0.5, 1, n)
    y = sum(filter_(puls, 'band', [f * 0.93, f * 1.07], 1) * g for f, g in ((520, 1), (1120, 0.8), (1900, 0.35)))
    return y / (np.abs(y).max() + 1e-9) * bol(d, 0.2, 0.3)
@klank("marktluik_open", "ding", "een houten luik klapt open", keer=3)
def _(r, i): return galm(rij(0.55, (piep_(r, 0.16, 50, 110), 0, 0.5), (klap_(r, (205, 240, 182)[i]), 0.15, 1.0), (klap_(r, (205, 240, 182)[i] * 1.04), 0.27, 0.28)), 0.12, 0.4)
@klank("marktluik_dicht", "ding", "een luik slaat dicht, met zijn haakje erop", keer=2)
def _(r, i): return galm(rij(0.5, (klap_(r, (168, 192)[i]), 0, 1.0), (klap_(r, (168, 192)[i] * 0.97), 0.085, 0.4), (staven(0.05, [(1350, 1, 0.03), (2150, 0.5, 0.02)]), 0.19, 0.22)), 0.12, 0.4)
@klank("luiken_open", "ding", "alle luiken van de markt klappen open, een voor een, steeds verder weg")
def _(r):
    uit = np.zeros(n_(2.1)); t = 0.0
    for i, h in enumerate((205, 236, 190, 252, 221, 270)):
        leg(uit, filter_(piep_(r, 0.1, 60, 120), 'low', 2600 - 250 * i, 1), t, 0.35 * 0.85 ** i)
        leg(uit, filter_(klap_(r, h), 'low', 4200 - 500 * i, 1), t + 0.09, 0.84 ** i); t += 0.27 - 0.018 * i
    return galm(uit, 0.2, 0.6)
@klank("luiken_dicht", "ding", "klap, klap: alle luiken weer dicht, vlug achter elkaar")
def _(r):
    uit = np.zeros(n_(1.2)); t = 0.0
    for i, h in enumerate((188, 166, 204, 176, 194)): leg(uit, klap_(r, h), t, (1, 0.9, 0.7, 0.8, 0.5)[i]); t += (0.17, 0.12, 0.1, 0.15, 0.1)[i]
    return galm(uit, 0.16, 0.5)
@klank("zonnescherm", "ding", "een zonnescherm rolt uit, en het zeil slaat bol", keer=2)
def _(r, i):
    d = (0.5, 0.42)[i]; uit = np.zeros(n_(d + 0.4)); t = 0.0
    while t < d: leg(uit, hout_(r.uniform(520, 760), 0.03, r), t, r.uniform(0.15, 0.4)); t += 0.055 - 0.03 * t / d      # de rol ratelt, steeds vlugger
    leg(uit, ruisglij(d, r, glij(d, 420, 900), 0.8) * bol(d, 0.4, 0.2), 0, 0.5)
    leg(uit, ruis(0.16, r, 130, 1500, -4) * omhul(0.16, 0.012, 0.16), d - 0.02, 1.5); leg(uit, ruis(0.12, r, 200, 1200, -4) * bol(0.12, 0.3, 0.6), d + 0.17, 0.5); return uit

# ================================================================== onder het doek
@klank("grom", "dier", "grrr: Rana gromt onder het doek, en ze doet erg haar best", keer=2)
def _(r, i):
    d = (0.95, 0.75)[i]; n = n_(d); t = np.arange(n) / HZ
    rol = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(np.interp(t / d, [0, 0.5, 1], [(19, 24, 17), (22, 27, 20)][i])) / HZ)      # de rollende r
    x = stem(glij(d, (0, 205), (0.35, 262), (1, 186)) * (1 + 0.02 * ongelijk_(r, d, 400)), [(0, (330, 1150, 2300)), (0.4, (420, 1350, 2400)), (1, (320, 1050, 2300))], schor=0.45, r=r, val=-9)
    return filter_(x * rol * bol(d, 0.18, 0.35), 'low', 2200, 1)      # het doek dempt
@klank("pit_rolt", "ding", "een dadelpit rolt over de stenen: tik, tik, tik")
def _(r):
    uit = np.zeros(n_(1.25)); t = 0.0
    for i in range(9): leg(uit, hout_(r.uniform(1050, 1400), 0.035, r), t, (1, 0.85, 0.75, 0.6, 0.55, 0.45, 0.36, 0.26, 0.18)[i]); t += 0.18 - 0.014 * i
    return uit

# ================================================================== de pan
@klank("pan_sist", "ding", "een lege pan op het vuur: sssss, met wat spetters", keer=2)
def _(r, i):
    d = (1.25, 0.95)[i]
    uit = ruis(d, r, 1700, 8200, -2) * lijn(d, (0, 0), (0.08, 1), (0.55, 0.75), (1, 0)) * np.clip(1 + 0.32 * ongelijk_(r, d, 260), 0.2, 2.2)
    for _ in range(int(26 * d)): l = r.uniform(0.002, 0.007); leg(uit, ruis(l, r, 1300, 6500) * omhul(l, 0.0004), r.uniform(0.02, d - 0.05), 0.4 + 1.6 * r.random() ** 3)
    return uit

# ================================================================== Moenier, de muis
@klank("muis_mmm", "dier", "mmm: een kleine muis met zijn mond vol, en het is lekker", keer=2)
def _(r, i):
    d = (0.95, 0.8)[i]
    f = glij(d, (0, 395), (0.25, (505, 470)[i]), (0.6, (470, 520)[i]), (1, 372)) * (1 + 0.008 * np.sin(2 * np.pi * 5.6 * np.arange(n_(d)) / HZ))
    x = stem(f, [(0, (300, 1050, 2250)), (0.5, (340, 1200, 2350)), (1, (290, 1000, 2200))], schor=0.06, r=r, val=-11)
    return filter_(x * bol(d, 0.16, 0.34), 'low', 1500, 1)      # met zijn mond dicht
@klank("muis_kauwt", "dier", "een muis knabbelt: vlugge zachte hapjes", keer=2)
def _(r, i):
    uit = np.zeros(n_((0.85, 0.7)[i])); t = 0.02
    while t < (0.72, 0.56)[i]:
        leg(uit, ruis(0.035, r, 500, 3000, -3) * omhul(0.035, 0.003), t, r.uniform(0.6, 1)); leg(uit, hout_(r.uniform(700, 950), 0.025, r), t + 0.006, 0.25)
        t += r.uniform(0.085, 0.115) + (0.09 if r.random() < 0.18 else 0)
    return uit

# ================================================================== de haan
@klank("haan_kraait", "dier", "de haan kraait: twee korte, een langere, en dan een heel lange die zakt")
def _(r):
    """Zoals een echte haan: een toon rond de 900 Hz met veel boventonen, schor, en de laatste zakt uit als bij iemand die zijn adem opmaakt. Uit achtenveertig gekozen met oren.py: hoe schorder, hoe meer haan."""
    uit = np.zeros(n_(2.35))
    for t, d, hz, sterk in ((0.0, 0.15, ((0, 520), (0.3, 700), (1, 640)), 0.6), (0.20, 0.14, ((0, 640), (0.3, 820), (1, 780)), 0.75), (0.38, 0.42, ((0, 760), (0.15, 960), (0.85, 980), (1, 860)), 1.0),
                            (0.86, 1.05, ((0, 860), (0.06, 960), (0.55, 900), (0.85, 740), (1, 520)), 1.0)):
        f = glij(d, *hz) * (1 + 0.012 * ongelijk_(r, d, 900)); half = np.sin(np.pi * np.cumsum(f) / HZ)      # half: een toon een octaaf eronder, die maakt hem schor
        x = toon(f, (0.55, 1, 0.85, 0.5, 0.34, 0.2, 0.12, 0.07), 0.7) * (1 + 0.5 * lijn(d, (0, 1), (0.2, 0.35), (0.6, 0.5), (1, 1)) * (0.6 * np.sin(2 * np.pi * np.cumsum(f / 9) / HZ) + 0.4 * half))
        x += 1.2 * filter_(ruis(d, r, 600, 7000, -3), 'band', [1200, 4200], 1) * (1 + 0.6 * half)
        leg(uit, x * bol(d, 0.06, 0.30 if d > 1 else 0.12), t, sterk)
    return galm(filter_(uit, 'low', 6500, 1), 0.14, 0.6)
