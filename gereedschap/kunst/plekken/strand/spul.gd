# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kleine spul: het bord naast de hut, de krab met zijn handdoekje, en wat vooraan ligt.
##   hutbord({"licht": false})      van binnen 54 bij 27, leeg en donker, op een paal      voetpunt M.HUTBORDVOET
##   krab({"doet": "rust", "op": 0})      hij zit in zijn handdoekje; op 1 en 2: hij trekt het een stukje op, tot over zijn ogen
##   emmertje() en schepje()        vooraan, in de hoeken
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Klein := preload("res://kern/klein/beestjes.gd")
const Waslijn := preload("res://plekken/strand/waslijn.gd")
const M := preload("res://plekken/strand/maten.gd")
const R := preload("res://plekken/strand/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func hutbord(p := {}) -> Art.Plaat: return Waslijn.bord(M.HUTBORD, M.HUTHOUT, M.HUTBORDVOET, p.get("licht", false), [], M.HUTBORDVOET.y - M.HUTBORD.end.y, 43)

static var _krab = null
static func krab(p := {}) -> Art.Plaat:
	if _krab == null:
		_krab = Klein.new()
		_krab.naam = "krab"
		_krab.groot = 0.8
	var pl: Art.Plaat = _krab.plaat(str(p.get("doet", "rust")), 3)
	var op: int = p.get("op", 0)
	var v := Vel.new(60, 50)
	var m := Vector2(30, 42)
	# de handdoek waar hij op ligt, en een punt die hij optrekt
	v.vh([[m.x - 19, m.y - 3], [m.x + 17, m.y - 6], [m.x + 21, m.y + 2], [m.x - 17, m.y + 5]], R.TEAL, func(x: int, _y: int) -> int: return 0 if posmod(x, 7) < 3 else 3)
	v.omlijn(6)
	var onder := v.plaat(Vector2i(m), licht)
	var w := Vel.new(60, 50)
	var h := 4.0 + op * 4.0
	w.vh([[m.x - 14, m.y - h], [m.x - 5, m.y - h - 2], [m.x + 6, m.y - h - 1], [m.x + 14, m.y - h + 1], [m.x + 17, m.y + 3], [m.x - 16, m.y + 5]], R.TEAL, func(x: int, y: int) -> int: return 0 if posmod(x + (y - int(m.y)) / 4, 7) < 3 else 2)
	w.omlijn(6)
	var boven := w.plaat(Vector2i(m), licht)
	var img := Image.create_empty(70, 60, false, Image.FORMAT_RGBA8)
	var o := Vector2i(35, 48)
	for q: Art.Plaat in [onder, pl, boven]: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), o + Vector2i(q.dx, q.dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

static func emmertje(_p := {}) -> Art.Plaat:
	var v := Vel.new(100, 80)
	v.ov(38, 60, 34, 9, R.ZAND, 2, {"lijn": false})
	v.vh([[14, 60], [20, 34], [28, 34], [28, 38], [34, 38], [34, 34], [42, 34], [42, 38], [48, 38], [48, 34], [55, 34], [62, 60]], R.ZAND, func(x: int, y: int) -> int: return 3 if posmod(x + y * 3, 11) < 2 else 2)      # een zandkasteel
	v.st([[38, 34], [38, 18]], 1.6, R.HOUT, 4)
	v.vh([[38, 17], [52, 21], [38, 26]], R.KLAP, 2)
	v.vh([[66, 40], [90, 40], [86, 66], [70, 66]], R.BLAUW, func(_x: int, y: int) -> int: return 1 if y > 48 and y < 53 else 3)
	v.ov(78, 40, 12.5, 3.4, R.BLAUW, 5)
	v.st([[82, 40], [91, 20]], 2.6, R.KLAP, 2)
	v.omlijn(6)
	return v.plaat(Vector2i(45, 66), licht)

static func gras(_p := {}) -> Art.Plaat:
	var v := Vel.new(90, 80)
	v.ov(48, 70, 40, 14, R.ZAND, 2, {"lijn": false})
	for i in 17:
		var x := 14.0 + i * 4.2
		var buig := (i - 7) * 1.5 + 5.0 * sin(i * 2.1)
		v.slinger([[x, 66], [x + buig * 0.3, 48 - (i * 7) % 11], [x + buig, 30 - (i * 5) % 17]], 2.2, R.GRAS, 4 + i % 3)
	v.omlijn(7)
	return v.plaat(Vector2i(45, 66), licht)
