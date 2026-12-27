# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles voor de bakker staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/bakker/bakker.json na (test_bakker.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 74      de lucht, de schoorsteen en zijn rook
##   66 tot 78     de dakrand; rechts is de gevel op, en daar zie je de zee met de toren
##   98 tot 148    de haak boven de deur, en het luik als het open staat
##   126 tot 206   de opening: de bakker, van voren achter het blad, of slapend erop
##   172 tot 219   wat er op de toonbank staat: het bord of het brood met de vlag, en de zak meel
##   219 tot 258   de voorkant van de toonbank
##   262 tot 318   vooraan: Stip, jij, en rechts Nabil

const NUL := Vector2i(135, 258)        ## de pixel van voxel (0, 0, 0)
const DAK := 66                        ## de bovenkant van de dakrand
const GEVEL := 214                     ## tot deze kolom loopt het huis
const EINDER := 150                    ## de zee, rechts
const MUUR := 176                      ## de bovenkant van het lage muurtje daar
const PIJP := Rect2i(148, 51, 28, 17)  ## de schoorsteen: laag, want op een korte telefoon begint het beeld bij rij 24, en de rook moet te zien zijn
const GROND := 258                     ## op deze rij staan de gevel en de toonbank
const OPENING := Rect2i(82, 126, 120, 80)
const PLANK := 134                     ## de plank bovenin de opening, waar het bolletje deeg vanaf rolt
const ACHTERPLANK := 156               ## en die achterin, met de broden
const TOP := 206                       ## de achterrand van het blad van de toonbank
const BLAD := 213                      ## hierop staat alles wat op de toonbank staat
const RAND := 219                      ## de voorkant van het blad
const BANK := Vector2i(72, 236)        ## van deze kolom tot deze
const BAKKER := Vector2i(166, 206)     ## van voren, achter het blad
const SLAAPT := Vector2i(166, 213)     ## en van opzij, erop
const BORD := Vector2i(110, 213)       ## het bord van de bakker op de toonbank ...
const HAAK := Vector2i(39, 100)        ## ... en later aan de haak
const HANGT := Vector2i(39, 150)       ## dan is dit zijn voetpunt
const HOUT := Vector2i(46, 34)         ## het lege hout in dat bord
const LIJST := 4                       ## de lijst eromheen
const DEUR := Rect2i(11, 156, 56, 102)
const BROOD := Vector2i(106, 214)
const VLAG := Rect2i(88, 158, 44, 31)  ## het lege doek van het vlaggetje
const MEEL := Vector2i(218, 214)
const MAND := Vector2i(168, 272)
const TOREN := Vector2i(244, 174)
const BOL := Vector2i(192, 134)        ## hier ligt het bolletje deeg, op de plank
const KOP := Vector2i(167, 152)        ## en hier komt het neer: op haar kop, waar het lichtje van Chaa hoort (kern/dieren/bakker@slaap.gd)
