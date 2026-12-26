# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat van blad is bij het tuinhuis: de klimop die eerst over alles heen hangt, het muurtje, en de haag rechts, waar het paadje naar de tuin doorheen gaat.
##   Klimop.klimop({"stand": "dicht"})      dicht, en valt0 tot valt2: dan glijdt hij van het huis af. Voetpunt van alles hier: de hoek linksboven van de plek
## Het blad zit in bollen, [x, y, straal x, straal y] in pixels van de plek; ze lopen in elkaar over (zoals in beeld1/groen.gd).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const GROND := 294
const BLAD := [["..a..", "aaab.", "abbbb", ".bbbc", "..bc.", "..c.."], [".a...", "aabaa", "abbbb", "bbbc.", ".bc..", ".c..."], [".aa..", "aabb.", "abbbb", ".bbbc", "..cc."], ["..aa.", ".aabb", "abbbc", "bbbc.", ".cc.."]]
const STANDEN := {
	# een berg, met een bult waar de schoorsteen zit en een waar de topgevel zit; links ligt hij over het muurtje en de paal
	"dicht": [[128, 268, 150, 66], [22, 238, 48, 64], [58, 218, 38, 34], [100, 214, 40, 20], [148, 212, 34, 26], [185, 200, 27, 40], [185, 188, 15, 27], [214, 226, 34, 26], [233, 206, 17, 36], [246, 256, 22, 44], [110, 282, 150, 26]],
	"valt0": [[128, 278, 152, 56], [22, 256, 46, 52], [60, 240, 40, 26], [150, 232, 40, 26], [185, 222, 26, 34], [226, 240, 40, 32], [246, 266, 22, 38], [110, 286, 154, 24]],
	"valt1": [[126, 290, 150, 28], [24, 280, 40, 26], [70, 276, 36, 22], [150, 278, 44, 24], [206, 280, 44, 22], [238, 284, 26, 22]],
	"valt2": [[40, 296, 44, 12], [104, 298, 40, 10], [166, 297, 46, 11], [222, 297, 36, 12]],
}
const LOS := {"valt0": [[70, 214], [132, 210], [204, 214]], "valt1": [[60, 246], [98, 238], [128, 250], [178, 244], [216, 250], [150, 226]], "valt2": [[72, 274], [118, 280], [190, 272], [150, 284], [236, 278]]}      ## toefjes die nog in de lucht zijn

static func _klaar(d: Doek, x: int, y: int) -> Art.Plaat:
	var img := Dak._omlijn(d.klaar(func(_x: int, _y: int) -> float: return 0.0))
	return Art.Plaat.new(img, x - 1, y - 1)

static func _schuif(bollen: Array, x: int, y: int) -> Array: return bollen.map(func(b: Array) -> Array: return [b[0] - x, b[1] - y, b[2], b[3]])

## Een dikke laag blad over deze bollen: grote kussens van blad met de zon van rechtsboven, donker in de plooien en onderaan, en de lichtste blaadjes bovenop.
## o: zaad; toon (erbij); stap (hoe ver de blaadjes uit elkaar staan); kussen (hoe groot de bulten zijn); voet (de rij waar het de grond raakt: daar is het donker)
static func _laag(d: Doek, bollen: Array, o := {}) -> void:
	var zaad: int = o.get("zaad", 1)
	var stap: float = o.get("stap", 3.9)
	var bult: float = o.get("kussen", 19.0)
	var voet: float = o.get("voet", 9999.0)
	var k := Rect2(bollen[0][0], bollen[0][1], 0, 0)
	for b: Array in bollen: k = k.merge(Rect2(b[0] - b[2], b[1] - b[3], 2 * b[2], 2 * b[3]))
	k = k.intersection(Rect2(-4, -4, d.b + 8, d.h + 8))
	var hoog := func(x: float, y: float) -> float: return Ruis.vlek(x + 500.0, (y + 500.0) * 1.15, bult, zaad) * 0.7 + Ruis.vlek(x + 500.0, y + 500.0, bult * 0.45, zaad + 9) * 0.3
	var toon := func(x: float, y: float) -> float:
		var helling: float = (hoog.call(x + 3.0, y) - hoog.call(x - 3.0, y)) * 0.55 - (hoog.call(x, y + 3.0) - hoog.call(x, y - 3.0)) * 0.84
		return 3.1 + float(o.get("toon", 0.0)) + helling * 6.5 - (hoog.call(x, y) - 0.5) * 3.0 + 1.6 * clampf(1.0 - (voet - y) / 26.0, 0.0, 1.0)
	for y in range(floori(k.position.y), ceili(k.end.y)):
		for x in range(floori(k.position.x), ceili(k.end.x)):
			if Groen._veld(bollen, x + 0.5, y + 0.5)[0] > 0.10 + 0.22 * Ruis.punt(x / 3, y / 3, zaad): d.zet(x, y, T.GROEN, clampi(roundi(toon.call(x, y)) + 2, 3, 8))
	var lijst: Array = []
	var i := 0
	for r in ceili(k.size.y / stap) + 1:
		for c in ceili(k.size.x / stap) + 1:
			i += 1
			var p := k.position + Vector2(c + (0.5 if r % 2 else 0.0) + (Ruis.punt(i, 1, zaad) - 0.5) * 1.0, r + (Ruis.punt(i, 2, zaad) - 0.5) * 1.0) * stap
			var v: float = Groen._veld(bollen, p.x, p.y)[0]
			if v < 0.05 + 0.22 * Ruis.punt(i, 3, zaad): continue
			var t: float = toon.call(p.x, p.y) + (Ruis.punt(i, 4, zaad) - 0.5) * 1.1 - (0.7 if v < 0.30 else 0.0)
			if Ruis.punt(i, 7, zaad) < 0.10 + 0.16 * clampf(t - 3.5, 0.0, 2.0): continue      # in het donker staat er minder
			lijst.append([-t, p, i])
	lijst.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
	for q: Array in lijst: Groen._stempel(d, q[1], BLAD, T.GROEN, clampi(roundi(-q[0]), 1, 6), q[2], zaad, null)

static func klimop(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "dicht"))
	var top: int = {"dicht": 152, "valt0": 184, "valt1": 220, "valt2": 266}[stand]
	var bollen := _schuif(STANDEN[stand], 0, top)
	var d := Doek.new(270, GROND + 6 - top)
	_laag(d, bollen, {"zaad": 4, "voet": GROND - top})
	for q: Array in LOS.get(stand, []): _laag(d, [[q[0], q[1] - top, 9, 7]], {"zaad": q[0]})
	for y in range(GROND - top, d.h): for x in d.b:             # onderaan ligt hij op de grond: een rafelrand
		if y > GROND - top + 1 + 3.0 * Ruis.vlek(x, 0.0, 7.0, 8): d._rij[y * d.b + x] = Doek.LEEG
	return _klaar(d, 0, top)

# ------------------------------------------------------------------ het muurtje

const MUUR := 280                      ## de bovenkant van het muurtje: daarachter gaat straks een pet langs
static func muurtje(_p := {}) -> Art.Plaat:
	const X := 0
	const Y := 268
	var d := Doek.new(52, 30)
	for y in range(MUUR - Y, GROND + 1 - Y):                    # los gestapelde stenen, met platte dekstenen erop
		for x in 50:
			var j := y - MUUR + Y
			if j < 4:
				var in_ := posmod(x + 5, 15)
				d.zet(x, y, T.STEEN, 5 if in_ == 0 else (0 if j == 0 else 1 if j < 3 else 3) + (1 if x < 20 else 0))
				continue
			var rij := (j - 4) / 5
			var in_ := posmod(x + rij * 6, 11 + rij)
			var naad := (j - 4) % 5 == 4 or in_ == 0
			d.zet(x, y, T.STEEN, 6 if naad else 3 + Ruis.heel((x + rij * 6) / (11 + rij), rij, 5) % 2 + (1 if x < 16 else 0) - (1 if (j - 4) % 5 == 0 else 0))
	_laag(d, [[3, 285 - Y, 11, 6], [1, 291 - Y, 8, 8], [47, 285 - Y, 7, 5], [49, 290 - Y, 6, 8]], {"zaad": 6, "kussen": 11.0, "voet": GROND - Y + 4})
	for q: Array in [[12, 283, 8, 0.12, 3], [40, 283, 7, -0.1, 5]]: _rank(d, q[0] - X, q[1] - Y, q[2], q[3], q[4])
	return _klaar(d, X, Y)

## Een dunne rank met kleine blaadjes, zonder bloemen.
static func _rank(d: Doek, x: float, y: float, lang: int, scheef: float, zaad: int) -> void:
	for i in lang:
		var p := Vector2(x + scheef * i + sin(i * 0.4 + zaad) * 1.1, y + i)
		d.zet(roundi(p.x), roundi(p.y), T.GROEN, 6)
		if i % 3 == 0: for q: Array in [[1, 0, 2], [2, 0, 3], [1, -1, 1]]: d.zet(roundi(p.x) + q[0] * (1 if i / 3 % 2 else -1), roundi(p.y) + q[1], T.GROEN, q[2])

# ------------------------------------------------------------------ de haag

## Een haag rechts naast het huis, met een hoge boog waar het paadje doorheen gaat: het is er donker, en aan het eind zie je het licht van de tuin.
static func haag(_p := {}) -> Art.Plaat:
	const X := 236
	const Y := 194
	var d := Doek.new(34, GROND + 3 - Y)
	_laag(d, _schuif([[264, 226, 20, 26], [252, 222, 9, 18], [268, 262, 20, 56], [247, 250, 8, 40], [248, 286, 10, 14]], X, Y), {"zaad": 11, "kussen": 15.0, "toon": 0.4, "voet": GROND - Y})
	for y in range(226, GROND + 2):
		for x in range(251, 270):
			var u := (270.5 - x) / 17.0
			var boog := 246.0 - 17.0 * sqrt(maxf(0.0, 1.0 - u * u))
			if u > 1.0 or y < boog: continue
			var rand := minf(x - 253.4 + 4.0 * u, y - boog) if y < 246 else x - 253.4
			var t := 8.0 if rand < 1.6 + 2.2 * Ruis.vlek(x, y, 3.0, 6) else 7.0 - 1.6 * clampf(1.0 - absf(x - 270.0) / 12.0, 0.0, 1.0) - (1.4 if Ruis.vlek(x * 1.4, y, 3.4, 2) > 0.62 else 0.0)
			if y > 286: t = 4.6 + (Ruis.vlek(x, y * 2.0, 4.0, 5) - 0.5) * 2.0
			d.zet(x - X, y - Y, T.GROEN, clampi(roundi(t), 0, 9))
	for q: Array in [[254, 238, 14, -0.12, 2], [260, 231, 10, 0.1, 4], [267, 229, 12, -0.05, 7]]: _rank(d, q[0] - X, q[1] - Y, q[2], q[3], q[4])
	return _klaar(d, X, Y)
