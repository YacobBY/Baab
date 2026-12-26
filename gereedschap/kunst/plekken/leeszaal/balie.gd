# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De balie van de leeuw, met zijn bord, de koektrommel en de zak dadels.
##   Balie.trommel({"stand": "wipt"})       "" dicht, "wipt" het deksel springt even op, "zonder" geen deksel, "koekjes" geen deksel en vol, "om" het deksel ligt er ondersteboven op
##   Balie.deksel({})                       het deksel los, zoals het wegvliegt
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Zaal := preload("zaal.gd")
const Fornuis := preload("res://plekken/werkplaats/fornuis.gd")
const LEEG: Color = Palet.HOUT[6]

static func _hout(v: Vel, q: Array) -> void:
	for y in range(q[1] - 1, q[3] + 1):
		for x in range(q[0] - 1, q[2] + 1):
			if x < q[0] or x >= q[2] or y < q[1] or y >= q[3]: v.zet(x, y, R.BORD, 6 if y < q[1] or x >= q[2] else 3)
			else: v.kleur(x, y, LEEG)

## De balie zelf: een breed blad, en eronder panelen van notenhout.
static func balie(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BALIE
	var r := float(q[2])
	v.blok(-4, M.BLAD + 4, r - 4, q[3], R.NOOT, 3)
	for x: float in [2.0, r - 14.0]:                                          # twee zuiltjes
		v.blok(x, M.BLAD + 6, x + 8, q[3] - 5, R.NOOT, 2)
		v.blok(x + 3, M.BLAD + 9, x + 5, q[3] - 9, R.NOOT, 4, {"kant": false, "lijn": false})
	v.blok(-4, q[3] - 5, r - 2, q[3], R.NOOT, 4)
	v.vh([[-4, q[1]], [r - 5, q[1]], [r, M.BLAD], [-4, M.BLAD]], R.NOOT, func(x: int, y: int) -> int: return 2 if Ruis.punt(x / 11, y, 6) < 0.18 else 1)
	v.blok(-4, M.BLAD, r + 1, M.BLAD + 4, R.NOOT, 3)
	v.blok(-4, M.BLAD, r + 1, M.BLAD + 1, R.NOOT, 0, {"kant": false, "lijn": false})
	v.omlijn(6)
	# kruimels op het blad, bij de trommel
	for k: Array in [[82, 218], [85, 221], [117, 220], [79, 222], [114, 216]]: if v.vol(k[0], k[1]): v.zet(k[0], k[1], R.KAFT, 1)
	return v.plaat(Vector2i(0, q[3]), Zaal.licht)

## Het bord met de vraag. Het hangt aan twee koperen haakjes, want het gaat straks mee.
static func bord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BALIEBORD
	for x: int in [q[0] + 8, q[2] - 10]: v.blok(x, q[1] - 7, x + 3, q[1] - 2, R.GOUD, 2)
	v.blok(q[0] - 3, q[1] - 3, q[2] + 3, q[3] + 3, R.LAK, 4, {"rond": 2.0})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.LAK, 5, {"kant": false, "lijn": false})
	for s: Array in [[q[0] - 2, q[1] - 2], [q[2], q[1] - 2], [q[0] - 2, q[3]], [q[2], q[3]]]: v.blok(s[0], s[1], s[0] + 2, s[1] + 2, R.GOUD, 1, {"kant": false, "lijn": false})
	v.omlijn(6)
	_hout(v, q)
	var voet := Vector2i((q[0] + q[2]) / 2, q[3])
	var pl := v.plaat(voet, Zaal.licht)
	return pl if not p.get("licht", false) else Fornuis.schijn(pl, Rect2(q[0] - 4 - voet.x, q[1] - 4 - voet.y, q[2] - q[0] + 8, q[3] - q[1] + 8), -999)

# ------------------------------------------------------------------ de koektrommel

const DIEP := 6.0                    ## zo ver gaat het deksel over de trommel heen, onder zijn bord

static func trommel(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new(270, 360)
	var m := float(M.TROMMEL.x)
	var o := float(M.TROMMEL.y)
	# de trommel zelf: rood, met een lichte band
	v.vh([[m - 13, o - 16], [m + 13, o - 16], [m + 13, o - 2.4], [m + 9, o - 0.2], [m, o + 0.6], [m - 9, o - 0.2], [m - 13, o - 2.4]], R.ROOD, _rond(m, 13.0, 3))
	for x in range(int(m) - 13, int(m) + 13): for y: int in [int(o) - 7, int(o) - 6]: if v.vol(x, y): v.zet(x, y + int(1.6 * (1.0 - pow((x + 0.5 - m) / 13.0, 2.0))), R.STEEN, 2 + int(absf(x + 0.5 - m) > 9.0))
	for q: Array in [[m - 6.6, o - 3.4], [m + 0.4, o - 2.6], [m + 7.2, o - 3.6]]:      # er staan koekjes op geschilderd
		v.ov(q[0], q[1], 2.4, 2.2, R.KAFT, 2, {"kant": false, "lijn": false, "op": true})
		v.zet(int(q[0]), int(q[1]), R.NOOT, 6)
	if stand in ["zonder", "koekjes", "wipt", "om"]:
		v.ov(m, o - 16, 13, 3.4, R.ROOD, 2)
		v.ov(m, o - 15.6, 11.4, 2.6, R.NOOT, 8, {"kant": false, "lijn": false})
	if stand == "koekjes":
		for q: Array in [[m - 7, o - 18, 4.4], [m + 1, o - 20, 4.8], [m + 7.4, o - 18, 4.2], [m - 2, o - 16.6, 4.2]]:
			v.ov(q[0], q[1], q[2], q[2] * 0.86, R.KAFT, 2, {"bol": true})
			for s: Array in [[-1.6, -1.0], [1.4, 0.6], [0.4, -2.0]]: v.zet(int(q[0] + s[0]), int(q[1] + s[1]), R.NOOT, 6)
	elif stand == "": _deksel(v, m, o, 0.0)
	elif stand == "wipt":
		v.ov(m + 10, o - 19, 1.0, 1.0, R.KAFT, 1)
		_deksel(v, m, o - 9, 0.0)
	elif stand == "om": _deksel(v, m, o - 1, 0.0, true)
	v.omlijn(6)
	if stand in ["", "wipt"]: _hout(v, [M.TROMMELBORD[0], M.TROMMELBORD[1] - (9 if stand == "wipt" else 0), M.TROMMELBORD[2], M.TROMMELBORD[3] - (9 if stand == "wipt" else 0)])
	var pl := v.plaat(M.TROMMEL, Zaal.licht)
	return pl if not p.get("licht", false) else Fornuis.schijn(pl, Rect2(-15, -44, 30, 32), -999, 10.0)

## Rond, van voren gezien: links en rechts donkerder, en een glans rechts van het midden.
static func _rond(m: float, half: float, toon: int) -> Callable:
	return func(x: int, _y: int) -> int:
		var u := (x + 0.5 - m) / half
		return toon + (2 if u < -0.82 else 1 if u < -0.5 or u > 0.88 else -1 if u > 0.34 and u < 0.56 else 0)

## Een hoog, rond deksel dat ver over de trommel valt, met een leeg bordje erop en een knop erboven. om: het ligt op zijn kop, en je ziet de achterkant.
static func _deksel(v: Vel, m: float, o: float, _scheef: float, om := false) -> void:
	if om:
		v.vh([[m - 14, o - 46], [m + 14, o - 46], [m + 14, o - 20], [m + 10, o - 17], [m, o - 16], [m - 10, o - 17], [m - 14, o - 20]], R.ROOD, _rond(m, 14.0, 4))
		v.ov(m, o - 46, 14, 3.6, R.ROOD, 3)
		v.ov(m, o - 45.6, 12, 2.6, R.NOOT, 7, {"kant": false, "lijn": false})
		return
	v.ov(m, o - 47, 3.4, 3.0, R.GOUD, 2, {"bol": true})
	v.vh([[m - 14, o - 42], [m + 14, o - 42], [m + 14, o - 12.6], [m + 10, o - 10.6], [m, o - 9.6], [m - 10, o - 10.6], [m - 14, o - 12.6]], R.ROOD, _rond(m, 14.0, 3))
	v.ov(m, o - 42, 14, 3.2, R.ROOD, 2)
	v.ov(m, o - 42.4, 9.5, 1.8, R.ROOD, 1, {"kant": false, "lijn": false})
	for x in range(int(m) - 14, int(m) + 14): if v.vol(x, int(o - 13)): v.zet(x, int(o - 13.6 + 2.0 * (1.0 - pow((x + 0.5 - m) / 14.0, 2.0))), R.GOUD, 2 + int(absf(x + 0.5 - m) > 9.0))

static func deksel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	_deksel(v, float(M.TROMMEL.x), float(M.TROMMEL.y), 0.0)
	v.omlijn(6)
	_hout(v, M.TROMMELBORD)
	return v.plaat(M.TROMMEL, Zaal.licht)

## Een zakje van stof met dadels. Hier staat geen nee op.
static func zak(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := float(M.ZAK.x)
	var o := float(M.ZAK.y)
	for q: Array in [[m - 5, o - 17], [m, o - 19], [m + 5, o - 17], [m + 1.4, o - 15.4]]: v.ov(q[0], q[1], 3.4, 2.6, R.KERS, 4, {"bol": true})
	v.vh([[m - 9, o - 15], [m - 6, o - 13], [m, o - 12], [m + 6, o - 13], [m + 9, o - 15], [m + 11, o - 6], [m + 9, o], [m - 9, o], [m - 11, o - 6]], R.KAFT, 2)
	v.st([[m - 8, o - 10.4], [m, o - 9], [m + 8, o - 10.4]], 1.4, R.ROOD, 3, {"kant": false, "lijn": false})
	v.omlijn(6)
	return v.plaat(M.ZAK, Zaal.licht)
