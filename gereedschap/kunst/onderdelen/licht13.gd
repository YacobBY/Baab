# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht13.png + .json: de plaatjes van licht van de winkel van de goudsmid (verhaal 5, hoofdstukje 3), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "goudenbal").
##   voetstappen     een rijtje pootjes dat wegloopt, steeds kleiner (dhahaba: hij ging weg)
##   goudenbal       een bal met een ring eromheen, en een kaartje eraan: die van zijn tafel (dhahab: goud)
##   vraaguitroep    een vraagteken met een uitroepteken ernaast (maadhaa: wat?!)
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"voetstappen": [[14, 20, 4], [30, 10, 2], [78, 60, 3]],
	"goudenbal": [[80, 18, 5], [82, 48, 3], [10, 76, 4], [8, 12, 3], [36, 82, 2], [66, 6, 2]],
	"vraaguitroep": [[8, 40, 3], [82, 30, 4], [80, 76, 3], [12, 76, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["voetstappen", "goudenbal", "vraaguitroep"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))
static func _om(l: Array, waar: Vector2, hoek: float, maat: float) -> Array: return l.map(func(q: Vector2) -> Vector2: return waar + (q * maat).rotated(hoek))

## Vijf pootjes, van linksonder groot naar rechtsboven klein: [x, y, hoe groot]. Ze lopen om en om.
const STAPPEN := [[17, 72, 1.0], [38, 66, 0.86], [46, 44, 0.72], [65, 38, 0.58], [69, 21, 0.46]]
const HOEK := 0.62
static func voetstappen() -> Array: return []
static func voetstappen_vol() -> Array:
	var uit: Array = []
	for q: Array in STAPPEN:
		var m := Vector2(q[0], q[1])
		uit.append(_om(_k([[-8, 6], [-7, -1], [0, -4], [7, -1], [8, 6], [4, 10], [0, 8.6], [-4, 10], [-8, 6]]), m, HOEK, q[2]))
		for t: Array in [[-9.4, -7.4], [-3.4, -12], [3.4, -12], [9.4, -7.4]]: uit.append(_om(Licht._boog(t[0], t[1], 2.7, 3.8, 0, 360), m, HOEK, q[2]))
	return uit

## Een bal met een ring eromheen, en een kaartje aan een touwtje. Zonder voetje: op een voetje werd het een glazen bol om in te kijken.
static func goudenbal() -> Array: return [Licht._boog(40, 41, 29, 29, 0, 360), _k([[12, 33], [24, 46], [40, 51], [56, 46], [68, 33]]), _k([[12.5, 49], [24, 60], [40, 65], [56, 60], [67.5, 49]]),
	_k([[59, 62], [64, 64], [67, 69]]), _v([[60, 68], [84, 68], [84, 84], [60, 84], [60, 68]])]
static func goudenbal_vol() -> Array: return [_k([[13, 40], [25, 52], [40, 57], [55, 52], [67, 40]]) + _k([[67, 43], [55, 54.5], [40, 59.5], [25, 54.5], [13, 43]]), _k([[46, 20], [56, 24], [61, 33], [56, 31], [49, 26], [46, 20]]), _v([[65, 73], [79, 73], [79, 75.4], [65, 75.4]]), _v([[65, 78], [75, 78], [75, 80.4], [65, 80.4]])]

static func vraaguitroep() -> Array: return []
static func vraaguitroep_vol() -> Array:
	var buiten := _k([[17, 34], [19, 19], [32, 10], [47, 14], [52, 27], [47, 38], [38, 46], [37, 58]])
	var binnen := _k([[28, 58], [28.5, 43], [37, 34], [42.6, 27], [40, 20.4], [32, 18.6], [26.6, 24], [26, 34]])
	return [buiten + binnen, Licht._boog(32.6, 72, 6.0, 6.0, 0, 360), _v([[61, 11], [73, 11], [70.4, 58], [63.6, 58]]), Licht._boog(67, 72, 6.0, 6.0, 0, 360)]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht13.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht13.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht13.json", {"platen": at[1]})
