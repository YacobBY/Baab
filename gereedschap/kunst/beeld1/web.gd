# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Het icoon en het wachtbeeld voor de webpagina. Aangeroepen door web.sh:  godot --headless --script res://beeld1/web.gd -- <uitmap> <lettertype.ttf>
const Doek := preload("res://beeld1/doek.gd")
const R := preload("res://beeld1/rijen.gd")
const Teken := preload("res://kern/teken.gd")
const Voordeur := preload("res://beeld1/voordeur.gd")

const MAAT := 64                      ## het icoon in kunstpixels: 8 keer is 512, 3 keer is 192
const MIDDEN := 32.0
const BOOG := 29.0

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var icoon := _icoon(a[1])
	for m: int in [192, 512]:
		var groot: Image = icoon.duplicate()
		groot.resize(m, m, Image.INTERPOLATE_NEAREST)
		Teken.bewaar(groot, "%s/icoon-%d.png" % [a[0], m])
	Teken.bewaar(Voordeur.los(), a[0] + "/wacht.png")
	print("KLAAR")
	quit(0)

func _process(_d: float) -> bool: return true

## De blauwe deur, met de zon erboven en een gouden baa erop. Loopt door tot elke rand, en alles wat telt blijft binnen een cirkel van 51: dan mag het toestel er
## een rondje of een vierkant met ronde hoeken van maken.
func _icoon(lettertype: String) -> Image:
	var d := Doek.new(MAAT, MAAT)
	d.vul(Rect2i(0, 0, MAAT, MAAT), R.MUUR, func(_x: int, _y: int) -> int: return 0)
	for y in MAAT:
		for x in MAAT:
			var p := Vector2(x + 0.5 - MIDDEN, y + 0.5 - BOOG)
			var af := p.length() if p.y < 0.0 else absf(p.x)
			var hoek := fposmod(rad_to_deg(Vector2(p.x, -p.y).angle()), 30.0)
			if af < 19.0: d.zet(x, y, R.DEUR, 3 if af > 18.0 else 0 if af > 16.4 else 1 if x % 7 == 3 and y > 28 else 0)
			elif af < 20.4: d.zet(x, y, R.STEEN, 5 if x > 20 else 2)
			elif af < 26.4: d.zet(x, y, R.STEEN, 4 if af > 25.4 else 3 if (p.y < 0.0 and hoek < 2.4) or (p.y >= 0.0 and int(p.y) % 11 == 10) else 0)
			var z := Vector2(x + 0.5 - MIDDEN, 27.0 - y - 0.5)          # de zon
			if z.y > 0.0 and z.length() < 14.0:
				var u := absf(fposmod(rad_to_deg(z.angle()) + 18.0, 36.0) - 18.0) / 180.0 * PI * z.length()
				if z.length() > 13.0 or z.y < 1.0: d.zet(x, y, R.DEUR, 3)
				elif z.length() > 5.0 and u < 0.8 or z.length() > 4.0 and z.length() < 5.4: d.zet(x, y, R.DEUR, 0)
				else: d.kleur(x, y, Voordeur.GLAS[clampi(int(z.length() / 3.4), 0, 5)])
	var letter := _letter(lettertype, 39.0, Vector2(MIDDEN, 39.8))
	var vol: Dictionary = letter[0]
	var puntje: Vector2 = letter[1].floor() + Vector2(0.5, 0.5)          # op een hele pixel, dan is het rondje rond
	for ring: int in [2, 1]:                                                        # een donkere rand, dan houdt de letter het ook klein uit
		for q: Vector2i in vol:
			for i in range(-ring, ring + 1): for j in range(-ring, ring + 1):
				if absi(i) + absi(j) <= ring and not vol.has(q + Vector2i(i, j)): d.zet(q.x + i, q.y + j, R.DEUR if ring == 2 else R.GOUD, 5 if ring == 2 else 4)
	for q: Vector2i in vol: d.kleur(q.x, q.y, R.GOUD[1] if not vol.has(q + Vector2i.UP) else R.GOUD[3] if not vol.has(q + Vector2i.DOWN) else R.GOUD[2])
	for y in range(40, MAAT):
		for x in range(20, 46):
			var af := (Vector2(x + 0.5, y + 0.5) - puntje).length()
			if af < 3.5: d.kleur(x, y, Voordeur.GLAS[0 if af < 1.5 else 1 if af < 2.6 else 2])      # het puntje is een lichtje
			elif af < 4.5: d.zet(x, y, R.GOUD, 4)
			elif af < 7.4 and not vol.has(Vector2i(x, y)) and not vol.has(Vector2i(x, y - 1)) and not vol.has(Vector2i(x, y - 2)): d.tint(x, y, -2 if af < 5.8 else -1)
	return d.klaar(func(x: int, y: int) -> float: return clampf(1.2 + Vector2(x - 40.0, y - 22.0).length() / 14.0, 0.0, 4.4))

## Een losse baa uit het lettertype, `breed` pixels breed en met het midden op `om`: [de pixels van de romp, het midden van het puntje].
func _letter(pad: String, breed: float, om: Vector2) -> Array:
	var f := FontFile.new()
	f.load_dynamic_font(pad)
	var ts := TextServerManager.get_primary_interface()
	var c: Dictionary = ts.font_get_glyph_contours(f.get_rids()[0], 200, ts.font_get_glyph_index(f.get_rids()[0], 200, 0x0628, 0))
	var lijnen: Array = []
	var van := 0
	for eind: int in c["contours"]:
		lijnen.append(_rond(c["points"].slice(van, eind + 1)))
		van = eind + 1
	var k := Rect2(lijnen[0][0], Vector2.ZERO)
	for l: PackedVector2Array in lijnen: for q in l: k = k.expand(q)
	var schaal := breed / k.size.x
	lijnen.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool: return a.size() > b.size())          # de kleinste omtrek is het puntje
	var punt := Rect2(lijnen[1][0], Vector2.ZERO)
	for q: Vector2 in lijnen[1]: punt = punt.expand(q)
	var uit := {}
	for y in MAAT:
		for x in MAAT:
			var raak := 0
			for i in 9:                                                              # negen proefpunten per pixel
				var p := (Vector2(x + (i % 3 + 0.5) / 3.0, y + (i / 3 + 0.5) / 3.0) - om) / schaal
				raak += int(Geometry2D.is_point_in_polygon(p + k.get_center(), lijnen[0]))
			if raak >= 3: uit[Vector2i(x, y)] = true
	return [uit, (punt.get_center() - k.get_center()) * schaal + om]

## Een omtrek van een TrueType-letter als veelhoek: punten met z = 0 zijn trekpunten van een boogje.
static func _rond(punten: PackedVector3Array) -> PackedVector2Array:
	var alle: Array = []
	for i in punten.size():
		var a := punten[i]
		var b := punten[(i + 1) % punten.size()]
		alle.append(a)
		if a.z != 1.0 and b.z != 1.0: alle.append(Vector3((a.x + b.x) / 2.0, (a.y + b.y) / 2.0, 1.0))
	var uit := PackedVector2Array()
	for i in alle.size():
		var q: Vector3 = alle[i]
		if q.z == 1.0:
			uit.append(Vector2(q.x, q.y))
			continue
		var a: Vector3 = alle[(i - 1 + alle.size()) % alle.size()]
		var b: Vector3 = alle[(i + 1) % alle.size()]
		for j in range(1, 6): uit.append(Vector2(a.x, a.y).lerp(Vector2(q.x, q.y), j / 6.0).lerp(Vector2(q.x, q.y).lerp(Vector2(b.x, b.y), j / 6.0), j / 6.0))
	return uit
