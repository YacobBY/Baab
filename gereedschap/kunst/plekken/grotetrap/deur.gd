# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het blok onder de trap, met de boekdeur: ze lijkt op een boek dat rechtop staat, met de rug rechts, zoals een Arabisch boek. Het is een oud, versleten boek van bruin leer: een naad van dik garen,
## kale hoeken en een lap erop. Geen goud en geen siertekening in het midden: het moet nergens een heilig boek lijken (docs/VERHAAL-3.md, "Waar je bij het bouwen op let").
##   Deur.blok(v)                              de muur, de lijst om de deur en de drempel, op een doek (vel.gd)
##   Deur.boekdeur({"open": 1.0})              0 = dicht, 0.3 = op een kier, 1 = open; ze draait naar ons toe, om de rug heen
##   Deur.luikje({"open": 0.5})                het luikje hoog in de deur: 0 = dicht, 1 = open, en dan is het er donker achter
##   Deur.leeslint({"stand": "trek"})          het lint dat onder de deur uit steekt: "", trek, wapper0, wapper1 of wapper2
##   Deur.bord({"licht": true})                het lege bord erboven. Voetpunt: het midden van zijn hout
##   Deur.bloemen()                            de struik die over de rand van het blok hangt
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Vel := preload("vel.gd")
const M := preload("maten.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

static func blok(v: Vel) -> void:
	var b := M.BLOK
	v.vul(b, T.MUUR, func(x: int, y: int) -> float:
		var t := 2.5 - 1.1 * (x - b.position.x) / float(b.size.x) + (Ruis.vlek(x, y * 1.5, 15.0, 4) - 0.5) * 0.9
		t += 1.8 * clampf(1.0 - (y - b.position.y - M.KROON) / 7.0, 0.0, 1.0)      # onder de rand valt schaduw
		return t)
	for kant: int in [0, 1]:                                     # hoekstenen, om en om lang en kort
		for k in 14:
			var lang := 10 if k % 2 else 6
			var y0: int = b.position.y + M.KROON + 2 + k * 11
			for y in range(y0, mini(y0 + 11, b.end.y)): for i in lang:
				var x: int = b.position.x + i if kant == 0 else b.end.x - 1 - i
				v.zet(x, y, T.STEEN, (2.6 if kant == 0 else 1.0) + (1.7 if y == y0 + 10 or i == lang - 1 else -0.5 if y == y0 else 0.0) + (Ruis.heel(k, kant, 3) % 3) * 0.3)
	v.vul(Rect2i(b.position.x - 3, b.position.y, b.size.x + 6, M.KROON), T.STEEN, func(x: int, y: int) -> Variant:      # de rand bovenop
		var j := y - b.position.y
		if j > 5 and (x < b.position.x - 1 or x > b.end.x): return null
		return [0.4, 0.8, 1.2, 1.6, 3.0, 1.4, 1.8, 3.2][j] + 0.8 * (1.0 - Vel.zon(x + 60)) + (1.4 if posmod(x, 22) == 0 and j < 5 else 0.0))
	# de lijst van steen om de deur, en de drempel
	var d := M.DEUR
	v.vul(Rect2i(d.position.x - 4, d.position.y - 4, d.size.x + 8, d.size.y + 4), T.STEEN, func(x: int, y: int) -> float:
		var in_x := x >= d.position.x and x < d.end.x
		var t := 1.6 if x > M.MIDDEN else 2.6
		if y < d.position.y and in_x: t = 1.8 + (1.2 if posmod(x + 3, 15) == 0 else 0.0)
		elif not in_x and posmod(y, 17) == 0: t += 1.4
		return t + (1.6 if x == d.position.x - 1 or y == d.position.y - 1 and in_x else -0.5 if y == d.position.y - 4 else 0.0))
	v.vul(Rect2i(d.position.x - 6, M.VLOER - 1, d.size.x + 12, 6), T.STEEN, func(x: int, y: int) -> float: return [0.2, 0.5, 0.9, 2.6, 2.9, 3.6][y - M.VLOER + 1] + (0.9 if y > M.VLOER + 1 and posmod(x, 21) == 0 else 0.0) + 0.6 * (1.0 - Vel.zon(x + 60)))

# ------------------------------------------------------------------ de deur

static var _voor: Image                ## de voorkant van de kaft, dicht en recht van voren: x 97 tot 160

const SCHARNIER := 160                 ## hier zit de kaft aan de rug vast

static func _kaft() -> Image:
	if _voor != null: return _voor
	var d := M.DEUR
	var v := Vel.new(d.position.x, d.position.y, SCHARNIER - d.position.x, d.size.y)
	var hoek := func(x: float, y: float, r: float) -> bool:      # ronde hoeken aan de open kant
		var q := Vector2(maxf(0.0, d.position.x + 2 + r - x), maxf(maxf(0.0, d.position.y + r - y), y - (d.end.y - r)))
		return q.length() <= r
	v.vul(Rect2i(d.position.x, d.position.y + 3, 6, d.size.y - 5), Vel.PAPIER, func(x: int, y: int) -> float: return 2.0 + (1.6 if (x + y / 23) % 2 else 0.0) + (1.0 if y > d.end.y - 8 else 0.0))      # de bladzijden steken er links nog net achter uit
	v.vul(Rect2i(d.position.x + 2, d.position.y, SCHARNIER - d.position.x - 2, d.size.y), Vel.LEER, func(x: int, y: int) -> Variant:
		if not hoek.call(x + 0.5, y + 0.5, 6.0): return null
		var rand := mini(mini(x - d.position.x - 2, SCHARNIER - 1 - x + 4), mini(y - d.position.y, d.end.y - 1 - y))
		var t := 3.5 - 0.9 * (x - d.position.x) / 63.0 + (Ruis.vlek(x * 1.2, y * 1.2, 11.0, 4) - 0.5) * 1.5 + (Ruis.punt(x, y, 7) - 0.5) * 0.5
		if rand == 0: t += 1.4 if x < d.position.x + 30 and y > d.position.y else -0.7
		if rand == 1: t -= 0.6
		var bij := Vector2(minf(absf(x - d.position.x - 2), 99.0), minf(y - d.position.y, d.end.y - 1 - y)).length()      # de hoeken zijn kaal gesleten
		if bij < 11.0 + 4.0 * Ruis.vlek(x * 2.0, y * 2.0, 5.0, 9): t -= 1.2
		return t)
	# de naad: steken van licht garen, evenwijdig aan de rand
	for y in range(d.position.y + 8, d.end.y - 7): if y % 6 < 4: v.zet(d.position.x + 7, y, Vel.PAPIER, 3.0); v.tint(d.position.x + 8, y, 1)
	for x in range(d.position.x + 9, SCHARNIER - 3): if x % 6 < 4: for y: int in [d.position.y + 6, d.end.y - 7]: v.zet(x, y, Vel.PAPIER, 3.0); v.tint(x, y + 1, 1)
	for y in range(d.position.y + 8, d.end.y - 7): if y % 6 < 4: v.zet(SCHARNIER - 5, y, Vel.PAPIER, 2.8); v.tint(SCHARNIER - 4, y, 1)
	# een lap van lichter leer, met grote steken eromheen, en een paar krassen
	v.vlak([[137, 252], [153, 249], [155, 272], [140, 275]], Vel.LEER, func(x: int, y: int) -> float: return 1.9 + (Ruis.vlek(x, y, 6.0, 8) - 0.5) * 0.9)
	for q: Array in [[137, 253, 152, 250], [153, 251, 154, 271], [140, 274, 153, 272], [138, 254, 140, 273]]:
		for k in 5:
			var p := Vector2(q[0], q[1]).lerp(Vector2(q[2], q[3]), (k + 0.5) / 5.0)
			for j in range(-2, 3): v.zet(roundi(p.x) + (j if absi(q[0] - q[2]) < 6 else 0), roundi(p.y) + (0 if absi(q[0] - q[2]) < 6 else j), Vel.PAPIER, 3.4)
	for q: Array in [[112, 276, 124, 270], [116, 281, 122, 278], [142, 194, 150, 197]]: v.lijn([[q[0], q[1]], [q[2], q[3]]], 1.0, Vel.LEER, 1.6)
	# de klopper: een ijzeren ring
	for y in range(236, 254): for x in range(106, 121):
		var af := Vector2(x + 0.5 - 113.5, y + 0.5 - 245.5).length()
		if af > 4.2 and af < 6.6: v.zet(x, y, T.IJZER, 3.4 - (x - 113.5) * 0.16 + (y - 245.5) * 0.12)
	v.bol(113.5, 238.5, 3.4, 3.2, T.IJZER, 3.2)
	_voor = v.beeld()
	return _voor

## De rug: bol, donkerder, met vier dikke ribben. Die blijft staan als de kaft opengaat.
static func _rug(v: Vel) -> void:
	var d := M.DEUR
	v.vul(Rect2i(SCHARNIER, d.position.y - 1, d.end.x - SCHARNIER, d.size.y + 1), Vel.LEER, func(x: int, y: int) -> float:
		var u := (x + 0.5 - SCHARNIER) / float(d.end.x - SCHARNIER)
		var t: float = 4.4 + [2.6, 0.9][mini(x - SCHARNIER, 1)] * (1.0 if x < SCHARNIER + 2 else 0.0) - 2.2 * sin(u * PI * 0.9) + (1.2 if u > 0.9 else 0.0) + (Ruis.vlek(x * 1.4, y, 7.0, 6) - 0.5)
		for r: int in [205, 231, 257, 280]:
			var j := y - r
			if j >= -2 and j <= 2: t += [-1.5, -1.1, -0.3, 0.6, 1.5][j + 2]
			elif j == 3: t += 1.6
		return t + (1.4 if y >= d.end.y - 2 else -0.8 if y < d.position.y + 1 else 0.0))

static func boekdeur(p := {}) -> Art.Plaat:
	var open: float = p.get("open", 0.0)
	var d := M.DEUR
	var v := Vel.new(d.position.x - 3, d.position.y - 4, d.size.x + 14, d.size.y + 22)
	if open > 0.0:                                               # binnen is het donker; alleen op de vloer valt wat licht
		v.vul(Rect2i(d.position.x, d.position.y, SCHARNIER + 1 - d.position.x, d.size.y), R.DEKEN, func(x: int, y: int) -> float:
			var vloer := clampf((y - d.end.y + 22) / 22.0, 0.0, 1.0)
			return 8.4 - 3.4 * vloer * vloer * (0.4 + 0.6 * (x - d.position.x) / 63.0) + (0.7 if x < d.position.x + 3 or y < d.position.y + 4 else 0.0))
	_rug(v)
	var kaft := _kaft()
	if open > 0.0:                                               # het luikje draait mee: los ligt het er dan niet meer op
		kaft = kaft.duplicate()
		var l := luikje()
		kaft.blend_rect(l.img, Rect2i(Vector2i.ZERO, l.img.get_size()), Vector2i(l.dx, l.dy) - d.position)
	var breed := kaft.get_width()
	var over := 1.0 - 1.24 * open                          # zo breed is de kaft nog, van 1 (dicht) tot -0.24 (open: je kijkt tegen de binnenkant aan)
	var zakt := 11.0 * sin(clampf(open, 0.0, 1.0) * PI * 0.62)   # naar ons toe is lager in beeld
	var buiten := over > 0.0
	var plaat := absf(over) * breed
	for k in ceili(plaat):
		var u := clampf((k + 0.5) / plaat, 0.0, 1.0)             # 0 = bij het scharnier
		var x := SCHARNIER - 1 - k if buiten else SCHARNIER + k
		for y in kaft.get_height():
			var c := kaft.get_pixel(breed - 1 - mini(breed - 1, int(u * breed)), y)
			if c.a == 0.0: continue
			var yy := d.position.y + y + roundi(u * zakt)
			if buiten: v.kleur(x, yy, c)
			else: _schutblad(v, x, yy, u, y, k >= ceili(plaat) - 2)
	return v.klaar()

## De binnenkant van de kaft: gemarmerd papier, zoals in een oud plakboek.
static func _schutblad(v: Vel, x: int, y: int, u: float, j: int, rand: bool) -> void:
	if rand: return v.zet(x, y, Vel.LEER, 2.2)
	if j < 4 or j > M.DEUR.size.y - 5: return v.zet(x, y, Vel.LEER, 4.2)
	var g := sin(j * 0.34 + sin(u * 5.0 + j * 0.09) * 1.4)
	v.zet(x, y, Vel.PAPIER, 3.6 if g > 0.86 else 2.6 if g > 0.5 else 1.8)

# ------------------------------------------------------------------ het luikje, en het lint

static func luikje(p := {}) -> Art.Plaat:
	var open: float = p.get("open", 0.0)
	var g := M.LUIKJE
	var v := Vel.new(g.position.x - 4, g.position.y - 4, g.size.x + 8, g.size.y + 8)
	v.vul(g.grow(3), T.IJZER, func(x: int, y: int) -> float:
		var t := 3.4 - (0.9 if x >= g.end.x or y < g.position.y - 1 else 0.0) + (1.0 if x < g.position.x else 0.0)
		if (x in [g.position.x - 2, g.end.x + 1]) and (y in [g.position.y - 2, g.end.y + 1]): t = 1.0      # een spijker in elke hoek
		return t + (1.6 if x == g.position.x - 1 or y == g.position.y - 1 or x == g.end.x or y == g.end.y else 0.0))
	v.vul(g, R.DEKEN, func(x: int, y: int) -> float: return 9.0 - (0.8 if y > g.end.y - 3 else 0.0) + 0.0 * x)
	var tot := g.end.x - roundi(open * g.size.x)                # het plankje schuift opzij, achter de deur
	v.vul(Rect2i(g.position.x, g.position.y, maxi(0, tot - g.position.x), g.size.y), R.HOUT, func(x: int, y: int) -> float:
		return 4.0 + [0.0, -0.8, 0.0, 0.2, 1.6][(y - g.position.y) % 5] + (Ruis.punt((x + tot) / 6, y, 4) - 0.5) * 0.8 - (1.2 if x == tot - 1 else 0.0))
	if tot - 7 > g.position.x: v.bol(tot - 5.5, g.position.y + 7.0, 2.2, 2.2, T.IJZER, 2.4)
	return v.klaar(false)

const LINT_STAND := {
	"": [[110, 290], [110, 296], [108, 302], [110, 309], [115, 316]],
	"trek": [[110, 290], [110, 297], [110, 304], [110, 312], [110, 321]],
	"wapper0": [[110, 290], [110, 296], [113, 300], [118, 301], [124, 299]],
	"wapper1": [[110, 290], [109, 296], [111, 301], [117, 306], [122, 310]],
	"wapper2": [[110, 290], [110, 296], [107, 301], [102, 303], [97, 301]],
}
## Een rood leeslint, met een puntje eruit geknipt.
static func leeslint(p := {}) -> Art.Plaat:
	var l: Array = LINT_STAND[str(p.get("stand", ""))]
	var v := Vel.new(84, 286, 52, 44)
	var c := Curve2D.new()
	for i in l.size():
		var a := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var e := Vector2(l[mini(l.size() - 1, i + 1)][0], l[mini(l.size() - 1, i + 1)][1])
		c.add_point(Vector2(l[i][0], l[i][1]), (a - e) / 6.0, (e - a) / 6.0)
	var lang := c.get_baked_length()
	for k in range(0, int(lang * 3.0)):
		var af := k / 3.0
		var q := c.sample_baked(af)
		var n := (c.sample_baked(minf(lang, af + 0.6)) - c.sample_baked(maxf(0.0, af - 0.6))).normalized().orthogonal()
		for j in range(-7, 8):
			var opzij := j * 0.5
			if lang - af < 3.4 - absf(opzij): continue                 # het puntje
			var w := q + n * opzij
			v.zet(floori(w.x), floori(w.y), Vel.LINT, 2.0 + sin(af * 0.42) * 0.9 + (0.9 if opzij * n.x < -2.4 else -0.7 if opzij * n.x > 2.4 else 0.0) + (1.2 if af < 3.0 else 0.0))
	return v.klaar()

# ------------------------------------------------------------------ het bord, en de bloemen

## Een leeg bord met een lijst van hout. Voetpunt: het midden van het hout. maat: [midden x, y, breed, hoog] uit maten.gd.
static func bord(p := {}) -> Art.Plaat:
	var q: Array = p.get("maat", M.BORD)
	var b: int = q[2]
	var h: int = q[3]
	const RAND := 3
	var m := Vector2i(b / 2 + RAND + 2, h / 2 + RAND + 2)
	var t := Penseel.new(b + RAND * 2 + 4, h + RAND * 2 + 4)
	var hoek := m - Vector2i(b / 2, h / 2)
	t.bk(hoek.x - RAND, hoek.y - RAND, hoek.x + b + RAND, hoek.y + h + RAND, R.HOUT, {"toon": 3, "rond": 1.5})
	Spullen._nerf(t, Rect2i(0, 0, b + 12, h + 20), R.HOUT, 7, b)
	t.bk(hoek.x - 1, hoek.y - 1, hoek.x + b, hoek.y + h, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(hoek.x, hoek.y, hoek.x + b, hoek.y + h, [Spullen.BORD], {"lijn": false, "glad": true})
	return Spullen._bord(t, m, Rect2i(hoek.x, hoek.y, b, h), p)

## Een struik met roze bloemen die over allebei de hoeken van het blok hangt; het bord blijft vrij.
static func bloemen(_p := {}) -> Art.Plaat:
	var v := Vel.new(74, 122, 122, 74)
	for q: Array in [[94, 141, 13, 7, 0], [89, 151, 8, 9, 1], [92, 162, 5, 8, 2], [90, 173, 3, 6, 3], [105, 138, 8, 4, 7], [175, 140, 9, 5, 4], [179, 148, 5, 6, 5], [177, 156, 3, 5, 6], [165, 138, 6, 3, 8]]:
		for y in range(q[1] - q[3] - 2, q[1] + q[3] + 3): for x in range(q[0] - q[2] - 2, q[0] + q[2] + 3):
			var u := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3]))
			if u.length() + (Ruis.punt(x, y, 3) - 0.5) * 0.7 > 1.0: continue
			var t := 3.4 - u.dot(Vector2(0.5, -0.8)) * 1.6 + (Ruis.punt(x / 2, y / 2, 5) - 0.5) * 2.4
			if Ruis.vlek(x * 2.0, y * 2.0, 5.0, 21 + int(q[4])) > 0.46: v.zet(x, y, T.BLOEM, t - 0.9)
			else: v.zet(x, y, T.GROEN, t)
	return v.klaar()
