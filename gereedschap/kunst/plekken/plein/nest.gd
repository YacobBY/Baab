# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het nest op de schoorsteen: dat is Noen. De dikke rand van takken loopt precies zoals de letter, en het ei ligt waar zijn puntje hoort.
##   Nest.nest({"wiebel": -1.0})        het ei helt naar links; 1.0 naar rechts, 0 ligt stil
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")

## De lijn die het kind schrijft, van de rechterpunt naar de linker, en het puntje (spel/kern/letters.json, noen_los: x naar rechts, y omlaag, in
## letterhonderdsten). Zo dik als de letter met ogen is het vak eromheen 121 x 145; op het plein is dat 46 x 56 kunstpixels.
const NOEN := [[101.0, -84.0], [102.3, -74.3], [104.5, -61.2], [107.9, -48.7], [112.5, -37.1], [116.8, -25.2], [118.6, -13.8], [116.5, -2.2], [111.3, 8.7], [103.9, 17.7],
	[94.4, 24.4], [83.2, 29.4], [71.6, 32.4], [59.4, 33.0], [47.0, 30.8], [36.2, 25.7], [27.5, 17.5], [21.0, 6.8], [18.2, -4.9], [19.7, -17.6], [23.2, -30.4], [26.0, -40.0]]
const PUNTJE := [60.0, -91.0]
const VAK := Vector2(46, 56)              ## zo groot is de letter over het nest heen
const HOEK := Vector2(12, 11)             ## waar dat vak begint, in de tekening
const VOET := Vector2i(35, 67)            ## het voetpunt: midden onder het nest, op de rand van de schoorsteen
const B := 72
const H := 74

const TAK := [Color("#EBCB9E"), Color("#D6AC7C"), Color("#BC8E62"), Color("#9C7350"), Color("#7C5842"), Color("#604538"), Color("#4E3A34")]
const STRO := [Color("#FFF6D8"), Color("#FAE7B8"), Color("#F0D396"), Color("#DDB878"), Color("#C0975F")]
const EI := [Color("#FFFEFA"), Color("#F6ECE6"), Color("#DCCDD6")]
const EIRAND := Color("#8E7A86")

static func _punt(q: Array) -> Vector2:
	return Vector2((q[0] - 7.74) * VAK.x / 121.36, (q[1] + 101.5) * VAK.y / 145.0) + HOEK

static func nest(p := {}) -> Art.Plaat:
	var lijn := PackedVector2Array(NOEN.map(func(q: Array) -> Vector2: return _punt(q)))
	var lang := PackedFloat32Array([0.0])
	for i in range(1, lijn.size()): lang.append(lang[-1] + lijn[i].distance_to(lijn[i - 1]))
	var links := lijn[-1]
	var rechts := lijn[0]
	var t := Penseel.new(B, H)
	_kom(t, lijn, links, rechts)
	_ei(t, _punt(PUNTJE), p.get("wiebel", 0.0))
	_sprieten(t, _punt(PUNTJE) + Vector2(0.0, 9.0))
	_rand(t, lijn, lang)
	# takjes die uitsteken: een waaiertje bij elke punt, en hier en daar een
	for q: Array in [[lijn[2], Vector2(6.5, -14.5), 2], [lijn[2], Vector2(1.5, -17.5), 3], [lijn[2] + Vector2(-1, 0), Vector2(-3.5, -13.0), 1], [lijn[3] + Vector2(1, 0), Vector2(8.0, -7.0), 3],
			[lijn[19], Vector2(-2.0, -11.5), 1], [lijn[19] + Vector2(-1, 0), Vector2(-6.5, -8.5), 3], [lijn[19] + Vector2(1, 0), Vector2(3.0, -9.5), 2], [lijn[18] + Vector2(-2, 2), Vector2(-7.5, -1.5), 4],
			[lijn[6] + Vector2(2, 0), Vector2(7.0, -3.5), 2], [lijn[8] + Vector2(2, 1), Vector2(7.5, 2.0), 4], [lijn[16] + Vector2(-1, 2), Vector2(-7.5, 2.5), 3], [lijn[14] + Vector2(0, 2), Vector2(-6.0, 3.0), 5]]:
		var n := ceili((q[1] as Vector2).length())
		for i in n + 1: t._stip(floori(q[0].x + q[1].x * i / n), floori(q[0].y + q[1].y * i / n), TAK[mini(6, q[2] + int(i < n / 3))])
	return Art.Plaat.new(t.klaar(), -VOET.x, -VOET.y)

## De kom: alles binnen de lijn. Bovenin een berg stro, daaronder de gevlochten voorkant, lichter dan de rand.
static func _kom(t: Penseel, lijn: PackedVector2Array, links: Vector2, rechts: Vector2) -> void:
	var kom := lijn.duplicate()
	var mx := _punt(PUNTJE).x
	for q: Array in [[-12.0, 20.0], [-10.5, 16.0], [-8.0, 13.4], [-4.0, 11.6], [4.0, 11.4], [8.0, 13.0], [11.5, 15.6], [15.0, 17.6]]: kom.append(Vector2(mx + q[0], HOEK.y + q[1]))
	var hart := Vector2(mx + 1.5, HOEK.y + 21.0)
	t._vorm(func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, kom), STRO, {"toon": 2, "glad": true, "lijn": false})
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, _c: Color) -> Color:
		var q := Vector2(x + 0.5, y + 0.5)
		var u := clampf((q.x - links.x) / (rechts.x + 4.0 - links.x), 0.0, 1.0)
		var rand := HOEK.y + 26.5 + 5.5 * sin(u * PI) - 5.0 * u * u                 # de voorste rand hangt een beetje door
		if q.y < rand:                                                              # stro: sprietjes alle kanten op
			var s := Ruis.heel(floori((x + y * (1 if (x / 5 + y / 4) % 2 else -1)) / 2.0), y / 3, 5) % 9
			var diep := (rand - q.y) / 16.0
			return STRO[clampi((2 if s < 4 else 1 if s < 7 else 3) + int(diep < 0.2) + int(q.x < links.x + 8.0) - int(diep > 0.6 and q.x > mx), 0, 4)]
		var af := q - hart
		var ring := af.length() / 2.9 + sin(af.angle() * 6.0) * 0.6                  # takjes liggen in lagen, om en om
		var toon := 1.3 + (Ruis.punt(floori(af.angle() * 4.0 + floorf(ring) * 1.7), floori(ring), 9) - 0.5) * 1.7 - (q.x - hart.x) / 30.0 + (q.y - hart.y - 14.0) / 30.0
		if fposmod(ring, 1.0) < 0.34: toon += 1.5
		if q.y < rand + 1.5: toon -= 1.2
		return TAK[clampi(roundi(toon), 0, 4)])

## De rand: een dikke streng takken, om elkaar gedraaid, die naar de punten toe dunner wordt.
static func _rand(t: Penseel, lijn: PackedVector2Array, lang: PackedFloat32Array) -> void:
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5, y + 0.5)
			var af := 1e9
			var langs := 0.0
			var kant := 0.0
			for i in lijn.size() - 1:
				var c := Geometry2D.get_closest_point_to_segment(q, lijn[i], lijn[i + 1])
				var d := q.distance_to(c)
				if d < af:
					af = d
					langs = lang[i] + c.distance_to(lijn[i])
					kant = signf((lijn[i + 1] - lijn[i]).cross(q - lijn[i])) * d      # onder nul = de buitenkant
			var dik := lerpf(1.7, 4.4, smoothstep(0.0, 17.0, langs)) if langs < 17.0 else lerpf(1.7, 4.4, smoothstep(0.0, 12.0, lang[-1] - langs))
			if af > dik + (Ruis.punt(floori(langs / 3.0), int(kant > 0.0), 6) - 0.5) * 1.4: continue
			var streng := (kant + langs * 0.42) / 2.6
			var toon := 3.5 + (Ruis.punt(floori(streng), floori(langs / 9.0), 8) - 0.5) * 1.7 + (1.1 if fposmod(streng, 1.0) < 0.34 else 0.0)
			toon += (0.9 if af > dik - 1.0 else 0.0) - clampf((q.x - _punt(PUNTJE).x) / 26.0, -0.6, 0.9)
			t._stip(x, y, TAK[clampi(roundi(toon), 1, 6)])

## Het ei: met zijn punt omhoog, licht van rechtsboven. Het draait om zijn onderkant.
static func _ei(t: Penseel, m: Vector2, wiebel: float) -> void:
	var voet := m + Vector2(0.0, 7.8)
	for y in range(int(m.y) - 12, int(m.y) + 11):
		for x in range(int(m.x) - 13, int(m.x) + 14):
			var q := (Vector2(x + 0.5, y + 0.5) - voet).rotated(-wiebel * 0.27) + Vector2(0.0, 7.8)
			var ry := 9.8 if q.y < 0.0 else 7.8
			if Vector2(q.x / 7.3, q.y / ry).length() > 1.0:
				if Vector2(q.x / 8.3, q.y / (ry + 1.0)).length() < 1.0: t._stip(x, y, EIRAND)
				continue
			var l := Vector2((q.x - 1.8) / 7.3, (q.y + 2.2) / 9.0).length()
			t._stip(x, y, EI[0] if l < 0.66 else EI[1] if l < 0.96 else EI[2])

## Het ei ligt in het stro: aan de voet vallen er sprietjes en een veertje overheen.
static func _sprieten(t: Penseel, voet: Vector2) -> void:
	for x in range(-11, 12):
		var hoog := x * x * 0.03 + Ruis.punt(x, 3, 2) * 1.8 if absi(x) < 9 else 1.6
		for i in int(hoog) + 3: t._stip(floori(voet.x) + x + (i / 3) * (1 if Ruis.heel(x, 1, 8) % 2 else -1), floori(voet.y) + 1 - i, STRO[clampi(1 + Ruis.heel(x, i / 3, 4) % 3 - int(i > hoog and x > 0), 0, 4)])
	for q: Array in [[-8, 0, 0], [-7, -1, 0], [-6, -1, 1], [6, 0, 0], [7, -1, 0], [8, -1, 0], [9, 0, 1]]: t._stip(floori(voet.x) + q[0], floori(voet.y) + q[1], [Color("#FFFEFA"), Color("#E9DEE6")][q[2]])
