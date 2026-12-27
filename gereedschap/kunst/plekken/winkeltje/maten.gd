# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in het winkeltje staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/winkeltje/winkeltje.json na (test_winkeltje.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 88      de lucht, en het doek van strepen dat schaduw geeft
##   90 tot 126    het bord van het winkeltje, en rechts het raam: daar zie je het strand
##   126 tot 166   vijf potten op een plank
##   168 tot 220   de wasbeer, en wat er op de toonbank staat: de emmer, de ijskar, de toeter, de knikkerbaan
##   214 tot 266   de toonbank
##   280 tot 318   vooraan: links de krukken van de beer, in het midden Stip en jij, rechts plaats voor het grote ijsje

const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const DOEK := 34                       ## het doek hangt van deze rij ...
const FRANJE := 78                     ## ... tot hier, en dan komt de geschulpte rand
const TOP := 214                       ## de achterkant van het blad van de toonbank: wat erachter staat zie je tot hier
const BLAD := 219                      ## hierop staat alles wat op de toonbank staat
const RAND := 224                      ## de voorkant van het blad
const GROND := 265                     ## op deze rij staat de toonbank
const WASBEER := Vector2i(72, 216)
const BORD := Rect2i(76, 88, 74, 36)
const HOUT := Rect2i(82, 94, 62, 24)       ## het lege hout daarin
const RAAM := Rect2i(231, 86, 37, 42)
const SCHAP := 162                     ## de plank waar de potten op staan
const POTTEN := {"kersen": [20, 36], "olijven": [62, 40], "suiker": [105, 38], "banaan": [146, 36], "amandel": [186, 36]}      ## het midden, en hoe breed
const VOOR := {"banaan": Vector2i(111, 222), "amandel": Vector2i(155, 222)}      ## twee potten vooraan op de toonbank. Alleen bananen? Dan komt er maar een: Winkeltje.SMAKEN
const EMMER := Vector2i(26, 219)
const KAR := Vector2i(132, 219)
const KARBORD := Rect2i(103, 184, 58, 26)      ## het lege hout op de ijskar
const TOETER := Vector2i(183, 219)
const PLANK := Rect2i(210, 134, 58, 82)        ## de knikkerbaan, schuin tegen de muur
const BAAN := Vector2(226, 180)        ## waar (0, 0) van de letter Raa ligt ...
const S := 0.4                         ## ... en zoveel kunstpixels is een letterhonderdste
const ZAYNBORD := Rect2i(214, 141, 26, 24)      ## een bordje op de plank, naast Zayn
const PAN := Vector2i(219, 221)
const LEITJE := Rect2i(178, 226, 40, 30)
const KRUK := Vector2i(64, 313)
const KRUK2 := Vector2i(25, 313)
const ZIT := 33                        ## zo hoog is de zitting van een kruk
const STAPEL := Vector2i(20, 270)      ## daar stond de tweede kruk eerst, met nog een erop
const KRUKBORD := Rect2i(49, 286, 30, 23)
const GROOT := Vector2i(235, 316)      ## het grote ijsje, voor de toonbank
const JOUW := Vector2i(191, 319)

## Twintig kleine ijsjes: [x, y, hoeveel rijen dichterbij het telt]. Van achter naar voren, en het laatste staat op jouw hoofd (staplek speler).
const IJSJES := [[86, 89, 3], [139, 89, 3], [20, 129, 4], [62, 129, 4], [207, 163, 80], [188, 288, 0], [186, 129, 4], [230, 134, 140], [257, 134, 140], [98, 224, 54], [172, 224, 54], [46, 224, 54], [204, 226, 54], [8, 225, 54], [64, 281, 40], [218, 287, 0], [246, 292, 0], [232, 309, 0], [198, 306, 0], [158, 272, 60]]
