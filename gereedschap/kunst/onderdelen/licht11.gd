# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht11.png + .json: de plaatjes van licht bij de brug en op de berg (verhaal 5), 90 x 90, net zo gemaakt als die in licht.gd en licht8.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "brug").
##   brug   een brug als een boog over het water (djisr)      berg   een berg met sneeuw en een pad, zo hoog dat zijn top bijna uit beeld valt (djabal)      bel   een bel die net geluid heeft (djaras)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"brug": [[12, 18, 4], [78, 14, 4], [45, 8, 3], [84, 38, 2]],
	"berg": [[12, 24, 4], [80, 30, 4], [10, 52, 2], [78, 10, 3]],
	"bel": [[45, 86, 2], [12, 80, 3], [79, 80, 3]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["brug", "berg", "bel"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## De boog van de weg, de boog eronder, en spijlen ertussen.
static func brug() -> Array:
	var uit: Array = [_k([[4, 58], [24, 44], [45, 39], [66, 44], [86, 58]]), _k([[6, 44], [25, 31], [45, 26], [65, 31], [84, 44]]), _k([[18, 66], [28, 54], [45, 49], [62, 54], [72, 66]]), _v([[4, 40], [4, 66], [18, 66]]), _v([[86, 40], [86, 66], [72, 66]])]
	for q: Array in [[17, 36.5, 48], [31, 29, 41.5], [45, 26, 39], [59, 29, 41.5], [73, 36.5, 48]]: uit.append(_v([[q[0], q[1]], [q[0], q[2]]]))
	uit.append(_k([[10, 77], [18, 73], [26, 77], [34, 73], [42, 77], [50, 73], [58, 77], [66, 73], [74, 77], [81, 74]]))
	return uit
static func brug_vol() -> Array: return [_k([[5, 59], [24, 45], [45, 40], [66, 45], [85, 59]]) + _k([[72, 64], [62, 53], [45, 48], [28, 53], [18, 64]])]

## Een hoge spitse berg, met een lagere ernaast.
static func berg() -> Array:
	return [_v([[3, 84], [16, 62], [24, 50], [34, 27], [45, 3], [53, 20], [62, 38], [70, 58], [87, 84], [3, 84]]), _v([[33, 29], [39, 25], [44, 31], [50, 24], [56, 27]]),
		_k([[40, 84], [52, 78], [58, 70], [46, 64], [34, 58], [40, 50], [50, 46], [48, 40]]), _v([[62, 44], [58, 52]]), _v([[24, 58], [28, 66]])]
static func berg_vol() -> Array: return [_v([[45, 5], [36, 25], [39, 23], [44, 29], [50, 22], [54, 24]])]

## Een bel met zijn klepel, en aan elke kant twee boogjes geluid.
static func bel() -> Array:
	return [_k([[22, 66], [28, 58], [30, 44], [32, 30], [39, 21], [45, 19], [51, 21], [58, 30], [60, 44], [62, 58], [68, 66]]), _v([[20, 66], [70, 66]]), Licht._boog(45, 14, 5, 5, 0, 360), _k([[29, 54], [45, 57], [61, 54]]),
		Licht._boog(45, 40, 27, 27, -24, 24), Licht._boog(45, 40, 36, 36, -26, 26), Licht._boog(45, 40, 27, 27, 156, 204), Licht._boog(45, 40, 36, 36, 154, 206)]
static func bel_vol() -> Array: return [Licht._boog(45, 73, 6.5, 6.0, 0, 360)]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht11.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht11.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht11.json", {"platen": at[1]})
