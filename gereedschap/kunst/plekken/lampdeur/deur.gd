# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De deur van de lamp, met wat eromheen hangt.
##   lampdeur({"stand": "dicht"})   dicht, zonder klink · bonk: ze trilt · kier · half · open: een paar treden naar een kamer van glas, in de nacht; {"licht": true} erbij: de lamp brandt
##   lampbord({"stand": ""})        het oudste bord van de stad, met een stuk uit de rand · licht · schijnt0 schijnt1: het bord gaat zelf schijnen
##   rondraam({"stand": "avond"})   avond (0, 1: er vliegt een meeuw) · haven: heel klein de haven, en op zee vier lantaarns (0, 1) · nacht
##   krijtmuur()                    het gladde stuk muur, leeg: de woorden tekent spel/plekken/lampdeur/krijtmuur.gd
##   slak({"houding": "rust"})      Sabir op een richeltje aan de deurpost, tegen het koper       haak({"nr": 0, "bord": ""})   leeg: alleen de haak · bord · licht
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const Zomer := preload("res://plekken/trapgat/zomer.gd")
const Spul := preload("res://plekken/trapgat/spul.gd")
const Achter := preload("res://plekken/lampdeur/achter.gd")
const M := preload("res://plekken/lampdeur/maten.gd")
const R := preload("res://plekken/lampdeur/rijen.gd")
const VOET := Vector2i(137, 252)

static func lampdeur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var brandt: bool = p.get("licht", false)
	var r := Rect2(M.DEUR)
	var v := Vel.new(270, 280)
	Zomer._lijst(v, r, 20.0, 7.0)
	var in_deur := func(q: Vector2) -> bool: return Zomer.boog(r, q, 20.0)
	if stand in ["kier", "half", "open"]: _kamer(v, r, in_deur, brandt)
	var x1: float = r.position.x + {"dicht": 78.0, "bonk": 78.0, "kier": 62.0, "half": 34.0, "open": 9.0}[stand]
	var krimp := (x1 - r.position.x) / r.size.x
	v._vorm(r, func(q: Vector2) -> bool: return Zomer.boog(r, q, 20.0) and q.x < x1, R.KOPER, func(x: int, y: int) -> int:
		var u := (x - r.position.x) / krimp
		var t := 3 + (1 if Ruis.vlek(u * 0.6, y * 1.1, 9.0, 12) > 0.62 else 0) - (1 if absf(fposmod(u + y * 0.5, 70.0) - 20.0) < 5.0 else 0)
		return t + (1 if stand == "bonk" and Ruis.punt(x, y, 4) > 0.9 else 0), {})
	if stand != "open":
		for y: int in [176, 206, 236]:                                 # banden met klinknagels; geen klink
			v.st([[r.position.x + 1, y], [x1 - 2, y]], 5.0, R.KOPER, 5, {"op": true})
			for i in 6: v.ov(r.position.x + (7 + i * 13) * krimp, y, 1.8 * maxf(0.5, krimp), 1.8, R.KOPER, 1, {"op": true, "lijn": false})
		for y in range(int(r.position.y), int(r.end.y)): for x in range(int(r.position.x), int(x1)):      # groen uitgeslagen, zoals oud koper
			if in_deur.call(Vector2(x + 0.5, y + 0.5)) and Ruis.vlek(x * 1.0, y * 0.45, 8.0, 21) + (0.12 if y > 226 else 0.0) > 0.82: v.zet(x, y, R.GROENSPAAN, 4 + (x + y) % 2)
	v.blok(r.position.x - 9, r.end.y, r.end.x + 9, r.end.y + 5, R.TOREN, func(x: int, y: int) -> int: return 0 if y < r.end.y + 2 else 5 if posmod(x, 26) == 0 else 2, {})
	return v.plaat(VOET, func(x: int, y: int) -> float: return 0.0 if r.has_point(Vector2(x, y)) and x >= x1 else Achter.los(x, y))

## Wat je door de open deur ziet: treden, een rand van koper, en glas met de nacht erachter.
static func _kamer(v: Vel, r: Rect2, binnen: Callable, brandt: bool) -> void:
	var nacht: Array = [Color("#1D2350"), Color("#27306A"), Color("#343F80"), Color("#47549A")]
	for y in range(int(r.position.y), int(r.end.y)): for x in range(int(r.position.x), int(r.end.x)):
		if not binnen.call(Vector2(x + 0.5, y + 0.5)): continue
		if y < 208: v.kleur(x, y, nacht[clampi((y - 150) / 15, 0, 3)] if not brandt else Color("#FFF3B8").lerp(Color("#E79A52"), clampf(floorf((Vector2(x, y) - Vector2(137, 184)).length() / 9.0) * 9.0 / 58.0, 0.0, 1.0)))
		elif y < 214: v.zet(x, y, R.KOPER, 3 if y < 211 else 5)
		else: v.zet(x, y, R.TOREN, 1 + (y - 214) / 11 if posmod(y - 214, 11) > 2 else 0)
	if not brandt: for q: Array in [[112, 170], [128, 162], [150, 168], [165, 178], [120, 186], [158, 192]]: v.kleur(q[0], q[1], Color("#FFF6D8"))
	for x: int in [118, 137, 156]: for y in range(152, 208): if binnen.call(Vector2(x + 0.5, y + 0.5)): v.zet(x, y, R.KOPER, 4)      # de spijlen van het glas
	if not brandt:                                                    # de lamp zelf, groot en donker
		v.blok(127, 178, 147, 206, R.IJZER, 5, {"rond": 6.0, "lijn": false})
		v.ov(137, 190, 7, 9, R.IJZER, 3, {"bol": true, "lijn": false})
	else: v.ov(137, 188, 12, 14, R.GLAS, 0, {"lijn": false, "kant": false})

static func lampbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	var s: String = p.get("stand", "")
	Toren.bord(v, M.BORD, M.HOUT, {"rij": R.KOPER if s != "" else R.HOUT, "toon": 2 if s != "" else 4, "licht": s != ""})
	# het is heel oud: een hap uit de hoek, en een barst in de rand
	for y in range(M.BORD.position.y, M.BORD.position.y + 5): for x in range(M.BORD.end.x - 9, M.BORD.end.x): if x - (M.BORD.end.x - 9) > (y - M.BORD.position.y) * 2 + 1: v.wis(x, y)
	v.st([[M.BORD.position.x + 13, M.BORD.end.y - 1], [M.BORD.position.x + 16, M.BORD.end.y - 4]], 1.0, R.HOUT, 7, {"op": true})
	v.omlijn(7)
	if s.begins_with("schijnt"):
		for y in range(M.HOUT.position.y, M.HOUT.end.y): for x in range(M.HOUT.position.x, M.HOUT.end.x): v.kleur(x, y, Color("#8A4F34") if s == "schijnt0" else Color("#96583A"))
		var om := Rect2(M.BORD)
		for y in range(M.BORD.position.y - 9, M.BORD.end.y + 9): for x in range(M.BORD.position.x - 9, M.BORD.end.x + 9):
			var af := (Vector2(x + 0.5, y + 0.5) - Vector2(x + 0.5, y + 0.5).clamp(om.position, om.end)).length()
			if not v.vol(x, y) and (af < 3.5 or af < (7.5 if s == "schijnt0" else 9.0) and (x + y) % 2 == 0): v.kleur(x, y, Color("#FFF1B0") if af < 3.5 else Color("#FFDC80"))
	return v.plaat(Vector2i(137, 151), Achter.los if not s.begins_with("schijnt") else Toren.hel)

static func rondraam(p := {}) -> Art.Plaat:
	var s: String = p.get("stand", "avond")
	var k: int = p.get("beeld", 0)
	var c := M.RAAM
	var v := Vel.new(270, 140)
	v._vorm(Rect2(c.x - 20, c.y - 20, 40, 40), func(q: Vector2) -> bool: return (q - Vector2(c)).length() < M.RAAMR + 3.4, R.KOPER, func(x: int, y: int) -> int: return 5 if fposmod(atan2(y - c.y, x - c.x) * 4.0 / PI, 1.0) < 0.12 else 3, {})
	v.omlijn(7)
	var lucht: Array = [Color("#E88F7E"), Color("#F2A987"), Color("#FAC796"), Color("#FFE0A8")] if s != "nacht" else [Color("#1D2350"), Color("#27306A"), Color("#343F80"), Color("#47549A")]
	for y in range(c.y - 16, c.y + 17): for x in range(c.x - 16, c.x + 17):
		if (Vector2(x + 0.5, y + 0.5) - Vector2(c)).length() >= M.RAAMR: continue
		var zee := y > c.y + 3
		v.kleur(x, y, (Color("#5E6FA8") if s != "nacht" else Color("#1A2148")).lightened(0.08 * float((x * 3 + y * 5) % 7 == 0)) if zee else lucht[clampi((y - c.y + 15) / 5, 0, 3)])
	if s == "haven":                                                 # heel klein: de daken van de stad, en vier lantaarns die nog zoeken
		for q: Array in [[-13, 6, 3], [-8, 5, 5], [-4, 7, 3]]: for x in range(q[0], q[0] + q[1]): for y in range(3 - q[2], 5): if (Vector2(x, y)).length() < M.RAAMR - 1.0: v.kleur(c.x + x, c.y + y, Color("#5C5486"))
		for i in 4: v.kleur(c.x + [3, 6, 9, 0][i], c.y + [7, 10, 6, 11][i], Color("#FFF3B0") if (i + k) % 2 == 0 else Color("#FFC95E"))
	else:
		if s == "avond": for q: Array in ([[-5, 0], [-4, -1], [-3, 0]] if k == 0 else [[-4, -2], [-3, -1], [-2, -2]]): v.kleur(c.x + q[0] - 3, c.y + q[1], Color("#7A5470"))      # een meeuw, heel ver weg
		for i in 5: v.kleur(c.x - 6 + i, c.y - 8 + i, Color("#FFF3DC") if s != "nacht" else Color("#5A67AC"))
	return v.plaat(Vector2i(c.x, c.y + 19), Achter.los)

static func krijtmuur(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	var g := M.KRIJT
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x):
		var in_ := minf(minf(x - g.position.x, g.end.x - 1 - x), minf(y - g.position.y, g.end.y - 1 - y)) + (Ruis.vlek(x * 1.0, y * 1.0, 7.0, 31) - 0.5) * 7.0
		if in_ > 0.0: v.zet(x, y, R.PLEISTER, 5 + (1 if Ruis.vlek(x * 0.5, y * 0.9, 11.0, 8) > 0.6 else 0) - (1 if in_ < 1.6 else 0))
	for i in 3: v.st([[60 + i * 9, 249], [66 + i * 9, 249]], 2.4, R.WIT, 1 + i % 2)      # stompjes krijt op de plint
	return v.plaat(Vector2i(47, 250), func(_x: int, _y: int) -> float: return 0.0)

static func slak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	Spul.richel(v, M.HOEK, M.RICHEL, [184])
	Spul.dier(v, "slak", p.get("houding", "rust"), M.HOEK)
	return v.plaat(M.HOEK, Achter.los)

static func haak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	var g: Rect2i = M.HAKEN[p["nr"]]
	var m := g.get_center().x
	var b: String = p.get("bord", "")
	if b != "":
		for s: int in [-1, 1]: v.st([[m, g.position.y - 9], [m + s * 15, g.position.y + 1]], 1.4, R.RIET, 2, {"lijn": false})
		Toren.bord(v, g, g.grow(-4), {"rij": [R.KORAAL, R.OKER, R.TEAL][p["nr"]], "toon": 3, "licht": b == "licht"})
	v.ov(m, g.position.y - 8, 5, 5, R.KOPER, 3, {"bol": true})
	if b == "": v.st([[m, g.position.y - 4], [m, g.position.y + 6], [m + 4, g.position.y + 9], [m + 8, g.position.y + 7], [m + 9, g.position.y + 2]], 3.0, R.KOPER, 2)
	v.omlijn(7)
	if b == "": for y in range(g.position.y + 1, g.end.y): for x in range(g.position.x + 1, g.end.x - 1): if not v.vol(x, y) and (y in [g.position.y + 1, g.end.y - 1] or x in [g.position.x + 1, g.end.x - 2]) and (x + y) % 4 < 2: v.zet(x, y, R.TOREN, 6)      # hier hoort iets te hangen
	return v.plaat(Vector2i(m, g.end.y), Achter.los)

# ------------------------------------------------------------------ bij de laatste trap

## De gele streep. deel 0 tot 1: tot hoever hij brandt; de rest zie je maar net.
static func lijn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	var tot: float = p.get("deel", 0.0)
	for i in 700:
		var t := i / 699.0
		var q := M.lijn(t)
		for dy in range(-3, 4): for dx in range(-1, 2):
			var x := int(q.x) + dx
			var y := int(q.y) + dy
			if x < 0 or y < 0: continue
			if t <= tot:
				if absi(dy) < 2: v.kleur(x, y, Color("#FFF6C4") if dy == 0 else Color("#FFD85A"))
				elif not v.vol(x, y) and (x + y) % 2 == 0: v.kleur(x, y, Color("#C99A54"))
			elif absi(dy) < 2 and not v.vol(x, y): v.kleur(x, y, Color("#8C7A62") if (x / 3) % 3 else Color("#77697A"))
	return v.plaat(Vector2i(135, 220), Toren.hel)

static func lijnbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	Toren.bord(v, M.LIJNBORD, M.LIJNHOUT, p.merged({"rij": R.OKER, "toon": 3}))
	v.omlijn(7)
	return v.plaat(Vector2i(218, 138), Toren.hel)

## Een paaltje met een bordje, en daarboven een pijl die naar boven wijst.
static func pijl(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	var q := M.PIJL
	v.blok(q.x - 3, 232, q.x + 3, q.y, R.HOUT, 4)
	Toren.bord(v, M.PIJLHOUT.grow(4), M.PIJLHOUT, {"rij": R.OKER, "toon": 3, "licht": p.get("licht", false)})
	var o := Vector2(q.x, 180)
	v.vh([[o.x, o.y - 14], [o.x + 14, o.y + 1], [o.x + 5.5, o.y + 1], [o.x + 5.5, o.y + 17], [o.x - 5.5, o.y + 17], [o.x - 5.5, o.y + 1], [o.x - 14, o.y + 1]], R.GOUD if p.get("licht", false) else R.OKER, 2 if p.get("licht", false) else 4)
	v.omlijn(7)
	return v.plaat(q, Toren.hel)

## Alleen om op te tikken en te laten oplichten: de onderste drie treden, met een warm randje.
static func treden(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	for i in 3:
		var x1 := M.VOETTREE.x - i * M.TREE.x
		var top := M.VOETTREE.y - (i + 1) * M.TREE.y
		for x in range(x1 - M.TREE.x, x1): for y in 2: v.kleur(x, top + y, Color("#FFE39A") if p.get("licht", false) else Color("#C6CBEA"))
	return v.plaat(Vector2i(M.VOETTREE.x - 36, M.VOETTREE.y), Toren.hel)
