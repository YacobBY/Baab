# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de lucht van midden op de dag, links de zee met een trapje erin, rechts de wand van de winkel met zijn plank, het zonnescherm, en vooraan de stenen met een spoor van hoopjes.
##   Achter.lucht(x, y) -> Color      onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image   270 bij 360, alles onder de lucht. schaduw(x, y) -> trappen donkerder op de grond
##   Achter.glinster({"beeld": 0})    glinsteringen op het water, vier beeldjes. Voetpunt: de einder, helemaal links
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/goudsmid/maten.gd")
const R := preload("res://plekken/goudsmid/rijen.gd")
const HEMEL: Array = [Color("#7DC0EE"), Color("#8AC9F0"), Color("#9AD2F2"), Color("#ACDBF3"), Color("#C0E5F3"), Color("#D4EDF1"), Color("#E6F4EE")]

static func lucht(x: int, y: int) -> Color: return HEMEL[clampi(Doek.trap(1.2 + y / 23.0 if y >= 0 else 1.2 + y / 90.0, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_wand(d)
	_schap(d)
	_doek(d)
	_grond(d)
	_treden(d)
	for q: Array in M.SPOOR: hoop(d, Vector2(q[0], q[1]), q[2], int(q[0]))
	return d.klaar(func(x: int, y: int) -> float:
		if y < M.FRANJE + 9: return 0.0
		if y < M.KADE: return 0.0 if x < M.KANT else 0.9 + 1.6 * clampf(1.0 - (y - M.FRANJE - 8) / 18.0, 0.0, 1.0)
		return schaduw.call(x, y))

static func _zee(d: Vel) -> void:
	for x in range(0, M.KANT):                                 # een verre kust
		var hoog := roundi(4.5 * sin(clampf((52.0 - x) / 52.0, 0.0, 1.0) * PI * 0.5) * (0.8 + 0.2 * sin(x * 0.21)))
		for j in maxi(0, hoog): d.kleur(x, M.EINDER - 1 - j, Color("#D5E6DD") if j == hoog - 1 else Color("#BFD9D9"))
	for y in range(M.EINDER, M.KADE + 1):
		var diep := y - M.EINDER
		for x in M.KANT + 4:
			var t := 1.0 + 3.0 * pow(diep / 146.0, 0.6) + (Ruis.vlek(x * 0.45, y * 2.6, 17.0, 3) - 0.5) * 1.3
			var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 13) / (3.0 + diep / 14.0)), y, 8)
			if diep == 0: t = 0.0
			elif golf > 0.95: t -= 1.6
			elif golf < 0.045: t += 0.8
			d.zet(x, y, R.ZEE, clampi(int(t), 0, 6))
	var m := M.TOREN                                           # de rots onder de toren
	for q: Array in [[-10, 1, 6, 3], [0, 0, 13, 5], [11, 2, 7, 3]]:
		d.ov(m.x + q[0], m.y + q[1], q[2], q[3], R.BLOK, func(x: int, y: int) -> int: return 3 + (1 if x < m.x + q[0] else 0) + (1 if Ruis.punt(x / 3, y / 2, 5) < 0.3 else 0))
	for x in range(m.x - 18, mini(m.x + 20, M.KANT)): if (x * 7) % 5 != 0: d.kleur(x, m.y + 4 + (1 if posmod(x, 7) < 3 else 0), Color("#F4FFFC"))

## De wand van de winkel: gepleisterd, met een houten stijl aan de kant van het water. Onder de stijl is de kade van steen.
static func _wand(d: Vel) -> void:
	for y in range(M.DOEK + 4, M.KADE): for x in range(M.KANT + 2, 270):
		var n := Ruis.vlek(x * 0.7, y * 1.1, 12.0, 5)
		var ster := posmod(x - 98 + (12 if posmod(floori((y - 100) / 14.0), 2) else 0), 24) == 0 and posmod(y - 100, 14) == 7      # een behang met kleine ruitjes
		d.zet(x, y, R.WINKELWAND, 1 + (1 if n > 0.62 else 0) + (1 if ster or posmod(x - 97 + (12 if posmod(floori((y - 100) / 14.0), 2) else 0), 24) <= 2 and posmod(y - 100, 14) == 7 else 0))
	for y in range(M.DOEK + 4, M.KADE): for x in range(M.KANT - 1, M.KANT + 7):
		var i := x - M.KANT + 1
		d.zet(x, y, R.HOUT, 6 if i == 0 or i == 7 else 1 if i == 6 else 2 + (1 if Ruis.punt(x, floori(y / 9.0), 7) < 0.25 else 0) + (1 if i < 3 else 0))
	for y in range(M.TOP, M.KADE): d.tint(M.KANT + 7, y, 1)

## De plank waar de lepels, de knopen en het kroontje op staan.
static func _schap(d: Vel) -> void:
	for x: int in [100, 131, 169, 200]: d.vh([[x - 2, M.SCHAP + 4], [x + 3, M.SCHAP + 4], [x + 2, M.SCHAP + 10], [x - 1, M.SCHAP + 10]], R.HOUT, 5)
	for y in range(M.SCHAP + 5, M.SCHAP + 9): for x in range(M.KANT + 8, 209): if posmod(x + y, 2) == 0 or y < M.SCHAP + 7: d.tint(x, y, 1)
	d.blok(M.KANT + 7, M.SCHAP, 208, M.SCHAP + 5, R.HOUT, func(x: int, y: int) -> int: return 1 if y < M.SCHAP + 2 else 3 + (1 if Ruis.punt(floori(x / 7.0), y, 6) < 0.2 else 0))

## Het zonnescherm: banen van fluweelrood en wit, met een geschulpte rand. Het loopt rechts het beeld uit.
static func _doek(d: Vel) -> void:
	for y in range(M.DOEK, M.FRANJE + 9):
		var u := clampf((y - M.DOEK) / float(M.FRANJE - M.DOEK), 0.0, 1.0)
		var links := lerpf(M.KANT + 6.0, M.KANT - 6.0, u)
		for x in range(M.KANT - 8, 270):
			if x + 0.5 < links: continue
			var w := (x + 0.5 - links) / lerpf(20.0, 21.0, u)
			var f := absf(fposmod(w, 1.0) - 0.5)
			if y >= M.FRANJE and y + 0.5 > M.FRANJE + 1.0 + 6.0 * sqrt(maxf(0.0, 1.0 - 4.0 * f * f)): continue
			d.zet(x, y, R.FLUWEEL if posmod(floori(w), 2) == 0 else R.WIT, (0 if u < 0.12 else 1 if u < 0.62 else 2) + (1 if f > 0.45 else 0) + (2 if y == M.FRANJE else 1 if y > M.FRANJE else 0) + (1 if posmod(floori(w), 2) == 0 else 0))
	for x in range(M.KANT - 6, 270):                           # een donker lijntje onder de schulpen
		for y in range(M.FRANJE + 9, M.FRANJE, -1):
			var boven := d._rij[(y - 1) * 270 + x]
			if d._rij[y * 270 + x] != boven and boven in [d._rijnr(R.FLUWEEL), d._rijnr(R.WIT)]:
				d.zet(x, y, R.WINKELWAND, 5)
				break
	d.blok(M.KANT + 2, M.DOEK - 4, 272, M.DOEK + 1, R.HOUT, 2, {"rond": 1.0})

## Grote warme stenen. Langs het water een rand van lichte blokken.
static func _grond(d: Vel) -> void:
	var y := M.KADE
	var rij := 0
	while y < 360:
		var hoog := roundi(6.0 + (y - M.KADE) / 12.0)
		var breed := 20.0 + (y - M.KADE) / 5.0
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [1, 2, 1, 1, 2, 1, 2, 1, 2][Ruis.heel(k, rij, 21) % 9]
				if j == hoog - 1 or f < 1.0: toon = 4
				elif j == 0 or f > breed - 1.6: toon -= 1
				elif Ruis.punt(x / 2, y + j, 6) < 0.03: toon += 1
				d.zet(x, y + j, R.PLAVEI, maxi(0, toon))
		y += hoog
		rij += 1
	for x in range(0, M.KANT + 2): for j in range(-1, 5):
		d.zet(x, M.KADE + j, R.BLOK, 5 if j == 4 else 4 if posmod(x + 7, 24) == 0 else 0 if j < 1 else 1 + (1 if Ruis.punt(x / 3, j, 9) < 0.2 else 0))

## Drie treden die het water in gaan. Je kijkt er van boven op: hoe verder weg, hoe dieper.
static func _treden(d: Vel) -> void:
	var r := M.TREDEN
	for i in 3:
		var y1 := r.end.y - i * 7
		for y in range(y1 - 7, y1): for x in range(r.position.x + i, r.end.x):
			d.zet(x, y, R.BLOK, (i + 1) + (2 if y == y1 - 7 else 0) - (1 if y == y1 - 6 else 0) + (1 if Ruis.punt(x / 3, y / 2, 15) < 0.18 else 0) + (3 if x == r.position.x + i else 0))
	for x in range(r.position.x + 1, r.end.x): if (x * 3) % 7 < 5: d.kleur(x, r.position.y + (0 if (x / 4) % 2 else 1), Color("#F4FFFC"))
	for y in range(r.position.y, r.end.y): if y % 4 != 0: d.kleur(r.position.x - 1 + (r.end.y - y) / 8, y, Color("#D5F1EE"))

## Een hoopje opgegraven zand, midden onder op `m`.
static func hoop(d: Vel, m: Vector2, half: float, zaad: int, hoog := 0.62) -> void:
	d.ov(m.x - 1.5, m.y, half * 1.25, half * 0.24, R.PLAVEI, 4, {"kant": false, "lijn": false})
	var top := half * hoog * 1.6
	d._vorm(Rect2(m.x - half - 1, m.y - top - 1, half * 2 + 2, top + 2), func(q: Vector2) -> bool:
		var u := (q.x - m.x) / half
		return absf(u) < 1.0 and q.y <= m.y + 0.5 and q.y >= m.y - top * pow(cos(u * PI * 0.5), 0.8) + 0.7 * sin(q.x * 1.7 + zaad), R.OPGEGRAVEN, func(x: int, y: int) -> int:
			var u := (x + 0.5 - m.x) / half
			return 1 + (1 if u < -0.25 else 0) + (1 if y > m.y - 2 else 0) + (1 if Ruis.punt(x, y, zaad) < 0.14 else 0) - (1 if Ruis.punt(x, y, zaad + 3) > 0.9 else 0), {"kant": true})
	for i in 3:                                                # en een paar korrels ernaast
		var x := int(m.x + half * [-1.35, 1.3, 1.6][i])
		d.zet(x, int(m.y) - (i % 2), R.OPGEGRAVEN, 2)
		d.zet(x + 1, int(m.y) - (i % 2), R.OPGEGRAVEN, 3)

static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(M.KANT, 140, false, Image.FORMAT_RGBA8)
	for y in range(1, 140):
		for x in M.KANT:
			var s := floori((x + Ruis.heel(y, 7, 3) % 11) / (3.0 + y / 16.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.022 and not (y > 120 and x > M.TREDEN.position.x - 3): img.set_pixel(x, y, Color("#FDFFF8"))
	return Art.Plaat.new(img, 0, 0)
