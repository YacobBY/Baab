# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles boven op de berg staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/berg/berg.json na (test_berg.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 112     de lucht. Op rij 96 de balk, over de hele breedte: links het bord, in het midden de bel, rechts het touw
##   112 tot 154   de zee, met de toren
##   154 tot 262   de stad van boven: het winkeltje van de goudsmid aan het water, het plein met de fontein, de markt
##   262 tot 360   de top van de berg: hier staan jij en Stip
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const EINDER := 112
const KADE := 154
const RAND := 260                      ## hier begint het gras van de bergtop
const BALK := 95
const PALEN := [9, 261]
const PAALVOET := 274
const HAAK := Vector2i(126, 106)       ## hier hangt de bel
const BEL := 0.6                       ## zo groot is hij, naast die van dichtbij (plekken/brug/groot.gd)
const TOUW := Vector2i(214, 104)
const TOUWEIND := 268
const HOUT := Rect2i(20, 116, 62, 28)  ## het lege hout van het bord
const HOOP := Vector2i(66, 308)
const TOREN := Vector2i(182, 150)

const WINKEL := Vector2i(48, 174)      ## het winkeltje van de goudsmid: midden onder
const FONTEIN := Vector2(122, 201)
const BAKKER := Vector2i(161, 210)
const PIJP := Vector2(168, 189)        ## zijn schoorsteen

## Het spoor van hoopjes: van het winkeltje aan het water, om de fontein, over de markt, en over de onderste straat weer terug.
const SPOOR := [[48, 180], [62, 187], [84, 188], [97, 195], [104, 207], [122, 214], [143, 213], [160, 220], [178, 229], [204, 219], [228, 227], [242, 236], [230, 247], [190, 247], [130, 248], [70, 247], [36, 246], [28, 236], [29, 212], [31, 194], [38, 183]]
## Waar mensen lopen als het brood klaar is: van alle kanten naar de bakker.
const LOPEN := [[[66, 186], [146, 187], [152, 200], [158, 212]], [[232, 187], [184, 187], [172, 194], [170, 213], [162, 213]], [[42, 217], [100, 217], [150, 218], [159, 213]], [[232, 245], [168, 244], [160, 236], [160, 214]], [[44, 245], [152, 244], [158, 234], [159, 214]]]
