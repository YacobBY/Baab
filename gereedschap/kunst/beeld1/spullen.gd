# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de tas zit, de tas zelf en de knopjes, met het penseel van tas/penseel.gd. Een naam is een regel in MATEN en een functie die zo heet (een / wordt een _).
const Penseel := preload("res://tas/penseel.gd")
const Knoppen := preload("res://tas/knoppen.gd")
const Palet := preload("res://kern/palet.gd")

const MATEN := {
	"tas/pet": [28, 28], "tas/verf": [28, 28], "tas/thee": [28, 28], "tas/vak": [36, 36], "tas/tas": [60, 56],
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
