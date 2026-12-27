# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht10.png + .json: de plaatjes van licht van voor de bakker (verhaal 5), 90 x 90, net zo gemaakt als die in licht.gd en licht8.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "rondbrood").
##   inktpot      een potje inkt, met een veer erin en een druppel ernaast (hibr)
##   rondbrood    een rond brood met drie schuine sneden, en damp (choebz). Geen kruis: dat leest een kind als mis
##   lachgezicht  een rond gezicht dat lacht (chajr: goed). Geen duim: dat was op sommige plekken een grof gebaar
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"inktpot": [[12, 24, 4], [82, 60, 4], [10, 56, 3], [36, 12, 3], [84, 34, 2]],
	"rondbrood": [[10, 34, 4], [81, 30, 4], [6, 60, 2], [84, 58, 3]],
	"lachgezicht": [[9, 16, 4], [81, 14, 4], [7, 74, 3], [83, 76, 3]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["inktpot", "rondbrood", "lachgezicht"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Een buikig potje met een smalle hals. De inkt erin is van licht, en er staat een veer in.
static func inktpot() -> Array:
	return [_k([[33, 45], [32, 50], [23, 55], [17, 66], [20, 78], [30, 82]]) + _v([[52, 82]]) + _k([[52, 82], [62, 78], [65, 66], [59, 55], [50, 50], [49, 45]]), Licht._boog(41, 43, 11, 3.4, 0, 360),
		_v([[41, 43], [52, 27], [76, 5]]), _k([[50, 30], [50, 21], [58, 11], [76, 5]]), _v([[76, 5], [73, 15], [67, 16], [68, 21], [61, 22], [60, 27], [52, 30]]),
		_k([[76, 66], [71, 74], [76, 80], [81, 74], [76, 66]])]
static func inktpot_vol() -> Array: return [_k([[22, 66], [32, 63], [41, 66], [50, 69], [60, 66]]) + _k([[60, 66], [58, 74], [51, 77]]) + _k([[31, 77], [24, 74], [22, 66]]), _k([[76, 71], [74, 75], [76, 77], [78, 75], [76, 71]])]

## Bol van boven, plat van onderen; de sneden zijn van licht, en er komt damp af.
static func rondbrood() -> Array:
	return [_k([[14, 74], [8, 62], [13, 47], [27, 37], [45, 34], [63, 37], [77, 47], [82, 62], [76, 74]]) + _v([[14, 74]]),
		_k([[31, 27], [28, 21], [33, 15], [30, 8]]), _k([[46, 24], [42, 18], [48, 11], [44, 4]]), _k([[61, 27], [58, 21], [63, 15], [60, 8]])]
static func rondbrood_vol() -> Array: return [[27, 58], [43, 56], [59, 54]].map(func(q: Array) -> Array: return _k([[q[0] - 6, q[1] + 9], [q[0] - 2, q[1]], [q[0] + 7, q[1] - 9], [q[0] + 9, q[1] - 7], [q[0] + 4, q[1] + 1], [q[0] - 3, q[1] + 10], [q[0] - 6, q[1] + 9]]))

static func lachgezicht() -> Array:
	return [Licht._boog(45, 45, 32, 32, 0, 360), _k([[27, 40], [31, 34], [36, 34], [39, 40]]), _k([[51, 40], [54, 34], [59, 34], [63, 40]]), _k([[25, 52], [31, 63], [45, 68], [59, 63], [65, 52]]) + _v([[25, 52]])]
static func lachgezicht_vol() -> Array: return [_v([[29, 55], [61, 55]]) + _k([[61, 55], [56, 61], [45, 64], [34, 61], [29, 55]]), Licht._boog(23.5, 47.5, 2.6, 2.0, 0, 360), Licht._boog(66.5, 47.5, 2.6, 2.0, 0, 360)]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht10.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht10.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht10.json", {"platen": at[1]})
