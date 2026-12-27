# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in de bakkerij staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/bakkerij/bakkerij.json na (test_bakkerij.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 84      de balken van het dak, en links de schoorsteen van de oven
##   87 tot 119    het bord boven het raam
##   122 tot 150   het raam, met de plank waar de broden op staan
##   154 tot 216   de bakker, achter haar tafel
##   216 tot 270   het blad van de tafel: de lap deeg, de bakplaat, het brood met het vlaggetje
##   222 tot 266   Nabil, in de kist
##   266 tot 312   de kist, met het halve bord; links de zak meel, in het midden Stip en jij

const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const GROND := 248                     ## op deze rij houdt de wand op
const OVEN := Rect2i(0, 128, 78, 130)  ## het gemetselde blok
const MOND := Vector2(37, 190)         ## het midden van de ronde mond ...
const MONDR := 24.0                    ## ... en hoe ver hij open is
const MONDVOET := 208                  ## onder deze rij is de mond recht
const SCHEP := Vector2i(74, 262)
const BORD := Rect2i(111, 87, 82, 32)
const HOUT := Rect2i(116, 92, 72, 22)  ## het lege hout daarin
const RAAM := Rect2i(84, 122, 138, 28) ## de opening
const PLANK := 150                     ## hier staan de broden op
const BRODEN := [206, 170, 134, 98]    ## van rechts naar links, zo lees je ze
const DEUR := Rect2i(230, 122, 38, 124)
const TAFEL := Rect2i(82, 216, 106, 54)        ## het blad, van achterrand tot voorkant
const TAFELVOET := 286
const BAKKER := Vector2i(108, 216)
const LAP := Vector2i(107, 246)        ## de lap deeg, met de rol ervoor
const PLAAT := Rect2i(131, 230, 55, 28)        ## de bakplaat
const POTJE := Vector2i(180, 230)
const BROOD := Vector2i(153, 226)      ## het halve brood, met het vlaggetje erin
const VLAG := Rect2i(142, 172, 40, 25) ## het doek van het vlaggetje
const ROL := Vector2i(166, 250)        ## het sliertje deeg dat een rond broodje wordt
const KIST := Rect2i(192, 266, 76, 46) ## de voorkant; de bovenkant is de rand waar Nabil overheen hangt
const KISTBORD := Rect2i(200, 273, 60, 32)
const KISTHOUT := Rect2i(204, 277, 48, 24)     ## het lege hout; rechts is er een stuk af
const ZAK := Vector2i(28, 306)
const PET := Vector2i(246, 218)        ## daar zweeft hij, boven de kop van Nabil
