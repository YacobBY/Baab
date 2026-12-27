# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drie uilen in het bed van de beer: klein leven, zonder stem. Van voren, rond, met heel grote ogen.
##   uil({"nr": 0, "stand": "kijkt"})     nr 0 tot 2: bruin, grijs, licht. stand: kijkt, knipper, oehoe (bek open), scheef (kop scheef), snavel (snavel onder zijn vleugel), vliegt0 en vliegt1, ver (vliegt, half zo groot)
##   kop(v, m, nr, maat, stand)           alleen de kop, op een doek: voor het raampje
## Voetpunt: midden onder. Hij zit half achter de deken: daar valt zijn onderkant weg.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

const OOG := Color("#FFE27A")
const OOGRAND := Color("#E9A94A")
const PUPIL := Color("#33283F")
const WIT := Color("#FFFFFF")

static func licht(_x: int, _y: int) -> float: return 0.8
static func rij(nr: int) -> Array: return [R.UIL, R.GRIJS, R.VANILLE][nr]
static func toon(nr: int) -> int: return [4, 3, 4][nr]

static func uil(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var stand: String = p.get("stand", "kijkt")
	var v := Vel.new(80, 70)
	var m := Vector2(40, 60)
	var k := rij(nr)
	var t := toon(nr)
	if stand == "ver":                                          # al bijna het raampje uit: half zo groot
		var pl := _vliegt(v, m, nr, false)
		var klein: Image = pl.img.duplicate()
		klein.resize(pl.img.get_width() / 2, pl.img.get_height() / 2, Image.INTERPOLATE_NEAREST)
		return Art.Plaat.new(klein, -klein.get_width() / 2, -30)
	if stand.begins_with("vliegt"): return _vliegt(v, m, nr, stand == "vliegt1")
	# het lijf, met een lichte buik vol veertjes
	v._vorm(Rect2(m.x - 13, m.y - 26, 26, 27), func(q: Vector2) -> bool: return ((q - Vector2(m.x, m.y - 12)) / Vector2(12.5, 14.0)).length() <= 1.0, k, t, {})
	v.ov(m.x, m.y - 9, 8.0, 10.0, k, func(x: int, y: int) -> int: return t - 1 if posmod(x + (y / 3 % 2) * 2, 4) == 0 and posmod(y, 3) == 0 else t - 3, {"lijn": false, "kant": false})
	for s: int in [-1, 1]: v.ov(m.x + s * 11.5, m.y - 10, 3.6, 9.5, k, t + 1)
	kop(v, m + Vector2(0, -24), nr, 1.0, stand)
	if stand == "snavel":                                       # een vleugel ervoor: daar zit zijn snavel onder
		v._vorm(Rect2(m.x - 14, m.y - 24, 26, 16), func(q: Vector2) -> bool: return ((q - Vector2(m.x - 1, m.y - 15)).rotated(0.18) / Vector2(12.5, 6.6)).length() <= 1.0, k, t + 1, {})
		for i in 4: v.st([[m.x - 9 + i * 5, m.y - 14 - i * 0.8], [m.x - 7 + i * 5, m.y - 10 - i * 0.8]], 1.2, k, t + 2, {"lijn": false, "kant": false})
	v.omlijn(7)
	return v.plaat(Vector2i(m), licht)

## De kop, midden op m. maat 1.0 = 28 breed.
static func kop(v: Vel, m: Vector2, nr: int, maat := 1.0, stand := "kijkt") -> void:
	var k := rij(nr)
	var t := toon(nr)
	var draai := 0.42 if stand == "scheef" else 0.0
	if stand == "scheef" and nr == 1: draai = -0.42
	var op := func(x: float, y: float) -> Vector2: return m + Vector2(x, y).rotated(draai) * maat
	for s: int in [-1, 1]:                                      # de pluimpjes
		var a: Vector2 = op.call(s * 5.0, -8.0)
		var b: Vector2 = op.call(s * 12.5, -14.5)
		var c: Vector2 = op.call(s * 12.5, -4.0)
		v.vh([[a.x, a.y], [b.x, b.y], [c.x, c.y]], k, t + 1)
	v._vorm(Rect2(m - Vector2(15, 13) * maat, Vector2(30, 26) * maat), func(q: Vector2) -> bool: return ((q - m).rotated(-draai) / (Vector2(14.0, 11.0) * maat)).length() <= 1.0, k, t, {})
	for s: int in [-1, 1]:                                      # een licht gezicht om elk oog
		var g: Vector2 = op.call(s * 5.8, 0.8)
		v._vorm(Rect2(g - Vector2(7, 7) * maat, Vector2(14, 14) * maat), func(q: Vector2) -> bool: return (q - g).length() <= 6.6 * maat, k, t - 3, {"lijn": false, "kant": false, "op": true})
	for s: int in [-1, 1]:
		var g: Vector2 = op.call(s * 5.6, 0.4)
		if stand in ["knipper", "snavel", "slaapt"]:
			for i in range(-3, 4): v.kleur(int(g.x + i * maat), int(g.y + (1.0 if absi(i) < 3 else 0.0)), PUPIL)
			continue
		var groot := 4.7 if stand != "oehoe" else 5.1
		for y in range(-6, 7): for x in range(-6, 7):
			var d := Vector2(x, y).length() / maat
			var q := Vector2i(floori(g.x) + x, floori(g.y) + y)
			if d <= 2.6: v.kleur(q.x, q.y, PUPIL)
			elif d <= groot - 0.9: v.kleur(q.x, q.y, OOG)
			elif d <= groot: v.kleur(q.x, q.y, OOGRAND)
		v.kleur(floori(g.x) + 1, floori(g.y) - 1, WIT)
		if maat > 0.8: v.kleur(floori(g.x) + 1, floori(g.y) - 2, WIT)
	if stand == "snavel": return
	var n: Vector2 = op.call(0.0, 4.6)
	if stand == "oehoe":
		v.ov(n.x, n.y + 1.4, 2.6 * maat, 3.4 * maat, R.KLAP, 6, {"kant": false})
		v.vh([[n.x - 2.4 * maat, n.y - 1.6], [n.x + 2.4 * maat, n.y - 1.6], [n.x, n.y + 1.4 * maat]], R.OKER, 2, {"lijn": false})
	else: v.vh([[n.x - 2.4 * maat, n.y - 1.4], [n.x + 2.4 * maat, n.y - 1.4], [n.x, n.y + 4.4 * maat]], R.OKER, 2)

static func _vliegt(v: Vel, m: Vector2, nr: int, neer: bool) -> Art.Plaat:
	var k := rij(nr)
	var t := toon(nr)
	var h := m + Vector2(0, -20)
	for s: int in [-1, 1]:
		var punt := Vector2(s * 27, 10 if neer else -15)
		v.vh(Vel.vloeiend([[h.x + s * 6, h.y - 5], [h.x + s * 17, h.y + punt.y * 0.35 - 7], [h.x + punt.x, h.y + punt.y], [h.x + s * 21, h.y + punt.y * 0.7 + 6], [h.x + s * 8, h.y + 9]]), k, func(x: int, y: int) -> int: return t + (1 if posmod(x, 5) == 0 else 0) + (1 if absf(x - h.x) > 18 else 0))
	for s: int in [-1, 1]: v.st([[h.x + s * 3, h.y + 13], [h.x + s * 3, h.y + 17]], 2.0, R.OKER, 3)
	v._vorm(Rect2(h.x - 10, h.y - 6, 20, 21), func(q: Vector2) -> bool: return ((q - Vector2(h.x, h.y + 4)) / Vector2(9.5, 10.5)).length() <= 1.0, k, t, {})
	v.ov(h.x, h.y + 6, 6, 7, k, t - 2, {"lijn": false, "kant": false})
	kop(v, h + Vector2(0, -6), nr, 0.92)
	v.omlijn(7)
	return v.plaat(Vector2i(m), licht)
