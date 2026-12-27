# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht8.png + .json: de plaatjes van licht van het winkeltje (verhaal 4), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "bolletjes").
##   bolletjes   een hele berg kleine bolletjes ijs in een bakje (kathier: veel)      grootijs   een heel groot ijsje: drie bollen in een schaal (kabier: groot)
##   beer        zijn kop, met ronde oren (doebb)                                      bananen amandelen kersen olijven suiker   wat er in de potten zit
##   kraampje    een kraampje met een gestreept doek, en de wasbeer erachter (doekkaan)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"bolletjes": [[10, 20, 4], [80, 18, 4], [82, 48, 3], [8, 46, 3], [68, 6, 2]],
	"grootijs": [[9, 22, 4], [82, 30, 4], [10, 70, 3], [80, 72, 3]],
	"beer": [[8, 50, 3], [82, 52, 4], [45, 7, 3], [12, 78, 3], [78, 80, 2]],
	"bananen": [[12, 20, 4], [80, 72, 4], [74, 12, 3], [10, 66, 3]],
	"amandelen": [[12, 16, 4], [80, 22, 4], [10, 76, 3], [82, 74, 3]],
	"kersen": [[14, 20, 4], [80, 34, 4], [8, 56, 3], [48, 84, 2]],
	"olijven": [[12, 72, 4], [80, 70, 4], [10, 16, 3], [46, 82, 2]],
	"suiker": [[12, 16, 4], [80, 20, 4], [10, 66, 3], [80, 74, 3]],
	"kraampje": [[8, 48, 3], [83, 50, 3], [45, 5, 3]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["bolletjes", "grootijs", "beer", "bananen", "amandelen", "kersen", "olijven", "suiker", "kraampje"]
const STIPPEN := {
	"beer": [[34, 44, 1.8], [56, 44, 1.8]],
	"kraampje": [[40.5, 49, 1.0], [49.5, 49, 1.0]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))
static func _rond(x: float, y: float, r: float) -> Array: return Licht._boog(x, y, r, r, 0, 360)
static func _om(l: Array, waar: Vector2, hoek: float) -> Array: return l.map(func(q: Vector2) -> Vector2: return waar + q.rotated(hoek))

const BERG := [[45, 18], [37, 29], [53, 29], [29, 40], [45, 40], [61, 40], [21, 51], [37, 51], [53, 51], [69, 51]]
static func bolletjes() -> Array: return BERG.map(func(q: Array) -> Array: return _rond(q[0], q[1], 7.0)) + [_v([[10, 61], [80, 61]]), _v([[13, 61], [23, 82], [67, 82], [77, 61]]), _v([[34, 66], [36, 78]]), _v([[45, 66], [45, 78]]), _v([[56, 66], [54, 78]])]
static func bolletjes_vol() -> Array: return BERG.map(func(q: Array) -> Array: return _rond(q[0], q[1], 3.6))

static func grootijs() -> Array: return [_rond(45, 24, 17), Licht._boog(28, 48, 17, 17, 62, 330), Licht._boog(62, 48, 17, 17, 210, 478), _v([[8, 62], [82, 62]]), _k([[10, 62], [16, 72], [30, 77], [45, 78], [60, 77], [74, 72], [80, 62]]), _v([[45, 78], [45, 83]]), _v([[32, 83.5], [58, 83.5]])]
static func grootijs_vol() -> Array: return [_rond(45, 24, 11.5), _rond(28, 47, 10.5), _rond(62, 47, 10.5)]

## De kop van de beer: breed, met kleine ronde oren, een lichte snuit, en zware oogleden.
static func beer() -> Array:
	return [_k([[24, 26], [15, 38], [13, 52], [20, 67], [34, 76], [45, 77], [56, 76], [70, 67], [77, 52], [75, 38], [66, 26]]), _k([[34, 20], [45, 18], [56, 20]]),
		Licht._boog(24, 21, 10.5, 10.5, 12, 252), Licht._boog(66, 21, 10.5, 10.5, -72, 168),
		_k([[29, 40], [34, 38], [39, 41]]), _k([[51, 41], [56, 38], [61, 40]]), Licht._boog(45, 60, 15, 11.5, 0, 360),
		_v([[45, 58], [45, 63]]), _k([[45, 63], [41, 66], [37, 65]]), _k([[45, 63], [49, 66], [53, 65]])]
static func beer_vol() -> Array: return [Licht._boog(45, 55, 5.6, 3.8, 0, 360), _rond(24, 21, 4.6), _rond(66, 21, 4.6)]

## Een tros van drie bananen, aan een kort steeltje.
static func bananen() -> Array:
	return [_k([[40, 16], [30, 30], [22, 48], [22, 64], [28, 74], [34, 70], [34, 56], [40, 40], [49, 26]]), _k([[34, 56], [38, 68], [46, 78], [54, 76], [54, 66], [50, 50], [51, 38], [54, 25]]), _k([[54, 66], [62, 73], [72, 72], [76, 65], [70, 56], [62, 42], [58, 24]]),
		_v([[38, 17], [42, 7], [54, 6], [59, 24]])]
static func bananen_vol() -> Array: return [_v([[40, 16], [43, 8], [53, 7], [57, 22], [50, 25]]), _k([[33, 34], [27, 48], [26, 62], [29, 66], [30, 55], [35, 42], [33, 34]]), _k([[45, 45], [43, 58], [48, 70], [50, 68], [47, 56], [45, 45]]), _k([[57, 42], [61, 54], [69, 64], [70, 62], [64, 52], [57, 42]])]

const AMANDEL := [[0, -21], [8, -10], [12, 3], [9, 14], [0, 19], [-9, 14], [-12, 3], [-8, -10], [0, -21]]
const HAND := [[27, 36, -0.5], [63, 38, 0.45], [45, 64, 1.75]]
static func amandelen() -> Array:
	var uit: Array = []
	for q: Array in HAND: for l: Array in [_k(AMANDEL), _k([[-3.5, -9], [-5, 2], [-3.5, 12]]), _k([[3.5, -9], [5, 2], [3.5, 12]])]: uit.append(_om(l, Vector2(q[0], q[1]), q[2]))
	return uit
static func amandelen_vol() -> Array: return HAND.map(func(q: Array) -> Array: return _om(_k([[0, -13], [2, 0], [0, 13], [-2, 0], [0, -13]]), Vector2(q[0], q[1]), q[2]))

static func kersen() -> Array: return [_rond(27, 62, 15), _rond(61, 66, 15), _k([[28, 47], [32, 32], [42, 20], [52, 13]]), _k([[60, 51], [60, 36], [56, 23], [52, 13]]), _k([[52, 13], [62, 6], [76, 8], [82, 18], [70, 23], [58, 20], [52, 13]])]
static func kersen_vol() -> Array: return [_rond(27, 62, 10), _rond(61, 66, 10)]

static func olijven() -> Array:
	return [Licht._boog(29, 54, 13, 16, 0, 360), Licht._boog(62, 50, 13, 16, 0, 360), _k([[14, 26], [30, 24], [48, 20], [66, 12]]), _v([[31, 24], [29, 38]]), _v([[58, 16], [62, 34]]),
		_k([[40, 22], [38, 12], [44, 5], [50, 11], [46, 20]]), _k([[66, 12], [74, 6], [84, 8], [80, 16], [66, 12]]), _k([[14, 26], [10, 34], [14, 42], [19, 35], [14, 26]])]
static func olijven_vol() -> Array: return [Licht._boog(29, 55, 8, 11, 0, 360), Licht._boog(62, 51, 8, 11, 0, 360)]

## Drie suikerklontjes, schuin gezien: twee onder en een erop.
static func _klont(x: float, y: float) -> Array: return [_v([[x, y - 14], [x + 16, y - 7], [x, y], [x - 16, y - 7], [x, y - 14]]), _v([[x - 16, y - 7], [x - 16, y + 9], [x, y + 17], [x + 16, y + 9], [x + 16, y - 7]]), _v([[x, y], [x, y + 17]])]
static func suiker() -> Array: return _klont(27, 58) + _klont(63, 58) + _klont(45, 25)
static func suiker_vol() -> Array: return [[27, 58], [63, 58], [45, 25]].map(func(q: Array) -> Array: return _v([[q[0], q[1] - 11], [q[0] + 10, q[1] - 7], [q[0], q[1] - 3], [q[0] - 10, q[1] - 7]]))

## Het winkeltje: een doek met banen en schulpen, twee palen, een toonbank, en de kop van de wasbeer erachter, met haar masker van licht.
static func kraampje() -> Array:
	var uit: Array = [_v([[20, 12], [70, 12], [80, 30], [10, 30], [20, 12]]), _v([[16, 38], [16, 62]]), _v([[74, 38], [74, 62]]), _v([[8, 62], [82, 62], [82, 68], [8, 68], [8, 62]]), _v([[13, 68], [13, 85], [77, 85], [77, 68]]),
		_k([[34, 62], [31, 54], [33, 45], [40, 42], [45, 42], [50, 42], [57, 45], [59, 54], [56, 62]]), _v([[34, 45], [33, 37], [40, 42]]), _v([[56, 45], [57, 37], [50, 42]])]
	for i in 5: uit.append(Licht._boog(17 + i * 14, 30, 7, 6, 180, 360))
	for i in range(1, 5): uit.append(_v([[20 + i * 10, 12], [10 + i * 14, 30]]))
	return uit
static func kraampje_vol() -> Array:
	var uit: Array = [Licht._boog(45, 55.5, 2.6, 1.8, 0, 360)]
	for i in [1, 3]: uit.append(_v([[21.5 + i * 10, 14], [28.5 + i * 10, 14], [22 + i * 14, 28], [12 + i * 14, 28]]))
	return uit

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht8.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht8.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht8.json", {"platen": at[1]})
