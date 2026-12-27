# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht9.png + .json: de plaatjes van licht van het strand en van de nacht erna (verhaal 4, hoofdstukje 4 en 5), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd.
## Je vraagt ze gewoon als Platen.plaat("licht", "kleren").
##   kleren      een broek en een trui (thiejaab)
##   hand        een hand die naar beneden wijst, naar een plekje: hier (hoenaa). Voor het grote bord op het dak ook
##   hij         het gezicht van Baba, met twee zwembandjes (hoewa)
##   zij         het gezicht van Rana, met haar duikbril (hieja)
##   kater       een kater die staat, met een zwembandje om elke arm (hoewa hirr)
##   golfje      een rivier: drie golfjes (nahr)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"kleren": [[45, 12, 4], [8, 70, 3], [82, 12, 3], [84, 78, 4], [6, 12, 2]],
	"hand": [[12, 24, 4], [80, 30, 3], [14, 62, 3], [78, 60, 4], [84, 12, 2]],
	"hij": [[45, 8, 3], [82, 10, 3], [7, 12, 2]],
	"zij": [[8, 80, 3], [84, 80, 3], [49, 9, 3]],
	"kater": [[10, 16, 4], [80, 14, 3], [8, 82, 2], [82, 52, 2]],
	"golfje": [[14, 14, 4], [76, 18, 3], [82, 82, 3], [10, 84, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["kleren", "hand", "hij", "zij", "kater", "golfje"]
const STIPPEN := {"zij": [[39.5, 47.0, 2.0], [61.5, 47.0, 2.0]], "kater": [[40.0, 29.5, 1.6], [50.0, 29.5, 1.6]]}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Links een trui met een boord en een streep, rechts een broek met een riem.
static func kleren() -> Array:
	return [_v([[17, 30], [5, 42], [12, 52], [19, 46], [19, 72], [43, 72], [43, 46], [50, 52], [56, 42], [45, 30], [38, 28]]) + _k([[38, 28], [31, 34], [24, 28]]) + _v([[17, 30]]),
		_v([[19, 67], [43, 67]]), _v([[60, 26], [83, 26], [87, 74], [75, 74], [71.5, 44], [67, 74], [55, 74], [60, 26]]), _v([[59.4, 32], [83.6, 32]])]
static func kleren_vol() -> Array: return [_v([[20.5, 51], [41.5, 51], [41.5, 60], [20.5, 60]])]

## Een hand van opzij, met de wijsvinger omlaag; eronder een plekje dat gloeit.
static func hand() -> Array:
	return [_k([[34, 6], [33, 16], [27, 26], [27, 36], [32, 42], [38, 42]]) + _v([[38, 42], [38, 62]]) + _k([[38, 62], [39, 67], [43, 69], [47, 67], [48, 62]]) + _v([[48, 62], [48, 43]])
			+ _k([[48, 43], [54, 44], [58, 41], [62, 42], [66, 38], [66, 26], [60, 16], [59, 6]]),
		_v([[34, 6], [59, 6]]), _v([[34, 12], [59, 12]]), _k([[48, 43], [48, 37], [49, 33]]), _k([[57, 41], [57, 36], [58, 32]]), _k([[27, 32], [33, 30], [38, 34], [38, 42]]),
		Licht._boog(43, 80, 24, 6.0, 150, 390)]
static func hand_vol() -> Array: return [Licht._boog(43, 80, 11, 3.4, 0, 360)]

static func hij() -> Array: return Licht.baba()
## Zijn schort is nu uit: hij heeft twee zwembandjes om.
static func hij_vol() -> Array:
	return [_k([[8, 74], [16, 69], [25, 74], [24, 83], [15, 88], [7, 83], [8, 74]]), _k([[82, 74], [74, 69], [65, 74], [66, 83], [75, 88], [83, 83], [82, 74]])]

static func zij() -> Array:
	return Licht.rana() + [_v([[24, 43], [28, 43]]), _v([[72, 43], [76, 42]]),
		_k([[29, 37], [48, 36], [50, 40], [52, 36], [72, 37], [73, 48], [69, 58], [57, 59], [50, 52], [43, 59], [31, 58], [27, 48], [29, 37]])]
static func zij_vol() -> Array: return Licht.rana_vol()

static func kater() -> Array:
	return [_k([[29, 24], [28, 33], [34, 41], [45, 43], [56, 41], [62, 33], [61, 24]]), _v([[29, 24], [29, 9], [38, 17], [52, 17], [61, 9], [61, 24]]),
		_v([[42, 34], [48, 34], [45, 36.5], [42, 34]]), _v([[27, 32], [17, 30]]), _v([[27, 36], [18, 38]]), _v([[63, 32], [73, 30]]), _v([[63, 36], [72, 38]]), _v([[45, 17], [45, 22]]),
		_k([[36, 43], [32, 54], [32, 68], [34, 82]]) + _v([[34, 82], [43, 82], [45, 72], [47, 82], [56, 82]]) + _k([[56, 82], [58, 68], [58, 54], [54, 43]]),
		_k([[33, 50], [24, 56], [17, 53], [12, 48]]), _k([[57, 50], [66, 56], [73, 53], [78, 48]]), _k([[58, 70], [70, 74], [78, 68], [76, 60], [71, 61]])]
static func kater_vol() -> Array:
	return [_k([[28, 47], [22, 49], [19, 55], [22, 61], [28, 61], [32, 56], [28, 47]]), _k([[62, 47], [68, 49], [71, 55], [68, 61], [62, 61], [58, 56], [62, 47]])]

static func golfje() -> Array:
	var uit: Array = []
	for y: float in [30.0, 66.0]:
		var l: Array = []
		for i in 41: l.append(Vector2(8.0 + i * 1.85, y + 6.0 * sin(i / 40.0 * TAU * 2.0)))
		uit.append(l)
	return uit
static func golfje_vol() -> Array:
	var op: Array = []
	var neer: Array = []
	for i in 41:
		var x := 8.0 + i * 1.85
		op.append(Vector2(x, 44.0 + 6.0 * sin(i / 40.0 * TAU * 2.0)))
		neer.push_front(Vector2(x, 52.0 + 6.0 * sin(i / 40.0 * TAU * 2.0)))
	return [op + neer]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht9.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht9.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht9.json", {"platen": at[1]})
