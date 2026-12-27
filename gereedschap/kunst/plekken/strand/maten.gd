# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles op het strand staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/strand/strand.json na (test_strand.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 108     de lucht
##   108 tot 190   de zee: twee bootjes die wachten, en dichterbij twee die liggen. Op een rots de toren, tussen de hokjes en de hut
##   104 tot 252   links de twee kleedhokjes, met het bord dat kan draaien erbovenop
##   156 tot 262   in het midden de hut van handdoeken. Valt ze om, dan is de zee erachter vrij: daar steekt Baba zijn teen in
##   114 tot 262   rechts achteraan de waslijn met haar bord, en daaronder het bord van de hut
##   300 tot 318   hier staan jij en Stip

const EINDER := 108                    ## de rij waar de zee begint
const KUST := 191                      ## en waar ze ophoudt
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const TOREN := Vector2i(116, 124)
const HOKJES := {"hij": Vector2i(29, 252), "zij": Vector2i(81, 252)}      ## 48 breed, met een lijn eromheen; ertussen precies genoeg voor twee vingers
const DEUR := Rect2i(-19, -66, 38, 66)       ## de opening, vanaf dat voetpunt; de onderste 13 rijen zijn de kier
const KIER := 13
const DEURBORD := Vector2i(0, -84)     ## het midden van het bordje erboven, vanaf dat voetpunt
const DEURHOUT := Vector2i(30, 28)
const DRAAIBORD := Rect2i(18, 102, 72, 39)      ## het bord op de hokjes
const DRAAIHOUT := Rect2i(23, 107, 62, 29)
const HUT := Vector2i(155, 262)
const TOP := 166                       ## hier kruisen de stokken van de hut
const LIJN := 118                      ## de waslijn
const PALEN := [205, 265]
const LIJNVOET := Vector2i(235, 198)
const WASBORD := Rect2i(208, 160, 56, 33)
const WASHOUT := Rect2i(212, 164, 48, 25)
const HUTBORD := Rect2i(205, 203, 62, 35)
const HUTHOUT := Rect2i(209, 207, 54, 27)
const HUTBORDVOET := Vector2i(236, 262)
const KRAB := Vector2i(22, 297)
const DANA := Vector2i(161, 189)       ## vlak voor Baba, tussen de twee bootjes: de hut ligt dan al om
const DANA_VER := Vector2i(168, 127)   ## en zo springt ze bij een tik op de zee: verder weg, boven alles uit
