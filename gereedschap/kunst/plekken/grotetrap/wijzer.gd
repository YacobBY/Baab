# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wijzer links vooraan: een paal met bovenop een pijl die ronddraait. Op het hart van de pijl ligt een rond plankje: daar staat 's nachts de haan op. Het bord eronder draait niet mee: letters die
## meedraaien staan de helft van de tijd in spiegelbeeld. En daaronder hangt later nog een klein rond bordje.
##   Wijzer.paal()                             Voetpunt: midden onder
##   Wijzer.pijl({"beeld": 0})                 acht standen, met de klok mee van boven gezien: 0 = naar rechts, 1 = rechts naar je toe, 2 = naar je toe, 3 = links naar je toe, 4 = links ...
##                                             Net als haan/draai#0 tot #7. Voetpunt: het hart van de pijl
##   Wijzer.rondbord({"licht": true})          Voetpunt: het midden van het hout
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Vel := preload("vel.gd")
const M := preload("maten.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const HAAN := 7                        ## zoveel boven het hart van de pijl staat de haan

static func paal(_p := {}) -> Art.Plaat:
	var h := M.WIJZER.y - M.PIJL.y
	var t := Penseel.new(40, h + 12)
	var o := Vector2(20, h + 8)
	t.schuif = o
	t.bk(-3, -h + 3, 3, 0, R.HOUT, {"toon": 4})
	t.bk(1, -h + 4, 3, -1, R.HOUT, {"toon": 3, "op": true, "glad": true})
	Spullen._nerf(t, Rect2i(0, 0, 40, h + 12), R.HOUT, 5, 3)
	t.bk(-4.4, -h + 2, 4.4, -h + 6, T.IJZER, {"toon": 3, "rond": 1})
	t.ov(-7, -2, 5.4, 3.4, T.STEEN, {"toon": 4, "bol": true})
	t.ov(7, -2, 5.8, 3.6, T.STEEN, {"toon": 3, "bol": true})
	t.ov(0, 0.4, 5.0, 2.8, T.STEEN, {"toon": 3, "bol": true})
	return Art.Plaat.new(t.klaar(), -int(o.x), -int(o.y))

## De pijl is een plank die plat ligt, schuin van boven gezien: [langs de pijl, opzij]. Zo zie je in elke stand waar zijn punt is, ook als hij naar je toe wijst.
const STEEL := [[-15, -2.6], [10, -2.6], [10, 2.6], [-15, 2.6]]
const PUNT := [[9, -8.5], [24, 0], [9, 8.5]]
const VEREN := [[-22, -7], [-13, -2.6], [-13, 2.6], [-22, 7], [-18, 0]]
const DIK := 3                         ## zo dik is de plank

static func pijl(p := {}) -> Art.Plaat:
	var hoek: float = p.get("beeld", 0) * PI / 4.0
	const PLAT := 0.62                                         # van je af is alles korter
	var zet := func(q: Array) -> Vector2: return Vector2(cos(hoek) * q[0] - sin(hoek) * q[1], (sin(hoek) * q[0] + cos(hoek) * q[1]) * PLAT)
	const O := Vector2i(28, 22)
	var v := Vel.new(-O.x, -O.y, 56, 44)
	for laag in range(DIK, -1, -1):                            # eerst de dikte, dan de bovenkant
		for q: Array in [[STEEL, R.HOUT, 1.4], [VEREN, T.DEUR, 2.4], [PUNT, Vel.LINT, 1.4]]:      # alleen de punt is rood: dan zie je meteen waar hij heen wijst
			v.vlak(q[0].map(func(w: Array) -> Array: var u: Vector2 = zet.call(w); return [u.x, u.y + laag]), q[1], q[2] + (2.0 if laag > 0 else 0.0))
	var licht: Vector2 = zet.call([19, 0])                       # een lichte streep over de punt
	v.lijn([[(zet.call([10, 0]) as Vector2).x, (zet.call([10, 0]) as Vector2).y], [licht.x, licht.y]], 1.4, Vel.LINT, func(_x: int, _y: int) -> float: return 0.4)
	# het hart: een ijzeren pin, en het ronde plankje voor de haan
	v.vul(Rect2i(-2, -HAAN, 4, HAAN), T.IJZER, func(x: int, _y: int) -> float: return 3.4 - x * 0.6)
	for y in range(-HAAN - 4, -HAAN + 5): for x in range(-11, 12):
		var u := Vector2((x + 0.5) / 10.5, (y + 0.5 + HAAN) / 3.2)
		if u.length() <= 1.0: v.zet(x, y, R.HOUT, 1.4 if u.x > -0.3 else 2.0)
		elif Vector2(u.x, (y - 1.5 + HAAN) / 3.2).length() <= 1.0: v.zet(x, y, R.HOUT, 4.0 if u.x > -0.3 else 5.0)
	return v.klaar()

## Een klein rond bord, aan een kettinkje. licht: zoals het brandt.
static func rondbord(p := {}) -> Art.Plaat:
	var b: int = M.RONDBORD[2]
	var h: int = M.RONDBORD[3]
	var licht: bool = p.get("licht", false)
	var g: int = Spullen.GLOED if licht else 0
	var o := Vector2i(b / 2 + 5 + g, h / 2 + 7 + g)
	var img := Image.create_empty(o.x * 2, o.y * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width():
		var q := Vector2(x + 0.5 - o.x, y + 0.5 - o.y)
		var af := Vector2(q.x / (b / 2.0), q.y / (h / 2.0)).length()
		var px := (af - 1.0) * b / 2.0                         # zoveel pixels buiten het hout
		if px < 0.0: img.set_pixel(x, y, Spullen.BORD)
		elif px < 1.0: img.set_pixel(x, y, (Palet.LICHT if q.x > q.y else Palet.LICHT_D) if licht else R.HOUT[6])
		elif px < 3.6: img.set_pixel(x, y, R.HOUT[clampi(roundi(3.0 - (q.x * 0.6 - q.y) / 22.0 * 1.6 + (Ruis.punt(int(q.angle() * 9.0), 1, 4) - 0.5)), 1, 5)])
		elif px < 4.6: img.set_pixel(x, y, Color("#4A3439"))
		elif licht:
			var a := snappedf(0.50 * (1.0 - (px - 4.6) / Spullen.GLOED) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	for k in 4: for x: int in [-1, 0]: img.set_pixel(o.x + x, o.y - h / 2 - 5 - k + 1, T.IJZER[3 if (k + x) % 2 else 5])
	return Art.Plaat.new(img, -o.x, -o.y)

## Twee korte kettinkjes, waar het grote bord aan hangt, en de dwarsbalk. Voetpunt: het midden van het bord.
static func ketting(_p := {}) -> Art.Plaat:
	var q: Array = M.WIJZERBORD
	var v := Vel.new(-30, -q[3] / 2 - 12, 60, 14)
	v.vul(Rect2i(-22, -q[3] / 2 - 10, 44, 4), R.HOUT, func(x: int, y: int) -> float: return 3.0 + (y + q[3] / 2 + 10) * 0.7 - x * 0.02)
	for x: int in [-18, 17]: for k in 4: v.zet(x + k % 2, -q[3] / 2 - 6 + k, T.IJZER, 3.0)
	return v.klaar()
