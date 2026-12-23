#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt spel/letters/Bordletter-Bold.ttf, de Arabische letter van het spel, en spel/letters/lichtjes.json, dat daarbij hoort (zie lichtjes.py).

  python3 gereedschap/letters/letters.py <ScheherazadeNew-Bold.ttf>

Het is Scheherazade New Bold van SIL met alleen wat ons Arabisch nodig heeft. Bron: https://github.com/google/fonts/tree/main/ofl/scheherazadenew (versie 4.500, OFL 1.1).
"Scheherazade" en "SIL" zijn voorbehouden namen, dus de ingekorte versie heet anders. De licentie staat in spel/letters/OFL-Bordletter.txt.
Bold, omdat de letters op een bord goud zijn met een donkere rand: dan blijft er van de gewone dikte op een telefoon te weinig over, vooral van de klinkertekens."""
import os
import sys
from fontTools import subset
from fontTools.ttLib import TTFont
import lichtjes

TEKENS = (
    "ابتثجحخدذرزسشصضطظعغفقكلمنهوي"
    + "ءأإآؤئٱةى"                       # met een hamza of een golfje, en de twee die alleen achteraan staan
    + "ٮںڡٯە"                           # rompen die zelf geen gewone letter zijn: het tandje, het nest, de lus van ف en ق, en de ronde Haa van ة
    + "ـ"                               # het verbindingsstreepje
    + "".join(map(chr, range(0x64B, 0x653))) + "\u0670"      # an oen in, a oe i, dubbel, rondje, klein alifje
    + " ؟،؛"
)
VORMEN = ["init", "medi", "fina", "rlig", "liga", "calt", "ccmp", "mark", "mkmk", "kern"]

uit = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../spel/letters")
f = TTFont(sys.argv[1])
if f["name"].getDebugName(6) != "ScheherazadeNew-Bold":
    sys.exit("dit is %s, niet ScheherazadeNew-Bold" % f["name"].getDebugName(6))
mist = [t for t in TEKENS if ord(t) not in f.getBestCmap()]
if mist:
    sys.exit("het lettertype mist: %s" % mist)
o = subset.Options()
o.layout_features = VORMEN
o.hinting = False
o.name_IDs = ["*"]
o.notdef_outline = True
o.glyph_names = True               # lichtjes.py zoekt de vormen op naam
o.drop_tables += ["JSTF", "Silt"]
s = subset.Subsetter(o)
s.populate(text=TEKENS)
s.subset(f)
n = f["name"]
for wat in {r.nameID for r in n.names} - {0, 13, 14}:      # auteursrecht en licentie blijven staan
    n.removeNames(nameID=wat)
for wat, tekst in ((1, "Bordletter"), (2, "Bold"), (3, "Bordletter-Bold-1"), (4, "Bordletter Bold"), (5, "Version 1.0"), (6, "Bordletter-Bold")):
    n.setName(tekst, wat, 3, 1, 0x409)
doel = os.path.normpath(os.path.join(uit, "Bordletter-Bold.ttf"))
f.save(doel)
print(doel, os.path.getsize(sys.argv[1]), "->", os.path.getsize(doel), "B")
t = lichtjes.tabel(TTFont(doel))                           # de nummers horen bij precies dit bestand
with open(os.path.join(uit, "lichtjes.json"), "w") as b:
    b.write(lichtjes.tekst(t))
print(len(t), "letters met lichtjes, in", sum(map(len, t.values())), "vormen")
