# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raampje met zijn luik, het licht dat erdoor valt, en de deur naar het strand.
##   raampje({"stand": "dicht"})    dicht, kier, half, open; en met de drie uilen in de boom buiten: ogen (drie paar ogen in het blad), ogendicht (ze knipperen), uilen (drie koppen op het kozijn). Voetpunt: M.RAAMVOET
##   zonlicht({"stand": "kier"})    kier: een streep zon, precies op de neus van de beer op de vloer. open: een brede baan, over het bed en de vloer. Voetpunt: M.RAAMVOET
##   deur({"stand": "dicht"})       dicht, kier, open: dan zie je het strand. Voetpunt: midden onder
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Kamer := preload("res://plekken/beerhut/kamer.gd")
const Uil := preload("res://plekken/beerhut/uil.gd")
const M := preload("res://plekken/beerhut/maten.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

const ZON := Color("#FFF2B4")
static func licht(x: int, y: int) -> float: return Kamer.licht(x, y) - 0.8

static func raampje(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 150)
	var r := M.RAAM
	var weg: float = {"dicht": 0.0, "kier": 0.16, "half": 0.5}.get(stand, 0.82)      # zover is het luik opengedraaid
	if weg > 0.0: _buiten(v, stand)
	if stand == "kier": for y in range(r.position.y, r.end.y): for x in range(r.end.x - 9, r.end.x): v.kleur(x, y, Kamer.KIER)      # zo fel dat je er niets door ziet
	var breed := r.size.x * (1.0 - weg)
	for y in range(r.position.y, r.end.y):
		for i in ceili(breed):
			var u := (i + 0.5) * r.size.x / breed
			var f := posmod(int(u), 11)
			var t := 3 + int(u / 11.0) % 2 + (1 if Ruis.punt(floori((y + int(u / 11.0) * 9) / 9.0), int(u), 8) < 0.14 else 0)
			if f == 0 and u > 2.0: t = 6
			var yy := y - r.position.y
			if yy in range(6, 11) or yy in range(23, 28): t = 2 if yy in [6, 23] else 5 if yy in [10, 27] else 3      # twee klampen
			# een hartje eruit gezaagd: daar schijnt de zon door
			var q := Vector2(absf(u - 23.0), yy - 16.0)
			var hart := q.y > -3.4 and q.y < 3.8 and q.x < 4.4 - maxf(0.0, q.y) * 1.1 - (1.6 if q.y < -2.2 and (q.x < 1.0 or q.x > 3.2) else 0.0)
			var rand := i >= ceili(breed) - 2
			if hart and not rand:
				if weg < 0.3: v.kleur(r.position.x + i, y, Kamer.KIER)
				else: v.zet(r.position.x + i, y, R.KORAAL, 6)
				continue
			v.zet(r.position.x + i, y, R.KORAAL, (1 if rand and weg > 0.0 else t) + (1 if weg > 0.3 and not rand else 0))
	if stand == "dicht":                                       # licht langs de rand
		for y in range(r.position.y, r.end.y): v.kleur(r.end.x - 1, y, Kamer.KIER)
	if stand == "uilen": for i: int in [2, 0, 1]: Uil.kop(v, Vector2(r.position.x + 14 + [0, 24, 12][i], r.end.y - [8, 8, 15][i]), [0, 2, 1][i], 0.62)
	# het kozijn
	for q: Array in [[r.position.x - 4, r.position.y - 4, r.end.x + 4, r.position.y], [r.position.x - 4, r.position.y, r.position.x, r.end.y], [r.end.x, r.position.y, r.end.x + 4, r.end.y]]:
		v.blok(q[0], q[1], q[2], q[3], R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(x / 5, y / 3, 7) < 0.2 else 0))
	v.blok(r.position.x - 6, r.end.y, r.end.x + 6, r.end.y + 5, R.HOUT, func(_x: int, y: int) -> int: return 1 if y < r.end.y + 2 else 3)
	v.omlijn(6)
	return v.plaat(M.RAAMVOET, licht)

## Buiten: lucht, een streep zee, en een boom met brede bladeren.
static func _buiten(v: Vel, stand: String) -> void:
	var r := M.RAAM
	var boom := stand in ["ogen", "ogendicht"]
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if y < 111: v.kleur(x, y, R.LUCHT[clampi(1 + (y - r.position.y) / 5, 0, 6)])
			elif y < 117: v.zet(x, y, R.ZEE, -1 if Ruis.punt(x / 4, y, 5) > 0.85 else 1)
			else: v.zet(x, y, R.ZAND, 0 if Ruis.punt(x / 2, y, 9) > 0.1 else 1)
	var blad := func(x: float, y: float) -> float: return Ruis.vlek(x, y, 6.0, 12) * 0.42
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if stand == "uilen": continue
			var d := (Vector2(x, y) - Vector2(r.end.x - 6, r.position.y + 6)).length() / 27.0 if not boom else (Vector2(x, y) - Vector2(180, 103)).length() / 33.0
			if d + blad.call(x, y) < 1.0: v.zet(x, y, R.KLIMOP, (4 if boom else 2) + (1 if Ruis.vlek(x, y, 4.0, 3) < 0.45 else 0) + (1 if Ruis.punt(x / 2, y / 2, 5) < 0.2 else 0))
	if stand.begins_with("ogen"):
		for q: Array in [[173, 100, 0], [186, 107, 1], [176, 115, 2]]:
			v.ov(q[0] + 2.5, q[1] + 0.5, 7.5, 5.4, R.KLIMOP, 6, {"lijn": false, "kant": false})
			for s: int in [0, 6]:
				for y in range(-2, 3): for x in range(-2, 3):
					if Vector2(x, y).length() > 2.4: continue
					if stand == "ogendicht":
						if y == 1 and absi(x) < 3: v.kleur(q[0] + s + x, q[1] + y, Uil.PUPIL)
					else: v.kleur(q[0] + s + x, q[1] + y, Uil.PUPIL if Vector2(x, y).length() < 1.3 else Uil.OOG)

## Doorzichtig, en het ligt over de beer heen. Kleur en sterkte in trappen, zodat er weinig kleuren bij komen.
static func zonlicht(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "open")
	var r := M.RAAM
	var img := Image.create_empty(270, 340, false, Image.FORMAT_RGBA8)
	var van := Vector2(r.end.x - 4, r.get_center().y) if stand == "kier" else Vector2(r.get_center().x + 4, r.get_center().y)
	var naar := M.NEUS if stand == "kier" else Vector2(112, 296)
	var n := (naar - van).normalized()
	var lang := van.distance_to(naar)
	for y in range(84, 340):
		for x in 270:
			var q := Vector2(x + 0.5, y + 0.5) - van
			var langs := q.dot(n)
			var u := langs / lang
			var dwars := absf(q.cross(n))
			var a := 0.0
			if stand == "kier":
				if u >= -0.03 and u <= 1.05: a = 0.62 * clampf((lerpf(2.4, 8.5, u) - dwars) / 2.0, 0.0, 1.0) * lerpf(0.6, 1.0, u)
			else:
				if u >= -0.12: a = 0.50 * clampf((lerpf(20.0, 58.0, clampf(u, 0.0, 1.3)) - dwars) / 9.0, 0.0, 1.0) * clampf(1.55 - u * 0.75, 0.0, 1.0)
				a = maxf(a, 0.30 * clampf(1.0 - (Vector2(x, y) - Vector2(r.get_center())).length() / 74.0, 0.0, 1.0))      # een gloed om het raam
				if r.has_point(Vector2i(x, y)) or M.BORD.has_point(Vector2i(x, y)): a = 0.0      # niet over het raam zelf, en niet over de letters
			a = floorf(a * 8.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 8.0
			if a > 0.0: img.set_pixel(x, y, Color(ZON, a))
	return Art.Plaat.new(img, -M.RAAMVOET.x, -M.RAAMVOET.y)

# ------------------------------------------------------------------ de deur

static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 270)
	var r := M.DEUR
	var weg: float = {"kier": 0.2, "open": 0.78}.get(stand, 0.0)
	if weg > 0.0:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var kust := 176.0 + 1.4 * sin(x * 0.3)
				if y < 158: v.kleur(x, y, R.LUCHT[clampi(2 + (y - r.position.y) / 4, 0, 6)])
				elif y < kust - 2: v.zet(x, y, R.ZEE, -1 if Ruis.punt(x / 4, y, 5) > 0.88 else 1)
				elif y < kust: v.kleur(x, y, Color("#FFFFF8"))
				else: v.zet(x, y, R.ZAND, -1 + (1 if Ruis.vlek(x * 0.7, y * 2.2, 8.0, 6) > 0.62 else 0))
		for q: Array in [[250, 196], [246, 206], [252, 217], [246, 230]]: v.ov(q[0], q[1], 1.8, 1.2, R.KLAP, 0, {"lijn": false})
	var breed := r.size.x * (1.0 - weg)
	for y in range(r.position.y, r.end.y):
		for i in ceili(breed):
			var u := (i + 0.5) * r.size.x / breed
			var f := posmod(int(u), 14)
			var plank := int(u / 14.0)
			var t := 3 + plank % 2 + (1 if Ruis.punt(floori((y + plank * 9) / 12.0), int(u), 8) < 0.12 else 0)
			var yy := y - r.position.y
			var x := r.end.x - ceili(breed) + i if weg > 0.0 else r.position.x + i
			if (yy >= 12 and yy < 19) or (yy >= 82 and yy < 89): t = 2 if yy in [12, 82] else 5 if yy in [18, 88] else 3
			elif f == 0 and plank > 0:
				if weg < 0.1 and Ruis.punt(plank, yy / 18, 3) < 0.7:
					v.kleur(x, y, Kamer.KIER)
					continue
				t = 6
			if yy >= r.size.y - 2 and weg < 0.1:
				v.kleur(x, y, Kamer.KIER)
				continue
			v.zet(x, y, R.OKER, t + (1 if weg > 0.3 else 0))
	if weg < 0.3: v.ov(r.position.x + 7 + weg * r.size.x, r.position.y + 54, 2.8, 2.8, R.IJZER, 2, {"bol": true})
	for q: Array in [[r.position.x - 5, r.position.y - 6, r.end.x + 5, r.position.y], [r.position.x - 5, r.position.y, r.position.x, r.end.y], [r.end.x, r.position.y, r.end.x + 5, r.end.y]]:
		v.blok(q[0], q[1], q[2], q[3], R.HOUT, func(x: int, y: int) -> int: return 3 + (1 if Ruis.punt(x / 3, y / 7, 7) < 0.2 else 0))
	v.omlijn(6)
	return v.plaat(Vector2i(r.get_center().x, r.end.y), licht)
