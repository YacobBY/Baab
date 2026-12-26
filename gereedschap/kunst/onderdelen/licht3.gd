# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht3.png + .json: plaatjes van licht van verhaal 3, voor de borden bij de grote trap, 90 x 90 en net zo gemaakt als die in licht.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "boek"). Die van de leeszaal staan in licht4, die van de markt in licht5.
##   boek          kitaab: een open plaatjesboek met een leeslint. Geen standaard en geen stralen: het is een gewoon boek
##   pijl_jamien   pijl_jasaar      de pijl van de wijzer, naar rechts en naar links. Pas als het bord gelezen is: terwijl het kind kiest zweeft er niets boven
##   pijlen        aw, of: een pijl naar elke kant
##   bed           sarier, op de wand van Baba: met een groot kussen en een heel klein kussen
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"boek": [[12, 14, 4], [78, 12, 4], [45, 9, 3], [6, 44, 2], [85, 46, 3], [22, 83, 3], [70, 82, 2]],
	"pijl_jamien": [[12, 20, 4], [40, 14, 3], [70, 18, 4], [18, 74, 3], [48, 78, 4], [80, 70, 2]],
	"pijl_jasaar": [[78, 20, 4], [50, 14, 3], [20, 18, 4], [72, 74, 3], [42, 78, 4], [10, 70, 2]],
	"pijlen": [[10, 10, 3], [80, 80, 3], [82, 46, 3], [8, 46, 3], [46, 8, 2], [44, 83, 2]],
	"bed": [[14, 14, 4], [48, 10, 3], [78, 18, 4], [8, 42, 2], [82, 82, 3], [30, 84, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["boek", "pijl_jamien", "pijl_jasaar", "pijlen", "bed"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Twee bladzijden die in het midden omlaag buigen, met een kaft eronder; links een plaatje van een zon boven zee, rechts een paar regels.
static func boek() -> Array:
	return [_k([[45, 30], [38, 25], [27, 23], [13, 25]]) + _v([[13, 66]]) + _k([[13, 66], [27, 64], [38, 66], [45, 71]]), _k([[45, 30], [52, 25], [63, 23], [77, 25]]) + _v([[77, 66]]) + _k([[77, 66], [63, 64], [52, 66], [45, 71]]),
		_v([[45, 30], [45, 71]]), _v([[9, 30], [9, 72]]) + _k([[9, 72], [26, 70], [38, 72], [45, 76], [52, 72], [64, 70], [81, 72]]) + _v([[81, 72], [81, 30]]),
		_k([[53, 36], [61, 33], [71, 34]]), _k([[53, 44], [61, 41], [71, 42]]), _k([[53, 52], [61, 49], [67, 49]]),
		_k([[19, 53], [23, 50], [27, 53], [31, 50], [35, 53], [39, 51]])]
static func boek_vol() -> Array:
	return [Licht._boog(28.5, 40, 5.4, 5.4, 0, 360), _v([[56, 68], [62, 66.6], [62, 84], [59, 80], [56, 84.6]])]      # de zon op het plaatje, en het lint

## De pijl: een plank met een punt en een staart, zoals op de paal. `kant` 1 = naar rechts.
static func _pijl(m: Vector2, s: float, kant: float) -> Array:
	return _v([[-34, -13], [-25, -6], [6, -6], [6, -17], [36, 0], [6, 17], [6, 6], [-25, 6], [-34, 13], [-28, 0], [-34, -13]]).map(func(q: Vector2) -> Vector2: return m + Vector2(q.x * kant, q.y) * s)
static func pijl_jamien() -> Array: return [_pijl(Vector2(44, 45), 1.0, 1.0)]
static func pijl_jamien_vol() -> Array: return [_v([[54, 34], [73, 45], [54, 56]])]
static func pijl_jasaar() -> Array: return [_pijl(Vector2(46, 45), 1.0, -1.0)]
static func pijl_jasaar_vol() -> Array: return [_v([[36, 34], [17, 45], [36, 56]])]
static func pijlen() -> Array: return [_pijl(Vector2(47, 28), 0.82, 1.0), _pijl(Vector2(43, 63), 0.82, -1.0)]
static func pijlen_vol() -> Array: return [_v([[55, 19.5], [70, 28], [55, 36.5]]), _v([[35, 54.5], [20, 63], [35, 71.5]])]

## Een bed van opzij: een hoge kant met een ronde bovenkant, een lage kant, een deken met een golfje, en twee kussens.
static func bed() -> Array:
	return [_v([[10, 78], [10, 38]]) + _k([[10, 38], [12, 30], [18, 27], [24, 31], [25, 40]]), _v([[80, 78], [80, 52]]) + _k([[80, 52], [77, 47], [73, 49], [72, 56]]), _v([[10, 70], [80, 70]]), _v([[10, 78], [16, 78], [16, 70]]), _v([[80, 78], [74, 78], [74, 70]]),
		_k([[46, 60], [51, 55], [62, 53], [72, 56]]), _k([[46, 60], [49, 64], [46, 69]])]
static func bed_vol() -> Array: return [_v([[22, 66], [20, 55], [23, 51], [30, 52], [38, 50], [41, 53], [41, 64], [38, 66], [30, 65]]), _v([[45, 50], [44, 43], [46, 41], [51, 42], [56, 41], [58, 43], [57, 49], [55, 50.4], [51, 49.6]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht3.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht3.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht3.json", {"platen": at[1]})
