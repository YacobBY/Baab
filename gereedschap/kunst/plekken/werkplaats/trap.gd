# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De trap naar het dak en zijn ronde leuning. De leuning is de letter Raa: haar lijn komt uit spel/kern/letters.json (raa_los, van boven naar het eind), `MAAT` kunstpixels per
## letterhonderdste, met (0, 0) van de letter op `HIER`. Verschuif je haar, verschuif dan ook de treden (RAND), en `leuning` en `glijbaan` in werkplaats.json.
## Een punt van de trap is (x, r, hoog): kolom, de rij waar het recht eronder de vloer raakt, en hoeveel pixels het daarboven zit. In beeld staat het op rij r - hoog.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const RAA := [[61.0, -53.0], [61.7, -48.3], [62.5, -42.6], [63.5, -36.1], [64.8, -29.4], [66.3, -23.1], [68.5, -17.3], [71.2, -11.7], [73.5, -6.1], [74.5, -0.4], [74.1, 5.2], [72.5, 10.5],
	[70.2, 16.0], [67.2, 21.6], [63.9, 27.1], [60.4, 32.2], [56.6, 36.9], [52.5, 41.2], [47.8, 45.2], [42.7, 48.6], [37.3, 51.4], [31.7, 53.4], [25.9, 54.6], [19.9, 54.8], [13.4, 54.2], [6.8, 52.9], [0.7, 51.4], [-4.6, 50.1], [-9.0, 49.0]]
const BOCHT := 9                   ## tot dit punt loopt de leuning langs de trap naar beneden; daarna zwaait ze de kamer in
const MAAT := 0.6
const HIER := Vector2(145.3, 132.1)

const TREDEN := 7                  ## zoveel treden tot de opening in de muur ...
const HOOG := 6                    ## ... elk zo hoog
const KANT := 230.0                ## de rechterkant
const VOET := Vector2i(207, 191)
const LEUNINGVOET := Vector2i(165, 183)

## De lijn van de leuning in beeld.
static func lijn() -> Array: return RAA.map(func(q: Array) -> Array: return [HIER.x + q[0] * MAAT, HIER.y + q[1] * MAAT])

## De leuning van boven gezien: (x, r), de rij waar het recht eronder de vloer raakt. Langs de trap hangt ze 19 pixels boven de treden, die per 4,5 pixel naar ons toe 6 zakken;
## in de bocht komt ze daarna rustig omlaag, tot 22 boven de vloer.
static func grond() -> Array:
	var uit := []
	var l := lijn()
	for i in l.size():
		var y: float = l[i][1]
		if i <= BOCHT: uit.append([l[i][0], (y + 279.7) / 2.333])
		else:
			var t := clampf(float(i - BOCHT) / 14.0, 0.0, 1.0)
			uit.append([l[i][0], y + lerpf(44.5, 22.0, 1.0 - pow(1.0 - t, 1.6))])
	return uit

## De voorkant van elke tree op de vloer, van rechts naar links; de onderste drie zwaaien met de leuning mee en eindigen rond. De achterkant ligt onder de tree erboven.
const RAND := {
	7: [[230, 164.0], [206, 164.6], [181, 164.4], [181, 158]],
	6: [[230, 168.5], [206, 169.3], [184, 169.0], [181, 158]],
	5: [[230, 173.0], [206, 174.0], [187, 173.8], [181, 158]],
	4: [[230, 177.5], [206, 178.8], [194, 179.0], [186, 177.6], [181, 158]],
	3: [[230, 182.0], [208, 183.5], [194, 184.0], [183, 183.4], [175, 181.4], [174, 178.4], [181, 175.0], [181, 158]],
	2: [[230, 186.5], [208, 188.2], [190, 189.0], [174, 189.2], [160, 188.0], [153, 185.4], [157, 182.2], [170, 178.8], [181, 172.0], [181, 158]],
	1: [[230, 191.0], [208, 193.0], [188, 194.0], [168, 194.4], [148, 193.2], [134, 190.4], [128, 186.6], [133, 182.8], [148, 180.0], [168, 176.0], [181, 168.0], [181, 158]],
}
static var _g := []
static var _vorm := {}

## Hoort dit punt van de vloer bij tree i (of ligt er een hogere tree op)?
static func in_tree(i: int, x: float, r: float) -> bool:
	if not _vorm.has(i):
		var punten := PackedVector2Array([Vector2(KANT, 150.0)])
		for q: Array in Vel.vloeiend(RAND[i].slice(0, -1)): punten.append(Vector2(q[0], q[1]))
		punten.append(Vector2(RAND[i][-1][0], 150.0))
		_vorm[i] = punten
	return x >= _links(r) and Geometry2D.is_point_in_polygon(Vector2(x, r), _vorm[i]) if i > 3 else Geometry2D.is_point_in_polygon(Vector2(x, r), _vorm[i])

static func _links(r: float) -> float:
	for i in BOCHT: if r <= _g[i + 1][1]: return lerpf(_g[i][0], _g[i + 1][0], clampf(inverse_lerp(_g[i][1], _g[i + 1][1], r), 0.0, 1.0))
	return _g[BOCHT][0] - (r - _g[BOCHT][1]) * 1.2

## De treden. open: het luik boven is open, en het daglicht valt naar beneden.
static func trap(p := {}) -> Art.Plaat:
	var open: bool = p.get("open", false)
	_g = grond()
	var v := Vel.new()
	_opening(v, open)
	for y in range(Kamer.DREMPEL - 6, 198):
		for x in range(124, int(KANT)):
			var raak := _raak(x + 0.5, y + 0.5)
			if raak.is_empty(): continue
			var i: int = raak[0]
			var hoog: int = raak[1]
			if hoog == 0:                                                   # bovenop
				var rand := not in_tree(i, x + 0.5, y + 1.5 + i * HOOG)
				v.zet(x, y, R.HOUT, -1 if rand else 1 if Ruis.punt(x / 7, i, 3) < 0.25 else 0)
				if not rand and i < TREDEN and in_tree(i + 1, x + 0.5, y - 0.5 + i * HOOG): v.tint(x, y, 2)      # in de hoek is het donkerder
			elif x < 190 and i > 2 and y + i * HOOG - hoog < _g[BOCHT][1] and in_tree(i, x + 0.5, y + 0.5 + i * HOOG - hoog) and not in_tree(i, x - 2.5, y + 0.5 + i * HOOG - hoog): v.zet(x, y, R.STEEN, 3)      # de zijkant
			else: _stoot(v, x, y, i, hoog)
	for q: Vector2i in [Vector2i(140, 183), Vector2i(151, 181)]: Kamer.pootje(v, q.x, q.y, 3)      # het spoor loopt door, naar de verfkast
	if open:                                                                   # een baan daglicht over de treden, naar beneden toe zachter
		for y in range(Kamer.DREMPEL - 6, 186):
			var ver := (y - Kamer.DREMPEL + 6) / 70.0
			for x in range(roundi(188 - ver * 6.0), roundi(227 - ver * 16.0)): if v.vol(x, y) and (ver < 0.5 or ver < 0.85 and (x + y) % 2 == 0): v.tint(x, y, -1)
	v.omlijn(6)
	return v.plaat(VOET, Kamer.licht)

## De voorkant van een tree: witte tegeltjes met een blauw ruitje, net als de rand langs de muur.
static func _stoot(v: Vel, x: int, y: int, i: int, hoog: int) -> void:
	if hoog == 1: return v.zet(x, y, R.HOUT, 4)
	var u := posmod(x - 2 + i * 4, 8)
	var af := absf(u - 3.5) + absf(hoog - 4.0) * 1.2
	if af < 3.1: v.zet(x, y, R.BLAUW, 3 if af > 1.6 else 2)
	else: v.zet(x, y, R.STEEN, 2 if u == 7 else 1 if hoog in [2, HOOG] else 0)

## Welke tree je hier ziet, en hoeveel pixels onder zijn bovenkant: [tree, 0 = bovenop]; [] = geen.
static func _raak(x: float, y: float) -> Array:
	for i in range(TREDEN, 0, -1):
		if in_tree(i, x, y + i * HOOG): return [i, 0]
		for q in range(1, HOOG + 1): if in_tree(i, x, y + i * HOOG - q): return [i, q]
	return []

## De opening in de muur, met de treden die daar verder naar boven gaan, en het luik naar het dak. open: je ziet de lucht, en het daglicht valt naar binnen.
static func _opening(v: Vel, open: bool) -> void:
	for y in range(66, Kamer.DREMPEL):
		for x in range(185, 230):
			var diep := Kamer.in_boog(x + 0.5, y + 0.5)
			if diep <= 0.0: continue
			var k := floori((Kamer.DREMPEL - 1 - y) / 10.5)
			var j := int(fposmod(Kamer.DREMPEL - 1 - y, 10.5))
			if k < 3:
				if j < 6:
					_stoot(v, x, y, 8 + k, HOOG - j)
					v.tint(x, y, 1 + k if not open else -1)
				else: v.zet(x, y, R.HOUT, (2 + k if not open else -1) + (1 if j == 6 else 0))
				continue
			if open:
				var wolk := minf(Vector2((x - 199.0) / 8.0, (y - 82.0) / 2.6).length(), Vector2((x - 203.0) / 4.6, (y - 80.0) / 3.4).length())
				v.kleur(x, y, Color("#FFFDF6") if wolk < 1.0 and y < 84 else [Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4")][clampi((y - 68) / 7, 0, 2)])
				continue
			# het luik: planken met twee klampen en een ring; eronder en opzij piept het licht
			var toon := 4 if posmod(x - 3, 9) == 0 else 2 if posmod(x - 3, 9) == 1 else 3
			if y in range(74, 78) or y in range(84, 87): toon = 2 if y in [74, 84] else 4 if y in [77, 86] else 3
			v.zet(x, y, R.HOUT, toon)
			if diep < 1.6 and y > 72: v.kleur(x, y, R.GLAS[3])
			if y > 87: v.kleur(x, y, R.GLAS[1 if y == 88 else 0])
	if not open:
		v.ov(207, 80, 3.0, 3.0, R.IJZER, 1, {"kant": false})
		v.ov(207, 80, 1.4, 1.4, R.HOUT, 5, {"kant": false, "lijn": false})
	else:                                                                      # het luik ligt open: je ziet nog net zijn rand
		v.vh([[219, 70], [229, 80], [229, 90], [222, 88]], R.HOUT, 2)
		for y in range(66, 92): for x in range(216, 232): if Kamer.in_boog(x + 0.5, y + 0.5) <= 0.0: v.wis(x, y)

## De leuning: een dikke ronde stang van kersenhout op witte spijlen, met een koperen dop op allebei de einden. Glad en zonder nerven lijkt ze op een worst.
static func leuning(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var l := lijn().map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
	_spijlen(v)
	const DIK := 4.2                                                          # de straal
	var ver := [0.0]                                                          # hoe ver elk punt is, langs de leuning gemeten
	for i in l.size() - 1: ver.append(ver[i] + l[i].distance_to(l[i + 1]))
	for y in range(90, 176):
		for x in range(130, 200):
			var q := Vector2(x + 0.5, y + 0.5)
			var af := Vector2.INF                                             # van de lijn naar deze pixel
			var langs := 0.0
			var dwars := 0.0
			for i in l.size() - 1:
				var n := Geometry2D.get_closest_point_to_segment(q, l[i], l[i + 1])
				if q.distance_to(n) >= af.length(): continue
				af = q - n
				langs = ver[i] + l[i].distance_to(n)
				dwars = af.dot((l[i + 1] - l[i]).normalized().orthogonal())
			if af.length() > DIK: continue
			var kant := af.dot(Vector2(0.62, -0.78)) / DIK                    # naar het licht toe
			var toon := -1 if kant > 0.30 and kant < 0.62 else 1 if kant > 0.0 else 2 if kant > -0.45 else 3
			var eind := minf(langs, ver[-1] - langs)
			if eind < 5.0: v.zet(x, y, R.GOUD, toon)
			elif eind < 6.2: v.zet(x, y, R.KERS, 5)
			else: v.zet(x, y, R.KERS, toon + int(_nerf(langs, dwars)))
	v.omlijn(6)
	return v.plaat(LEUNINGVOET, Kamer.licht)

## Loopt hier een nerf? Het zijn er twee; ze golven met de leuning mee, en houden af en toe even op.
static func _nerf(langs: float, dwars: float) -> bool:
	for k in 2: if absf(dwars - [1.5, -1.5][k] - sin(langs / 17.0 + k * 2.1) * 0.7) < 0.55 and fposmod(langs + k * 7.0, 13.0) > 1.5: return true
	return false

static func _spijlen(v: Vel) -> void:
	var g := grond()
	var l := lijn()
	for i: int in [13, 16, 19, 22, 25]:
		var x := roundi(l[i][0])
		for y in range(roundi(l[i][1]) + 3, roundi(g[i][1]) - (6 if i > 17 else 12 if i > 14 else 18)): for k in 3: v.zet(x - 1 + k, y, R.STEEN, [3, 1, 0][k])
