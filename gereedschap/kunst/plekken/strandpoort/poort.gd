# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De poort zelf: twee deuren van geel hout, samen rond van boven als een halve zon met stralen; en het bord erboven.
##   poort({"stand": "dicht"})      dicht (licht door de kieren), rammel0 en rammel1, kier, half, open: dan zie je het strand, met het hutje van de beer
##   bord({"licht": false, "duw": 0})      van binnen 62 bij 26, leeg en donker: het spel tekent er de letters op
##   zonlicht({})                   de baan zon die door de open poort over de grond valt
## Voetpunt: midden onder in de opening, op de drempel.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/strandpoort/maten.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

const KIER := Color("#FFFBD0")
const VOET := Vector2i(M.HART, M.GROND)
static func licht(_x: int, _y: int) -> float: return 0.0

static func _in(x: float, y: float) -> bool:
	if y >= M.GROND or absf(x - M.HART) > M.HALF: return false
	return y >= M.BOOG or Vector2(x - M.HART, y - M.BOOG).length() <= M.HALF

static func poort(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 270)
	var weg: float = {"kier": 0.14, "half": 0.52, "open": 0.80}.get(stand, 0.0)      # zover is elke deur opengedraaid
	if weg > 0.0: _strand(v)
	for k: int in [-1, 1]: _deur(v, k, weg, {"rammel0": -1, "rammel1": 1}.get(stand, 0))
	return v.plaat(VOET, licht)

## Een deur. Hij draait van ons af, om de kant van de boog: dan wordt hij smaller, en zijn rand komt iets hoger.
static func _deur(v: Vel, k: int, weg: float, rammel: int) -> void:
	var breed := M.HALF * (1.0 - weg)
	for y in range(M.BOOG - M.HALF, M.GROND):
		for i in ceili(breed):
			var x := M.HART + k * (M.HALF - i) - (1 if k > 0 else 0)
			var u := M.HALF - (i + 0.5) * M.HALF / breed          # zover van het midden zat dit stukje toen hij dicht was
			var schuin := (i / breed) * 9.0 * weg
			var yy := y + schuin * (0.25 if y < M.BOOG else (0.25 - 1.25 * (y - M.BOOG) / float(M.GROND - M.BOOG)))      # onderaan loopt hij weg naar achteren
			var bron := _hout(k * u, y + 0.5, rammel)
			if bron.is_empty() or not _in(M.HART + k * u, y + 0.5): continue
			if bron[0] is Color:
				if weg == 0.0: v.kleur(x, roundi(yy), bron[0])
				else: v.zet(x, roundi(yy), R.GEEL, 5)
			else: v.zet(x, roundi(yy), bron[0], bron[1] + (1 if weg > 0.0 and k > 0 else 0) + (3 if i >= ceili(breed) - 1 and weg > 0.0 else 0))

## Het hout, gezien van voren: [rij, toon], of [Color] waar het licht door een kier schijnt. x vanaf het midden.
static func _hout(x: float, y: float, rammel: int) -> Array:
	var q := Vector2(x, y - M.BOOG)
	if absf(x) < 1.0 + 0.6 * absi(rammel) and y < M.GROND - 2: return [KIER]      # tussen de twee deuren
	if y >= M.GROND - 2: return [KIER]                                             # en eronderdoor
	if absf(x) > M.HALF - 1.0 or q.y < 0.0 and q.length() > M.HALF - 1.0: return [R.GEEL, 6]
	if q.y < 0.0:                                                                  # de halve zon
		var r := q.length()
		if r > M.HALF - 4.5: return [R.GEEL, 4 if r > M.HALF - 1.8 else 3]
		if r < 12.0: return [R.GEEL, 5 if r > 10.8 else 0 if r < 7.0 and q.x > -3.0 else 1]
		var h := fposmod(rad_to_deg(q.angle()) + 180.0, 180.0) / 20.0
		var straal := floori(h)
		var naad := absf(h - roundf(h)) * r * 0.349
		if naad < 0.7: return [KIER] if straal % 2 == 0 or r > 20.0 else [R.GEEL, 6]
		return [R.GEEL, (1 if straal % 2 == 0 else 3) + (1 if Ruis.punt(int(r * 0.7), straal, 5) < 0.16 else 0) + (1 if naad < 1.6 else 0)]
	if q.y < 7.0: return [R.GEEL, 1 if q.y < 1.5 else 5 if q.y > 5.8 else 2 + (1 if Ruis.punt(int(x + 40) / 6, int(q.y), 3) < 0.25 else 0)]      # een balk
	var balk := q.y > 47.0 and q.y < 54.0
	var u := absf(x) - 1.0
	var plank := floori(u / 9.0)
	var f := fposmod(u, 9.0)
	if balk: return [R.IJZER, 5] if absf(f - 4.5) < 1.0 and absf(q.y - 50.5) < 1.0 else [R.GEEL, 1 if q.y < 48.5 else 5 if q.y > 52.8 else 2]
	if f < 1.0 and plank > 0: return [KIER] if Ruis.punt(plank, int(y / 11.0), 31 + int(signf(x))) < 0.72 else [R.GEEL, 6]
	if absf(Vector2(absf(x) - 6.0, q.y - 29.0).length() - 3.4) < 1.0: return [R.IJZER, 4]      # de ring om aan te trekken
	var n := Ruis.punt(floori((y + plank * 7) / 9.0), int(x + 60), 17)
	return [R.GEEL, 2 + (plank + (1 if x > 0 else 0)) % 2 + (1 if n < 0.13 else -1 if n > 0.94 else 0) + (1 if f > 7.9 else -1 if f < 2.0 else 0)]

## Wat je door de open poort ziet: heel licht zand tot aan een streep branding, een pad van schelpen, en links het hutje van de beer met een parasol ernaast.
static func _strand(v: Vel) -> void:
	for y in range(M.BOOG - M.HALF, M.GROND):
		for x in range(M.HART - M.HALF, M.HART + M.HALF):
			if not _in(x + 0.5, y + 0.5): continue
			var kust := 165.0 + 2.0 * sin(x * 0.17) + 1.0 * sin(x * 0.41 + 1.0)
			if y < kust - 4.0: v.zet(x, y, R.ZEE, 1 + int(clampf((kust - y) / 8.0, 0.0, 2.0)) - (1 if Ruis.punt(x / 4, y, 5) > 0.9 else 0))
			elif y < kust: v.kleur(x, y, Color("#FFFFF8") if y > kust - 3.0 else Color("#DDF6F2"))
			elif y < kust + 3.0: v.zet(x, y, R.ZAND, 3)
			else: v.zet(x, y, R.ZAND, 0 + (1 if Ruis.vlek(x * 0.7, y * 2.2, 8.0, 6) > 0.62 else 0) + (1 if Ruis.punt(x, y, 9) < 0.02 else 0))
	# het hutje: planken, een rieten dak, een donkere deur
	var h := Vector2(108, 207)
	v.ov(h.x - 5, h.y, 21, 3.0, R.ZAND, 4, {"kant": false, "lijn": false})
	v.blok(h.x - 13, h.y - 20, h.x + 13, h.y, R.TEAL, func(x: int, _y: int) -> int: return 3 if posmod(x, 5) == 0 else 1 + posmod(floori(x / 5.0), 2))
	v.blok(h.x - 1, h.y - 14, h.x + 8, h.y, R.HOUT, func(x: int, _y: int) -> int: return 6 if posmod(x, 4) == 0 else 5)
	v.blok(h.x - 10, h.y - 14, h.x - 4, h.y - 8, R.DIEP, 4)
	v.vh([[h.x - 18, h.y - 18], [h.x - 9, h.y - 31], [h.x + 9, h.y - 31], [h.x + 18, h.y - 18]], R.RIET, func(x: int, y: int) -> int: return 2 + (1 if posmod(x + y / 3, 3) == 0 else 0) + (1 if y > h.y - 20 else 0))
	# een pad van schelpen ernaartoe
	for i in 9:
		var u := i / 8.0
		var q := Vector2(lerpf(114, 128, u) + 3.0 * sin(u * 5.0), lerpf(213, 243, u))
		v.ov(q.x, q.y, 1.4 + u, 1.0 + 0.5 * u, R.KLAP if i % 3 == 0 else R.WIT, 1, {"lijn": false})
	# een handdoek en een emmertje
	v.vh([[134, 219], [150, 217], [154, 227], [136, 229]], R.BLAUW, func(x: int, _y: int) -> int: return 0 if posmod(x, 6) < 3 else 3)
	v.vh([[142, 201], [148, 201], [147, 208], [143, 208]], R.KLAP, 2)

# ------------------------------------------------------------------ het zonlicht

## De zon uit de open poort: stralen over de muur, verder waar die van de deuren ophielden, en een brede baan over de grond. Doorzichtig, en het ligt achter wie er staat.
static func zonlicht(_p := {}) -> Art.Plaat:
	const TOP := 138
	const VER := 104.0
	var img := Image.create_empty(270, 336 - TOP, false, Image.FORMAT_RGBA8)
	for y in range(TOP, 336):
		for x in 270:
			var a := 0.0
			var q := Vector2(x + 0.5 - M.HART, y + 0.5 - M.BOOG)
			var buiten := maxf(0.0, (q.length() if q.y < 0.0 else absf(q.x)) - M.HALF)
			if y < M.GROND:
				if _in(x + 0.5, y + 0.5): continue
				var h := fposmod(rad_to_deg(q.angle()) + 180.0, 360.0) / 20.0
				a = 0.74 * maxf(0.0, 1.0 - buiten / 15.0)          # een gloed om de rand
				if floori(h) % 2 == 0: a = maxf(a, 0.62 * maxf(0.0, 1.0 - buiten / VER))
			else:
				var u := (y - M.GROND) / float(336 - M.GROND)
				var d := M.HALF + 1.0 + u * 60.0 - absf(x + 0.5 - M.HART + u * 10.0)
				a = 0.80 * (1.0 - u * u) * clampf(d / (3.0 + u * 12.0), 0.0, 1.0)
			a = floorf(a * 7.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 7.0
			if a > 0.0: img.set_pixel(x, y - TOP, Color(Color("#FFE680") if y < M.GROND else Color("#FFEC94"), a))
	return Art.Plaat.new(img, -M.HART, TOP - M.GROND - 1)

# ------------------------------------------------------------------ het bord

## Een breed bord op twee korte palen, boven op de poort.
static func bord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	for x: int in [12, r.size.x - 17]: t.bk(RAND + x, RAND + r.size.y - 2, RAND + x + 5, RAND + r.size.y + 3, R.HOUT, {"toon": 4})
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.HOUT, 9, 23)
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	for q: Vector2i in [Vector2i(2, 2), Vector2i(r.size.x - 3, 2), Vector2i(2, r.size.y - 3), Vector2i(r.size.x - 3, r.size.y - 3)]: t.stip([[RAND + q.x, RAND + q.y]], R.IJZER[4])
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + VOET - r.position, h, p.get("licht", false))
