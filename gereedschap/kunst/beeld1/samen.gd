# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een groot mens en een kind kijken samen naar een telefoon, met een microfoontje erboven (150 x 110). Voor de vraag van het toestel aan het begin.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")

const BREED := 150
const HOOG := 110
const WIT := Color("#FFFDF6")
const OOG := Color("#4A3540")
const HUID_A: Array = [Color("#E8B58E"), Color("#D99F78"), Color("#C68863"), Color("#A86E51"), Color("#875643")]
const HUID_B: Array = [Color("#F8D2B0"), Color("#EDBC97"), Color("#DCA37E"), Color("#BE8364"), Color("#98654F")]
const HAAR_A: Array = [Color("#7A5A55"), Color("#634649"), Color("#50383F"), Color("#402D36"), Color("#33242D")]
const HAAR_B: Array = [Color("#8A6256"), Color("#714D48"), Color("#5B3D3D"), Color("#483033"), Color("#38262B")]
const ZACHT := {"lijn": false, "glad": true}

static func maak() -> Image:
	var t := Penseel.new(BREED, HOOG)
	_groot(t)
	_kind(t)
	_telefoon(t)
	_microfoon(t)
	return t.klaar()

## Een gezicht dat naar beneden kijkt, naar de telefoon. `kant` = 1: die ligt rechts van dit gezicht.
static func _gezicht(t: Penseel, x: float, y: float, wijd: float, kant: float, huid: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var ox := x + s * wijd + kant * 1.6
		t.ov(ox, y, 3.6, 3.7, [WIT], ZACHT)
		t.ov(ox + kant * 1.0, y + 1.0, 2.5, 2.7, [OOG], ZACHT)
		t.bk(ox + kant * 1.0 - 0.6, y - 0.9, ox + kant * 1.0 + 0.8, y + 0.5, [WIT], ZACHT)
		t.slinger([[ox - 3.6, y - 1.6], [ox - 2.0, y - 3.6], [ox + 2.0, y - 3.6], [ox + 3.6, y - 1.6]], 1.2, [huid[4]], ZACHT)
		t.slinger([[ox - 3.2, y - 6.6], [ox, y - 7.8], [ox + 3.2, y - 6.6]], 1.3, [huid[4]], ZACHT)
		t.ov(x + s * (wijd + 3.6) + kant, y + 5.4, 2.8, 1.8, [huid[1].lerp(Palet.ROZE[2], 0.6)], ZACHT)
	t.slinger([[x + kant * 1.6, y + 2.6], [x + kant * 3.0, y + 4.2], [x + kant * 1.4, y + 4.8]], 1.1, [huid[3]], ZACHT)
	t.slinger([[x - 3.6 + kant * 1.4, y + 8.4], [x + kant * 1.4, y + 10.6], [x + 3.6 + kant * 1.4, y + 8.4]], 1.5, [huid[4]], ZACHT)

static func _groot(t: Penseel) -> void:
	for q: Array in [[33, 26, 9], [30, 36, 7], [64, 27, 9], [66, 37, 6]]: t.ov(q[0], q[1], q[2], q[2], HAAR_A, {"toon": 3, "bol": true})
	t.vh([[8, 111], [10, 92], [16, 79], [28, 72], [66, 72], [78, 80], [84, 96], [84, 111]], Palet.MINT, {"toon": 3})
	t.vh([[52, 73], [66, 73], [76, 81], [81, 95], [72, 98], [62, 84]], Palet.MINT, {"toon": 2, "op": true, "glad": true})
	t.vh([[41, 58], [55, 58], [56, 73], [48, 79], [40, 73]], HUID_A, {"toon": 3})
	t.ov(30.6, 45, 3.6, 5.0, HUID_A, {"toon": 2})
	t.ov(66.4, 45, 3.6, 5.0, HUID_A, {"toon": 1})
	t.ov(48.5, 44, 17.6, 19.4, HUID_A, {"toon": 1, "bol": true})
	for q: Array in [[36, 25, 8.4], [61, 25, 8.4], [48.5, 21, 11.6], [43, 27, 6.4], [54, 27, 6.4]]: t.ov(q[0], q[1], q[2], q[2] * 0.86, HAAR_A, {"toon": 2, "bol": true, "lijn": false})
	_gezicht(t, 48.5, 44, 7.0, 1.0, HUID_A)
	# een bril
	for x: float in [43.0, 57.4]: t.ring(x, 44.4, 6.8, 6.6, 1.3, [Palet.BLAUW[5]], ZACHT)
	t.st([[49.4, 43.4], [51.0, 43.4]], 1.3, [Palet.BLAUW[5]], ZACHT)

static func _kind(t: Penseel) -> void:
	for x: float in [96.0, 129.0]: t.ov(x, 47, 8.4, 8.4, HAAR_B, {"toon": 2, "bol": true})
	t.vh([[88, 111], [90, 98], [98, 89], [127, 89], [136, 98], [139, 111]], Palet.GEEL, {"toon": 2})
	t.vh([[118, 89.6], [127, 89.6], [135, 98], [137.4, 110], [126, 110]], Palet.GEEL, {"toon": 1, "op": true, "glad": true})
	for y: float in [98, 104]: t.st([[90, y], [138, y]], 1.6, [Palet.ROOD[1]], {"op": true, "glad": true})
	t.vh([[106, 78], [119, 78], [119.6, 90], [112.6, 94], [105.6, 90]], HUID_B, {"toon": 3})
	t.ov(96.6, 66, 3.2, 4.4, HUID_B, {"toon": 2})
	t.ov(128.6, 66, 3.2, 4.4, HUID_B, {"toon": 1})
	t.ov(112.6, 65, 16.4, 17.4, HUID_B, {"toon": 1, "bol": true})
	t.vh([[96, 62], [97, 52], [104, 46], [112.6, 44.4], [121, 46], [128.4, 52], [129.4, 62], [126, 57], [120, 54.6], [113, 57.6], [105, 54.6], [99, 57]], HAAR_B, {"toon": 2, "lijn": false})
	t.slinger([[116, 47], [121, 48.4], [125, 52]], 1.6, [HAAR_B[0]], ZACHT)
	_gezicht(t, 112.6, 66, 6.4, -1.0, HUID_B)

static func _telefoon(t: Penseel) -> void:
	# licht van het scherm
	for q: Array in [[70, 74, 66, 69], [79, 72, 78.4, 65.6], [88, 74, 91, 68.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.8, [Palet.GEEL[2]], ZACHT)
	t.bk(67, 78, 91, 112, Palet.GROT, {"toon": 4, "rond": 3.6})
	t.bk(69, 80, 89, 112, Palet.GROT, {"toon": 3, "rond": 2.4, "lijn": false, "glad": true})
	t.ov(73.6, 84.6, 2.2, 2.2, [Palet.GROT[1]], {"lijn": false})
	t.ov(73.6, 84.6, 1.0, 1.0, [Palet.GROT[5]], {"lijn": false})
	# de hand van het grote mens houdt hem vast, het kind wijst
	t.st([[60, 111], [64, 100]], 9.0, HUID_A, {"toon": 2})
	for y: float in [90, 95.4, 100.8]: t.st([[65, y + 1.6], [72.4, y]], 5.0, HUID_A, {"toon": 1})
	t.st([[103, 110], [97, 101]], 8.0, HUID_B, {"toon": 1})
	t.st([[97, 101], [91.4, 93.6]], 4.4, HUID_B, {"toon": 1, "lijn": false})

static func _microfoon(t: Penseel) -> void:
	t.vh([[80, 31], [92, 31], [81, 47]], [WIT], {"lijn": false})
	t.ov(87, 19, 17.0, 16.4, Palet.WITHOUT, {"toon": 0, "glad": true})
	t.vh([[82, 31], [91, 31], [82, 44]], Palet.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.ring(87, 17.6, 7.4, 7.6, 1.9, Palet.STEEN, {"toon": 4, "van": 0.0, "tot": 180.0, "lijn": false})
	t.bk(85.9, 24.6, 88.1, 28.6, Palet.STEEN, {"toon": 4, "lijn": false})
	t.bk(82.6, 27.4, 91.4, 29.6, Palet.STEEN, {"toon": 4, "rond": 1, "lijn": false})
	t.bk(82.8, 7.4, 91.2, 21.6, Palet.LILA, {"toon": 3, "rond": 4.2, "lijn": false})
	for y: float in [11.4, 14.2, 17.0]: t.st([[84.4, y], [87.6, y]], 1.0, [Palet.LILA[4]], ZACHT)
	t.st([[89.4, 10.4], [89.4, 14]], 1.3, [Palet.LILA[0]], ZACHT)
	for s: float in [-1.0, 1.0]: t.ring(87, 14.4, 12.4, 12.4, 1.7, [Palet.GEEL[3]], {"van": -28.0 if s > 0 else 152.0, "tot": 28.0 if s > 0 else 208.0, "lijn": false, "glad": true})
