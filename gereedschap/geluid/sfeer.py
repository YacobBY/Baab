# SPDX-License-Identifier: GPL-3.0-or-later
"""De lagen die rondlopen: het geluid van een plek, zacht en zonder iets dat opvalt: geen toon, geen ritme, niets schels.  (De zee, de kamer en de krekels zijn die van Leesspel.)
De zee hoor je in de hele stad: dichtbij op de kade, achter de huizen op het plein, onder je op het dak, en door de muur in de werkplaats.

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
