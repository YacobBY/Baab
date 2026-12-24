# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de tas zit, de tas zelf en de knopjes, met het penseel van tas/penseel.gd. Een naam is een regel in MATEN en een functie die zo heet (een / wordt een _).
const Penseel := preload("res://tas/penseel.gd")
const Knoppen := preload("res://tas/knoppen.gd")
const Palet := preload("res://kern/palet.gd")

const MATEN := {
	"tas/pet": [28, 28], "tas/verf": [28, 28], "tas/thee": [28, 28], "tas/bananen": [28, 28], "tas/kwast": [28, 28], "tas/ketel": [28, 28], "tas/ketel_vol": [28, 28],
	"tas/lucifers": [28, 28], "tas/briefje": [28, 28], "tas/vak": [36, 36], "tas/tas": [60, 56],
	"knop/oor": [24, 24], "knop/oor_uit": [24, 24], "knop/groot": [24, 24], "knop/terug": [24, 24], "knop/nogeens": [24, 24], "knop/verder": [24, 24],
	"knop/geluid": [24, 24], "knop/stil": [24, 24], "knop/sluit": [24, 24], "knop/scherm": [24, 24],
}

const WIT := Color("#FFFDF6")
const INKT := Color("#5B4A55")
const PAPIER := Color("#FFFAF0")       ## dezelfde kleuren als Stijl.PAPIER en Stijl.RAND in het spel
const RAND := Color("#6B5876")
const PAARS: Array = Palet.LILA
const HUID: Array = [Color("#F6CFAE"), Color("#E9B48F"), Color("#D49A75"), Color("#B57A5C"), Color("#8E5C4A")]

static func maak(naam: String) -> Image:
	var m: Array = MATEN[naam]
	var t := Penseel.new(m[0], m[1])
	load("res://beeld1/spullen.gd").call(naam.replace("/", "_"), t)
	return t.klaar(naam != "tas/vak")

# ------------------------------------------------------------------ in de tas

## De blauwe pet van de havenmeester, met een gouden bies en een rond speldje.
static func tas_pet(t: Penseel) -> void:
	t.vh([[2.4, 11], [5, 6.4], [10, 3.8], [16, 3.2], [21.6, 4.6], [25, 8], [25.8, 12], [22, 16.6], [6, 16.6]], Palet.BLAUW, {"toon": 3})
	t.vh([[13, 4.4], [16.6, 4], [21, 5.4], [24, 8.6], [24, 11], [20, 12.4], [14.6, 11]], Palet.BLAUW, {"toon": 2, "op": true, "glad": true})
	t.vh([[5.4, 13.8], [22.8, 13.8], [22.6, 19.4], [5.6, 19.4]], Palet.BLAUW, {"toon": 5})
	t.st([[6, 18.4], [22.2, 18.4]], 1.6, Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[4.2, 19.4], [23.8, 19.4], [25, 22.4], [20, 25], [8, 25], [3, 22.4]], Palet.GROT, {"toon": 4})
	t.st([[7, 21.4], [15, 21.6]], 1.4, [Palet.GROT[2]], {"lijn": false})
	t.ov(14, 13.4, 3.4, 3.4, Palet.GEEL, {"toon": 2})
	t.ov(14, 13.4, 1.2, 1.2, [WIT], {"lijn": false})

## Drie potten verf: rood, geel en blauw.
static func tas_verf(t: Penseel) -> void:
	for q: Array in [[7.6, 7.4, Palet.GEEL, 3], [20.4, 7.4, Palet.BLAUW, 4], [14, 14.6, Palet.ROOD, 3]]:
		var x: float = q[0]
		var y: float = q[1]
		var rij: Array = q[2]
		var toon: int = q[3]
		t.vh([[x - 6.2, y], [x + 6.2, y], [x + 6.2, y + 9.4], [x + 3.6, y + 11.8], [x - 3.6, y + 11.8], [x - 6.2, y + 9.4]], rij, {"toon": toon})
		t.bk(x + 2.4, y, x + 5.4, y + 9.6, rij, {"toon": toon - 1, "op": true, "glad": true})
		t.st([[x - 5.8, y + 9.2], [x - 3.4, y + 11], [x + 3.4, y + 11], [x + 5.8, y + 9.2]], 1.4, [Palet.STEEN[2]], {"op": true})
		t.ov(x, y, 6.4, 3.0, Palet.STEEN, {"toon": 1})
		t.ov(x, y + 0.2, 4.7, 1.9, rij, {"toon": toon - 2, "lijn": false, "glad": true})
		t.vh([[x - 4.4, y + 1], [x - 1.4, y + 2], [x - 1.4, y + 5.4], [x - 2.4, y + 6.6], [x - 3.2, y + 4.8], [x - 4.4, y + 4.2]], rij, {"toon": toon - 2, "lijn": false, "glad": true})

## Een houten kistje vol thee, met een dampende kop erop getekend.
static func tas_thee(t: Penseel) -> void:
	for q: Array in [[7, 8.4, 3.6, -30], [12, 6.2, 3.8, -70], [17, 6.4, 3.8, -110], [21.6, 8.6, 3.6, -150], [14.4, 8.8, 3.4, -90]]:
		var h := deg_to_rad(q[3])
		t.vh([[q[0] - sin(h) * 2, q[1] + cos(h) * 2 + 2], [q[0] + cos(h) * q[2], q[1] + sin(h) * q[2]], [q[0] + sin(h) * 2, q[1] - cos(h) * 2 + 2], [q[0] - cos(h) * 2, q[1] + 5]], Palet.LOOF, {"toon": 3 if int(q[3]) % 40 else 2})
	t.bk(2.4, 10.8, 25.6, 25.6, Palet.HOUT, {"toon": 2, "rond": 1})
	t.bk(2.4, 10.8, 25.6, 13.8, Palet.HOUT, {"toon": 1, "rond": 1})
	t.st([[3.4, 19.6], [24.6, 19.6]], 0.9, [Palet.HOUT[4]], {"lijn": false})
	for x: float in [4.2, 23.8]: for y: float in [16.4, 23]: t.ov(x, y, 0.8, 0.8, [Palet.HOUT[5]], {"lijn": false})
	t.ov(14, 19, 7.4, 6.4, Palet.PLEISTER, {"toon": 0})
	t.ring(17.2, 20, 3.0, 2.6, 1.3, [Palet.HERFST[3]], {"lijn": false})
	t.vh([[9.8, 17.4], [16.8, 17.4], [16.4, 22], [14.8, 23.8], [11.8, 23.8], [10.2, 22]], Palet.HERFST, {"toon": 3, "lijn": false})
	for x: float in [11.6, 14.6]: t.slinger([[x, 16.4], [x + 0.9, 15.2], [x, 14.0]], 1.0, [Palet.STEEN[4]], {"lijn": false})

## Een tros van drie bananen aan een donkere steel, allemaal met dezelfde bocht.
static func tas_bananen(t: Penseel) -> void:
	for q: Array in [[[[19.4, 6.4], [13.6, 7.8], [8.2, 11.0], [3.4, 11.8]], 2.7], [[[20.4, 6.0], [18.0, 12.4], [11.8, 17.4], [4.2, 18.8]], 3.0], [[[22.0, 5.8], [23.4, 13.4], [17.6, 21.4], [7.4, 24.8]], 3.4]]:
		t.vh(_banaan(q[0], q[1]), Palet.GEEL, {"toon": 2})
		var rug: Array = q[0].map(func(p: Array) -> Array: return [p[0] + 0.2, p[1] + 0.7])
		t.slinger(rug, 1.0, [Palet.GEEL[3]], {"op": true, "glad": true})      # de ribbel over zijn rug
		t.ov(q[0][3][0], q[0][3][1], 1.5, 1.3, [Palet.HOUT[5]], {"op": true, "glad": true})
	t.st([[20.8, 7.2], [22.2, 3.4]], 3.4, Palet.HOUT, {"toon": 4})
	t.st([[20.4, 8.8], [21.0, 7.0]], 2.6, [Palet.GEEL[4]], {"op": true, "glad": true, "lijn": false})

## Een banaan langs deze punten: smal aan de punten, dik in het midden.
static func _banaan(punten: Array, dik: float) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var voor: Array = punten[maxi(0, i - 1)]
		var na: Array = punten[mini(punten.size() - 1, i + 1)]
		var bij := Vector2(na[0] - voor[0], na[1] - voor[1]) / 6.0
		c.add_point(Vector2(punten[i][0], punten[i][1]), -bij, bij)
	var heen: Array = []
	var terug: Array = []
	var lang := c.get_baked_length()
	for i in 13:
		var p := c.sample_baked(lang * i / 12.0)
		var n := (c.sample_baked(lang * minf(1.0, (i + 0.5) / 12.0)) - c.sample_baked(lang * maxf(0.0, (i - 0.5) / 12.0))).normalized().orthogonal() * dik * (0.34 + 0.66 * sin(PI * (0.08 + i / 12.0 * 0.86)))
		heen.append([p.x + n.x, p.y + n.y])
		terug.push_front([p.x - n.x, p.y - n.y])
	return heen + terug

## Jouw kwast: een houten steel, een blinkende bus, en haren die al in de verf zaten.
static func tas_kwast(t: Penseel) -> void:
	t.st([[14.6, 13.4], [24.8, 3.2]], 3.6, Palet.HOUT, {"toon": 2})
	t.ov(24.6, 3.6, 0.8, 0.8, [Palet.HOUT[5]], {"lijn": false})
	t.vh([[9.6, 11.4], [13.0, 9.6], [18.4, 15.0], [16.6, 18.4]], Palet.STEEN, {"toon": 2})
	t.st([[12.2, 11.4], [16.6, 15.8]], 1.1, [Palet.STEEN[4]], {"op": true, "glad": true})
	t.vh([[10.2, 11.2], [16.8, 17.8], [15.6, 22.0], [11.4, 25.0], [2.6, 25.4], [3.0, 16.6], [6.0, 12.4]], Palet.HOUT, {"toon": 4})
	for q: Array in [[[12.4, 15.6], [7.6, 20.4]], [[10.0, 13.6], [6.0, 17.6]], [[14.4, 18.0], [10.6, 21.8]]]: t.st(q, 0.9, [Palet.HOUT[5]], {"op": true, "glad": true})
	t.vh([[4.6, 14.6], [6.4, 17.0], [7.0, 19.4], [9.6, 21.2], [11.4, 21.8], [13.4, 23.6], [11.4, 25.0], [2.6, 25.4], [3.0, 16.6]], Palet.BLAUW, {"toon": 2, "lijn": false})
	t.st([[5.0, 18.6], [5.2, 21.4]], 1.4, [Palet.BLAUW[0]], {"op": true, "glad": true})

static func tas_ketel(t: Penseel) -> void: _ketel(t, false)
static func tas_ketel_vol(t: Penseel) -> void: _ketel(t, true)

## De koperen ketel van Baba, zoals hij op het fornuis staat (plekken/werkplaats). Vol: het deksel is eraf, het water golft boven de rand uit, en er hangt een druppel aan de tuit.
static func _ketel(t: Penseel, vol: bool) -> void:
	var r: Array = Palet.HERFST
	t.ring(12.0, 11.6, 8.4, 9.6, 2.0, r, {"toon": 4, "van": 180.0, "tot": 360.0})
	t.st([[8.4, 3.4], [12.0, 2.6], [15.6, 3.4]], 2.8, Palet.HOUT, {"toon": 5})
	t.vh([[19.6, 17.4], [22.2, 15.0], [23.2, 7.6], [27.0, 7.6], [26.8, 13.0], [24.6, 17.4], [21.0, 21.6]], r, {"toon": 2})
	t.vh([[5.6, 12.8], [18.4, 12.8], [21.6, 17.4], [22.4, 21.4], [20.2, 25.4], [3.8, 25.4], [1.6, 21.4], [2.4, 17.4]], r, {"toon": 3})
	t.vh([[15.0, 14.8], [18.0, 14.8], [20.2, 18.0], [20.6, 21.0], [19.0, 22.8], [18.4, 18.4]], r, {"toon": 1, "op": true, "glad": true})      # de glans van koper
	t.st([[3.2, 23.8], [20.6, 23.8]], 1.0, [r[4]], {"op": true, "glad": true})
	if vol:
		t.ov(12.0, 12.6, 7.2, 2.8, r, {"toon": 1})
		t.ov(12.0, 12.4, 6.0, 2.0, [Palet.WATER[3]], {"lijn": false})
		t.vh([[6.4, 13.0], [6.6, 9.6], [9.0, 11.0], [10.6, 8.8], [12.2, 7.4], [14.0, 8.4], [15.4, 11.2], [17.4, 10.0], [17.4, 13.0]], Palet.WATER, {"toon": 2, "lijn": false})
		t.st([[9.0, 12.4], [15.0, 12.4]], 1.0, [Palet.WATER[1]], {"op": true, "glad": true})
		t.vh([[26.0, 14.8], [27.4, 18.2], [27.0, 20.2], [25.0, 20.2], [24.6, 18.2]], Palet.WATER, {"toon": 3})
	else:
		t.ov(12.0, 12.4, 7.2, 2.6, r, {"toon": 2})
		t.ov(12.0, 9.4, 2.0, 1.7, Palet.GEEL, {"toon": 3})

## Een doos lucifers, half open. Dezelfde doos ligt in het bootje van Noen: blauw, met een vlam erop.
static func tas_lucifers(t: Penseel) -> void:
	for i in 4:
		t.st([[7.4 + i * 4.4, 13], [6.0 + i * 5.2, 6.4]], 2.0, Palet.HOUT, {"toon": 0})
		t.ov(5.8 + i * 5.3, 5.0, 2.2, 2.6, Palet.ROOD, {"toon": 2})
	t.bk(3.4, 10.6, 24.6, 15.0, Palet.WITHOUT, {"toon": 1})
	t.bk(2.2, 13.0, 25.8, 25.6, Palet.BLAUW, {"toon": 3, "rond": 1.0})
	t.bk(2.2, 22.6, 25.8, 25.6, Palet.GROT, {"toon": 3, "lijn": false})
	t.vh([[14.2, 13.8], [16.0, 16.6], [17.6, 18.8], [16.6, 21.2], [14.0, 22.0], [11.4, 21.2], [10.4, 18.8], [11.6, 17.2], [12.6, 17.8], [13.0, 15.8]], Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[14.0, 17.8], [15.4, 19.6], [14.0, 21.4], [12.6, 19.6]], [Palet.HERFST[3]], {"lijn": false, "glad": true})

## Het briefje uit de toren, met een vouw en een omgekruld hoekje, en drie doffe vormen: ضَوْء uit de woordenbank zonder lichtje en zonder tekens. Het blijft dof tot verhaal 7.
static func tas_briefje(t: Penseel) -> void:
	t.vh([[2.4, 6.6], [23.6, 3.6], [25.8, 20.8], [21.2, 24.2], [4.6, 25.4]], Palet.PLEISTER, {"toon": 0})
	t.vh([[25.8, 20.8], [21.2, 24.2], [20.8, 20.0]], Palet.PLEISTER, {"toon": 3})
	t.st([[13.4, 5.4], [14.6, 24.6]], 0.9, [Palet.PLEISTER[2]], {"op": true, "glad": true})
	t.zet(4, 9, INKT_KLEIN, {"#": INKT_DOF})

const INKT_DOF := Color("#675C80")
const INKT_KLEIN := [
	".................##..",
	"...............##..#.",
	".##....##.....#....#.",
	"#..#..#..#.#..#...#..",
	"#.....#..#.#.#..##...",
	".###...###########...",
	"#........#...........",
	"........#............",
	".....###............."]

## Een leeg vakje: ingedrukt papier.
static func tas_vak(t: Penseel) -> void:
	t.bk(0, 0, 36, 36, [RAND], {"rond": 5, "lijn": false, "glad": true})
	t.bk(2, 2, 34, 34, [PAPIER.lerp(RAND, 0.30)], {"rond": 3.6, "lijn": false, "glad": true})
	t.bk(2, 5, 34, 34, [PAPIER.lerp(RAND, 0.10)], {"rond": 3.6, "lijn": false, "glad": true})

## De schoudertas: van stevig doek, met een grote flap waar de speldjes op komen (`speldjes` in spul.json).
static func tas_tas(t: Penseel) -> void:
	t.slinger([[7, 22], [8, 11], [17, 4.4], [30, 2.6], [43, 4.4], [52, 11], [53, 22]], 3.6, Palet.HOUT, {"toon": 3})
	t.vh([[4.6, 16], [55.4, 16], [57.4, 46], [54.6, 53.6], [5.4, 53.6], [2.6, 46]], Palet.MINT, {"toon": 4})
	t.vh([[3.6, 14], [56.4, 14], [57.2, 38], [54, 45.6], [6, 45.6], [2.8, 38]], Palet.MINT, {"toon": 3})
	t.vh([[4.8, 15.2], [55.2, 15.2], [55.8, 37.6], [53.2, 44.4], [6.8, 44.4], [4.2, 37.6]], Palet.MINT, {"toon": 2, "op": true, "glad": true})
	for i in 14: t.st([[6.0 + i * 3.6, 42.8], [7.6 + i * 3.6, 42.8]], 0.9, [Palet.MINT[0]], {"lijn": false})      # een stiksel
	for x: float in [14, 46]:
		t.bk(x - 2.6, 40.6, x + 2.6, 51.4, Palet.HOUT, {"toon": 3, "rond": 1.2})
		t.bk(x - 3.4, 44.8, x + 3.4, 49.8, Palet.GEEL, {"toon": 2, "rond": 1})
		t.bk(x - 1.6, 46.4, x + 1.6, 48.2, [Palet.HOUT[4]], {"lijn": false})

## Vier plekken voor een speldje op de flap, twee naast elkaar en dan de rij eronder; de eerste zit rechtsboven: [x, y, b, h] in het plaatje van tas/tas.
const SPELDJES := [[31, 16, 23, 12], [6, 16, 23, 12], [31, 29, 23, 11], [6, 29, 23, 11]]

# ------------------------------------------------------------------ knopjes

static func knop_oor(t: Penseel) -> void: Knoppen.knop_oor(t)

## Hetzelfde oor, stil: een streepje erdoor, in de kleur van een potlood.
static func knop_oor_uit(t: Penseel) -> void:
	t.schuif = Vector2(1.0, 0)
	Knoppen._oor(t)
	t.schuif = Vector2.ZERO
	_streep(t)

static func _streep(t: Penseel) -> void:
	t.st([[4.4, 20], [20.6, 3.6]], 4.6, [WIT], {"lijn": false, "glad": true})
	t.st([[3.6, 20.8], [21.4, 2.8]], 2.4, [PAARS[4]], {"lijn": false, "glad": true})

## Voor grote mensen: een groot en een klein poppetje.
static func knop_groot(t: Penseel) -> void:
	t.vh([[1.8, 22.4], [2.4, 15.4], [5, 12], [12, 12], [14.6, 15.4], [15.2, 22.4]], PAARS, {"toon": 3})
	t.ov(8.6, 6.8, 4.8, 5.0, PAARS, {"toon": 2, "bol": true})
	t.vh([[13.4, 22.4], [13.8, 18.4], [15.6, 16.2], [20.2, 16.2], [22, 18.4], [22.4, 22.4]], Palet.GEEL, {"toon": 3})
	t.ov(17.9, 13, 3.4, 3.4, Palet.GEEL, {"toon": 2, "bol": true})

static func knop_terug(t: Penseel) -> void: Knoppen.knop_weg(t)
static func knop_nogeens(t: Penseel) -> void: Knoppen.knop_nogeens(t)
static func knop_verder(t: Penseel) -> void: Knoppen.knop_verder(t)
static func knop_geluid(t: Penseel) -> void: Knoppen.knop_geluid(t)

## De luidspreker met hetzelfde streepje als het oor.
static func knop_stil(t: Penseel) -> void:
	t.schuif = Vector2(3.0, 0)
	Knoppen._toeter(t)
	t.schuif = Vector2.ZERO
	_streep(t)

static func knop_sluit(t: Penseel) -> void: Knoppen.knop_klaar(t)

## Volledig scherm: vier hoeken die uit elkaar gaan.
static func knop_scherm(t: Penseel) -> void:
	for q: Array in [[2.4, 2.4, 1, 1], [21.6, 2.4, -1, 1], [2.4, 21.6, 1, -1], [21.6, 21.6, -1, -1]]:
		var x: float = q[0]
		var y: float = q[1]
		t.vh([[x, y], [x + 7.6 * q[2], y], [x + 7.6 * q[2], y + 3.4 * q[3]], [x + 3.4 * q[2], y + 3.4 * q[3]], [x + 3.4 * q[2], y + 7.6 * q[3]], [x, y + 7.6 * q[3]]], PAARS, {"toon": 3, "lijn": false})
