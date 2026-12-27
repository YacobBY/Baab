# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de goudsmid staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/goudsmid/goudsmid.json na (test_goudsmid.gd vergelijkt ze).
##
## Links het water (tot kolom 86), rechts de winkel. Van boven naar beneden; op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 62      de lucht
##   62 tot 100    het zonnescherm van de winkel; links in de verte de toren
##   100 tot 140   het bord. Alles wat het kind leest of aantikt hangt hieronder
##   142 tot 178   de plank met de lepels, de knopen en het kroontje; rechts de klok
##   176 tot 226   op de tafel: de lamp, de bal, de toeter en de drie belletjes
##   226 tot 263   het grote kaartje, voor de tafel; links Dana en de bootjes die binnen zijn
##   264 tot 318   de stenen: links het halve bordje, in het midden Stip en jij, rechts de goudsmid met zijn gat

const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const EINDER := 118                    ## hier begint de zee ...
const KADE := 264                      ## ... en hier houdt ze op: daaronder liggen de stenen
const KANT := 86                       ## rechts van deze kolom staat de winkel
const TOREN := Vector2i(66, 125)
const DOEK := 62                       ## het zonnescherm hangt van deze rij ...
const FRANJE := 92                     ## ... tot hier, en dan komt de geschulpte rand
const BORD := Rect2i(121, 99, 78, 40)
const HOUT := Rect2i(127, 105, 66, 28)     ## het lege hout daarin
const STREEPJE := Vector2i(140, 109)   ## het losse streepje boven Baa, de laatste letter
const SCHAP := 173                     ## de plank: hierop staan de lepels, de knopen en het kroontje
const LEPELS := Vector2i(113, 173)
const KNOPEN := Vector2i(150, 173)
const KROON := Vector2i(187, 173)
const KLOK := Vector2i(236, 157)       ## het midden
const TOP := 215                       ## de achterkant van het tafelblad ...
const BLAD := 222                      ## ... hierop staat alles ...
const RAND := 226                      ## ... en hier begint het kleed dat ervoor hangt
const TAFELVOET := 264
const LAMP := Vector2i(112, 222)
const BAL := Vector2i(149, 222)        ## de voet van zijn standaardje; zijn midden zit 14 hoger
const TOETER := Vector2i(182, 222)
const REK := Vector2i(236, 222)        ## het rekje van de belletjes
const BELLEN := [[214, 188, 16], [231, 188, 22], [253, 188, 28]]      ## waar ze hangen, en hoe hoog elk is
const KAART := Rect2i(98, 226, 98, 38)     ## het grote kaartje, met een touwtje aan de bal
const KAARTHOUT := Rect2i(102, 229, 90, 31)
const LADDER := Vector2i(208, 268)     ## de voet van het laddertje. Het staat tegen de rechterkant van het bord: daar begint het woord
const TREDEN := Rect2i(62, 243, 25, 22)      ## het trapje naar het water
const KRAB := Vector2i(75, 261)
const WAT := Vector2i(40, 304)         ## het halve bordje, en als ze samen zijn het hele: midden onder
const WATHOUT := Rect2i(11, 274, 58, 26)
const SCHEUR := 41                     ## daar loopt de scheur
const GAT := Vector2i(228, 292)        ## het gat in de vloer, en daar staat de goudsmid
const HOOPJE := Vector2i(240, 311)
const DANA := Vector2i(44, 212)        ## midden onder haar boog, op de waterlijn
const DANABAL := Vector2i(43, 147)     ## daar komt het lichtje van Dhaal
const LEPEL := Vector2i(184, 275)      ## daar blijft de lepel liggen
const POTJE := Vector2i(196, 306)
## Het spoor van de goudsmid: [x, y, half zo breed]. Het komt van rechts, gaat naar het gat, en gaat er ook weer weg.
const SPOOR := [[262, 272, 6.0], [248, 277, 6.6], [266, 300, 8.0], [214, 332, 10.0], [240, 344, 11.0], [262, 340, 9.0]]
