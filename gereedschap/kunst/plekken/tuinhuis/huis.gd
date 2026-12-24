# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het tuinhuis, recht van voren, met de zon van rechts: een lage gevel van pleister met een deurtje en twee ramen, een rij pannen, een schoorsteen, en in het midden een scheve topgevel.
## Om die topgevel loopt een kromme balk: het dak af, en dan de hoek om. Dat is de letter Daal, en die balk steekt eerst als enige uit de klimop.
##   Huis.huis({"nat": true})                  het huis zelf, met donkere ramen en een donkere deuropening; nat = het kreeg water, en het druipt nog
##   Huis.punt({"gloeit": true})               alleen die balk, zoals hij uit de klimop steekt
##   Huis.deurtje({"open": true})              de deur; open staat ze tegen de muur
##   Huis.luiken({"open": true})               de luiken van allebei de ramen
##   Huis.bord({"wie": "noera", "licht": true})      een leeg bord aan de dakrand. wie = een sleutel uit BORDEN
##   Huis.rook({"beeld": 1})                   rook uit de schoorsteen (voetpunt: midden op de pijp)
## Alle maten hieronder zijn pixels van de plek. Het voetpunt van huis, punt, deurtje en luiken is de hoek linksboven van de plek; dat van een bord het midden van zijn hout.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://beeld1/doek.gd")
const Penseel := preload("res://tas/penseel.gd")
const Groen := preload("res://beeld1/groen.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/dak/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

const LINKS := 48                      ## de gevel, van hier ...
const RECHTS := 246                    ## ... tot hier
const NOK := 202                       ## het dak, van deze rij ...
const DAKRAND := 211                   ## ... tot deze: daaronder hangen de borden
const PLINT := 283                     ## en onder deze rij is het steen
const GROND := 292
const DEUR := Rect2i(50, 248, 28, 44)  ## het gat, met een ronde bovenkant
const RAMEN: Array = [Rect2i(120, 251, 38, 32), Rect2i(207, 251, 30, 32)]      ## dat van Noera, en dat van Yara
const PIJP := Rect2i(227, 184, 12, 20)
const VAK := Rect2(163, 153, 44, 52)   ## hier past de letter Daal over de balk om de topgevel
## Van binnen zo groot, en hier is het midden (pixels van de plek): op een telefoon zijn er dan nog letters met een krul op te lezen.
const BORDEN := {"huis": [64, 226, 24, 19], "lantaarn": [100, 230, 30, 32], "noera": [139, 230, 34, 32], "bankje": [185, 226, 37, 22], "yara": [222, 225, 24, 19],
	"wegwijzer": [15, 203, 18, 19], "brievenbus": [22, 238, 34, 24]}
## De streek van Daal (spel/kern/letters.json, daal_los), in letterhonderdsten, y omhoog.
const DAAL := [[44, 88], [58, 69], [80, 43], [67, 19], [34, 14], [12, 4]]

const X0 := 40                         ## de hoek van de tekening
const Y0 := 148
const B := 214
const H := 146

static func _punt(q: Array) -> Vector2: return VAK.position + Vector2((q[0] - 1.5) * VAK.size.x / 89.0, (98.5 - q[1]) * VAK.size.y / 106.0)

## De balk als een vloeiende lijn, in pixels van de plek.
static func _balk() -> PackedVector2Array:
	var c := Curve2D.new()
	for i in DAAL.size():
		var voor := _punt(DAAL[maxi(0, i - 1)])
		var na := _punt(DAAL[mini(DAAL.size() - 1, i + 1)])
		c.add_point(_punt(DAAL[i]), (voor - na) / 6.0, (na - voor) / 6.0)
	return c.tessellate(5, 3.0)

# ------------------------------------------------------------------ het doek: alles in pixels van de plek

class Vel extends RefCounted:
	var d: Doek
	var x0: int
	var y0: int
	func _init(x: int, y: int, breed: int, hoog: int) -> void:
		x0 = x
		y0 = y
		d = Doek.new(breed, hoog)
	func zet(x: int, y: int, rij: Array, toon: float) -> void: d.zet(x - x0, y - y0, rij, clampi(Doek.trap(toon, x, y), 0, rij.size() - 1))
	func vul(r: Rect2i, rij: Array, f: Callable) -> void:
		for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x):
			var t: Variant = f.call(x, y)
			if t != null: zet(x, y, rij, t)
	func kleur(x: int, y: int, k: Color) -> void: d.kleur(x - x0, y - y0, k)
	func leeg(x: int, y: int) -> bool: return x < x0 or y < y0 or x >= x0 + d.b or y >= y0 + d.h or (d._rij[(y - y0) * d.b + x - x0] == Doek.LEEG and d._vast[(y - y0) * d.b + x - x0] == Doek.LEEG)
	func klaar(omlijn := true) -> Art.Plaat:
		var img := d.klaar(func(_x: int, _y: int) -> float: return 0.0)
		return Art.Plaat.new(Dak._omlijn(img), x0 - 1, y0 - 1) if omlijn else Art.Plaat.new(img, x0, y0)

## Hoeveel zon er op de gevel valt: rechts het meest. 0 tot 1.4 trappen erbij.
static func _zon(x: float) -> float: return 1.4 * (1.0 - clampf((x - LINKS) / float(RECHTS - LINKS), 0.0, 1.0))

# ------------------------------------------------------------------ het huis

static func huis(p := {}) -> Art.Plaat:
	var v := Vel.new(X0, Y0, B, H)
	_schoorsteen(v)
	_muur(v)
	_topgevel(v)
	_dak(v)
	for q: Rect2i in RAMEN: _raam(v, q)
	_deurgat(v)
	_teken_balk(v)
	var pl := v.klaar()
	if p.get("nat", false): _nat(pl)
	return pl

static func _muur(v: Vel) -> void:
	v.vul(Rect2i(LINKS, DAKRAND - 1, RECHTS - LINKS, GROND + 1 - DAKRAND), T.MUUR, func(x: int, y: int) -> float:
		var t := 1.2 + _zon(x) + (Ruis.vlek(x, y * 1.6, 15.0, 4) - 0.5) * 0.9
		t += 1.7 * clampf(1.0 - (y - DAKRAND) / 7.0, 0.0, 1.0)      # de schaduw van de dakrand
		if x < LINKS + 2: t += 1.4
		elif x > RECHTS - 3: t -= 1.0
		return t)
	# hier en daar is het pleister eraf, en zie je de stenen
	for q: Array in [[56, 268, 0, 0], [96, 279, 11, 6], [174, 262, 12, 8], [243, 258, 6, 9], [113, 218, 0, 0], [188, 276, 9, 6]]:
		if q[2] == 0: continue
		for y in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(maxi(LINKS + 1, q[0] - q[2]), mini(RECHTS - 1, q[0] + q[2] + 1)):
			var in_ := func(px: int, py: int) -> bool: return Vector2((px + 0.5 - q[0]) / float(q[2]), (py + 0.5 - q[1]) / float(q[3])).length() + (Ruis.vlek(px * 1.6, py * 1.6, 4.0, q[0]) - 0.5) * 0.9 < 0.8
			if not in_.call(x, y):
				if in_.call(x - 1, y) or in_.call(x, y - 1): v.zet(x, y, T.MUUR, 0.4 + _zon(x) * 0.6)
				continue
			var rij := y / 4
			var voeg := y % 4 == 0 or posmod(x + rij * 5, 9) == 0
			v.zet(x, y, T.MUUR if voeg else T.POT, (4.2 if voeg else 1.6 + Ruis.heel((x + rij * 5) / 9, rij, 2) % 2 + (1.0 if not in_.call(x, y - 1) or not in_.call(x + 1, y) else 0.0)) + _zon(x) * 0.5)
	# de plint: een rij grote stenen
	v.vul(Rect2i(LINKS - 1, PLINT, RECHTS - LINKS + 2, GROND + 1 - PLINT), T.STEEN, func(x: int, y: int) -> float:
		var steen := floori((x + 7) / 17.0)
		var in_ := posmod(x + 7, 17)
		if y == PLINT: return 0.6 + _zon(x) * 0.5
		if in_ == 0: return 5.0
		return 2.0 + _zon(x) * 0.7 + (Ruis.heel(steen, 3, 5) % 3) * 0.5 + (1.0 if y > GROND - 2 else 0.0) - (0.7 if in_ == 16 else 0.0) + (Ruis.punt(x / 2, y, 6) - 0.5) * 0.7)

## Een rij pannen met een nok erop, en eronder de balkjes die het dak dragen.
static func _dak(v: Vel) -> void:
	v.vul(Rect2i(LINKS - 5, NOK, RECHTS - LINKS + 10, DAKRAND - NOK), T.DAK, func(x: int, y: int) -> Variant:
		var rond := posmod(x - LINKS + 5, 8)
		if y >= DAKRAND - 1 and rond in [0, 7]: return null
		if y < NOK + 3:                                        # de nok
			var stuk := posmod(x + 3, 16)
			return 1.0 + _zon(x) * 0.6 + (2.6 if stuk == 0 else 0.0) - (0.9 if y == NOK else 0.0) + (1.2 if y == NOK + 2 else 0.0)
		return 2.2 + _zon(x) * 0.6 + [2.4, 1.2, 0.5, 0.0, -0.6, -0.4, 0.4, 1.4][rond] + (1.4 if y == NOK + 3 else 0.0) + (0.9 if y >= DAKRAND - 1 else 0.0))
	for x in range(LINKS + 5, RECHTS, 24):
		for k in 4: for j in 3: if not (j == 2 and k in [0, 3]): v.zet(x + k, DAKRAND + j, R.HOUT, 3.4 + [1.0, 0.2, -0.2, -1.0][k] + j * 0.7)

static func _schoorsteen(v: Vel) -> void:
	var p := PIJP
	v.vul(p, T.MUUR, func(x: int, y: int) -> Variant:
		var u := (x + 0.5 - p.position.x) / p.size.x
		return 3.2 - 2.2 * u + (1.0 if y < p.position.y + 3 else 0.0) + (Ruis.vlek(x, y, 5.0, 8) - 0.5))
	for q: Array in [[3, 8], [6, 8], [5, 11], [8, 11], [3, 14], [6, 14]]: for k in 3: for j in 2: v.zet(p.position.x + q[0] + k, p.position.y + q[1] + j, T.POT, 2.0 + j)
	v.vul(Rect2i(p.position.x - 2, p.position.y - 3, p.size.x + 4, 4), T.DAK, func(x: int, y: int) -> float: return 3.0 - 2.0 * (x - p.position.x) / float(p.size.x) + (1.0 if y == p.position.y else -0.4 if y == p.position.y - 3 else 0.0))
	v.vul(Rect2i(p.position.x + 3, p.position.y - 8, 6, 5), T.POT, func(x: int, y: int) -> float: return 3.0 - (x - p.position.x - 3) * 0.5 + (0.0 if y > p.position.y - 8 else -1.0))
	for k in 4: v.zet(p.position.x + 4 + k, p.position.y - 8, T.POT, 7.0)

## De driehoek boven het dak: blauwgroene planken, dan zie je de lichte balk eromheen goed, met een rond raampje. Links loopt een dunnere lat naar beneden.
static func _topgevel(v: Vel) -> void:
	var top := _punt([44, 90])
	var rechts := _punt([76, 34])
	var links := _punt([5, 4])
	var vorm := PackedVector2Array([top, _punt([70, 56]), rechts, Vector2(rechts.x - 1.0, NOK + 1.0), Vector2(links.x + 1.0, NOK + 1.0), links])
	v.vul(Rect2i(int(links.x) - 2, int(top.y), 48, NOK + 2 - int(top.y)), T.DEUR, func(x: int, y: int) -> Variant:
		if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), vorm): return null
		var plank := posmod(x + 2, 6)
		return 3.3 + (rechts.x - x) * 0.02 + (2.2 if plank == 0 else -0.7 if plank == 5 else 0.0) + (Ruis.punt(x, y / 6, 3) - 0.5) * 0.7)
	var af := 0.0
	for y in range(int(top.y), NOK + 1):                         # de schaduw onder de balk, en van de rand rechts
		for x in range(int(links.x) - 1, int(rechts.x) + 3):
			if v.leeg(x, y): continue
			af = _tot_balk(Vector2(x + 0.5, y + 0.5) + Vector2(0.6, -2.2))
			if af < 4.6: v.zet(x, y, T.DEUR, 6.2)
	var m := Vector2(181.5, 180.5)                               # het raampje
	for y in range(int(m.y) - 8, int(m.y) + 9): for x in range(int(m.x) - 8, int(m.x) + 9):
		var q := Vector2(x + 0.5, y + 0.5) - m
		if q.length() < 6.4: v.zet(x, y, R.HOUT, 2.4 - q.x * 0.12 + q.y * 0.10)
		if q.length() < 4.6: v.zet(x, y, R.STREEP, 5.4 - q.x * 0.35 + q.y * 0.25 if absf(q.x) > 0.6 and absf(q.y) > 0.6 else 0.0)
		if q.length() < 4.6 and (absf(q.x) < 0.6 or absf(q.y) < 0.6): v.zet(x, y, R.HOUT, 2.0)
	var weg := [top + Vector2(-1.0, 1.0), links + Vector2(1.0, -1.0)]
	for y in range(int(top.y) - 3, NOK + 1): for x in range(int(links.x) - 5, int(top.x) + 4):
		var c := Geometry2D.get_closest_point_to_segment(Vector2(x + 0.5, y + 0.5), weg[0], weg[1])
		var q := Vector2(x + 0.5, y + 0.5) - c
		if q.length() < 2.7: v.zet(x, y, R.HOUT, 4.0 - q.y * 0.5 - q.x * 0.4 + (Ruis.punt(int(y / 4.0), 3, 6) - 0.5))

static var _lijn := PackedVector2Array()
static func _tot_balk(p: Vector2) -> float:
	if _lijn.is_empty(): _lijn = _balk()
	var af := 1e9
	for i in _lijn.size() - 1: af = minf(af, p.distance_to(Geometry2D.get_closest_point_to_segment(p, _lijn[i], _lijn[i + 1])))
	return af

## De kromme balk: dik, van licht hout, met nerf die meeloopt en een zaagvlak aan het eind.
static func _teken_balk(v: Vel) -> void:
	if _lijn.is_empty(): _lijn = _balk()
	var lang := PackedFloat32Array([0.0])
	for i in range(1, _lijn.size()): lang.append(lang[-1] + _lijn[i].distance_to(_lijn[i - 1]))
	for y in range(int(VAK.position.y) - 2, int(VAK.end.y) + 3):
		for x in range(int(VAK.position.x) - 3, int(VAK.end.x) + 4):
			var q := Vector2(x + 0.5, y + 0.5)
			var af := 1e9
			var langs := 0.0
			var kant := 0.0
			var n := Vector2.ZERO
			for i in _lijn.size() - 1:
				var c := Geometry2D.get_closest_point_to_segment(q, _lijn[i], _lijn[i + 1])
				var a := q.distance_to(c)
				if a < af:
					af = a
					langs = lang[i] + c.distance_to(_lijn[i])
					kant = signf((_lijn[i + 1] - _lijn[i]).cross(q - _lijn[i])) * a
					n = (q - c) / maxf(a, 0.001)
			if af > 4.3: continue
			var t := 2.2 - n.dot(Vector2(0.55, -0.84)) * af * 0.42                      # rond, met de zon van rechtsboven
			var nerf := Ruis.punt(floori(langs / 7.0 + kant * 0.7), floori((kant + 6.0) / 1.7), 12)
			t += 0.9 if nerf < 0.20 else -0.4 if nerf > 0.88 else 0.0
			if af > 3.6: t += 1.2 if n.dot(Vector2(0.55, -0.84)) < 0.2 else -0.3
			if langs < 1.0 or langs > lang[-1] - 0.6: t = 1.0
			v.zet(x, y, R.HOUT, t)

## Een raam: een kozijn van licht hout, het donker van de kamer met twee gordijntjes, en een vensterbank. De kop van wie eruit kijkt hangt het spel erin.
static func _raam(v: Vel, q: Rect2i) -> void:
	v.vul(q.grow(2), R.HOUT, func(x: int, y: int) -> float: return 1.4 + (1.6 if x < q.position.x else 0.0) - (0.8 if x >= q.end.x else 0.0) - (0.7 if y == q.position.y - 2 else 0.0) + (1.0 if y == q.position.y - 1 else 0.0))
	v.vul(q, R.DEKEN, func(x: int, y: int) -> float:
		var u := (x + 0.5 - q.position.x) / q.size.x
		return 7.6 - 1.5 * clampf(1.0 - absf(u - 0.42) * 2.4, 0.0, 1.0) * clampf((y - q.position.y) / float(q.size.y), 0.0, 1.0) + (1.0 if y < q.position.y + 2 or x >= q.end.x - 1 else 0.0))
	for kant: int in [0, 1]:                                     # gordijntjes, opzij gebonden
		for y in range(q.position.y, q.position.y + 17):
			var diep := y - q.position.y
			var breed := 7.0 - 4.2 * smoothstep(3.0, 13.0, diep) + (2.0 if diep > 13 else 0.0)
			for k in ceili(breed):
				var x: int = q.position.x + k if kant == 0 else q.end.x - 1 - k
				v.zet(x, y, R.LAKEN, 2.6 + (1.3 if (k + kant) % 3 == 0 else 0.0) + (1.2 if kant == 0 else 0.0) + (1.4 if diep < 1 else 0.0) + (1.0 if diep == 13 else 0.0))
	v.vul(Rect2i(q.position.x - 4, q.end.y, q.size.x + 8, 4), T.STEEN, func(x: int, y: int) -> float: return 0.2 + _zon(x) * 0.4 + [0.0, 0.8, 1.8, 3.4][y - q.end.y] + (1.2 if x < q.position.x - 3 else 0.0))

## Is dit punt in het deurgat? `groei` maakt het zoveel groter.
static func _in_deur(x: float, y: float, groei := 0.0) -> bool:
	var half := DEUR.size.x / 2.0 + groei
	var m := DEUR.position.x + DEUR.size.x / 2.0
	var boog := DEUR.position.y + 11.0
	if absf(x - m) > half or y >= DEUR.end.y + 1: return false
	return y >= boog or Vector2((x - m) / half, (y - boog) / (11.0 + groei)).length() <= 1.0

static func _deurgat(v: Vel) -> void:
	v.vul(DEUR.grow(5), T.STEEN, func(x: int, y: int) -> Variant:           # een boog van stenen
		if not _in_deur(x + 0.5, y + 0.5, 4.0) or y > GROND: return null
		var m := Vector2(DEUR.position.x + DEUR.size.x / 2.0, DEUR.position.y + 11.0)
		var voeg := int(rad_to_deg((Vector2(x + 0.5, y + 0.5) - m).angle()) + 360.0) % 26 < 3 if y < m.y else (y + (4 if x < m.x else 0)) % 9 == 0
		return 4.6 if voeg else 1.6 + (1.2 if x < m.x else 0.0) + (Ruis.punt(x / 3, y / 3, 7) - 0.5) * 0.8)
	v.vul(DEUR, R.DEKEN, func(x: int, y: int) -> Variant:
		if not _in_deur(x + 0.5, y + 0.5): return null
		return 8.2 - 2.6 * clampf((y - DEUR.position.y - 20) / 24.0, 0.0, 1.0) + (0.8 if x > DEUR.end.x - 3 else 0.0))
	v.vul(Rect2i(DEUR.position.x, GROND - 7, DEUR.size.x, 7), R.HOUT, func(x: int, y: int) -> Variant: return 5.8 - (y - GROND + 7) * 0.32 + (1.2 if posmod(x + (y - GROND) * (1 if x < 64 else -1) / 3, 7) == 0 else 0.0))      # de vloer vangt licht
	v.vul(Rect2i(DEUR.position.x - 5, GROND - 1, DEUR.size.x + 10, 3), T.STEEN, func(_x: int, y: int) -> float: return 0.6 + (y - GROND + 1) * 1.3)      # de drempel

## Het huis kreeg water: donkere strepen onder de dakrand, met een druppel eraan, en natte pannen. Niet over een lijst of een raam: dat ligt er allemaal onder, of het hangt ervoor.
static func _nat(pl: Art.Plaat) -> void:
	var meng := func(x: int, y: int, k: Color, a: float) -> void:
		var q := Vector2i(x - pl.dx, y - pl.dy)
		if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(q) and pl.img.get_pixelv(q).a == 1.0: pl.img.set_pixelv(q, pl.img.get_pixelv(q).lerp(k, a))
	for i in 25:
		var x := LINKS + 2 + i * 8 + Ruis.heel(i, 1, 3) % 3
		if x > RECHTS - 3: continue
		var lang := 5 + Ruis.heel(i, 2, 3) % 17
		for k in lang: for j in 2: meng.call(x + j, DAKRAND + k, Color("#7C6F9E"), 0.26 if k < lang - 2 else 0.14)
		if i % 2 == 0: for q: Array in [[0, 0, 0], [0, 1, 1], [1, 1, 0], [0, 2, 2], [1, 2, 1], [0, 3, 3]]: meng.call(x + q[0], DAKRAND + lang + q[1], Palet.WATER[q[2]], 1.0)
	for i in 24: meng.call(LINKS - 1 + i * 8, NOK + 1 + i % 2, Palet.WATER[0], 1.0)

# ------------------------------------------------------------------ wat eraan beweegt

static func punt(p := {}) -> Art.Plaat:
	var v := Vel.new(X0 + 118, Y0, 56, 64)
	_teken_balk(v)
	var pl := v.klaar()
	if not p.get("gloeit", false): return pl
	for y in pl.img.get_height(): for x in pl.img.get_width():      # hij gloeit: warm van binnenuit, met een zachte rand licht
		var c := pl.img.get_pixel(x, y)
		if c.a == 1.0: pl.img.set_pixel(x, y, c.lerp(Palet.LICHT if c.get_luminance() > 0.55 else Palet.VUUR, 0.62))
		else:
			var a := snappedf(0.72 * (1.0 - (_tot_balk(Vector2(x + pl.dx + 0.5, y + pl.dy + 0.5)) - 4.0) / 6.5) + (0.04 if (x + y) & 1 else -0.04), 0.12)
			if a > 0.0: pl.img.set_pixel(x, y, Color(Palet.LICHT, minf(a, 0.72)))
	return pl

## De deur: groenblauwe planken met een ronde bovenkant, twee hengsels en een koperen knop. Open is ze naar buiten gedraaid, en zie je haar bijna van opzij.
static func deurtje(p := {}) -> Art.Plaat:
	var v := Vel.new(X0, DEUR.position.y - 4, 46, 52)
	var knop := func(x: int, y: int) -> void:
		for q: Array in [[0, 0, 1], [1, 0, 0], [2, 0, 1], [0, 1, 2], [1, 1, 1], [2, 1, 2], [0, 2, 3], [1, 2, 3], [2, 2, 4]]: v.zet(x + q[0], y + q[1], T.GOUD, q[2])
	if p.get("open", false):
		v.vul(Rect2i(DEUR.position.x - 7, DEUR.position.y + 1, 9, DEUR.size.y - 1), T.DEUR, func(x: int, y: int) -> Variant:
			var u := (x - DEUR.position.x + 7) / 9.0
			if y < DEUR.position.y + 1 + 9.0 * u * u: return null
			return (0.8 if u < 0.15 else 3.6 + (1.2 if int(u * 9.0) % 3 == 0 else 0.0)) + (0.8 if y > GROND - 4 else 0.0))
		for y: int in [262, 281]: v.vul(Rect2i(DEUR.position.x - 6, y, 8, 2), T.IJZER, func(_x: int, _y: int) -> float: return 3.0)
		return v.klaar()
	v.vul(DEUR, T.DEUR, func(x: int, y: int) -> Variant:
		if not _in_deur(x + 0.5, y + 0.5): return null
		var plank := (x - DEUR.position.x) % 7
		var nr := (x - DEUR.position.x) / 7
		var t: float = 2.8 + [0.0, 0.5, 0.1, 0.4][nr % 4] + (2.4 if plank == 0 else -0.8 if plank == 6 else 0.0) + (Ruis.punt(x, y / 5, 5) - 0.5) * 0.8
		if not _in_deur(x + 0.5, y - 1.0, -0.6): t -= 0.6
		return t + (1.0 if y > GROND - 4 else 0.0))
	for y: int in [262, 281]:
		for k in 15: for j in 2: v.zet(DEUR.position.x + 1 + k, y + j, T.IJZER, 2.6 + j * 1.6 if k < 13 or j == 0 else 3.0)
	knop.call(DEUR.end.x - 7, 273)
	return v.klaar()

static func _luik(v: Vel, r: Rect2i, donker: float) -> void:
	v.vul(r, T.DEUR, func(x: int, y: int) -> float:
		var kant := x - r.position.x
		if kant == 0 or kant == r.size.x - 1 or y < r.position.y + 2 or y >= r.end.y - 2 or absi(y - (r.position.y + r.end.y) / 2) < 1: return 2.4 + donker + (1.0 if kant == 0 else -1.0 if kant == r.size.x - 1 else 0.0) - (0.6 if y == r.position.y else 0.0)
		return 3.4 + donker + [1.6, -0.6, 0.4][posmod(y - r.position.y, 3)])

static func luiken(p := {}) -> Art.Plaat:
	var v := Vel.new(108, 246, 142, 44)
	for q: Rect2i in RAMEN:
		if p.get("open", false):
			_luik(v, Rect2i(q.position.x - 11, q.position.y - 1, 9, q.size.y + 2), 0.8)
			_luik(v, Rect2i(q.end.x + 2, q.position.y - 1, 9, q.size.y + 2), 0.0)
		else:
			var half := q.size.x / 2 + 1
			_luik(v, Rect2i(q.position.x - 1, q.position.y - 1, half, q.size.y + 1), 0.3)
			_luik(v, Rect2i(q.position.x - 1 + half, q.position.y - 1, half, q.size.y + 1), 0.0)
			for y: int in [q.position.y + 14, q.position.y + 15]: for k in 6: v.zet(q.get_center().x - 3 + k, y, T.IJZER, 2.0 + (y - q.position.y - 14))
	return v.klaar()

## Een wolkje uit de schoorsteen: vier beeldjes, en dan is het hoog en dun. Voetpunt: midden op de pijp.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(34, 40, false, Image.FORMAT_RGBA8)
	for i in 4:
		var t := (i + k / 4.0) / 4.0
		var m := Vector2(15.0 - t * 7.0 + sin(t * 5.0) * 2.0, 36.0 - t * 31.0)
		var r := 2.4 + 5.0 * t
		for y in 40: for x in 34:
			var af := (Vector2(x + 0.5, y + 0.5) - m).length() / r
			var a := snappedf((1.0 - t) * clampf(1.5 - af * 1.3, 0.0, 1.0) * 0.95 + (0.05 if (x + y) & 1 else -0.05), 0.15)
			if a > 0.0 and af < 1.0 and a > img.get_pixel(x, y).a: img.set_pixel(x, y, Color(Color("#FFFFFF") if (x + 0.5 - m.x) - (y + 0.5 - m.y) > -r * 0.3 else Color("#E3ECF6"), a))
	return Art.Plaat.new(img, -15, -37)

# ------------------------------------------------------------------ de borden

## Een leeg bord met een lijst van hout. Voetpunt: het midden van het hout.
static func bord(p := {}) -> Art.Plaat:
	var wie: String = p["wie"]
	var b: int = BORDEN[wie][2]
	var h: int = BORDEN[wie][3]
	const RAND := 3
	var m := Vector2i(b / 2 + RAND + 2, h / 2 + RAND + 2)
	var t := Penseel.new(b + RAND * 2 + 4, h + RAND * 2 + 4)
	var hoek := m - Vector2i(b / 2, h / 2)
	t.bk(hoek.x - RAND, hoek.y - RAND, hoek.x + b + RAND, hoek.y + h + RAND, R.HOUT, {"toon": 3, "rond": 1.5})
	Dak._nerf(t, Rect2i(0, 0, b + 12, h + 20), R.HOUT, 7, b)
	t.bk(hoek.x - 1, hoek.y - 1, hoek.x + b, hoek.y + h, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(hoek.x, hoek.y, hoek.x + b, hoek.y + h, [Dak.BORD], {"lijn": false, "glad": true})
	return Dak._bord(t, m, Rect2i(hoek.x, hoek.y, b, h), p)
