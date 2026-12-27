# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht16.png + .json: de plaatjes van licht van hoofdstukje 27 en 28 (verhaal 6: de steiger, en op zee), 90 x 90, net zo gemaakt als die in licht.gd en licht8.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "ooievaar").
##   buiging   een slurf die een buiging maakt (sjoekran: dank je)      ooievaar   met rode poten en een lange snavel (laqlaq)      bootje   met een zeil (qaarib)      hart (qalb)      hond   zijn kop, met hangende oren (kalb)
##   touwrol   een rol touw die zich uitrolt (habl)      kistopen   een kist die opengaat (fataha: hij deed open)      oog ('ajn)      potenvast   twee poten die elkaar vasthouden (ma'a: met)      sleutel (miftaah)      walvis (hoet)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"buiging": [[12, 16, 4], [76, 66, 4], [80, 8, 3], [10, 74, 3]],
	"ooievaar": [[66, 18, 4], [78, 74, 4], [14, 50, 3], [28, 78, 2]],
	"bootje": [[12, 20, 4], [80, 24, 4], [8, 52, 3]],
	"hart": [[10, 18, 4], [80, 16, 4], [12, 72, 3], [78, 72, 3]],
	"hond": [[10, 14, 3], [80, 16, 4], [10, 80, 3], [80, 80, 3]],
	"touwrol": [[14, 16, 4], [78, 20, 4], [10, 60, 3]],
	"kistopen": [[45, 14, 4], [22, 14, 3], [68, 14, 3], [45, 30, 2]],
	"oog": [[12, 14, 4], [78, 14, 4], [45, 82, 3]],
	"potenvast": [[14, 20, 4], [76, 20, 4], [45, 12, 3], [45, 80, 3]],
	"sleutel": [[14, 74, 4], [78, 70, 4], [76, 14, 3]],
	"walvis": [[10, 26, 3], [60, 10, 4], [12, 82, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["buiging", "ooievaar", "bootje", "hart", "hond", "touwrol", "kistopen", "oog", "potenvast", "sleutel", "walvis"]
const STIPPEN := {
	"buiging": [[45, 28, 1.8]], "ooievaar": [[36, 17.5, 1.4]], "hond": [[34, 40, 2.4], [56, 40, 2.4]], "walvis": [[28, 56, 2.0]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))
static func _rond(x: float, y: float, r: float) -> Array: return Licht._boog(x, y, r, r, 0, 360)

## Een olifant van opzij die diep buigt: zijn kop laag, zijn oor, en zijn slurf in een nette krul.
static func buiging() -> Array:
	return [_k([[82, 38], [76, 24], [62, 16], [48, 16], [38, 22], [32, 32], [27, 44], [22, 58], [22, 70], [30, 78], [40, 76], [43, 67], [37, 62]]), _k([[48, 44], [41, 46], [36, 54], [32, 62], [33, 68], [36, 69]]),
		_k([[48, 44], [54, 50], [62, 52]]), _k([[54, 22], [66, 20], [76, 28], [78, 42], [70, 52], [60, 48], [54, 36], [54, 22]])]
static func buiging_vol() -> Array: return [_k([[59, 27], [66, 26], [72, 32], [73, 41], [68, 46], [62, 42], [59, 34], [59, 27]])]

## Een ooievaar van opzij, op een poot, met haar snavel recht vooruit.
static func ooievaar() -> Array:
	return [_k([[30, 14], [36, 10], [42, 13], [43, 20], [40, 28], [39, 36], [46, 40], [58, 41], [72, 46], [80, 52], [68, 56], [56, 60], [44, 58], [35, 50], [32, 38], [34, 27], [32, 20]]), _v([[31, 14], [7, 22], [32, 21]]),
		_v([[49, 60], [49, 86], [42, 86]]), _v([[57, 59], [61, 70], [49, 74]])]
static func ooievaar_vol() -> Array: return [_k([[48, 46], [60, 46], [78, 52], [66, 54], [54, 55], [47, 52], [48, 46]])]

static func bootje() -> Array:
	return [_k([[10, 60], [28, 64], [48, 64], [66, 62], [82, 54]]), _k([[10, 60], [13, 70], [20, 77], [45, 78], [66, 77], [76, 68], [82, 54]]), _v([[44, 63], [44, 8]]), _v([[22, 14], [68, 14]]), _k([[22, 14], [24, 32], [22, 48], [34, 45], [45, 47], [56, 45], [68, 48], [66, 32], [68, 14]]),
		_k([[4, 84], [14, 81], [24, 84], [34, 81], [44, 84], [54, 81], [64, 84], [74, 81], [84, 84]])]
static func bootje_vol() -> Array: return [_v([[25, 23], [65, 23], [65, 35], [25, 35]])]

static func _hart(s: float) -> Array: return _k([[45, 45 + 32 * s], [45 - 14 * s, 45 + 19 * s], [45 - 29 * s, 45 + 2 * s], [45 - 33 * s, 45 - 14 * s], [45 - 26 * s, 45 - 27 * s], [45 - 13 * s, 45 - 28 * s], [45, 45 - 16 * s], [45 + 13 * s, 45 - 28 * s], [45 + 26 * s, 45 - 27 * s], [45 + 33 * s, 45 - 14 * s], [45 + 29 * s, 45 + 2 * s], [45 + 14 * s, 45 + 19 * s], [45, 45 + 32 * s]])
static func hart() -> Array: return [_hart(1.0)]
static func hart_vol() -> Array: return [_hart(0.62)]

## De kop van een hondje, recht van voren, met zijn tong uit zijn bek.
static func hond() -> Array:
	return [_k([[27, 20], [36, 15], [45, 14], [54, 15], [63, 20]]), _k([[25, 34], [25, 48], [31, 62], [45, 69], [59, 62], [65, 48], [65, 34]]), _k([[27, 20], [16, 21], [10, 34], [10, 50], [16, 58], [23, 50], [26, 34], [27, 20]]), _k([[63, 20], [74, 21], [80, 34], [80, 50], [74, 58], [67, 50], [64, 34], [63, 20]]),
		_v([[45, 55], [45, 60]]), _k([[45, 60], [39, 64], [34, 61]]), _k([[45, 60], [51, 64], [56, 61]]), _k([[41, 68], [41, 76], [45, 80], [49, 76], [49, 68]])]
static func hond_vol() -> Array: return [Licht._boog(45, 51.5, 5.4, 3.8, 0, 360)]

## Een rol touw, schuin van voren, en het eind loopt er in een slinger uit.
static func touwrol() -> Array:
	return [Licht._boog(40, 36, 24, 9, 0, 360), Licht._boog(40, 36, 11, 3.6, 0, 360), Licht._boog(40, 45, 24, 9, 180, 360), Licht._boog(40, 54, 24, 9, 180, 360), _v([[16, 36], [16, 54]]), _v([[64, 36], [64, 54]]),
		_k([[63, 57], [70, 64], [66, 73], [54, 73], [44, 77], [48, 84], [60, 84], [72, 80], [82, 82]])]
static func touwrol_vol() -> Array: return [_k([[17, 47], [24, 52.5], [40, 55.5], [56, 52.5], [63, 47], [63, 52], [56, 58], [40, 61], [24, 58], [17, 52]])]

## Een kist met zijn deksel omhoog. Er komt licht uit.
static func kistopen() -> Array:
	return [_v([[12, 52], [78, 52], [78, 82], [12, 82], [12, 52]]), _k([[12, 52], [8, 40], [10, 28], [18, 22]]), _v([[18, 22], [72, 22]]), _k([[72, 22], [80, 28], [82, 40], [78, 52]]), _v([[24, 52], [24, 82]]), _v([[66, 52], [66, 82]]),
		_v([[45, 48], [45, 36]]), _v([[34, 48], [30, 38]]), _v([[56, 48], [60, 38]])]
static func kistopen_vol() -> Array: return [_v([[39, 57], [51, 57], [51, 69], [39, 69]])]

static func oog() -> Array:
	return [_k([[8, 46], [20, 33], [34, 26], [45, 25], [56, 26], [70, 33], [82, 46]]), _k([[8, 46], [20, 58], [34, 65], [45, 66], [56, 65], [70, 58], [82, 46]]), _rond(45, 46, 15), _v([[24, 27], [19, 18]]), _v([[37, 22], [35, 12]]), _v([[53, 22], [55, 12]]), _v([[66, 27], [71, 18]])]
static func oog_vol() -> Array: return [_rond(45, 46, 8)]

## Twee armen die van opzij komen, en in het midden houden de poten elkaar vast.
static func potenvast() -> Array:
	return [_k([[4, 42], [18, 38], [30, 34], [40, 32], [50, 34], [55, 40]]), _k([[4, 62], [18, 62], [28, 62], [36, 64]]), _k([[86, 42], [72, 40], [62, 38], [54, 39], [46, 42], [39, 47], [36, 53], [40, 57], [47, 54], [53, 51]]), _k([[86, 62], [74, 62], [64, 63], [56, 66], [46, 67], [36, 64], [30, 57]]),
		_k([[53, 51], [58, 55], [57, 60], [51, 61]]), _k([[47, 56], [51, 60], [49, 65]])]
static func potenvast_vol() -> Array: return [_hartje(45, 20, 7.0)]
static func _hartje(x: float, y: float, r: float) -> Array: return _hart(r / 33.0).map(func(q: Vector2) -> Vector2: return q - Vector2(45, 45) + Vector2(x, y))

static func sleutel() -> Array:
	return [_rond(27, 30, 18), _rond(27, 30, 8), _v([[38, 45], [68, 76]]), _v([[43, 40], [74, 71]]), _v([[68, 76], [74, 71]]), _v([[56, 64], [48, 72], [54, 78], [62, 70]])]
static func sleutel_vol() -> Array: return [_v([[41, 43], [71, 73], [69, 74], [39, 45]])]

## Een walvis van opzij, met zijn staart omhoog, en een straal.
static func walvis() -> Array:
	return [_k([[10, 60], [12, 46], [24, 37], [40, 36], [54, 42], [66, 48], [74, 44], [76, 34]]), _k([[76, 34], [68, 30], [64, 22]]), _k([[64, 22], [73, 22], [78, 28], [84, 21], [87, 25]]), _k([[87, 25], [86, 32], [80, 36], [80, 48], [72, 62], [56, 71], [36, 73], [18, 70], [10, 60]]), _k([[10, 60], [22, 62], [32, 60]]),
		_k([[33, 32], [33, 22], [26, 16], [20, 20]]), _k([[33, 22], [40, 16], [46, 20]])]
static func walvis_vol() -> Array: return [_k([[20, 67], [34, 68], [50, 66], [62, 60], [54, 68], [36, 71], [20, 67]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht16.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht16.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht16.json", {"platen": at[1]})
