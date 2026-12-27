# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de lucht, het doek dat schaduw geeft, de wand met de plank voor de potten en het raam naar het strand, en de planken vloer.
##   Achter.lucht(x, y) -> Color      onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image   270 bij 360, alles onder de lucht. schaduw(x, y) -> trappen donkerder op de vloer
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/winkeltje/maten.gd")
const R := preload("res://plekken/winkeltje/rijen.gd")
const HEMEL: Array = [Color("#7FC2EE"), Color("#8CCAF0"), Color("#9BD2F2"), Color("#ACDBF3"), Color("#BFE4F3"), Color("#D2ECF1")]

static func lucht(x: int, y: int) -> Color: return HEMEL[clampi(Doek.trap(1.6 + (y + 0.5) / 14.0 if y >= 0 else 1.6 + y / 60.0, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_wand(d)
	_raam(d)
	_schap(d)
	_doek(d)
	_vloer(d)
	return d.klaar(func(x: int, y: int) -> float:
		if y < M.FRANJE + 8: return 0.0
		if y < M.GROND: return 1.5 + 1.1 * clampf(1.0 - (y - M.FRANJE - 8) / 16.0, 0.0, 1.0) if not M.RAAM.has_point(Vector2i(x, y)) else 0.0
		return schaduw.call(x, y))

## Smalle planken rechtop, zacht groen.
static func _wand(d: Vel) -> void:
	for y in range(M.FRANJE - 6, M.GROND): for x in 270:
		var k := floori(x / 15.0)
		var f := posmod(x, 15)
		var n := Ruis.punt(x, floori((y + k * 13) / 11.0), 5)
		d.zet(x, y, R.WAND, 4 if f == 0 else 0 if f == 1 else 1 + (Ruis.heel(k, 3, 8) % 2) + (1 if n < 0.10 else 0))
	for x: int in [3, 262]: d.blok(x, M.FRANJE - 4, x + 5, M.TOP + 8, R.HOUT, func(xx: int, _y: int) -> int: return 2 if xx > x + 1 else 4)
	# de schaduw van de knikkerbaan, die schuin tegen de muur staat
	var p := M.PLANK
	for y in range(p.position.y + 5, M.TOP): for x in range(p.position.x - 2 - (y - p.position.y) / 20, p.position.x + 4): d.tint(x, y, 2)

## Het raam: zand, een paar handdoeken en een streep zee. Hier kijk je naar buiten als Rana roept, en hier ga je naar het strand.
static func _raam(d: Vel) -> void:
	var r := M.RAAM
	d.blok(r.position.x, r.position.y, r.end.x, r.end.y, R.HOUT, 2, {"rond": 1.0})
	var g := Rect2i(r.position + Vector2i(4, 4), r.size - Vector2i(8, 10))
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x):
		var j := y - g.position.y
		var kust := 13.0 + 1.2 * sin(x * 0.35)
		if j < 7: d.kleur(x, y, HEMEL[clampi(3 + j / 3, 0, 5)])
		elif j < kust - 2.0: d.zet(x, y, R.ZEE, 2 + (1 if j < 9 else 0) - (2 if Ruis.punt(x / 3, y, 4) > 0.86 else 0))
		elif j < kust: d.kleur(x, y, Color("#FFFFF8"))
		else: d.zet(x, y, R.ZAND, 1 + (1 if Ruis.vlek(x * 0.8, y * 2.0, 6.0, 4) > 0.6 else 0))
	for q: Array in [[238, 107, 10, 5, R.BLAUW], [251, 104, 8, 4, R.KORAAL], [250, 113, 11, 5, R.OKER]]:      # drie handdoeken
		for y in q[3]: for x in q[2]: if g.has_point(Vector2i(q[0] + x + y / 2, q[1] + y)): d.zet(q[0] + x + y / 2, q[1] + y, q[4] if posmod(x, 4) < 2 else R.WIT, 1 + (1 if y == q[3] - 1 else 0))
	d.blok(r.position.x - 2, r.end.y - 6, r.end.x + 1, r.end.y, R.HOUT, func(_x: int, y: int) -> int: return 1 if y < r.end.y - 4 else 4)
	for y in range(g.position.y, g.end.y): d.zet(g.position.x, y, R.HOUT, 6)
	for x in range(g.position.x, g.end.x): d.zet(x, g.position.y, R.HOUT, 6)

## De plank waar de potten op staan, op vier steunen.
static func _schap(d: Vel) -> void:
	for x: int in [12, 41, 84, 126, 166, 196]: d.vh([[x - 2, M.SCHAP + 4], [x + 3, M.SCHAP + 4], [x + 2, M.SCHAP + 11], [x - 1, M.SCHAP + 11]], R.HOUT, 5)
	for y in range(M.SCHAP + 5, M.SCHAP + 9): for x in range(0, 207): if posmod(x + y, 2) == 0 or y < M.SCHAP + 7: d.tint(x, y, 1)
	d.blok(-2, M.SCHAP - 1, 207, M.SCHAP + 5, R.HOUT, func(x: int, y: int) -> int: return 1 if y < M.SCHAP + 1 else 3 + (1 if Ruis.punt(floori(x / 7.0), y, 6) < 0.2 else 0))

## Een doek van koraalrode en witte banen, met een geschulpte rand. De zon schijnt erop, dus het gloeit.
static func _doek(d: Vel) -> void:
	for y in range(M.DOEK, M.FRANJE + 9):
		var u := clampf((y - M.DOEK) / float(M.FRANJE - M.DOEK), 0.0, 1.0)
		var breed := lerpf(0.90, 1.0, u)
		for x in 270:
			var w := (x + 0.5 - 135.0) / breed / 27.0 + 5.5
			if absf(x + 0.5 - 135.0) > 139.0 * lerpf(0.93, 1.0, u): continue
			var f := absf(fposmod(w, 1.0) - 0.5)
			if y >= M.FRANJE and y + 0.5 > M.FRANJE + 1.0 + 7.0 * sqrt(maxf(0.0, 1.0 - 4.0 * f * f)): continue
			var t := (0 if u < 0.12 else 1 if u < 0.62 else 2) + (1 if f > 0.46 else 0) + (1 if y >= M.FRANJE else 0) + (1 if y == M.FRANJE else 0)
			d.zet(x, y, R.KORAAL if posmod(floori(w), 2) == 0 else R.WIT, t)
	for x in 270:                                              # een donker lijntje onder de schulpen, en de lat waar het doek aan hangt
		for y in range(M.FRANJE + 9, M.FRANJE, -1):
			if d._rij[y * 270 + x] != d._rijnr(R.KORAAL) and d._rij[y * 270 + x] != d._rijnr(R.WIT) and (d._rij[(y - 1) * 270 + x] == d._rijnr(R.KORAAL) or d._rij[(y - 1) * 270 + x] == d._rijnr(R.WIT)):
				d.zet(x, y, R.WAND, 6)
				break
	d.blok(7, M.DOEK - 4, 263, M.DOEK + 1, R.HOUT, 2, {"rond": 1.0})

## Een vloer van lange planken, met zand dat naar binnen gewaaid is.
static func _vloer(d: Vel) -> void:
	var y := M.GROND
	var rij := 0
	while y < 360:
		var hoog := 7 + rij
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var lang := 78 + rij * 6
				var u := posmod(x + rij * 47, lang)
				var n := Ruis.punt(floori((x + j * 5) / 8.0), y + j, 11)
				var t := 5 if j == hoog - 1 else 4 if u == 0 else (1 if j == 0 else 2 + (floori((x + rij * 47) / float(lang)) + rij) % 2) + (1 if n < 0.10 else 0)
				if u in [2, lang - 3] and j == hoog / 2: t = 5      # een spijker
				d.zet(x, y + j, R.PLANK, t)
		y += hoog
		rij += 1
	for q: Array in [[262, 292, 26, 6], [150, 338, 48, 7], [4, 334, 30, 7], [226, 330, 30, 6], [104, 276, 22, 3]]:
		for yy in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(q[0] - q[2], q[0] + q[2] + 1):
			var r := (Vector2(x + 0.5 - q[0], yy + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, yy * 2.6, 7.0, 13) - 0.5) * 0.6
			if yy > M.GROND and (r < 0.8 or r < 1.0 and (x + yy) % 2 == 0): d.zet(x, yy, R.ZAND, 1 + (1 if Ruis.vlek(x * 0.8, yy * 3.0, 6.0, 4) > 0.58 else 0))
