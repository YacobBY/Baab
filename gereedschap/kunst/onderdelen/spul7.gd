# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul7.png + .json: wat er uit het hutje van de beer (verhaal 4) over het beeld heen komt. Je vraagt het als Platen.plaat("spul", "snuit/th_0").
##   snuit/th_rust   Stips snuit heel groot, van voren: haar mond is dicht
##   snuit/th_0      zo doe je Thaa: het puntje van haar tong net tussen haar tanden
##   snuit/th_1  snuit/th_2      en ze blaast: drie strepen lucht. Om de beurt, dan waaien ze
##   tas/ijsbakje    28 x 28: het lege bakje van de beer
## De snuiten zijn 112 bij 104, met het midden op (0, 0). In verhaal 5 en 6 komen er meer, met een andere mond: _snuit() tekent haar gezicht, en wat erin zit is van de letter.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Stip := preload("res://kern/dieren/stip.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

const MATEN := {"snuit/th_rust": [112, 104], "snuit/th_0": [112, 104], "snuit/th_1": [112, 104], "snuit/th_2": [112, 104], "tas/ijsbakje": [28, 28]}
const TONG: Array = [Color("#FFC3C4"), Color("#FB9FA6"), Color("#EE7F8B"), Color("#D26576"), Color("#AC4F63")]
const TAND: Array = [Color("#FFFFFF"), Color("#FFFFFF"), Color("#FFFDF4"), Color("#EDE4DE"), Color("#CFC3C8")]
const MOND: Array = [Color("#8C3F50"), Color("#7A3547"), Color("#662C3E"), Color("#532436"), Color("#421D2D")]
const LUCHT: Array = [Color("#FFFFFF"), Color("#F2FBFF"), Color("#D5F0FB"), Color("#A5D8EE"), Color("#6FB2D3")]
const LIJN := Color("#7C5A54")

static func _tinten(hex: String) -> Array:
	var k := Color(hex)
	return [k.lightened(0.26), k.lightened(0.13), k, k.darkened(0.12), k.darkened(0.26)]

## Haar gezicht van heel dichtbij: van haar ogen tot haar kin, met haar gele doek eronder. De hoeken zijn rond.
static func _snuit(t: Penseel) -> void:
	var u: Dictionary = Stip.UITERLIJKEN[Stip.welk()]
	var vacht := _tinten(u["vacht"])
	var licht := _tinten(u["licht"])
	var wit := _tinten(u.get("snuit", u["licht"]))
	t.bk(2, 2, 110, 102, vacht, {"rond": 20.0, "toon": 2, "glad": true})
	var op := {"op": true, "glad": true, "lijn": false}
	for s: int in [-1, 1]:                                      # haar wangen, licht tot onder haar ogen
		t.ov(56 + s * 30, 46, 29, 33, licht, op.merged({"toon": 2}))
		t.ov(56 + s * 33, 78, 30, 26, licht, op.merged({"toon": 2}))
	t.ov(56, 100, 58, 22, licht, op.merged({"toon": 3}))
	t.ov(56, 88, 50, 20, licht, op.merged({"toon": 2}))
	for s: int in [-1, 1]:
		var x := 56.0 + s * 27.0
		t.ov(x, 24, 12.5, 15.5, [Color("#4A3534")], op)
		t.ov(x, 31, 8.5, 6.5, [Color("#6B4B45")], op)
		t.ov(x + 4, 17, 4.6, 5.0, [Color("#FFFFFF")], op)
		t.ov(x - 4.5, 30, 2.2, 2.2, [Color("#FFFFFF")], op)
		t.ov(56 + s * 41, 51, 9, 4.6, [Color(u["blos"]).lerp(Color(u["licht"]), 0.25)], op)
		for i in 2: t.st([[56 + s * 40, 62 + i * 8], [56 + s * 53, 60 + i * 11]], 1.4, [Color(u["oor"])], op)      # snorharen
	t.ov(56, 67, 31, 25, wit, op.merged({"toon": 3}))
	t.ov(56, 65.5, 30, 24, wit, op.merged({"toon": 2}))
	t.ov(56, 43, 9.5, 6.4, _tinten(u["neus"]), {"toon": 2, "bol": true})
	t.st([[56, 49], [56, 57]], 1.8, [LIJN], op)

static func snuit_th_rust(t: Penseel) -> void:
	_snuit(t)
	t.slinger([[38, 62], [43, 67], [50, 67], [56, 61], [62, 67], [69, 67], [74, 62]], 2.2, [LIJN], {"op": true, "glad": true, "lijn": false})

static func snuit_th_0(t: Penseel) -> void:
	_snuit(t)
	_mond(t)

## Haar mond een stukje open: boven en onder tanden, en daar net tussenuit het puntje van haar tong.
static func _mond(t: Penseel) -> void:
	var glad := {"glad": true, "lijn": false}
	var gat := [[35, 60], [46, 59], [56, 58], [66, 59], [77, 60], [75, 67], [69, 73], [62, 76], [56, 77], [50, 76], [43, 73], [37, 67]]
	t.vh(gat.map(func(q: Array) -> Array: return [56 + (q[0] - 56) * 1.07, 68 + (q[1] - 68) * 1.12]), [LIJN], glad)
	t.vh(gat, MOND, glad.merged({"toon": 2}))
	for i in 4: t.bk(41.5 + i * 7.6, 69, 48.4 + i * 7.6, 75.5, TAND, {"toon": 2, "rond": 1.8, "lijn": true})      # de tanden onder
	t.ov(56, 74.0, 11.0, 7.6, TONG, {"toon": 2, "bol": true})                                            # de tong ligt eroverheen
	t.st([[56, 72], [56, 78]], 1.2, [TONG[3]], glad)
	for i in 2: t.bk(47.2 + i * 9, 57.5, 55.8 + i * 9, 70.5, TAND, {"toon": 2, "rond": 2.4})                # en deze twee rusten erop
	for q: Array in [[40.5, 46.2], [65.8, 71.5]]: t.bk(q[0], 59, q[1], 65.0, TAND, {"toon": 3, "rond": 1.8})

## Drie strepen lucht, van haar mond naar opzij.
static func _lucht(t: Penseel, k: int) -> void:
	for i in 3:
		var y := 64.0 + i * 11.0
		var x := 74.0 - absf(i - 1) * 3.0 + k * 4.0
		var golf := 2.6 if (k + i) % 2 == 0 else -2.6
		var l := [[x, y - (1 - i) * -2.0], [x + 9, y + golf + (i - 1) * 2.0], [x + 19, y - golf + (i - 1) * 4.0], [x + 29 - k, y + golf * 0.5 + (i - 1) * 6.0]]
		t.slinger(l, 5.4, [LUCHT[4]], {"glad": true, "lijn": false})
		t.slinger(l, 3.0, [LUCHT[0]], {"glad": true, "lijn": false})

static func snuit_th_1(t: Penseel) -> void:
	snuit_th_0(t)
	_lucht(t, 0)

static func snuit_th_2(t: Penseel) -> void:
	snuit_th_0(t)
	_lucht(t, 1)

## Leeg, met nog een plasje erin, en de lepel.
static func tas_ijsbakje(t: Penseel) -> void:
	t.st([[17, 15], [23.5, 5]], 1.8, R.IJZER, {"toon": 2})
	t.bk(10, 21.6, 18, 24.4, R.DRUP, {"toon": 4, "rond": 1})
	t.vh([[2.6, 10], [5, 17], [9, 21], [14, 22.4], [19, 21], [23.4, 17], [25.6, 10]], R.DRUP, {"toon": 2})
	t.vh([[6, 16.4], [9, 20], [14, 21.4], [19, 20], [22.4, 16.4]], R.AARDBEI, {"toon": 2, "lijn": false})
	t.slinger([[2.8, 9.4], [4.4, 16.4], [9, 21], [14, 22.6], [19, 21], [23.8, 16.4], [25.4, 9.4]], 2.6, R.PETROL, {"toon": 2})

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul7.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul7.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul7.json", {"platen": at[1]})
