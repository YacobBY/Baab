# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de zeepoort staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/zeepoort/zeepoort.json na (test_zeepoort.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 104     de lucht: grijsblauw, met een streep licht laag boven zee
##   104 tot 142   de zee, plat en grijs, met rechts de toren op zijn rots
##   100 tot 136   het bord, boven op de poort
##   142 tot 240   de muur van de haven, met in het midden de poort; onder de poort door klotst het water
##   240 tot 264   het plasje voor de poort
##   200 tot 286   links de kar van Nabil; rechts Baba op zijn krukje, met zijn glas thee
##   300 tot 318   hier staan jij en Stip

const EINDER := 104                    ## de rij waar de zee ophoudt
const MUUR := 142                      ## de bovenkant van de muur
const GROND := 240                     ## op deze rij staat de muur
const NUL := Vector2i(135, 252)        ## de pixel van voxel (0, 0, 0)
const HART := 140                      ## het midden van de poort
const HALF := 58                       ## haar opening is twee keer zo breed
const BOOG := 172                      ## hier begint de ronding
const TOP := 24                        ## en zo hoog is die in het midden: een lage, brede boog
const BLOK := Rect2i(70, 138, 140, 102)      ## de stenen om de poort heen, met de rand erbovenop
const BORD := Rect2i(104, 100, 72, 36)
const HOUT := Rect2i(109, 105, 62, 26)       ## het lege hout daarin
const TOREN := Vector2i(238, 128)
const PLAS := Vector2i(140, 240)
const BABA := Vector2i(211, 262)
const GLAS := Vector2i(254, 270)       ## het kistje waar zijn glas op staat
const KAR := Vector2i(38, 284)
const BAK := Rect2i(0, 252, 90, 8)     ## de laadvloer van de kar
const PALM := Vector2i(22, 252)
const PALM2 := Vector2i(44, 252)
const POT := Vector2i(65, 252)         ## de honingpot, op de kar
const POTHOUT := Rect2i(44, 228, 42, 26)      ## het lege hout van zijn bordje
const DADEL := Vector2i(49, 304)
const MOENIER := Vector2i(27, 303)      ## voor de kar, links van Stip
const SCHELPEN := [Vector2i(162, 261), Vector2i(184, 262), Vector2i(168, 274), Vector2i(191, 275)]      ## half in het water voor de poort, naast Nabil
const BOOT := Vector2i(150, 228)       ## de boot staat op een blok, op de steiger achter de poort
const ZEIL := Rect2i(108, 156, 80, 35)       ## het lege stuk zeil waar de twee woorden komen
