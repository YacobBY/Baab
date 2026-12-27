# SPDX-License-Identifier: GPL-3.0-or-later
"""De lagen die rondlopen: het geluid van een plek, zacht en zonder iets dat opvalt: geen toon, geen ritme, niets schels.  (De zee, de kamer en de krekels zijn die van Leesspel.)
De zee hoor je in de hele stad: dichtbij op de kade, achter de huizen op het plein, onder je op het dak, en door de muur in de werkplaats. Op de heuvel ligt ze ver beneden je.
`vuurtje` is geen plek maar een ding: het klinkt over de laag van de plek heen (Geluid.lus("vuurtje")), en is daarom ook een ronde die eindeloos doorgaat.

Een laag duurt `ronde` + LAP seconden. De eerste en laatste LAP seconden zwellen aan en af; het spel begint elke `ronde` seconden opnieuw, zodat eind en
begin over elkaar liggen. Het geruis is op beide plekken anders, dus samen blijft het even hard, ook als de volgende ronde een paar beelden te laat
begint: een naad is er dan niet.
"""
from klank import *
import effecten as F
from scipy.interpolate import PchipInterpolator

LAP = 1.5
LUID = -24.0                 # LUFS van het bestand ...
IN_SPEL = -13.0              # ... en zoveel dB zachter speelt het spel een laag af
LIJST = {}                   # naam -> (uitleg, ronde in s, functie van toeval en duur, LUFS)

def laag(naam, uitleg, ronde, zachter=0.0):
    """zachter = zoveel dB onder LUID. Waar bijna niets gebeurt hoeft er alleen maar lucht te zijn."""
    def zet(f): LIJST[naam] = (uitleg, ronde, f, LUID - zachter); return f
    return zet

def maak(naam):
    _, ronde, f, doel = LIJST[naam]; D = ronde + LAP
    x = f(toeval('sfeer_' + naam), D)
    x = filter_(filter_(filter_(x[:n_(D)], 'high', 120), 'low', 3200, 1), 'low', 7000)      # het hoog is er wel, maar ver weg
    x = begrens(x * 0.1 / (np.sqrt(np.mean(x * x)) + 1e-9), 0.4)
    n = n_(LAP); boog = np.sin(np.linspace(0, np.pi / 2, n)); hel = x.copy(); hel[:n] *= boog; hel[-n:] *= boog[::-1]
    return hel * 10 ** ((doel - luid(x)) / 20)

def traag(r, D, laag_, hoog_, per=1.6):
    """Een kromme die rustig heen en weer zwerft; ongeveer een nieuwe waarde per `per` seconden."""
    k = int(D / per) + 3
    return PchipInterpolator(np.linspace(0, 1, k), r.uniform(laag_, hoog_, k))(np.linspace(0, 1, n_(D)))

def strooi(uit, r, per_s, maakt, laag_=0.2, hoog_=1.0):
    """Hier en daar iets kleins, `per_s` keer per tel, nooit op een vaste tijd."""
    t = r.exponential(1 / per_s)
    while t < len(uit) / HZ: leg(uit, maakt(), t, r.uniform(laag_, hoog_)); t += r.exponential(1 / per_s)
    return uit

def golven(r, D):
    uit = 0.4 * ruis(D, r, 220, 1000, -3) * traag(r, D, 0.8, 1, 2.5)
    for t0, s in ((-3.4, .7), (0.6, .95), (7.0, .75), (12.6, .7)):                 # de laatste is de eerste van de volgende ronde
        d = 8.0; leg(uit, ruisglij(d, r, glij(d, (0, 380), (0.45, 1050), (0.58, 1350), (1, 650)), 1.0) * lijn(d, (0, 0), (0.3, 0.35), (0.5, 1), (0.65, 0.65), (1, 0)), t0, 0.85 * s)
    return uit

def krekels(r, D, hoeveel):
    """Ver weg, elk op zijn eigen tijd; geen vast patroon."""
    uit = np.zeros(n_(D))
    for _ in range(hoeveel):
        h = r.uniform(2350, 3000); t = r.uniform(0, 1.5); s = r.uniform(0.3, 1)
        while t < D:
            for i in range(int(r.integers(2, 6))): leg(uit, toon(np.full(n_(0.03), h * r.uniform(0.985, 1.015))) * bol(0.03, 0.45, 0.5), t, s * r.uniform(0.5, 1)); t += r.uniform(0.038, 0.05)
            t += r.uniform(0.6, 3.2)
    return galm(uit, 0.5, 0.6, 3500, 0)

@laag("zee", "de zee, een eind weg", 16.0)
def _(r, D): return golven(r, D)
@laag("plein", "het plein: de fontein klatert zacht, en achter de huizen is de zee", 16.0, 1.0)
def _(r, D):
    uit = 0.16 * ruis(D, r, 400, 2000, -3) * traag(r, D, 0.75, 1, 0.9); strooi(uit, r, 34, lambda: F.druppel_(r.uniform(420, 1700), r.uniform(0.03, 0.08), 1.3), 0.02, 0.17)
    return uit + 0.35 * filter_(golven(r, D), 'low', 600, 1)
@laag("binnen", "de werkplaats: een stille houten kamer, met de zee door de muur heen", 16.0, 4.0)
def _(r, D): return strooi(0.4 * ruis(D, r, 330, 1100, -2) * traag(r, D, 0.7, 1, 2) + 0.7 * filter_(filter_(golven(r, D), 'low', 700, 1), 'high', 260, 1), r, 0.35, lambda: filter_(F.LIJST["krak"][3](r), 'low', 1100, 1), 0.08, 0.24)
@laag("dak", "boven op het dak: een zuchtje wind, en de zee onder je", 16.0, 1.5)
def _(r, D): return 0.6 * ruisglij(D, r, np.exp(traag(r, D, np.log(480), np.log(980), 2.2)), 0.45) * traag(r, D, 0.3, 1, 2) + 0.2 * ruis(D, r, 700, 2600, -3) * traag(r, D, 0.1, 1, 1.5) + 0.55 * filter_(filter_(golven(r, D), 'low', 900, 1), 'high', 240, 1)
@laag("nacht", "de nacht: een rustige zee, en heel ver weg een krekel", 16.0, 3.0)
def _(r, D): return 0.8 * filter_(golven(r, D), 'low', 700, 1) + 0.35 * ruis(D, r, 220, 1100, -4) * traag(r, D, 0.6, 1, 2) + 0.05 * krekels(r, D, 3)

# ------------------------------------------------------------------ verhaal 2
def bijen(r, D, hoeveel):
    """Een bij die langskomt, om een bloem hangt en weer gaat. Elke bij heeft haar eigen toon, en die staat nooit stil. Aan het begin en het eind hangt er ook een: anders is het op de naad ineens stil."""
    uit = np.zeros(n_(D)); wanneer = [((k + r.uniform(0.1, 0.9)) * (D - 2.0) / hoeveel, r.uniform(1.0, 2.2)) for k in range(hoeveel)] + [(-0.7, 2.6), (D - 1.9, 2.6)]
    for t0, d in wanneer:
        n = n_(d); hang = PchipInterpolator(np.linspace(0, 1, 7), r.uniform(0.94, 1.06, 7))(np.linspace(0, 1, n)); w = uniform_filter1d(r.normal(size=n), 500)
        x = toon(r.uniform(165, 215) * hang * (1 + 0.03 * w / np.std(w)), [1 / (1 + (j / 3.2) ** 2) for j in range(1, 18)])      # laag en rond: hoger en scherper is het een mug
        leg(uit, x * bol(d, 0.35, 0.35) * (0.6 + 0.4 * PchipInterpolator(np.linspace(0, 1, 12), r.uniform(0, 1, 12))(np.linspace(0, 1, n))), t0, r.uniform(0.35, 0.9))
    return uit
def vogeltje(r):
    """Heel in de verte: drie of vier piepjes."""
    h = r.uniform(2300, 3100); return rij(0.8, *[(toon(glij(0.07, (0, h * r.uniform(0.9, 1.1)), (0.5, h * r.uniform(1.0, 1.2)), (1, h * r.uniform(0.85, 1)))) * bol(0.07, 0.3, 0.5), 0.11 * i) for i in range(int(r.integers(3, 5)))])
def blaadjes(r, D, per_s):
    """Blaadjes in een zuchtje wind, elk apart: een golf van geruis klinkt als een auto die langsrijdt."""
    uit = np.zeros(n_(D))
    for t in r.uniform(0, D - 0.1, int(per_s * D)): l = r.uniform(0.02, 0.08); leg(uit, ruis(l, r, 1500, 6000, -2) * bol(l, 0.3, 0.6), t, r.random() ** 2)
    return uit

@laag("heuvel", "op de heuvel: wind door het gras, en heel ver beneden je de haven", 16.0, 1.5)
def _(r, D):
    uit = 0.62 * ruisglij(D, r, np.exp(traag(r, D, np.log(420), np.log(1050), 1.9)), 0.5) * traag(r, D, 0.25, 1, 1.8) + 0.24 * ruis(D, r, 1300, 4200, -3) * traag(r, D, 0.05, 1, 1.2) ** 1.5 + 0.34 * filter_(filter_(golven(r, D), 'low', 700, 1), 'high', 240, 1)
    return strooi(uit, r, 0.4, lambda: filter_(galm(staven(0.12, [(1450, 1, 0.1), (2230, 0.5, 0.06)]), 0.6, 0.8, 1800), 'low', 1700, 1), 0.012, 0.035)      # een touw dat tegen een mast tikt, beneden
@laag("tuin", "de tuin: bijen bij de bloemen, en blaadjes in een zuchtje wind", 16.0, 2.0)
def _(r, D): return 0.12 * bijen(r, D, 8) + 0.40 * blaadjes(r, D, 11) + 0.05 * ruis(D, r, 400, 3000, -3) + strooi(np.zeros(n_(D)), r, 0.35, lambda: vogeltje(r), 0.002, 0.007)
@laag("vuurtje", "een klein vuurtje dat zacht knettert", 9.0, 0.5)
def _(r, D):
    uit = 0.02 * ruis(D, r, 100, 500, -3) * traag(r, D, 0.6, 1, 0.5) + 0.024 * ruis(D, r, 900, 4000, -2) * traag(r, D, 0.3, 1, 0.35); t = 0.0
    while t < D - 0.05: l = r.uniform(0.0015, 0.0052); leg(uit, ruis(l, r, 1290, 7000) * omhul(l, 0.0003), t, 0.1 + r.random() ** 3.6 * 2.2); t += r.exponential(1 / 18)
    t = r.exponential(1 / 1.3)
    while t < D - 0.2:                                       # een blokje dat knapt, met wat vonkjes erna
        leg(uit, ruis(0.02, r, 300, 3000) * omhul(0.02, 0.0015), t, 0.75)
        for _ in range(int(r.integers(3, 9))): leg(uit, ruis(0.004, r, 700, 6800) * omhul(0.004, 0.0003), t + r.exponential(0.04), r.uniform(0.2, 0.9))
        t += r.exponential(1 / 1.3)
    return uit

# ------------------------------------------------------------------ verhaal 3
def zeilen(r, D, per_s):
    """Een opgerold zeil dat in de wind tegen zijn paal tikt en even bolt."""
    uit = np.zeros(n_(D))
    for t in r.uniform(0, D - 0.5, int(per_s * D)):
        l = r.uniform(0.18, 0.42); leg(uit, ruis(l, r, 140, 900, -4) * bol(l, 0.35, 0.5) * (0.6 + 0.4 * np.sin(2 * np.pi * r.uniform(9, 15) * np.arange(n_(l)) / HZ)), t, r.uniform(0.2, 1))
    return uit
def geroezemoes(r, D, hoeveel):
    """Veel stemmen door elkaar, een eind weg. Elke stem is alleen een rij klinkers in het rond: er zit geen woord in."""
    uit = np.zeros(n_(D)); mond = ((330, 900, 2400), (520, 1050, 2400), (640, 1250, 2500), (420, 1700, 2500), (360, 1950, 2700), (480, 1500, 2450))
    for k in range(hoeveel):
        h = r.uniform(125, 285); t = -r.uniform(0, 1.0)
        while t < D:
            for _ in range(int(r.integers(4, 11))):         # een zinnetje: lettergrepen van ongelijke lengte, en de toon zakt
                l = r.uniform(0.09, 0.2); a, b = (mond[i] for i in r.integers(0, len(mond), 2)); f = h * r.uniform(0.88, 1.16)
                leg(uit, stem(glij(l, f, f * r.uniform(0.9, 1.05)), [(0, a), (1, b)], val=-11) * bol(l, 0.3, 0.45), t, r.uniform(0.3, 1)); t += l * r.uniform(0.85, 1.25)
            t += r.uniform(0.5, 2.6)
    return galm(filter_(filter_(uit, 'low', 1300, 1), 'low', 1900, 1), 0.7, 0.8, 1600, 0)
@laag("markt", "de markt als alles dicht is: water tegen de kade, en zeilen die in de wind tikken", 16.0, 1.5)
def _(r, D): return 0.6 * filter_(golven(r, D), 'low', 800, 1) + 0.5 * zeilen(r, D, 1.1) + strooi(np.zeros(n_(D)), r, 1.6, lambda: F.druppel_(r.uniform(300, 620), r.uniform(0.05, 0.09), 1.2), 0.02, 0.09)
@laag("markt_open", "de markt op een drukke dag: geroezemoes zonder woorden, en het water", 16.0, 0.5)
def _(r, D): return 0.5 * geroezemoes(r, D, 9) + 0.32 * filter_(golven(r, D), 'low', 800, 1) + 0.18 * zeilen(r, D, 0.7) + strooi(np.zeros(n_(D)), r, 0.5, lambda: filter_(F.LIJST["klik"][3](r), 'low', 1800, 1), 0.02, 0.08)

# ------------------------------------------------------------------ verhaal 5
def hol(r):
    """Een druppel die ver beneden valt, tussen twee muren."""
    return galm(F.druppel_(r.uniform(330, 560), r.uniform(0.06, 0.1), 1.25), 0.9, 0.7, 1500)
@laag("brug", "bij de brug, vroeg in de ochtend: diep beneden stroomt water, en er drupt iets", 16.0, 2.0)
def _(r, D): return 0.3 * ruis(D, r, 180, 900, -3) * traag(r, D, 0.7, 1, 1.4) + 0.14 * ruis(D, r, 700, 2200, -3) * traag(r, D, 0.3, 1, 0.7) + 0.2 * filter_(golven(r, D), 'low', 500, 1) + strooi(np.zeros(n_(D)), r, 1.3, lambda: hol(r), 0.02, 0.1)
@laag("berg", "boven op de berg: wind, hoger en dunner dan op de heuvel, en verder is het stil", 16.0, 2.0)
def _(r, D): return 0.6 * ruisglij(D, r, np.exp(traag(r, D, np.log(480), np.log(1250), 2.4)), 0.38) * traag(r, D, 0.15, 1, 2.2) + 0.16 * ruis(D, r, 260, 900, -3) * traag(r, D, 0.5, 1, 2) + 0.12 * filter_(golven(r, D), 'low', 500, 1)
