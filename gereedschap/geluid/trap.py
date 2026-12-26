# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 3, bij de grote trap: het luikje, wat er achter de deur omvalt, de wijzer die piept, de lantaarns die een voor een aangaan, en de leeuw die snurkt. En de laag van die plek: de stad, ver weg.
Een recept werkt zoals in effecten.py. De snurk is ook voor de leeszaal.
"""
from klank import *
import effecten as F
from effecten import klank, bel_, hout_, tikje
from sfeer import laag, golven, traag, strooi
from stad import hz, plank_, klink_, kreun_, G2, D3, G3, D4, G4, B4, D5, G5
from huis import tijd_, ongelijk_, koper_

# ================================================================== de boekdeur
def schuif_(r, d, van, tot): return (ruisglij(d, r, glij(d, van, tot), 0.7) + 0.6 * filter_(ruis(d, r, 200, 900, -2), 'band', [260, 700], 1) * (0.6 + 0.4 * np.sin(2 * np.pi * 34 * tijd_(d)))) * bol(d, 0.25, 0.3)      # hout over hout, zonder tikjes
@klank("luikje_open", "ding", "hoog in de deur schuift een plankje opzij: sjoef, tok")
def _(r): return galm(rij(0.62, (klink_(r, 1300, 0.04), 0, 0.18), (schuif_(r, 0.32, 700, 1500), 0.04, 0.5), (hout_(520, 0.08, r), 0.36, 0.7), (hout_(610, 0.05, r), 0.44, 0.15)), 0.12, 0.4)
@klank("luikje_dicht", "ding", "en heel zacht schuift het weer dicht")
def _(r): return galm(rij(0.78, (schuif_(r, 0.5, 1200, 620), 0, 0.34), (hout_(430, 0.07, r), 0.52, 0.3)), 0.12, 0.4)
def boek_(r):
    """Een dik boek dat omvalt: een doffe klap zonder toon, en de bladzijden die nog even fladderen."""
    d = 0.3; klap = ruis(d, r, 70, 620, -4) * omhul(d, 0.003, 0.13); blad = ruis(d, r, 700, 3200, -2) * omhul(d, 0.012, 0.16) * (0.6 + 0.4 * np.sin(2 * np.pi * r.uniform(30, 44) * tijd_(d)))
    return klap / np.abs(klap).max() + 0.32 * blad / np.abs(blad).max()
@klank("boeken_vallen", "grap", "achter de deur valt een rij boeken om, een voor een, dof")
def _(r):
    uit = np.zeros(n_(1.75)); t = 0.12
    leg(uit, ruisglij(0.3, r, glij(0.3, 400, 800), 0.8) * bol(0.3, 0.6, 0.2), 0, 0.3)
    for i in range(8): leg(uit, boek_(r), t, 0.45 * r.uniform(0.6, 1.0) * (1 + 0.05 * i)); t += 0.2 * 0.87 ** i + r.uniform(0, 0.035)
    leg(uit, boek_(r), t + 0.12, 0.7)
    return galm(filter_(uit, 'low', 2100, 1), 0.16, 0.5)
@klank("sst", "dier", "heel zacht: sst!")
def _(r):
    d = 0.44; s = ruis(d, r, 2100, 5200, -1) + 0.7 * ruis(d, r, 4200, 9000, -1)
    return rij(0.6, (s * bol(d, 0.2, 0.1) * lijn(d, (0, 0.8), (0.6, 1), (1, 0.9)), 0, 0.5), (tikje(r, 0.016, 1800, 6000), 0.45, 0.55), (ruis(0.08, r, 2500, 8000) * omhul(0.08, 0.002), 0.455, 0.2))
@klank("boekdeur_open", "ding", "een kaft van leer gaat open, zo groot als een deur: hij kraakt, zucht, en een wolk stof")
def _(r):
    d = 1.25; leer = filter_(kreun_(r, d, 26, 44), 'low', 1300, 1); zucht = ruisglij(d, r, glij(d, (0, 260), (0.6, 620), (1, 380)), 0.8) * bol(d, 0.5, 0.35)
    return galm(rij(2.0, (klink_(r, 700, 0.06), 0, 0.2), (leer, 0.05, 0.42), (zucht, 0.1, 0.75), (plank_(r, 92, 24, 0.5), 1.28, 0.55), (F.LIJST["poef"][3](r) if "poef" in F.LIJST else F.LIJST["plof"][3](r), 1.36, 0.5)), 0.16, 0.6)

# ================================================================== de wijzer
@klank("wijzer_piept", "ding", "de pijl tolt drie keer rond, en piept bij elke halve slag; steeds langzamer")
def _(r):
    uit = np.zeros(n_(2.3)); ms = np.cumsum([45 + i * i // 5 for i in range(1, 25)]) / 1000                      # dezelfde tijden als het grapje in plek.gd
    for i in range(3, 24, 4):
        d = 0.10 + 0.004 * i; h = 980 * r.uniform(0.94, 1.06) * (1 - 0.006 * i)
        schuur = filter_(kreun_(r, d, 190, 240), 'band', [650, 2600], 1); piep = toon(glij(d, (0, h * 0.86), (0.4, h), (1, h * 0.9)), (1, 0.4, 0.3, 0.15)) * bol(d, 0.35, 0.45)      # ijzer op ijzer: schuren met een beetje toon erin. Alleen een toon is een vogel
        leg(uit, 0.8 * schuur / np.abs(schuur).max() + 0.22 * piep, ms[i] - d * 0.6, 0.3); leg(uit, ruisglij(0.16, r, glij(0.16, 500, 900, 500), 0.6) * bol(0.16, 0.5, 0.4), ms[i] - 0.12, 0.5 * (1 - i / 34))
    return galm(uit, 0.1, 0.4)
@klank("wijzer_stil", "ding", "met een ruk staat de pijl stil: tok, en hij trilt na")
def _(r):
    d = 0.42; t = tijd_(d); tril = filter_(ruis(d, r, 300, 1400), 'band', [420, 900], 1) * np.exp(-t * 11) * (0.5 + 0.5 * np.sin(2 * np.pi * 27 * t))
    return galm(rij(0.72, (ruisglij(0.17, r, glij(0.17, 520, 1250), 0.6) * bol(0.17, 0.7, 0.15), 0, 0.75), (plank_(r, 210, 40, 0.25), 0.15, 0.62), (klink_(r, 900, 0.05), 0.155, 0.2), (tril, 0.17, 0.5)), 0.1, 0.3)      # eerst de zwiep: dan hoor je hem aankomen

# ================================================================== de lantaarns
@klank("lantaarn_tree", "licht", "een lantaarn op de leuning gaat aan: tik, en een klein warm licht")
def _(r):
    uit = rij(0.75, (klink_(r, 1500, 0.03), 0, 0.07), (ruisglij(0.2, r, glij(0.2, (0, 220), (0.35, 520), (1, 260)), 0.8) * bol(0.2, 0.35, 0.6), 0.02, 0.3))
    leg(uit, snaar(hz(D5), 0.7, r, 0.7, 0.995, 0.3), 0.05, 0.42); leg(uit, toon(np.full(n_(0.6), hz(D4)), (1, 0.25, 0.08)) * bol(0.6, 0.25, 0.7), 0.04, 0.10)      # een snaar, en een warme gloed eronder: een bel klinkt als een deurbel
    return galm(uit, 0.22, 0.7)

# ================================================================== de bootjes van de derde nacht
@klank("bootje_neuriet", "natuur", "Miem vaart binnen en neuriet, met zijn mond dicht: mmm, mm-mmm")
def _(r):
    def mm(h, d): t = tijd_(d); f = hz(h) * (1 + 0.012 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 3)) * (1 - 0.05 * np.exp(-t * 18)); return filter_(toon(f, (1, 0.55, 0.22, 0.12, 0.05)), 'low', 620, 1) * bol(d, 0.18, 0.3)
    return galm(rij(1.9, (mm(G3, 0.62), 0.05, 0.5), (mm(G3, 0.24), 0.75, 0.42), (mm(D4, 0.72), 1.0, 0.5)), 0.16, 0.5)
@klank("bootje_sist", "natuur", "Sien komt sissend door het schuim")
def _(r):
    d = 1.7; schuim = (ruis(d, r, 2600, 8200, -1) + 0.5 * ruis(d, r, 900, 2600, -2)) * lijn(d, (0, 0), (0.12, 1), (0.55, 0.7), (1, 0)) * (0.72 + 0.28 * np.sin(2 * np.pi * (3.1 * tijd_(d) + 0.4 * np.sin(5 * tijd_(d)))))
    return galm(rij(1.9, (schuim, 0, 0.34), (F.LIJST["plonsje"][3](r), 0.9, 0.3), (F.LIJST["plonsje"][3](r), 1.25, 0.22)), 0.12, 0.4)

# ================================================================== het deurtje van je bed
def scharnier_(r, d, van, tot): k = filter_(filter_(kreun_(r, d, van, tot), 'low', 620, 2), 'high', 150, 1) + 0.25 * filter_(schuif_(r, d, van * 9, tot * 9), 'low', 1500, 1); return k / np.abs(k).max() * bol(d, 0.3, 0.45)
@klank("beddeurtje_open", "ding", "het deurtje van je bed: klik, en hout dat zacht kraakt")
def _(r): return galm(rij(0.95, (klink_(r, 1100, 0.05), 0, 0.3), (hout_(480, 0.06, r), 0.05, 0.4), (scharnier_(r, 0.55, 46, 72), 0.1, 0.34)), 0.12, 0.4)
@klank("beddeurtje_dicht", "ding", "en heel zacht weer bijna dicht: het kraakt, en valt niet in het slot")
def _(r): return galm(rij(0.95, (scharnier_(r, 0.62, 70, 40), 0, 0.26), (hout_(360, 0.07, r), 0.66, 0.24)), 0.14, 0.45)

# ================================================================== de leeuw snurkt
def snurk_(r):
    """Een heel groot dier: traag, laag, en zijn hele borst bromt mee. Naar buiten blaast hij zacht door zijn lippen."""
    d = 1.75; e = 1.35; t = tijd_(d); p = 2 * np.pi * np.cumsum(41 * (1 + 0.2 * ongelijk_(r, d, 2600)) * lijn(d, (0, 0.75), (0.55, 1.15), (1, 0.95))) / HZ
    lucht = ruis(d, r, 70, 4200, -4.5) * (0.12 + 0.88 * (0.5 + 0.5 * np.cos(p)) ** 2.4) + 0.006 * sum(np.sin(k * p) / k ** 0.8 for k in range(1, 30))
    keel = (0.35 * lucht + sum(filter_(lucht, 'band', [h / 1.16, h * 1.16], 1) * s for h, s in ((230, 1.0), (520, 1.1), (1150, 0.8), (2300, 0.3)))) * bol(d, 0.5, 0.22)
    t = tijd_(e); lip = ruisglij(e, r, glij(e, 1500, 620), 0.8) * (1 - 0.5 * (0.5 + 0.5 * np.sin(2 * np.pi * 17 * t))) * bol(e, 0.15, 0.7)
    return rij(d + e + 0.35, (keel / np.std(keel) * 0.13, 0), (lip / np.std(lip) * 0.045, d + 0.16))
@klank("snurk_reus", "dier", "een snurk zo hard als tien toeters: heel laag, en de ruiten zoemen mee")
def _(r):
    x = snurk_(r); t = tijd_(1.5); hoorn = koper_(np.full(n_(1.5), hz(G2)) * (1 + 0.02 * np.sin(2 * np.pi * 7 * t)), 1.5, 0.5, 0.5, 900)
    return galm(x + rij(len(x) / HZ, (hoorn, 0.15, 0.035)), 0.14, 0.7)
@klank("snurk_reus_ver", "dier", "dezelfde snurk, van heel ver weg of door een dikke deur")
def _(r): return galm(filter_(filter_(snurk_(toeval('snurk_reus')), 'low', 1100, 2), 'high', 110), 0.22, 0.7, 2200)

# ================================================================== de laag
@laag("trap", "onder de grote trap: de stad, ver weg. Een zuchtje wind, de zee, touwen die tegen masten tikken, en heel in de verte iemand die timmert", 16.0, 2.0)
def _(r, D):
    uit = 0.42 * ruisglij(D, r, np.exp(traag(r, D, np.log(420), np.log(860), 2.2)), 0.5) * traag(r, D, 0.3, 1, 2) + 0.5 * filter_(filter_(golven(r, D), 'low', 800, 1), 'high', 240, 1)
    strooi(uit, r, 0.55, lambda: filter_(galm(staven(0.12, [(1450, 1, 0.1), (2230, 0.5, 0.06)]), 0.6, 0.8, 1800), 'low', 1700, 1), 0.012, 0.035)
    for t0 in (2.6, 9.7):                                    # tok, tok, tok: een paar slagen, nooit in een vaste maat
        t = t0
        for _ in range(int(r.integers(3, 6))): leg(uit, filter_(galm(hout_(r.uniform(560, 640), 0.09, r), 0.7, 0.9, 1500), 'low', 1300, 1), t, r.uniform(0.02, 0.035)); t += r.uniform(0.3, 0.46)
    return uit
