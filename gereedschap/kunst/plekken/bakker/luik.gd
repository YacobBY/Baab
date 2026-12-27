# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het luik en de deur van de bakker, de toonbank, het bord dat er eerst op staat en later aan de haak hangt, en de schoorsteen met zijn rook.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/bakker/maten.gd")
const R := preload("res://plekken/bakker/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

# ------------------------------------------------------------------ het luik

## stand: kier (dicht, met een streep licht eronder), klop0 en klop1 (er wordt geklopt), half, open (het staat als een afdak omhoog). Voetpunt: midden onder de opening, op M.TOP.
static func luik(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "kier")
	var o := M.OPENING
	var v := Vel.new(270, 230)
	var voet := Vector2i(o.get_center().x, M.TOP)
	if stand in ["half", "open"]:                              # hij klapt naar je toe, omhoog: de voorrand is breder dan waar hij scharniert
		var hoog := 26.0 if stand == "open" else 15.0
		var onder := o.position.y + 1.0
		var b := 7.0 if stand == "open" else 4.0
		if stand == "half":                                    # nog half dicht: hij hangt schuin voor de opening
			v.vh([[o.position.x, onder], [o.end.x, onder], [o.end.x + b, onder + 34], [o.position.x - b, onder + 34]], R.TEAL, func(x: int, y: int) -> int: return _lat(x, y, 9), {})
			v.blok(o.position.x - b - 1, onder + 32, o.end.x + b + 1, onder + 36, R.TEAL, 1)
		else:
			v.vh([[o.position.x - b, onder - hoog], [o.end.x + b, onder - hoog], [o.end.x, onder], [o.position.x, onder]], R.TEAL, func(x: int, y: int) -> int: return _lat(x, y, 6) + 1, {})
			v.blok(o.position.x - b - 1, onder - hoog - 3, o.end.x + b + 1, onder - hoog + 1, R.TEAL, 1)
			for k: int in [0, 1]:
				var x := o.position.x - b + 2 if k == 0 else o.end.x + b - 2
				v.st([[x, onder - hoog + 2], [o.position.x - 2 if k == 0 else o.end.x + 2, onder + 26]], 2.4, R.HOUT, 3)      # de stokken waar hij op steunt
		v.omlijn(6)
		return v.plaat(voet, licht)
	var dy: int = {"klop0": 1, "klop1": -1}.get(stand, 0)
	var onder := M.TOP - 5 + dy
	for y in range(o.position.y, onder): for x in range(o.position.x, o.end.x): v.zet(x, y, R.TEAL, _lat(x, y - dy, 10) + (1 if y < o.position.y + 2 else 0))
	for x: int in [o.position.x + 7, o.end.x - 13]: v.blok(x, o.position.y + 1, x + 6, onder - 2, R.TEAL, 1)      # twee klampen
	# een gat in de vorm van een broodje, waar het licht ook door schijnt
	var m := Vector2(o.get_center().x, 158 + dy)
	v.ov(m.x, m.y, 13, 8.4, R.TEAL, 6, {"kant": false})
	v.ov(m.x, m.y, 11.4, 6.8, [Palet.LICHT_D], 0, {"kant": false, "lijn": false})
	v.ov(m.x + 1, m.y - 1, 8.4, 4.4, [Palet.LICHT], 0, {"kant": false, "lijn": false})
	for i in 3: v.st([[m.x - 7 + i * 6, m.y + 4], [m.x - 3 + i * 6, m.y - 4]], 1.4, R.TEAL, 5, {"kant": false, "lijn": false})
	v.blok(o.position.x, onder - 3, o.end.x, onder, R.TEAL, 1)
	for y in range(onder, M.TOP + 1): for x in range(o.position.x, o.end.x): v.kleur(x, y, Palet.LICHT if y > onder + 1 else Palet.LICHT_D)      # de kier
	return v.plaat(voet, licht)
static func _lat(x: int, y: int, hoog: int) -> int:
	var u := posmod(y, hoog)
	return _nerf(x, y, 5 if u == hoog - 1 else 1 if u == 0 else 2, 9)

## De streep licht die onder het luik door op de grond valt. Voetpunt: midden bovenaan, op M.GROND.
static func streep(p := {}) -> Art.Plaat:
	var img := Image.create_empty(150, 44, false, Image.FORMAT_RGBA8)
	for y in 44: for x in 150:
		var half := 52.0 - y * 0.06
		var af := half - absf(x + 0.5 - 75.0)
		if af < 0.0: continue
		var a := 0.62 - y * 0.008 if af > 5.0 or (x + y) % 2 == 0 else 0.0
		if y > 36 and (x + y) % 2 == 0: a = 0.0
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT, a * (0.6 if p.get("zwak", false) else 1.0)))
	return Art.Plaat.new(img, -75, 0)

# ------------------------------------------------------------------ de toonbank

## Een houten toonbank met een blad van gladde steen, en broodjes in het hout gesneden. Voetpunt: midden onder, op M.GROND.
static func toonbank(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	var b := M.BANK
	v.blok(b.x + 4, M.RAND + 3, b.y - 4, M.GROND, R.HOUT, func(x: int, y: int) -> int:
		var u := posmod(x - b.x - 4, 26)
		return 5 if u == 0 else _nerf(y, x, 2 if u != 1 else 1, 12) + (1 if y < M.RAND + 6 else 0) + (1 if y > M.GROND - 5 else 0))
	for i in 5:                                                # op elk paneel een broodje
		var m := Vector2(b.x + 4 + 26 * i + 13.5 + 13.0, 240)
		if m.x > b.y - 12: continue
		v.ov(m.x, m.y, 9, 5.6, R.HOUT, 4, {"kant": false, "lijn": false})
		v.ov(m.x + 0.5, m.y - 0.5, 7.6, 4.4, R.KORST, 2, {"kant": true, "lijn": false})
		for k in 3: v.st([[m.x - 4.5 + k * 4, m.y + 2.4], [m.x - 2 + k * 4, m.y - 2.6]], 1.2, R.KORST, 4, {"kant": false, "lijn": false})
	for y in range(M.TOP, M.RAND + 4): for x in range(b.x, b.y):
		if y == M.TOP and (x == b.x or x == b.y - 1): continue
		var j := y - M.TOP
		var glans := posmod(x + j * 2, 57)
		if y < M.RAND: v.zet(x, y, R.WIT, 3 if j == 0 else 0 if j == 1 or glans in [4, 5, 6, 9] else 1 + (1 if Ruis.vlek(x * 0.6 + y * 2.0, y * 1.0, 9.0, 14) > 0.66 else 0))
		else: v.zet(x, y, R.WIT, [1, 2, 3, 5][y - M.RAND])
	v.omlijn(6)
	return v.plaat(Vector2i((b.x + b.y) / 2, M.GROND), licht)

## Hier likte Nabil: een zwarte streep over het blad.
static func likstreep(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 230)
	v.slinger([[150, 216], [164, 213], [180, 216], [196, 214]], 3.6, R.INKT, 4, {"kant": false})
	v.st([[176, 214], [186, 214]], 1.2, R.INKT, 1, {"kant": false, "lijn": false})
	return v.plaat(Vector2i(172, 218), licht)

# ------------------------------------------------------------------ het bord

static func _hout(voet: Vector2i) -> Rect2i: return Rect2i(voet.x - M.HOUT.x / 2, voet.y - M.LIJST - 1 - M.HOUT.y, M.HOUT.x, M.HOUT.y)

## Het bord van de bakker: leeg hout in een lijst van korst, bol van boven als een brood. haak: het hangt aan twee touwtjes. licht: het geeft licht. Voetpunt: midden onder.
static func bakkerbord(p := {}) -> Art.Plaat:
	const OM := 14
	var h := Rect2i(OM + M.LIJST, OM + M.LIJST, M.HOUT.x, M.HOUT.y)
	var t := Penseel.new(M.HOUT.x + (OM + M.LIJST) * 2, M.HOUT.y + (OM + M.LIJST) * 2)
	if p.get("haak", false): for x: int in [h.position.x + 8, h.end.x - 10]: t.bk(x, 2, x + 2, OM + 2, R.RIET, {"toon": 4})
	t.bk(OM, OM, h.end.x + M.LIJST, h.end.y + M.LIJST, R.KORST, {"toon": 3, "rond": 4})
	t.bk(OM + 2, OM + 2, h.end.x + M.LIJST - 2, h.end.y + M.LIJST - 2, R.KORST, {"toon": 5, "rond": 2, "lijn": false})
	for i in 7: t.bk(h.position.x + 3 + i * 6, OM, h.position.x + 5 + i * 6, OM + 2, R.KRUIM, {"toon": 2, "lijn": false})      # de sneetjes in de korst
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Dak.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, Vector2i(h.get_center().x, h.end.y + M.LIJST + 1), h, p.get("licht", false))

## De lege haak boven de deur: een ijzeren krul met twee haakjes. Voetpunt: M.HAAK.
static func haak(_p := {}) -> Art.Plaat:
	var v := Vel.new(90, 130)
	var m := Vector2(39, 100)
	v.blok(m.x - 3, m.y - 8, m.x + 3, m.y + 1, R.IJZER, 3, {"rond": 1.0})
	v.st([[m.x - 15, m.y - 2], [m.x + 15, m.y - 2]], 2.4, R.IJZER, 3)
	for k: int in [-1, 1]: v.slinger([[m.x + k * 14, m.y - 1], [m.x + k * 14, m.y + 4], [m.x + k * 17, m.y + 6], [m.x + k * 19, m.y + 2]], 1.9, R.IJZER, 2)
	v.omlijn(7)
	return v.plaat(M.HAAK, licht)

# ------------------------------------------------------------------ de deur

## Bol en bruin als een brood, met drie sneden in de korst. stand: dicht, kraak0, kraak1, kier, open (dan staat hij naar binnen, en zie je de gang). Voetpunt: midden onder, op M.GROND.
static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var r := M.DEUR
	var v := Vel.new(90, 270)
	var voet := Vector2i(r.get_center().x, M.GROND)
	if stand == "open":                                        # van opzij: een dikke bruine rand, links in de gang
		v._vorm(Rect2(r.position.x, r.position.y + 14, 13, 90), func(q: Vector2) -> bool: return q.x > r.position.x + maxf(0.0, (r.position.y + 28.0 - q.y) * 0.7) and q.x < r.position.x + 9.0 + 3.0 * sin(clampf((q.y - r.position.y - 14.0) / 88.0, 0.0, 1.0) * PI) and q.y < M.GROND, R.KORST, func(x: int, _y: int) -> int: return 2 if x > r.position.x + 7 else 4, {})
		v.omlijn(6)
		return v.plaat(voet, licht)
	var kier := 11.0 if stand == "kier" else 0.0
	var wiebel: float = {"kraak0": 1.0, "kraak1": -1.0}.get(stand, 0.0)
	var m := Vector2(r.get_center().x, r.position.y + r.size.x / 2.0)
	var half := r.size.x / 2.0
	v._vorm(Rect2(r).grow(1.0), func(q: Vector2) -> bool: return ((q - m).length() if q.y < m.y else absf(q.x - m.x)) < half - 0.4 and q.y < M.GROND and q.x < r.end.x - kier, R.KORST, func(x: int, y: int) -> int:
		var u := Vector2((x + 0.5 - m.x) / half, (y + 0.5 - r.get_center().y) / (r.size.y / 2.0))      # bol: het licht komt van rechtsboven
		var af := (u - Vector2(0.28 + wiebel * 0.05, -0.42)).length()
		return (1 if af < 0.34 else 2 if af < 0.72 else 3 if af < 1.08 else 4 if af < 1.38 else 5) + (1 if Ruis.punt(x / 2, y / 2, 17) < 0.06 else 0), {})
	for i in 3:                                                # de sneden: daar zie je de lichte kruim
		var y := 184.0 + i * 24
		var l := [[m.x - 16, y + 8], [m.x - 4, y + 1], [m.x + 14 - kier * 0.8, y - 5]]
		v.slinger(l, 8.0 + absf(wiebel), R.KORST, 5, {"kant": false, "lijn": false})
		v.slinger(l.map(func(q: Array) -> Array: return [q[0], q[1] + 0.8]), 4.6 + wiebel, R.KRUIM, 3, {"lijn": false})
	v.ov(r.end.x - 9 - kier, 218, 3.6, 3.6, R.OKER, 2, {"bol": true})      # de knop: een klein broodje
	if stand == "kier": for y in range(r.position.y, M.GROND): for x in range(int(r.end.x - kier), r.end.x): if ((Vector2(x + 0.5, y + 0.5) - m).length() if y < m.y else absf(x + 0.5 - m.x)) < half - 0.4: v.kleur(x, y, Palet.LICHT if x > r.end.x - 8 else Palet.LICHT_D)
	if wiebel != 0.0: for q: Array in [[-20, 6], [-6, 2], [12, 7], [20, 1]]: v.zet(int(m.x + q[0] + wiebel * 2), M.GROND - q[1], R.KORST, 1)      # kruimels
	v.omlijn(6)
	return v.plaat(voet, licht)

## De wolk warme lucht die naar buiten rolt, vier beeldjes. Voetpunt: dat van de deur.
static func warmte(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(150, 110, false, Image.FORMAT_RGBA8)
	var ballen: Array = [[40, 84, 16], [54, 76, 15], [34, 66, 13], [66, 88, 14]].map(func(q: Array) -> Vector3: return Vector3(q[0] + k * 9, q[1] - k * 5 + (q[2] % 3) * k, q[2] + k * 3.5))
	for y in 110: for x in 150:
		var a := 0.0
		for q: Vector3 in ballen: a = maxf(a, 1.0 - (Vector2(x, y) - Vector2(q.x, q.y)).length() / q.z)
		if a <= 0.0: continue
		var vol: float = [0.72, 0.6, 0.44, 0.26][k]
		if a < 0.16 and (x + y) % 2 == 0: continue
		img.set_pixel(x, y, Color(Color("#FFF8E6") if a > 0.34 else Color("#FCE6C4"), vol))
	return Art.Plaat.new(img, -44, -106)

# ------------------------------------------------------------------ boven

## De schoorsteen van baksteen. Voetpunt: midden onder, op de dakrand.
static func schoorsteen(_p := {}) -> Art.Plaat:
	var r := M.PIJP
	var v := Vel.new(270, 90)
	for y in range(r.position.y + 5, r.end.y): for x in range(r.position.x + 2, r.end.x - 2):
		var rij := floori(y / 5.0)
		var u := x + (4 if rij % 2 else 0)
		v.zet(x, y, R.PAN, 5 if posmod(y, 5) == 4 or posmod(u, 9) == 0 else 2 + Ruis.heel(floori(u / 9.0), rij, 5) % 2 + (1 if x < r.position.x + 7 else 0))
	v.blok(r.position.x, r.position.y, r.end.x, r.position.y + 6, R.BLOK, 2)
	v.omlijn(6)
	return v.plaat(Vector2i(r.get_center().x, r.end.y), licht)

## Rook in ringen. kleur: zwart of wit; beeld: 0 tot 5. vlinder: 0 tot 5, de ring valt uit elkaar en fladdert weg. Voetpunt: midden op de schoorsteen.
static func rook(p := {}) -> Art.Plaat:
	var wit: bool = p.get("kleur", "zwart") == "wit"
	var vol := Color("#FFFFFF") if wit else Color("#33344F")
	var rand := Color("#D9E2F0") if wit else Color("#8086AE")      # een lichte rand: zo zie je zwarte rook ook in de nacht
	var img := Image.create_empty(64, 60, false, Image.FORMAT_RGBA8)
	var stip := func(x: float, y: float, k: Color) -> void: if x >= 0.0 and y >= 0.0 and x < 64.0 and y < 60.0: img.set_pixel(int(x), int(y), k)
	if p.has("vlinder"):
		var k: int = p["vlinder"]
		var m := Vector2(30 + k * 2.4 + (2.0 if k % 2 else -1.0), 40 - k * 6)
		if k == 0: _ring(img, m, Vector2(12, 7), vol, rand)
		else:
			var vleugel: float = [0.0, 9.0, 5.0, 9.0, 5.0, 9.0][k]
			for y in 60: for x in 64:
				var q := Vector2(x + 0.5, y + 0.5) - m
				var u := Vector2(absf(q.x), q.y)
				var a := minf(((u - Vector2(vleugel * 0.62 + 1.0, -3.2)) / Vector2(vleugel * 0.62 + 0.4, 5.2)).length(), ((u - Vector2(vleugel * 0.5 + 1.0, 4.4)) / Vector2(vleugel * 0.5 + 0.2, 3.6)).length())
				if a < 1.0: stip.call(x, y, rand if a > 0.7 else vol)
			for y in range(-6, 7): stip.call(m.x, m.y + y, rand)
		return Art.Plaat.new(img, -32, -58)
	var b: int = p.get("beeld", 0)
	for i in 3:
		var t := (b / 6.0 + i) / 3.0                           # drie ringen onder elkaar: de zesde stap is weer de eerste
		var m := Vector2(32 + 5.0 * sin(t * 5.0), 55 - t * 52.0)
		if t < 0.86 or b % 2 == 0: _ring(img, m, Vector2(5.0 + t * 9.0, 3.0 + t * 4.6), vol, rand)
	return Art.Plaat.new(img, -32, -58)
static func _ring(img: Image, m: Vector2, half: Vector2, vol: Color, rand: Color) -> void:
	for y in img.get_height(): for x in img.get_width():
		var a := ((Vector2(x + 0.5, y + 0.5) - m) / half).length()
		var dik := 3.4 / half.y
		if a < 1.0 + 0.1 and a > 1.0 - dik: img.set_pixel(x, y, rand if a > 1.0 - 0.6 / half.y or a < 1.0 - dik + 0.5 / half.y else vol)
