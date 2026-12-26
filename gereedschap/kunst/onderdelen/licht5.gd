# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht5.png + .json: de plaatjes van licht van de markt (verhaal 3), 90 x 90, net zo gemaakt als die in licht.gd en licht2.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "dadels").
##   zon   luipaard   dadels   vissen
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"zon": [[9, 13, 4], [81, 14, 3], [8, 78, 3], [82, 79, 4]],
	"luipaard": [[8, 10, 3], [83, 9, 4], [7, 80, 4], [83, 80, 3], [45, 7, 2]],
	"dadels": [[14, 60, 4], [80, 50, 3], [12, 84, 2], [77, 80, 4], [78, 12, 2]],
	"vissen": [[80, 18, 4], [9, 30, 3], [84, 60, 3], [10, 82, 4], [70, 84, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["zon", "luipaard", "dadels"]
## Volle stippen: een oog. [x, y, straal]
const STIPPEN := {
	"luipaard": [[33.0, 45.0, 2.0], [57.0, 45.0, 2.0]],
	"vissen": [[21.0, 23.5, 1.3], [35.0, 46.5, 1.3], [17.0, 68.5, 1.3]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

# ------------------------------------------------------------------ de zon

## Een ronde zon die vol licht is, met lange en korte stralen.
static func zon() -> Array:
	var uit: Array = [Licht._boog(45, 45, 21, 21, 0, 360)]
	for i in 12:
		var r := Vector2.from_angle(TAU * i / 12.0)
		uit.append([Vector2(45, 45) + r * 27.0, Vector2(45, 45) + r * (38.0 if i % 2 == 0 else 33.0)])
	return uit
static func zon_vol() -> Array: return [Licht._boog(45, 45, 15, 15, 0, 360)]

# ------------------------------------------------------------------ de luipaard

## Zijn kop van voren: ronde oren, een brede snuit met snorharen, en vlekken van licht.
static func luipaard() -> Array:
	return [_k([[19, 30], [15, 44], [17, 58], [25, 69], [36, 76], [45, 78], [54, 76], [65, 69], [73, 58], [75, 44], [71, 30]]), _k([[30, 20], [45, 17], [60, 20]]),
		Licht._boog(22, 22, 9.5, 9.5, 20, 248), Licht._boog(68, 22, 9.5, 9.5, -68, 160),
		Licht._boog(33, 45, 6.6, 7.4, 0, 360), Licht._boog(57, 45, 6.6, 7.4, 0, 360),
		_k([[45, 60], [44, 66], [38, 68], [33, 65]]), _k([[45, 60], [46, 66], [52, 68], [57, 65]]),
		_v([[26, 60], [11, 57]]), _v([[27, 65], [13, 69]]), _v([[64, 60], [79, 57]]), _v([[63, 65], [77, 69]])]
static func luipaard_vol() -> Array:
	var uit: Array = [_v([[40, 54], [50, 54], [45, 60]])]
	for q: Array in [[45, 25, 3.4, 2.6], [37, 30, 2.6, 2.2], [53, 30, 2.6, 2.2], [28, 32, 2.4, 2.0], [62, 32, 2.4, 2.0], [22, 41, 1.8, 2.6], [68, 41, 1.8, 2.6], [22, 52, 1.8, 2.2], [68, 52, 1.8, 2.2], [45, 34, 2.0, 1.8]]: uit.append(Licht._boog(q[0], q[1], q[2], q[3], 0, 360))
	return uit

# ------------------------------------------------------------------ de dadels

## Een tak met een volle tros: elke dadel is een ovaal van licht, met een dopje.
const TROS := [[45, 36, 0.0], [34, 41, 0.35], [56, 41, -0.35], [40, 50, 0.12], [51, 51, -0.12], [29, 53, 0.4], [62, 54, -0.4], [35, 62, 0.2], [46, 64, 0.0], [57, 64, -0.2], [41, 76, 0.1], [52, 77, -0.1]]
static func dadels() -> Array:
	return [_k([[45, 30], [44, 20], [38, 10], [28, 4]]), _k([[44, 20], [56, 14], [70, 17], [80, 27]]), _k([[52, 15], [57, 6]]), _k([[59, 14], [66, 6]]), _k([[66, 16], [75, 11]]), _k([[62, 15], [62, 25]]), _k([[70, 18], [69, 29]]),
		_k([[42, 16], [30, 14], [20, 19], [13, 28]]), _k([[34, 14], [28, 8]]), _k([[27, 16], [20, 11]]), _k([[24, 17], [25, 27]]), _k([[31, 15], [33, 25]])]
static func dadels_vol() -> Array:
	return TROS.map(func(q: Array) -> Array: return Licht._boog(0, 0, 3.9, 5.6, 0, 360).map(func(p: Vector2) -> Vector2: return Vector2(q[0], q[1]) + p.rotated(q[2])))

# ------------------------------------------------------------------ de vissen

## Drie vissen die dezelfde kant op zwemmen.
static func _vis(x: float, y: float, s: float) -> Array:
	var op := func(l: Array) -> Array: return _k(l).map(func(q: Vector2) -> Vector2: return Vector2(x, y) + q * s)
	return [op.call([[-24, 0], [-15, -9], [-2, -11.5], [10, -7], [18, -1], [27, -10], [25, 0], [27, 10], [18, 1], [10, 7], [-2, 10], [-15, 8], [-24, 0]]), op.call([[-9, -8], [-6, 0], [-9, 7]]), op.call([[2, -2], [6, 0], [2, 2]])]
static func vissen() -> Array: return _vis(35.0, 25.0, 0.92) + _vis(50.0, 48.0, 1.0) + _vis(32.0, 70.0, 0.98)

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht5.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht5.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht5.json", {"platen": at[1]})
