# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht7.png + .json: de plaatjes van licht van het hutje van de beer (verhaal 4), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "uil").
##   uil         bij boem: een uil met heel grote ogen
##   knoflook    bij thoem: een bol, met zijn teentjes
##   kussen      bij nawm: een kussen, met een maantje erboven
## (Bij jawm hoort "zon": die is er al.)
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"uil": [[10, 14, 3], [80, 16, 4], [8, 62, 4], [82, 66, 3]],
	"knoflook": [[13, 34, 4], [76, 26, 3], [80, 74, 4], [10, 78, 2]],
	"kussen": [[16, 20, 4], [74, 12, 3], [80, 30, 2], [30, 8, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["uil", "knoflook", "kussen"]
## Volle stippen: een oog. [x, y, straal]
const STIPPEN := {"uil": [[34.5, 34.0, 3.6], [55.5, 34.0, 3.6]]}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Rond, met twee pluimen, grote kringen om zijn ogen, en veertjes op zijn buik. Hij zit op een takje.
static func uil() -> Array:
	return [_k([[24, 22], [19, 34], [18, 50], [21, 64], [30, 75], [45, 79], [60, 75], [69, 64], [72, 50], [71, 34], [66, 22]]),
		_v([[24, 22], [19, 8], [34, 16]]), _v([[66, 22], [71, 8], [56, 16]]), _k([[34, 16], [45, 18], [56, 16]]),
		Licht._boog(34.5, 34, 10.4, 10.4, 0, 360), Licht._boog(55.5, 34, 10.4, 10.4, 0, 360),
		_k([[22, 48], [27, 58], [28, 70]]), _k([[68, 48], [63, 58], [62, 70]]),
		_k([[36, 55], [39, 58], [42, 55]]), _k([[48, 55], [51, 58], [54, 55]]), _k([[42, 63], [45, 66], [48, 63]]),
		_v([[12, 84], [78, 84]])]
static func uil_vol() -> Array: return [_v([[41, 42], [49, 42], [45, 51]])]

## Een bol met een spits topje: het middelste teentje is helemaal van licht.
static func knoflook() -> Array:
	return [_k([[42, 6], [41, 16], [36, 25], [23, 36], [15, 51], [17, 66], [29, 77], [45, 80], [61, 77], [73, 66], [75, 51], [67, 36], [54, 25], [49, 16], [50, 5]]),
		_k([[38, 25], [28, 41], [26, 58], [32, 74]]), _k([[52, 25], [62, 41], [64, 58], [58, 74]]),
		_v([[42, 6], [50, 5]]), _k([[36, 84], [39, 81]]), _k([[45, 86], [45, 81]]), _k([[54, 84], [51, 81]])]
static func knoflook_vol() -> Array: return [_k([[45, 26], [38, 40], [36, 56], [40, 70], [45, 73], [50, 70], [54, 56], [52, 40], [45, 26]])]

## Een dik kussen met een deuk waar een hoofd lag, en erboven een maantje van licht.
static func kussen() -> Array:
	return [_k([[12, 54], [24, 49], [36, 47], [45, 49], [54, 47], [66, 49], [78, 54]]), _k([[78, 54], [82, 62], [82, 72], [78, 80]]), _k([[78, 80], [62, 85], [45, 86], [28, 85], [12, 80]]), _k([[12, 80], [8, 72], [8, 62], [12, 54]]),
		_v([[12, 54], [7, 49]]), _v([[78, 54], [83, 49]]), _v([[78, 80], [84, 85]]), _v([[12, 80], [6, 85]]),
		_k([[33, 60], [45, 65], [57, 60]]), _k([[20, 60], [24, 65]]), _k([[70, 60], [66, 65]])]
static func kussen_vol() -> Array:
	return [Licht._boog(45, 22, 15, 15, 60, 300) + Licht._krom([Vector2(52.5, 9.0), Vector2(46.5, 14.5), Vector2(44, 22), Vector2(46.5, 29.5), Vector2(52.5, 35.0)].map(func(q: Vector2) -> Vector2: return Vector2(q.x, 44.0 - q.y)))]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht7.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht7.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht7.json", {"platen": at[1]})
