# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twee kleedhokjes, een blauw en een geel, en het bord dat eroverheen ligt en kan draaien.
##   hokje({"wie": "hij", "stand": "dicht", "poten": 0})
##        wie: hij (blauw; hier zit Baba) of zij (geel; hier zit Rana)
##        stand: dicht, rammel, kier, half of open      poten: 0 = er is niemand, 1 en 2 = je ziet poten in de kier (en bij hem een staart met verf)
##   draaibord({"draai": 0, "licht": false})      van binnen 62 bij 29, leeg en donker; draai 1 tot 3: het klapt om, en is dan steeds smaller, tot je alleen zijn kant ziet
## Voetpunt van een hokje: midden onder. Van het bord: M.HOKJES.hij en .zij ertussenin, op de grond.
## Het bordje hangt boven het deurtje en niet erop: gaat het open, dan staan de letters er nog.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/strand/maten.gd")
const R := preload("res://plekken/strand/rijen.gd")
const BORDVOET := Vector2i(54, 252)

static func licht(_x: int, _y: int) -> float: return 1.0

static func hokje(p := {}) -> Art.Plaat:
	var hij: bool = p.get("wie", "hij") == "hij"
	var rij: Array = R.BLAUW if hij else R.OKER
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(120, 300)
	var m := Vector2(M.HOKJES["hij" if hij else "zij"])
	var x0 := m.x - 24.0
	var x1 := m.x + 24.0
	var top := m.y - 103.0
	# de wand: planken om en om
	v.blok(x0 + 2, top + 5, x1 - 2, m.y - 3, rij, func(x: int, y: int) -> int:
		var u := posmod(x - int(x0) - 1, 8)
		var n := Ruis.punt(floori((x - x0) / 8.0), y / 7, 5)
		return 5 if u == 7 else (2 if floori((x - x0 - 1) / 8.0) % 2 else 3) + (1 if n < 0.14 else 0))
	for x: float in [x0 + 2, x1 - 7]: v.blok(x, m.y - 5, x + 5, m.y, R.HOUT, 4)      # pootjes
	# de opening, met het donker erin
	var d := Rect2(M.DEUR)
	d.position += m
	v.blok(d.position.x - 3, d.position.y - 3, d.end.x + 3, d.end.y - 1, R.WIT, 2, {"lijn": false})
	v.blok(d.position.x, d.position.y, d.end.x, d.end.y, R.DIEP, func(x: int, y: int) -> int: return 5 if y < d.position.y + 5 or x < d.position.x + 4 else 4 if y < d.end.y - 9 else 3, {"kant": false, "lijn": false})
	v.blok(d.position.x, d.end.y - 4, d.end.x, d.end.y, R.HOUT, 5, {"kant": false, "lijn": false})
	_haakje(v, d)
	var poten: int = p.get("poten", 0)
	if poten > 0: _poten(v, d, hij, poten)
	_deur(v, d, rij, stand)
	# het dakje, met een schulprand
	v.vh([[x0 - 1, top + 6], [x0 + 2, top - 2], [x1 - 2, top - 2], [x1 + 1, top + 6]], R.WIT, 1)
	for i in 6:
		var a := x0 + i * 8.0
		v.ov(a + 4.0, top + 6.4, 4.2, 3.8, rij if i % 2 == 0 else R.WIT, 2 if i % 2 == 0 else 1, {"lijn": false})
	# het bordje
	var b := m + Vector2(M.DEURBORD)
	var h := Vector2(M.DEURHOUT) / 2.0
	v.blok(b.x - h.x - 2, b.y - h.y - 2, b.x + h.x + 2, b.y + h.y + 2, R.HOUT, 2, {"rond": 1.5})
	v.blok(b.x - h.x, b.y - h.y, b.x + h.x, b.y + h.y, [Spullen.BORD], 0, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

## Achterin hangt een handdoek aan een haak.
static func _haakje(v: Vel, d: Rect2) -> void:
	v.blok(d.position.x + 6, d.position.y + 12, d.position.x + 14, d.position.y + 34, R.TEAL, func(_x: int, y: int) -> int: return 4 if posmod(y, 6) < 3 else 6, {"lijn": false, "kant": false})

static func _deur(v: Vel, d: Rect2, rij: Array, stand: String) -> void:
	if stand == "open":
		v.vh([[d.position.x, d.position.y], [d.position.x + 5, d.position.y + 4], [d.position.x + 5, d.end.y - M.KIER + 5], [d.position.x, d.end.y - M.KIER]], rij, 4, {"lijn": false})
		return
	var breed: float = {"kier": 0.86, "half": 0.5}.get(stand, 1.0) * d.size.x
	var schuin := (d.size.x - breed) * 0.16
	var op := -1.0 if stand == "rammel" else 0.0
	var tot := d.end.y - M.KIER
	v.vh([[d.position.x, d.position.y], [d.position.x + breed, d.position.y + schuin], [d.position.x + breed, tot + schuin + op], [d.position.x, tot + op]], rij, func(x: int, y: int) -> int:
		var u := (x + 0.5 - d.position.x) / breed * d.size.x
		var yy := y - d.position.y - schuin * u / d.size.x
		if yy < 4.0 or yy > d.size.y - M.KIER - 5.0 or u < 4.0 or u > d.size.x - 4.0: return 1
		if absf(yy - 27.0) < 2.0: return 1
		return 4 if posmod(int(yy), 4) == 0 else 2, {"kant": true})
	if stand != "half": v.ov(d.position.x + breed - 6.5, d.position.y + 31, 2.2, 2.2, R.IJZER, 1)
	# een hartje van licht hout, uitgezaagd
	v.stempel(int(d.position.x + breed * 0.5) - 4, int(d.position.y + 10), [".aa.aa..", "aaaaaaa.", "aaaaaaa.", ".aaaaa..", "..aaa...", "...a...."], {"a": [R.DIEP, 4]})

const VACHT_B: Array = [Color("#F2B06C"), Color("#DE9552"), Color("#C67C44"), Color("#A8643C"), Color("#8A5038")]      ## zoals Baba
const VACHT_R: Array = [Color("#F6A070"), Color("#E8825A"), Color("#D06A4C"), Color("#AE5444"), Color("#8C4440")]      ## zoals Rana
static func _poten(v: Vel, d: Rect2, hij: bool, k: int) -> void:
	var m := d.get_center().x
	var y := d.end.y - 1.0
	var op := 1.0 if k == 2 else 0.0
	if hij:
		for q: Array in [[-7.0, 0.0], [6.0, op * 2.0]]:
			v.blok(m + q[0] - 3.6, y - 16 - q[1], m + q[0] + 3.6, y - 3 - q[1], VACHT_B, 1, {"rond": 1.0})
			v.ov(m + q[0], y - 3.0 - q[1], 6.0, 3.4, VACHT_B, 0)
			for i in 2: v.zet(int(m + q[0]) - 2 + i * 3, int(y - 1 - q[1]), VACHT_B, 3)
		# zijn staart, met verf aan het puntje
		var s := 2.5 if k == 2 else 0.0
		v.slinger([[m + 11, y - 12], [m + 15, y - 6], [m + 18, y - 4], [m + 20, y - 7 - s], [m + 20, y - 10 - s]], 4.0, VACHT_B, 1)
		v.ov(m + 20, y - 11.5 - s, 3.0, 3.4, R.TEAL, 2)
	else:
		for q: Array in [[-4.0, op * 2.0], [4.0, 0.0]]:
			v.blok(m + q[0] - 2.2, y - 16 - q[1], m + q[0] + 2.2, y - 2 - q[1], VACHT_R, 1, {"rond": 1.0})
			v.ov(m + q[0], y - 2.2 - q[1], 3.8, 2.4, R.WIT, 1)

static func draaibord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.DRAAIBORD
	var k: int = p.get("draai", 0)
	if k > 0: return _omgeklapt(k)
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2 + 8)
	_as(t, RAND, r)
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.HOUT, 9, 17)
	var h := Rect2i(M.DRAAIHOUT.position - r.position + Vector2i(RAND, RAND), M.DRAAIHOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + BORDVOET - r.position, h, p.get("licht", false))

## De pen waar het op draait, en twee touwtjes.
static func _as(t: Penseel, rand: int, r: Rect2i) -> void:
	t.bk(rand + r.size.x / 2 - 3, rand + r.size.y - 2, rand + r.size.x / 2 + 3, rand + r.size.y + 8, R.IJZER, {"toon": 2})

static func _omgeklapt(k: int) -> Art.Plaat:
	const RAND := 6
	var r := M.DRAAIBORD
	var breed: float = r.size.x * [0.0, 0.72, 0.38, 0.09][k]
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2 + 8)
	_as(t, RAND, r)
	var m := RAND + r.size.x / 2.0
	t.bk(m - breed / 2.0, RAND, m + breed / 2.0, RAND + r.size.y, R.HOUT, {"toon": 2 if k < 3 else 4, "rond": 1})
	if k < 3: t.bk(m - breed / 2.0 + 5.0 * breed / r.size.x, RAND + 5, m + breed / 2.0 - 5.0 * breed / r.size.x, RAND + 34, [Spullen.BORD], {"lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), r.position.x - RAND - BORDVOET.x, r.position.y - RAND - BORDVOET.y)
