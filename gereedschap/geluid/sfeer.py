# SPDX-License-Identifier: GPL-3.0-or-later
"""De lagen die rondlopen: het geluid van een plek, zacht en zonder iets dat opvalt: geen toon, geen ritme, niets schels.  (De zee is die van Leesspel.)

Een laag duurt `ronde` + LAP seconden. De eerste en laatste LAP seconden zwellen aan en af; het spel begint elke `ronde` seconden opnieuw, zodat eind en
begin over elkaar liggen. Het geruis is op beide plekken anders, dus samen blijft het even hard, ook als de volgende ronde een paar beelden te laat
begint: een naad is er dan niet.
"""
from klank import *
from scipy.interpolate import PchipInterpolator

LAP = 1.5
LUID = -24.0                 # LUFS van het bestand ...
IN_SPEL = -13.0              # ... en zoveel dB zachter speelt het spel een laag af
LIJST = {}                   # naam -> (uitleg, ronde in s, functie van toeval en duur)

def laag(naam, uitleg, ronde):
    def zet(f): LIJST[naam] = (uitleg, ronde, f); return f
    return zet

def maak(naam):
    _, ronde, f = LIJST[naam]; D = ronde + LAP
    x = f(toeval('sfeer_' + naam), D)
    x = filter_(filter_(filter_(x[:n_(D)], 'high', 120), 'low', 3200, 1), 'low', 7000)      # het hoog is er wel, maar ver weg
    x = begrens(x * 0.1 / (np.sqrt(np.mean(x * x)) + 1e-9), 0.4)
    n = n_(LAP); boog = np.sin(np.linspace(0, np.pi / 2, n)); hel = x.copy(); hel[:n] *= boog; hel[-n:] *= boog[::-1]
    return hel * 10 ** ((LUID - luid(x)) / 20)

def traag(r, D, laag_, hoog_, per=1.6):
    """Een kromme die rustig heen en weer zwerft; ongeveer een nieuwe waarde per `per` seconden."""
    k = int(D / per) + 3
    return PchipInterpolator(np.linspace(0, 1, k), r.uniform(laag_, hoog_, k))(np.linspace(0, 1, n_(D)))

@laag("zee", "de zee, een eind weg", 16.0)
def _(r, D):
    uit = 0.4 * ruis(D, r, 220, 1000, -3) * traag(r, D, 0.8, 1, 2.5)
    for t0, s in ((-3.4, .7), (0.6, .95), (7.0, .75), (12.6, .7)):                 # de laatste is de eerste van de volgende ronde
        d = 8.0; leg(uit, ruisglij(d, r, glij(d, (0, 380), (0.45, 1050), (0.58, 1350), (1, 650)), 1.0) * lijn(d, (0, 0), (0.3, 0.35), (0.5, 1), (0.65, 0.65), (1, 0)), t0, 0.85 * s)
    return uit
