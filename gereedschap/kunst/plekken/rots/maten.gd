# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de rots staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/rots/rots.json na (test_rots.gd vergelijkt ze).
##
## De toren is die van op zee (plekken/zee/rots.gd), en dan 2,6 keer zo dichtbij: dezelfde rode en witte banden, dezelfde deur met een boog van stenen, hetzelfde bord erboven, en de trap die nu droog staat.
## Van achter naar voren. Op een staande tablet zie je rij 86 tot 318, op een telefoon rij 0 tot 324:
##   -120 tot 60   mist; de toren verdwijnt erin, met twee ramen
##   102 tot 142   het bord
##   148 tot 240   de deur
##   120 tot 214   links en rechts de zee in de mist, met een bootje aan elke kant
##   240 tot 268   de trap, en links en rechts daarvan rots
##   268 tot 360   nat zand: hier staan jij en Stip. Links een plas, rechts de boot met Baba erin, en daarachter een stuk van de walvis

const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const HART := 120                      ## het midden van de toren, de deur en de trap
const VOET := 240                      ## op deze rij staat de toren
const HALF := 68.0                     ## zo breed is de toren daar (de helft)
const BAND := 43                       ## zo hoog is een rode of een witte band
const DEUR := 30                       ## de deuropening is twee keer zo breed
const BOOG := 178                      ## hier begint de ronding van de deur
const BORD := Rect2i(84, 102, 72, 40)
const HOUT := Rect2i(89, 107, 62, 30)  ## het lege hout daarin
const RAMEN := [Vector2i(142, 78), Vector2i(100, 26)]      ## het midden van de vensterbank: onder en boven
const VLOED := 196                     ## zo hoog stond het water
const TREDEN := 4
const TREE := 7                        ## rijen per tree
const ZAND := 268                      ## hieronder ligt zand
const PLAS := Vector2i(30, 314)
const STEEN := Vector2i(66, 246)       ## een losse steen naast de trap: daar valt het zeewier op
const WIER := Vector2i(66, 206)        ## het zeewier hangt aan een haak in de muur
const BOOT := Vector2i(262, 304)       ## onder aan de kiel
const LANG := 120                      ## zo lang is de boot, zoals op de steiger
const BABA := Vector2i(234, 270)
const WALVIS := Vector2i(258, 246)
const NABIL := Vector2i(50, 268)
const TOUW := Vector2i(76, 212)        ## hier houdt hij het touw vast
const MAND := Vector2i(181, 259)
const WACHTER := Vector2i(114, 244)
const LAMPJE := Vector2i(146, 247)
const HOOP := Vector2i(118, 290)       ## de hoop zeewier van hoofdstukje 35
const TREEBORD := Vector2i(177, 266)
