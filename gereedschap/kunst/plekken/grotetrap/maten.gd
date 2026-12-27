# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat bij de grote trap, in pixels van de plek (270 x 360). Verschuif je hier iets, kijk dan ook na of spel/plekken/grotetrap/grotetrap.json nog klopt (test_grotetrap.gd).
const EINDER := 140                    ## de rij waar de zee ophoudt; links verdwijnt ze achter de daken
const VLOER := 294                     ## hier begint het pleintje
const MIDDEN := 135                    ## alles hieronder is om deze kolom heen gespiegeld: links en rechts een trap
# het blok met de deur
const BLOK := Rect2i(91, 141, 88, 153)
const KROON := 8                       ## zo hoog is de rand van stenen bovenop
const DEUR := Rect2i(97, 188, 76, 106) ## de hele boekdeur, met de rug rechts
const RUG := 13                        ## zo breed is die rug
const GAT := Rect2i(101, 190, 59, 104) ## de opening, als ze openstaat
const LUIKJE := Rect2i(114, 204, 30, 14)      ## het gat van het luikje
const BORD := [135, 166, 57, 28]       ## het bord van de deur: midden, en van binnen zo breed en hoog
const LINT := Vector2i(110, 291)       ## hier komt het leeslint onder de deur vandaan
# de wijzer
const WIJZER := Vector2i(32, 316)      ## de voet van de paal
const PIJL := Vector2i(32, 211)        ## hier draait de pijl; de haan staat erop
const WIJZERBORD := [32, 240, 51, 28]
const RONDBORD := [32, 281, 34, 38]
const KAR := Vector2i(237, 314)        ## midden onder, waar de wielen de grond raken; verder naar rechts valt het doek uit beeld
const TOREN := Vector2i(135, 142)      ## zijn voet; het onderste stuk zit achter het blok
const MAAN := Vector2(43, 122)
const MAAN_R := 24.0
