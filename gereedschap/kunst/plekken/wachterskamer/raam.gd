# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam met alles wat erbij hoort, en de deur naar de trap.
##   uitzicht({"beeld": 0})       de namiddag boven de zee, met de stad ver weg; beeld 0 tot 3: de zon glinstert op het water, en de bootjes deinen. Hiervoor hangt de mand
##   raam({"meeuw": 0})           het kozijn, de vensterbank en de muur eromheen: die liggen voor de mand, dus wat boven of onder het raam uitkomt zie je niet. meeuw 1 tot 4: er vliegt er een langs
##   gordijn({"laag": 0.0})       half opgerold; laag 0.5 en 1.0: hij komt tot de vensterbank. Het bord hangt aan de rol en blijft waar het is. licht: het geeft licht
##   schaduw({"beeld": 0})        de reuzenschaduw van Zafir (onderdelen/figuren20.gd), doorzichtig: over de plank en de doos heen
##   zonlicht({})                 de baan zon die door het raam op de vloer valt
##   deur({"open": true})         open: het donkere trapgat
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Figuren := preload("res://onderdelen/figuren20.gd")
const Kamer := preload("res://plekken/wachterskamer/kamer.gd")
const Spul := preload("res://plekken/wachterskamer/spul.gd")
const M := preload("res://plekken/wachterskamer/maten.gd")
const R := preload("res://plekken/wachterskamer/rijen.gd")
const VOET := Vector2i(225, 208)
const DEURVOET := Vector2i(15, 250)
const EINDER := 164
const MUURTOP := 14                    ## zo hoog loopt de muur door boven het raam: een hele mand

static func uitzicht(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	var g := M.RAAM
	var k: int = p.get("beeld", 0)
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x):
		var t := float(y - g.position.y) / (EINDER - g.position.y) * 4.0
		if y < EINDER: v.kleur(x, y, R.ZOMERLUCHT[mini(3, int(t) + (1 if t - int(t) > 0.8 and (x + y) % 2 == 0 else 0))])
		else:
			var glim := absf(x - 246.0) < 3.0 + (y - EINDER) * 0.3 and Ruis.punt(floori((x + k * 2) / 4.0), y, 6 + k) < 0.45      # de zon op het water
			v.kleur(x, y, Color("#FFF6D2") if glim else R.NAMIDDAGZEE[0 if y < EINDER + 2 else 1 if y < EINDER + 10 else 2 if Ruis.punt(floori((x + [0, 1, 2, 1][k]) / 6.0), y, 2) > 0.12 else 1])
	for q: Array in [[186, 13, 9], [198, 9, 13], [206, 12, 7], [217, 6, 5]]:      # de stad, klein en ver
		for y in range(EINDER - int(q[2]), EINDER): for x in range(int(q[0]), int(q[0]) + int(q[1])): v.kleur(x, y, Color("#E9C6A6") if x < q[0] + q[1] - 3 else Color("#F6DBB6"))
		for x in range(int(q[0]), int(q[0]) + int(q[1])): v.kleur(x, EINDER - int(q[2]), Color("#D59A86"))
	for q: Array in [[214 + [0, 0, 1, 1][k], 184], [239, 176 + [0, 1, 1, 0][k]]]:      # twee zeiltjes
		for i in 6: for x in range(q[0], q[0] + 1 + i / 2): v.kleur(x, q[1] - 6 + i, Color("#FFFBEA"))
		for x in range(q[0] - 2, q[0] + 5): v.kleur(x, q[1], Color("#B9695E"))
	return v.plaat(VOET, Spul.licht)

static func raam(p := {}) -> Art.Plaat:
	var g := M.RAAM
	var v := Vel.new(276, 260)
	v.blok(g.position.x - 6, g.position.y - 6, 271, g.end.y + 2, R.HOUT, func(x: int, y: int) -> int: return Spul.nerf(x, y, 2, 4), {})
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): v.wis(x, y)
	for y in range(g.position.y, g.end.y): v.zet(g.position.x - 1, y, R.HOUT, 5); v.zet(g.end.x, y, R.HOUT, 1)
	# de vensterbank steekt uit: eerst de bovenkant, dan de voorkant
	v.vh([[g.position.x - 6, M.BANK], [271, M.BANK], [271, M.BANKVOOR], [g.position.x - 14, M.BANKVOOR]], R.HOUT, func(x: int, y: int) -> int: return Spul.nerf(x, y, 1, 9), {})
	v.blok(g.position.x - 14, M.BANKVOOR, 271, M.BANKVOET, R.HOUT, func(x: int, y: int) -> int: return Spul.nerf(x, y, 3, 7), {})
	v.omlijn(6)
	var pl := v.plaat(VOET, Spul.licht)
	# de muur eromheen, precies zoals hij in de achtergrond staat
	var muur: Image = Kamer.teken().klaar(func(_x: int, _y: int) -> float: return 0.0)
	var onder := 236
	var vak := Rect2i(g.position.x - 16, MUURTOP, 270 - g.position.x + 16, onder - MUURTOP)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	for y in range(vak.position.y, vak.end.y): for x in range(vak.position.x, vak.end.x):
		if x >= g.position.x - 4 and not (y >= g.position.y and y < g.end.y and x >= g.position.x and x < g.end.x): img.set_pixel(x - vak.position.x, y - vak.position.y, muur.get_pixel(x, y + Kamer.BOVEN))
	var nr: int = p.get("meeuw", 0)
	if nr > 0:                                                                 # wit, met grijze vleugeltoppen
		var m := Vector2i([0, 194, 212, 231, 250][nr], [0, 172, 160, 156, 164][nr]) - vak.position
		var op := nr % 2 == 1
		for i in range(-7, 8):
			var h := (absi(i) if absi(i) < 4 else 7 - absi(i) + 1) if op else -(absi(i) / 3)
			for dik in 2: img.set_pixelv(m + Vector2i(i, -h + dik), Color("#9AA3B8") if absi(i) > 5 else Color("#FFFFFF") if dik == 0 else Color("#D9DEEA"))
		for q: Array in [[-2, 1], [-1, 1], [0, 1], [1, 1], [2, 1], [-1, 2], [0, 2], [1, 2]]: img.set_pixelv(m + Vector2i(q[0], q[1]), Color("#FFFFFF"))
		img.set_pixelv(m + Vector2i(3, 1), Color("#EDA23C"))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), VOET + Vector2i(pl.dx, pl.dy) - vak.position)
	for x in range(g.position.x - 13, 270): for i in 3: if i < 2 or x % 2 == 0:      # de schaduw onder de vensterbank
		var q := Vector2i(x, M.BANKVOET + 1 + i) - vak.position
		if img.get_pixelv(q).a > 0.0: img.set_pixelv(q, img.get_pixelv(q).darkened(0.16))
	return Art.Plaat.new(img, vak.position.x - VOET.x, vak.position.y - VOET.y)

static func gordijn(p := {}) -> Art.Plaat:
	var g := M.GORDIJN
	var v := Vel.new(276, 260)
	var onder := roundi(lerpf(g.end.y, M.BANK - 1, float(p.get("laag", 0.0))))
	v.blok(g.position.x + 3, g.position.y, g.end.x - 3, onder, R.LAKEN, func(x: int, y: int) -> int:
		var baan := posmod(y - onder, 16) < 5                               # de strepen zakken mee
		if posmod(y - onder, 16) == 5: return 4
		return (3 if baan else 1) + (1 if posmod(x, 14) == 3 and not baan else 0), {})
	for y in range(g.position.y, onder): for x in range(g.position.x + 4, g.end.x - 4): if posmod(y - onder, 16) < 5: v.zet(x, y, R.SCHELP, 3 if posmod(y - onder, 16) < 4 else 4)
	v.blok(g.position.x + 2, onder - 3, g.end.x - 2, onder + 1, R.HOUT, 2, {"rond": 1.0})
	if onder < M.BANK - 10:                                                     # het touwtje met een houten bolletje
		v.st([[g.get_center().x + 26, onder], [g.get_center().x + 26, onder + 7]], 1.4, R.OKER, 3)
		v.ov(g.get_center().x + 26, onder + 9, 2.8, 2.8, R.KORAAL, 3, {})
	var dik := 5.0 - 1.6 * float(p.get("laag", 0.0))
	v.blok(g.position.x, g.position.y - 3, g.end.x, g.position.y - 3 + dik * 2.0, R.LAKEN, func(_x: int, y: int) -> int: return 1 if y < g.position.y else 2 if y < g.position.y + 3 else 4, {"rond": 2.0, "kant": false})
	for x: float in [g.position.x, g.end.x - 3]: v.blok(x, g.position.y - 4, x + 3, g.position.y + 8, R.HOUT, 3, {"rond": 1.0})
	var h := M.GORDIJNHOUT
	for x: int in [h.position.x + 5, h.end.x - 6]: v.st([[x, g.position.y + 5], [x, h.position.y - 3]], 1.4, R.HOUT, 5)
	Spul.bord(v, h.grow_individual(4, 4, 4, 4), h, R.RIET, p.get("licht", false))
	v.omlijn(6)
	return v.plaat(VOET, func(_x: int, _y: int) -> float: return 0.0)

static func schaduw(p := {}) -> Art.Plaat:
	var pl: Art.Plaat = Figuren._hommel(p.get("beeld", 0))
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var a := pl.img.get_pixel(x, y).a
		if a > 0.0: pl.img.set_pixel(x, y, Color(0.26, 0.18, 0.42, 0.46))
	return pl

static func zonlicht(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(150, 58, false, Image.FORMAT_RGBA8)
	for y in range(256, 314): for x in range(70, 220):
		var s := x + (y - 256) * 0.9
		if s < 172 or s > 236 or absf(s - 204) < 1.5 or y > 310: continue
		img.set_pixel(x - 70, y - 256, Color(1.0, 0.95, 0.68, 0.44 if s > 175 and s < 233 else 0.22))
	return Art.Plaat.new(img, 70 - 135, 256 - 262)

static func deur(p := {}) -> Art.Plaat:
	var d := M.DEUR
	var v := Vel.new(270, 270)
	var midden := Vector2(d.get_center().x - 2, d.position.y + 18)
	var binnen := func(q: Vector2) -> bool: return q.x < d.end.x and q.y < d.end.y and (q.y > midden.y or ((q - midden) / Vector2(d.end.x - midden.x, 18.0)).length() < 1.0)
	v._vorm(Rect2(-1, d.position.y - 6, d.end.x + 8, d.size.y + 6), func(q: Vector2) -> bool: return binnen.call(q) or binnen.call(q - Vector2(6, 0)) or binnen.call(q + Vector2(0, 6)) or binnen.call(q + Vector2(-4, 4)), R.BLOK, func(x: int, y: int) -> int: return 6 if posmod(y, 15) == 0 else 3 + (1 if y < 150 and posmod(x, 9) == 0 else 0), {})
	if p.get("open", true):
		for y in range(d.position.y, d.end.y): for x in range(0, d.end.x):
			if not binnen.call(Vector2(x + 0.5, y + 0.5)): continue
			# het trapgat: donker, met treden die omlaag draaien en een beetje licht van onder
			var trede := floori((y - 200 + x * 0.55) / 9.0)
			if y > 196 + x * -0.35 and trede > -1: v.kleur(x, y, Color("#6B5470") if posmod(floori(y - 200 + x * 0.55), 9) < 2 else Color("#4B3B58"))
			else: v.kleur(x, y, Color("#3A2F4C") if Ruis.punt(floori(x / 9.0), floori(y / 11.0), 3) < 0.4 else Color("#332A45"))
		for q: Array in [[0, 214], [8, 211], [16, 207], [24, 204]]: v.st([[q[0], q[1]], [q[0], q[1] - 26]], 1.4, R.HOUT, 5, {"lijn": false})
		v.st([[0, 187], [31, 176]], 2.6, R.HOUT, 3, {"lijn": false})                # de leuning
	else:
		v._vorm(Rect2(0, d.position.y, d.end.x, d.size.y), binnen, R.TEAL, func(x: int, y: int) -> int: return 5 if posmod(x, 9) == 8 else 2 + (1 if Ruis.punt(x, floori(y / 9.0), 3) < 0.25 else 0), {})
		for y: int in [150, 218]: v.blok(0, y, d.end.x - 7, y + 4, R.IJZER, 4, {})
		v.ov(d.end.x - 6, 190, 2.6, 2.6, R.OKER, 1)
	v.omlijn(6)
	return v.plaat(DEURVOET, Spul.licht)
