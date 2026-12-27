# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles van deeg: het zwarte brood, het nieuwe brood met zijn vlaggetje, de broden achterin en op de toonbank, het bolletje, de zak meel en de mand.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/bakker/maten.gd")
const R := preload("res://plekken/bakker/rijen.gd")
const VLAGGETJE := Color("#33486F")    ## het doek van de vlag: een kleur, en donker. Het spel tekent er de letters op

static func licht(_x: int, _y: int) -> float: return 1.0

## Een rond brood met een platte onderkant en schuine sneden, naast elkaar (nooit een kruis: dat leest een kind als mis). hap: rechts is er een hap uit.
static func _rond(v: Vel, m: Vector2, half: Vector2, rij: Array, hap := false, snee: Array = R.KRUIM) -> void:
	var beet := func(q: Vector2) -> bool: return hap and [Vector2(0.96, -0.62), Vector2(0.86, -0.16), Vector2(1.02, 0.3)].any(func(b: Vector2) -> bool: return (q - m - b * half + Vector2(0, half.y)).length() < half.y * 0.40)
	var in_ := func(q: Vector2) -> bool:
		var u := (q - m + Vector2(0, half.y)) / half
		return q.y < m.y and pow(absf(u.x), 2.4) + pow(absf(u.y), 2.4) <= 1.0
	v._vorm(Rect2(m.x - half.x, m.y - half.y * 2.0, half.x * 2.0, half.y * 2.0), func(q: Vector2) -> bool: return in_.call(q) and not beet.call(q), rij, func(x: int, y: int) -> int:
		var af := ((Vector2(x + 0.5, y + 0.5) - m + Vector2(0, half.y)) / half - Vector2(0.30, -0.46)).length()
		return (1 if af < 0.42 else 2 if af < 0.86 else 3 if af < 1.2 else 4) + (1 if Ruis.punt(x, y, 23) < 0.05 else 0), {})
	for i in 3 if half.x > 12.0 else 2:
		var x := (i - (1.0 if half.x > 12.0 else 0.5)) * (0.52 if half.x > 12.0 else 0.62) - (0.14 if hap else 0.0)
		v.slinger([[-0.20, -0.86], [-0.02, -1.22], [0.24, -1.52]].map(func(q: Array) -> Array: return [m.x + (q[0] + x) * half.x, m.y + (q[1] + 0.16 * absf(x)) * half.y]), maxf(1.3, half.y * 0.24), snee, 2, {"lijn": half.x > 12.0, "op": true})
	if hap: for y in range(int(m.y - half.y * 2.0), int(m.y)): for x in range(int(m.x), int(m.x + half.x) + 1):      # waar de hap zit zie je de kruim
		var q := Vector2(x + 0.5, y + 0.5)
		if v.vol(x, y) and beet.call(q + Vector2(3.4, 0.0)): v.zet(x, y, snee, 1)

## Het brood van inkt. Het drupt. stand: heel, hap (Nabil nam er een), vinger (en jij zat eraan). Voetpunt: M.BROOD.
static func zwartbrood(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "heel")
	var v := Vel.new(270, 240)
	var m := Vector2(M.BROOD)
	v.ov(m.x + 3, m.y + 0.6, 20, 2.6, R.INKT, 4, {"kant": false, "lijn": false})      # een plasje, en een straaltje dat over de rand loopt
	v.st([[m.x + 9, m.y + 1], [m.x + 9, m.y + 8]], 2.0, R.INKT, 4, {"kant": false, "lijn": false})
	v.ov(m.x + 9.5, m.y + 9, 1.9, 2.4, R.INKT, 3, {"kant": false, "lijn": false})
	_rond(v, m, Vector2(21, 14), R.INKT, stand != "heel", R.INKT)
	if stand == "vinger":                                      # een vingerafdruk: ringen om elkaar
		var u := m + Vector2(-9.0, -9.0)
		for y in range(-9, 10): for x in range(-7, 8):
			var af := (Vector2(x, y + absf(x) * 0.12) / Vector2(5.6, 7.2)).length()
			if af < 1.0: v.zet(int(u.x) + x, int(u.y) + y, R.INKT, 0 if int(af * 5.0) in [0, 2, 4] and not (y > 2 and int(af * 5.0) == 2 and absi(x) < 2) else 3)      # ringen, met een opening onderaan
	v.omlijn(7)
	return v.plaat(M.BROOD, licht)

## Het eerste goede brood. vlag: met het vlaggetje erin; hap: en Nabil nam een hap; damp: 1 of 2. Voetpunt: M.BROOD.
static func brood(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	var m := Vector2(M.BROOD)
	var h := M.VLAG
	if p.get("vlag", false):
		v.st([[h.position.x - 2.5, h.position.y - 5], [h.position.x - 2.5, m.y - 12]], 2.6, R.HOUT, 3)
		v.ov(h.position.x - 2.5, h.position.y - 6, 2.6, 2.6, R.OKER, 1, {"bol": true})
		var uit := [[h.position.x - 2, h.position.y - 2], [h.end.x + 8, h.position.y - 2], [h.end.x + 3, h.get_center().y], [h.end.x + 8, h.end.y + 2], [h.position.x - 2, h.end.y + 2]]
		v.vh(uit, R.KRUIM, 1)
		for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(x, y, VLAGGETJE)
	_rond(v, m, Vector2(21, 13), R.KORST, p.get("hap", false))
	v.omlijn(6)
	var d: int = p.get("damp", 0)
	if d > 0: for i in 3:
		for j in 13:
			var x := m.x + 5 + i * 7 + 1.7 * sin(j * 0.55 + i * 2.0 + d * PI)
			var y := int(m.y) - 29 - j
			if y > h.end.y + 3 or not p.get("vlag", false): v.kleur(int(x), y, Color(Color("#FFFCEF"), 0.75 - j * 0.05))
	return v.plaat(M.BROOD, licht)

## De broden op de plank achterin. wat: zwart, goud. Voetpunt: midden op de achterste plank.
static func binnenplank(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 170)
	for i in 7:
		var m := Vector2(92 + i * 16.6, M.ACHTERPLANK)
		_rond(v, m, Vector2(7.4, 4.6 + (i % 3) * 0.5), R.INKT if p.get("wat", "goud") == "zwart" else R.KORST)
	v.omlijn(6)
	return v.plaat(Vector2i(M.OPENING.get_center().x, M.ACHTERPLANK), licht)

## En als het dag is ligt de hele toonbank vol, voor de bakker langs. Voetpunt: (166, M.RAND).
static func toonbankbrood(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	for q: Array in [[146, 214, 9, 5.6], [186, 214, 9, 5.6], [166, 213, 9.5, 5.6], [156, 219, 10, 6.2], [177, 219, 10.5, 6.2], [197, 219, 9, 5.8], [137, 219, 9, 5.8]]: _rond(v, Vector2(q[0], q[1]), Vector2(q[2], q[3]), R.KORST)
	v.omlijn(6)
	return v.plaat(Vector2i(166, M.RAND), licht)

## Een bolletje deeg. draai: 0 tot 3, het rolt. plat: het is ergens op geland. Voetpunt: midden onder.
static func bolletje(p := {}) -> Art.Plaat:
	var v := Vel.new(24, 24)
	var m := Vector2(12, 14)
	if p.get("plat", false): v.ov(m.x, m.y + 2.6, 6.2, 3.2, R.DEEG, 1, {"bol": true})
	else:
		v.ov(m.x, m.y, 5.2, 5.2, R.DEEG, 1, {"bol": true})
		var h := m + Vector2(2.6, 0).rotated(p.get("draai", 0) * PI / 2.0 + 0.6)
		v.zet(int(h.x), int(h.y), R.DEEG, 4)
		v.zet(int(h.x) - 1, int(h.y), R.DEEG, 3)
	v.omlijn(5)
	return v.plaat(Vector2i(12, 20), licht)

## De zak meel, open, met een houten schepje. pof: 1 en 2, er stuift een wolk uit. Voetpunt: M.MEEL.
static func meelzak(p := {}) -> Art.Plaat:
	var pof: int = p.get("pof", 0)
	var v := Vel.new(270, 240)
	var m := Vector2(M.MEEL)
	var laag := 3.0 if pof == 1 else 0.0                       # hij zakt even in elkaar
	v.st([[m.x + 8, m.y - 30 + laag], [m.x + 16, m.y - 42 + laag]], 3.0, R.HOUT, 3)
	v._vorm(Rect2(m.x - 18, m.y - 30 + laag, 36, 30 - laag), func(q: Vector2) -> bool:
		var t := (q.y - m.y + 30.0 - laag) / (30.0 - laag)
		return absf(q.x - m.x) < 13.0 + 3.6 * sin(clampf(t, 0.0, 1.0) * PI) - (2.6 if t > 0.94 else 0.0), R.RIET, func(x: int, y: int) -> int: return (1 if x > m.x + 7 else 3 if x < m.x - 8 else 2) + (1 if posmod(x + y, 4) == 0 else 0), {})
	v.ov(m.x, m.y - 30 + laag, 13.4, 4.4, R.RIET, 4)
	v.ov(m.x, m.y - 31.4 + laag, 11.0, 4.4, R.DEEG, 0)
	v.ov(m.x, m.y - 13, 9.0, 5.6, R.DEEG, 2, {"kant": false})      # een lap erop, met een broodje
	v.ov(m.x, m.y - 13, 6.0, 3.6, R.KORST, 2, {"lijn": false})
	for k in 2: v.st([[m.x - 3 + k * 4, m.y - 11.4], [m.x - 1 + k * 4, m.y - 14.8]], 1.2, R.KORST, 5, {"kant": false, "lijn": false})
	v.omlijn(6)
	if pof > 0:
		for q: Array in [[[0, -40, 9], [-9, -36, 7], [9, -37, 7]], [[-2, -50, 11], [-14, -43, 8], [12, -46, 9], [2, -38, 8]]][pof - 1]:
			for y in range(-13, 14): for x in range(-13, 14):
				var af: float = Vector2(x, y).length() / q[2]
				if af < 1.0 and (af < 0.72 or (x + y) % 2 == 0): v.kleur(int(m.x) + q[0] + x, int(m.y) + q[1] + y, Color("#FFFFFA") if af < 0.6 else Color("#EFEAE2"))
	return v.plaat(M.MEEL, licht)

## Een mand vol brood, voor in je tas. Voetpunt: M.MAND.
static func mand(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	var m := Vector2(M.MAND)
	v.slinger([[m.x - 18, m.y - 16], [m.x - 13, m.y - 34], [m.x, m.y - 40], [m.x + 13, m.y - 34], [m.x + 18, m.y - 16]], 3.2, R.RIET, 4)
	for q: Array in [[-9, -17, 8, 6], [9, -17, 8, 6], [0, -20, 9, 6.4]]: _rond(v, m + Vector2(q[0], q[1]), Vector2(q[2], q[3]), R.KORST)
	v.vh([[m.x - 21, m.y - 19], [m.x + 21, m.y - 19], [m.x + 16, m.y], [m.x - 16, m.y]], R.RIET, func(x: int, y: int) -> int: return (2 if posmod(floori(x / 4.0) + floori(y / 3.0), 2) else 4) + (1 if x < m.x - 10 else 0))
	v.blok(m.x - 22, m.y - 21, m.x + 22, m.y - 17, R.RIET, 2, {"rond": 1.5})
	v.omlijn(6)
	return v.plaat(M.MAND, licht)
