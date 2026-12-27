# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht21.png + .json: de plaatjes van licht van hoofdstukje 31 (verhaal 7), 90 x 90, net zo gemaakt als die in licht.gd en licht17.gd. Je vraagt ze gewoon als Platen.plaat("licht", "toren").
##   toren       de toren van dichtbij: twee banden die helemaal van licht zijn, een deur, twee ramen, een omloop, en een lamp die schijnt (boerdj)
##   zomerzon    een grote zon die achter een strandparasol vandaan komt (sajf)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"toren": [[12, 40, 4], [80, 44, 4], [14, 68, 2], [77, 72, 3]],
	"zomerzon": [[8, 70, 3], [84, 64, 3], [80, 82, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["toren", "zomerzon"]
const STIPPEN := {"toren": [[49.0, 77.5, 1.4]]}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Zo breed is de toren op rij y (de helft).
static func _half(y: float) -> float: return lerpf(11.0, 17.0, (y - 30.0) / 54.0)
static func toren() -> Array:
	var uit: Array = [_v([[45 - _half(30), 30], [45 - _half(84), 84], [45 + _half(84), 84], [45 + _half(30), 30]]), _v([[28, 30], [62, 30]]), _v([[28, 24], [62, 24]]),
		_v([[37, 24], [37, 13], [53, 13], [53, 24]]), _v([[34, 13], [45, 4], [56, 13], [34, 13]]),
		[Vector2(39, 84)] + Licht._boog(45, 75, 6, 6, 180, 0) + [Vector2(51, 84)], _v([[41, 40], [49, 40], [49, 47], [41, 47], [41, 40]]), _v([[20, 85], [70, 85]])]
	for x: int in [28, 36, 45, 54, 62]: uit.append(_v([[x, 24], [x, 30]]))
	for q: Array in [[28, 17, 12, 12], [28, 20, 10, 21], [62, 17, 78, 12], [62, 20, 80, 21]]: uit.append(_v([[q[0], q[1]], [q[2], q[3]]]))      # de lamp schijnt naar twee kanten
	return uit
static func toren_vol() -> Array:
	var uit: Array = [Licht._boog(45, 18.5, 3.4, 3.4, 0, 360)]
	for y: float in [33.0, 52.0]: uit.append(_v([[45 - _half(y) + 1, y], [45 - _half(y + 5 if y < 40 else y + 13) + 1, y + 5 if y < 40 else y + 13], [45 + _half(y + 5 if y < 40 else y + 13) - 1, y + 5 if y < 40 else y + 13], [45 + _half(y) - 1, y]]))
	return uit

static func zomerzon() -> Array:
	var uit: Array = [_k([[13, 55], [17, 41], [30, 31], [45, 28], [60, 31], [73, 41], [77, 55]]),
		_k([[13, 55], [21, 50], [29, 55]]), _k([[29, 55], [37, 50], [45, 55]]), _k([[45, 55], [53, 50], [61, 55]]), _k([[61, 55], [69, 50], [77, 55]]),
		_k([[45, 28], [33, 38], [29, 55]]), _k([[45, 28], [45, 55]]), _k([[45, 28], [57, 38], [61, 55]]),
		_v([[45, 55], [45, 82]]), _k([[24, 84], [36, 81], [45, 82], [56, 80], [68, 84]])]
	for i in 7:                                                  # stralen, alleen boven de parasol
		var r := Vector2.from_angle(deg_to_rad(-172.0 + i * 27.4))
		var m := Vector2(58, 24)
		if (m + r * 24.0).y < 40.0: uit.append([m + r * 18.5, m + r * 24.5])
	return uit
## De zon, voor zover hij boven de parasol uitkomt, en twee banen van het doek.
static func zomerzon_vol() -> Array:
	return [Licht._boog(58, 24, 14, 14, 196, -58) + _k([[65, 33], [57, 28], [47, 26]]),
		_k([[43.5, 30], [34, 39], [31, 52]]) + _k([[31, 52], [37, 47.5], [43.5, 52]]), _k([[59, 40], [62.5, 52]]) + _k([[62.5, 52], [69, 47.5], [74.5, 52]]) + _k([[74.5, 52], [70, 42], [59, 33], [50, 30]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht21.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht21.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht21.json", {"platen": at[1]})
