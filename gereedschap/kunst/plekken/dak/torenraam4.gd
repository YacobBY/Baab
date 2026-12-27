# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam van de toren van dichtbij, in de nacht van verhaal 4 (docs/VERHAAL-4.md, hoofdstukje 5, stap 4): het gaat open, en er komt een klein, oud kopje uit, met een rond schild erachter.
## De muur, het licht erachter en de gloed zijn die van torenraam.gd (verhaal 3). spel/plekken/dak/torenzwaai.gd zet het in elkaar.
##   raam({"open": 0.0})            de muur om het raam heen, met het kozijn; open 0 (dicht), 0.5 of 1: twee helften slaan naar buiten open. Voetpunt: links boven, op rij TOP
##   schildpad({"oog": "kijkt", "poot": 0})      oog: kijkt, leest (hij kijkt omlaag, naar jouw bord), dicht, lacht      poot: 0 op de vensterbank, 1 tot 3 langzaam omhoog, 4 en 5 hij zwaait
##        Voetpunt: midden op de vensterbank
## Hij heeft geen naam en geen stem: die komen pas in verhaal 7. Je ziet zijn kop, zijn schild en een poot.
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Art := preload("res://kern/art.gd")
const T3 := preload("torenraam.gd")

const GROEN: Array = [Color("#F1F6C0"), Color("#CFE79C"), Color("#A9D17E"), Color("#86B470"), Color("#669269"), Color("#4D7161"), Color("#3A5358"), Color("#2C3D4C")]
const SCHILD: Array = [Color("#FFDFA4"), Color("#EBBE84"), Color("#CF9F6C"), Color("#AE7F5A"), Color("#8B6450"), Color("#6B4D4A"), Color("#4F3A44"), Color("#392C3C")]
const WIT: Array = [Color("#FFFDF2"), Color("#EDEBEA"), Color("#CFCCDA")]
const OOG := Color("#33284A")
const RUIT: Array = [Color("#F3DDA0"), Color("#C9AF92"), Color("#8E88A8"), Color("#5F6596")]

static func _vol(_x: int, _y: int) -> float: return 0.0

static func raam(p := {}) -> Art.Plaat:
	var open: float = p.get("open", 0.0)
	var v := Vel.new(270, T3.HOOG)
	var g: Rect2 = T3.GLAS
	var m := g.get_center().x
	for y in T3.HOOG: for x in 270:
		var d: float = T3._in(x + 0.5, y + 0.5)
		if d > 3.0: continue
		if d > 0.0: v.zet(x, y, T3.KOZIJN, 1 if d < 1.0 else 3 if d > 2.2 else 2)
		elif d > -9.0 and y < g.end.y:
			var naad := posmod(y - int(g.position.y + T3.BOL), 14) == 13
			if y < g.position.y + T3.BOL: naad = fposmod(rad_to_deg(Vector2(x + 0.5 - m, g.position.y + T3.BOL - y - 0.5).angle()), 22.5) < 1.5
			v.zet(x, y, T3.MUUR, 4 if d > -1.0 or d < -8.0 else 3 if naad else 0 if d > -5.0 else 1)
		else: v.zet(x, y, T3.MUUR, T3._steen(x, y) + (1 if d > -11.0 and y < g.end.y else 0))
	v.blok(g.position.x - 13, g.end.y - 2, g.end.x + 13, g.end.y + 7, T3.MUUR, 0, {"rond": 1.0})
	for x in range(int(g.position.x) - 11, int(g.end.x) + 12): for y in 3: v.zet(x, int(g.end.y) + 7 + y, T3.MUUR, 6 - y)
	if open <= 0.0:
		v.blok(m - 1.5, g.position.y + 1, m + 1.5, g.end.y, T3.KOZIJN, 2, {"lijn": false})
		v.blok(g.position.x + 1, g.position.y + 40, g.end.x - 1, g.position.y + 43, T3.KOZIJN, 2, {"lijn": false})
	else: for k: int in [-1, 1]: _helft(v, k, open)
	return v.plaat(Vector2i.ZERO, _vol)

## Een helft die naar buiten openslaat: hij wordt smal, en komt een stukje over de muur.
static func _helft(v: Vel, k: int, open: float) -> void:
	var g: Rect2 = T3.GLAS
	var a := g.get_center().x + k * g.size.x * 0.5
	var b := a - k * 24.0 if open < 1.0 else a + k * 23.0      # zijn vrije rand: halverwege nog voor het glas
	var af := 5.0 if open < 1.0 else 8.0
	var top := g.position.y + 34.0
	var boven: Array = []
	var onder := g.end.y - 1.0
	for i in 9:                                                # de ronde bovenkant, schuin gezien
		var u := i / 8.0
		boven.append([lerpf(a, b, u), top - 26.0 * sin(u * PI * 0.5) - af * 0.4 * u])
	v.vh(boven + [[b, onder + af], [a, onder]], T3.KOZIJN, 1 if k > 0 else 2)
	var binnen := func(x0: float, y0: float, x1: float, y1: float) -> void:
		var pt := func(u: float, y: float) -> Array: return [lerpf(a, b, u), y + af * u * (1.0 if y > g.get_center().y else -0.2)]
		v.vh([pt.call(x0, y0), pt.call(x1, y0 - (8.0 if y0 < top + 6.0 else 0.0)), pt.call(x1, y1), pt.call(x0, y1)], RUIT, func(x: int, y: int) -> int: return 1 if posmod(x * 2 + y, 34) < 6 else 2, {"kant": false, "lijn": false})
	binnen.call(0.18, top + 2.0, 0.84, top + 20.0)
	binnen.call(0.18, top + 25.0, 0.84, onder - 5.0)

static func schildpad(p := {}) -> Art.Plaat:
	var v := Vel.new(190, 150)
	var m := Vector2(84, 118)                                  # midden op de vensterbank
	var oog: String = p.get("oog", "kijkt")
	var poot: int = p.get("poot", 0)
	# zijn schild: een grote ronde koepel, met een rand en zes platen
	var s := m + Vector2(-11, -26)
	v._vorm(Rect2(s.x - 31, s.y - 32, 62, 60), func(q: Vector2) -> bool: return q.y < m.y - 1.0 and ((q - s) / Vector2(30, 31)).length() <= 1.0, SCHILD, 3, {"bol": true})
	for q: Array in [[0, -17, 9.5, 8.0], [-18, -9, 8.0, 8.5], [17, -10, 7.5, 8.0], [-9, 4, 9.0, 8.5], [10, 4, 8.5, 8.0], [-23, 11, 5.5, 7.0]]:
		v.ov(s.x + q[0], s.y + q[1], q[2], q[3], SCHILD, 1 if q[0] > -5 else 2, {"bol": true})
	# zijn hals, met plooien, en zijn kop: klein en oud
	var k := m + Vector2(17, -44) + (Vector2(2, 3) if oog == "leest" else Vector2.ZERO)
	v.slinger([[m.x + 4, m.y - 10], [m.x + 12, m.y - 20], [k.x - 3, k.y + 8]], 13.0, GROEN, 3)
	for i in 3: v.st([[m.x + 2 + i * 4, m.y - 15 - i * 5], [m.x + 12 + i * 3, m.y - 12 - i * 6]], 1.2, GROEN, 5, {"op": true, "lijn": false, "kant": false})
	v.ov(k.x, k.y, 15.5, 13.5, GROEN, 2, {"bol": true})
	v.ov(k.x + 7, k.y + 4.5, 10.5, 8.0, GROEN, 1, {"bol": true, "lijn": false})
	for q: Array in [[-6, -9.5], [0, -11.5], [6, -10.0]]: v.ov(k.x + q[0], k.y + q[1], 1.6, 1.2, GROEN, 4, {"lijn": false, "kant": false})      # vlekjes op zijn kruin
	for e: float in [-4.5, 8.5]:
		var c := k + Vector2(e, -1.5)
		if oog in ["dicht", "lacht"]:
			for i in 7: v.kleur(int(c.x) - 3 + i, int(c.y) + ([0, 1, 2, 2, 2, 1, 0][i] if oog == "dicht" else [2, 1, 0, 0, 0, 1, 2][i]), OOG)
		else:
			var kijk := Vector2(1.0, 1.6) if oog == "leest" else Vector2(0.4, 0.0)
			v.ov(c.x, c.y, 3.9, 4.3, WIT, 0, {"kant": false, "lijn": false})
			v.ov(c.x + kijk.x, c.y + kijk.y, 2.6, 3.0, [OOG], 0, {"kant": false, "lijn": false})
			v.kleur(int(c.x + kijk.x) + 1, int(c.y + kijk.y) - 2, Color.WHITE)
		v.st([[c.x - 4.5, c.y - 6.0], [c.x + 0.5, c.y - 7.4], [c.x + 4.0, c.y - 6.2]], 2.2, WIT, 1, {"lijn": false})      # grote witte wenkbrauwen
	for i in 7: v.kleur(int(k.x) + 1 + i, int(k.y) + 8 + [0, 1, 2, 2, 2, 1, 0][i], GROEN[6])      # een klein lachje
	for q: int in [5, 9]: v.kleur(int(k.x) + q - 1, int(k.y) + 3, GROEN[5])
	# zijn poten: een op de vensterbank, en die ene
	v.ov(m.x - 14, m.y - 2, 10, 5.0, GROEN, 2, {"bol": true})
	for i in 3: v.st([[m.x - 18 + i * 4, m.y - 1], [m.x - 18 + i * 4, m.y + 2]], 1.0, GROEN, 5, {"op": true, "lijn": false, "kant": false})
	var hand: Vector2 = m + [Vector2(28, -3), Vector2(40, -14), Vector2(46, -32), Vector2(47, -52), Vector2(43, -58), Vector2(56, -53)][poot]
	if poot == 0: v.ov(hand.x, hand.y + 1, 10, 5.0, GROEN, 2, {"bol": true})
	else:
		var elle: Vector2 = m + [Vector2.ZERO, Vector2(28, -6), Vector2(36, -12), Vector2(38, -22), Vector2(37, -24), Vector2(39, -23)][poot]
		v.slinger([[m.x + 9, m.y - 7], [elle.x, elle.y], [hand.x, hand.y]], 9.0, GROEN, 2)
		v.ov(hand.x, hand.y, 7.4, 8.0, GROEN, 1, {"bol": true, "lijn": false})
		for i in 3: v.st([[hand.x - 4 + i * 4, hand.y - 5], [hand.x - 5 + i * 5, hand.y - 9]], 2.6, WIT, 1)      # drie nageltjes
	v.omlijn(6)
	return v.plaat(Vector2i(m), _vol)
