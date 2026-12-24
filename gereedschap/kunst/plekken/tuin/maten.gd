# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in de tuin staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/tuin/tuin.json na (test_tuin.gd vergelijkt ze).
##
## Op een staande tablet zie je maar 232 rijen: van 88 tot 320. Alles waar het verhaal iets mee doet staat daar dus tussen, in lagen boven elkaar:
##   96 tot 184   de boom, de planten tegen de muur, de deur
##   184 tot 202  het hekje met de bordjes
##   204 tot 234  het bord van het bloembed        236 tot 266  de drie koppen tussen de bloemen
##   290 tot 318  hier staat iedereen: wie klein is mag voor het bed staan, wie groot is ernaast

const GROND := 196                     ## hier begint het gras: onder aan de muur
const MUUR := 130                      ## de bovenkant van de muur
const TOREN := Vector2i(146, 172)      ## ver weg: alleen zijn top komt boven de muur uit
const STOK := {"1": 213, "2": 176, "3": 139, "4": 102}      ## de vier stokjes, van de tuindeur af. Een letter hangt links aan zijn stokje, als een vlag: van 35 links tot 2 rechts ervan
const VOET := 183                      ## hier staat een stokje in de aarde; het is 42 hoog
const HEK := Vector2i(144, 202)        ## het hekje loopt van 66 tot 224
const GLAS := Vector2i(220, 186)       ## jouw glas thee, op de laatste paal van het hekje
const KLEINTJE := Vector2i(111, 190)   ## en naast het laatste stokje gaat het kleintje van Waaw zitten
const STOK_LOS := Vector2i(219, 262)   ## het lege stokje naast het bloembed
const BOOM := Vector2i(26, 262)
const BOOMBORD := Vector2i(26, 264)
const REGENTON := Vector2i(19, 306)
const KLIMOP := Vector2i(62, 252)      ## het paadje erin is 30 breed
const BED := Vector2i(136, 284)        ## het bloembed, van 88 tot 184
const BEDBORD := Vector2i(136, 252)
const KOPPEN := {"rood": 102, "geel": 136, "blauw": 170}      ## de drie bloemen met een strik, en later de koppen
const KOPVOET := 268
const KRUIWAGEN := Vector2i(252, 252)
const VLINDER := Vector2i(238, 276)    ## hier fladdert er een boven het gras
const GEEL_BLAD := Vector2i(56, 150)   ## hier laat een blad los uit de boom
const BLOEMBLAD := Vector2i(93, 250)   ## en hier een bloemblaadje uit het bed
