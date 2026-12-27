#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt al het geluid van het spel in spel/geluid/. Zie LEESMIJ.md.

    maak.py                 alles (een paar tellen)        maak.py plop brom zee       alleen deze
Daarna: keur.py (meet de gemaakte bestanden na, tekent ze, en maakt een vel om te luisteren).
"""
import json, os, sys
from multiprocessing import Pool
import bakken, bakker, bakkerij, beerhut, boek, brug, dik, effecten, goudsmid, huis, kadenacht5, kadenacht6, kadenacht7, keel, knikker, lamp, lampdeur, leeszaal, luiden, markt, rots, sfeer, stad, steiger, strand, strandpoort, strooien, torenspel, trap, trapgat, tuin, wachterskamer, winkeltje, zee, zeepoort, zeespel
from klank import *

UIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel/geluid')

def werk():
    """(pad onder spel/geluid zonder .ogg, soort, uitleg, naam, de hoeveelste)"""
    for naam, (soort, uitleg, keer, _) in effecten.LIJST.items():
        for i in range(keer): yield (naam if keer == 1 else '%s_%d' % (naam, i + 1), soort, uitleg, naam, i)
    for naam, (uitleg, *_) in sfeer.LIJST.items(): yield ('sfeer/' + naam, 'sfeer', uitleg, naam, 0)

def bak(w):
    """Hoe doffer het geluid, hoe lager de bemonstering: dat scheelt bytes en is niet te horen."""
    pad, soort, _, naam, i = w
    x = sfeer.maak(naam) if soort == 'sfeer' else np.pad(effecten.maak(naam, i), n_(0.005))      # ruimte voor de inpakker, anders begint of eindigt een tik met een sprong
    boven = lambda f: 10 * np.log10(np.mean(filter_(x, 'high', f, 4) ** 2) / np.mean(x * x) + 1e-12)
    schrijf(os.path.join(UIT, pad + '.ogg'), x, (12000 if boven(4500) < -35 else 16000) if soort == 'sfeer' else 16000 if soort in ('film', 'slaap') else 32000 if boven(10500) > -14 else 24000, 0)

if __name__ == '__main__':
    alles = list(werk()); namen = sys.argv[1:]
    doen = [w for w in alles if not namen or w[3] in namen]
    if not doen: sys.exit('ken ik niet: ' + ' '.join(namen))
    with Pool(4) as p: p.map(bak, doen, 1)
    # Wat het spel moet weten: van elk geluid de soort en hoeveel er van zijn; van elke laag de ronde.
    regels = lambda d: '{\n%s\n }' % ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in d)
    with open(os.path.join(UIT, 'lijst.json'), 'w') as f:
        f.write('{\n "geluiden": %s,\n "sfeer": %s,\n "sfeer_db": %s\n}\n' % (regels((n, [s, k]) for n, (s, _, k, _) in effecten.LIJST.items()), regels((n, l[1]) for n, l in sfeer.LIJST.items()), sfeer.IN_SPEL))
    goed = {w[0] + '.ogg' for w in alles}                   # wat niet meer in de lijst staat gaat weg
    for map_, _, bestanden in os.walk(UIT):
        for b in bestanden:
            p = os.path.relpath(os.path.join(map_, b), UIT)
            if p.removesuffix('.import').endswith('.ogg') and p.removesuffix('.import') not in goed: os.remove(os.path.join(UIT, p)); print('weg:', p)
    maat = lambda q: sum(os.path.getsize(os.path.join(UIT, w[0] + '.ogg')) for w in alles if (w[1] == 'sfeer') == q) / 1e3
    print('%d van %d gemaakt; geluidjes samen %.0f kB, de lagen %.0f kB' % (len(doen), len(alles), maat(False), maat(True)))
