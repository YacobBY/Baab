# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam met de plank voor de broden, en de deur naar het plein.
##   raam({"stand": "dag"})      dag: laat in de middag, met een oranje lucht boven de daken · avond: het is donker, en er branden raampjes
##   deur({"open": false, "avond": false})
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Spul := preload("res://plekken/bakkerij/spul.gd")
const M := preload("res://plekken/bakkerij/maten.gd")
const R := preload("res://plekken/bakkerij/rijen.gd")
const HEMEL := [Color("#F7B58E"), Color("#FBC393"), Color("#FFD29B"), Color("#FFE0A8"), Color("#FFECBC")]
const NACHT := [Color("#222B5E"), Color("#2B376E"), Color("#36467F"), Color("#445990"), Color("#5670A2")]
const VOET := Vector2i(153, 156)
const DEURVOET := Vector2i(249, 246)
## De daken buiten: [x, breed, rij van de nok, platdak]. Van achter naar voren.
const HUIZEN := [[92, 26, 134, true], [118, 22, 138, false], [146, 30, 132, false], [178, 24, 137, true], [204, 22, 133, false]]

static func _lucht(w: Vel, x: int, y: int, top: int, hoog: int, nacht: bool) -> void:
	var rij: Array = NACHT if nacht else HEMEL
	var t := float(y - top) / hoog * rij.size()
	var i := mini(int(t), rij.size() - 1)
	if t - i > 0.75 and (x + y) % 2 == 0: i = mini(i + 1, rij.size() - 1)
	w.kleur(x, y, rij[i])

static func raam(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("stand", "dag") == "avond"
	var g := M.RAAM
	var v := Vel.new(270, 200)
	v.blok(g.position.x - 5, g.position.y - 5, g.end.x + 5, g.end.y + 1, R.HOUT, func(x: int, y: int) -> int: return Spul._nerf(x, y, 2, 4), {})
	v.blok(g.position.x - 9, M.PLANK, g.end.x + 9, M.PLANK + 5, R.HOUT, func(x: int, y: int) -> int: return 1 if y < M.PLANK + 2 else Spul._nerf(x, y, 3, 4), {})
	for x: int in [g.position.x + 4, g.end.x - 8]: v.vh([[x, M.PLANK + 5], [x + 5, M.PLANK + 5], [x + 3, M.PLANK + 10], [x + 2, M.PLANK + 10]], R.HOUT, 4)
	v.omlijn(6)
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): _lucht(v, x, y, g.position.y, g.size.y, nacht)
	if nacht: for q: Array in [[98, 126], [131, 125], [172, 127], [199, 125], [214, 129]]: v.kleur(q[0], q[1], Color("#FFF6D8"))
	for q: Array in HUIZEN:
		var muur := Color("#4A4C80") if nacht else Color("#E3A78F")
		var dak := Color("#3A3560") if nacht else Color("#B9696B")
		for y in range(int(q[2]), g.end.y): for x in range(int(q[0]), int(q[0]) + int(q[1])):
			var in_dak: bool = not q[3] and y < q[2] + 6
			if in_dak and absf(x + 0.5 - q[0] - q[1] / 2.0) > (y - q[2] + 1) * q[1] / 12.0 + 1.0: continue
			v.kleur(x, y, dak if in_dak or q[3] and y == int(q[2]) else muur.lightened(0.12) if x > q[0] + q[1] - 4 else muur)
		for xx: int in [q[0] + 6, q[0] + q[1] - 9]: for y in 4: for x in 3: v.kleur(xx + x, int(q[2]) + 9 + y, (Palet.LICHT if nacht else Color("#8E5562")))
	# een kruis in het raam, dun, zodat de broden goed te zien zijn
	for x: int in [g.position.x + 45, g.position.x + 91]: for y in range(g.position.y, g.end.y): v.zet(x, y, R.HOUT, 4); v.zet(x + 1, y, R.HOUT, 2)
	for x in range(g.position.x, g.end.x): if v.vol(x, g.position.y): v.zet(x, g.position.y, R.HOUT, 6)
	return v.plaat(VOET, Spul.licht)

static func deur(p := {}) -> Art.Plaat:
	var d := M.DEUR
	var open: bool = p.get("open", false)
	var nacht: bool = p.get("avond", false)
	var v := Vel.new(276, 260)
	var binnen := func(q: Vector2) -> bool: return q.x > d.position.x and q.x < d.end.x and q.y < d.end.y and (q.y > d.position.y + 14 or ((q - Vector2(d.get_center().x, d.position.y + 14)) / Vector2(d.size.x / 2.0, 14.0)).length() < 1.0)
	v._vorm(Rect2(d.position.x - 5, d.position.y - 5, d.size.x + 10, d.size.y + 5), func(q: Vector2) -> bool: return binnen.call(q) or binnen.call(q + Vector2(5, 0)) or binnen.call(q - Vector2(5, 0)) or binnen.call(q + Vector2(0, 5)) or binnen.call(q + Vector2(4, 4)) or binnen.call(q + Vector2(-4, 4)), R.BLOK, func(x: int, y: int) -> int: return 5 if posmod(y, 13) == 0 else 3 + (1 if x < d.position.x else 0), {})
	if open:
		for y in range(d.position.y, d.end.y): for x in range(d.position.x, d.end.x):
			if not binnen.call(Vector2(x + 0.5, y + 0.5)): continue
			if y < 196: _lucht(v, x, y, d.position.y, 80, nacht)
			elif y < 222: v.kleur(x, y, (Color("#4A4C80") if nacht else Color("#E3A78F")) if y > 199 + (x / 7) % 3 * 3 else (Color("#3A3560") if nacht else Color("#B9696B")))
			else: v.zet(x, y, R.ZAND, (6 if nacht else 1) + (1 if posmod(y, 7) == 0 or posmod(x + y / 7 * 5, 11) == 0 else 0))
		v.vh([[d.position.x, d.position.y + 10], [d.position.x + 8, d.position.y + 2], [d.position.x + 8, d.end.y + 3], [d.position.x, d.end.y]], R.TEAL, 5)
	else:
		v._vorm(Rect2(d.position.x, d.position.y, d.size.x, d.size.y), binnen, R.TEAL, func(x: int, y: int) -> int: return 5 if posmod(x - d.position.x, 9) == 8 else 2 + (1 if Ruis.punt(x, floori(y / 9.0), 3) < 0.25 else 0), {})
		for y: int in [146, 214]: v.blok(d.position.x + 1, y, d.end.x - 5, y + 4, R.IJZER, 4, {})
		v._vorm(Rect2(d.get_center().x - 7, 158, 14, 14), func(q: Vector2) -> bool: return (q - Vector2(d.get_center().x, 165)).length() < 6.5, R.OKER, 3, {})      # een rond ruitje
		for y in range(158, 173): for x in range(240, 260): if Vector2(x + 0.5 - d.get_center().x, y + 0.5 - 165).length() < 4.6: v.kleur(x, y, NACHT[2] if nacht else HEMEL[2])
		v.ov(d.position.x + 5, 188, 2.6, 2.6, R.OKER, 1)
	v.omlijn(6)
	return v.plaat(DEURVOET, Spul.licht)
