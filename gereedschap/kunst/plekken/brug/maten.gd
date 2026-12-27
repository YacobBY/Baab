# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de brug staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/brug/brug.json na (test_brug.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 92      de ochtendlucht
##   94 tot 122    links de top van de berg, met de bel aan zijn balk; in het midden de balk van de poort
##   122 tot 206   de berg, met zijn pad; rechts daarvan de brug die rechtop staat, met het bord ervoor
##   206 tot 244   de overkant: gras, een pad, en plaats voor de hoopjes
##   244 tot 284   het water, diep beneden. Ligt de brug, dan ligt hij hieroverheen
##   284 tot 360   het eind van de stad: hier staan jij en Stip
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const TOP := Vector2i(78, 122)         ## de top van de berg, onder de bel
const HAAK := Vector2(78, 98)          ## hier draait de bel, heel in de verte
const VOET := 206                      ## hier houdt de berg op en begint het gras van de overkant
const OEVER := 238                     ## de rand van de overkant
const DIEP := 246                      ## hier begint het water
const KADE := 284                      ## de rand van de stad
const PADVOET := Vector2i(104, 210)    ## hier begint het pad de berg op

const POORT := [125, 225]              ## het midden van de twee palen
const BALK := 117                      ## de balk erboven
const SCHARNIER := 236                 ## op deze rij zit de brug vast
const HALF := 41                       ## zo breed is hij daar aan elke kant
const HART := 175
const LANG := 108                      ## zo hoog staat hij rechtop
const PLAT := 48                       ## en zo diep ligt hij
const HOUT := Rect2i(142, 134, 66, 28) ## het lege hout van zijn bord

const HOOP := Vector2i(36, 230)        ## het hoopje waar Rana op staat
const HOOPBORD := Rect2i(56, 188, 50, 24)
const HOOPBORD_SCHEEF := 0.14
const PADBORD := Rect2i(65, 184, 50, 24)
const HOOPJES := [Vector2i(66, 233), Vector2i(98, 237)]
const MAND := Vector2i(30, 313)
const PAAL := Vector2i(249, 306)
const VIS := Vector2i(70, 266)
