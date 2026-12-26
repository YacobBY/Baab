# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kar bij de trap, van opzij: een hoge rug, een platte vloer met een lipje, en midden op die vloer een krul. Dat is de letter Kaaf (kaaf_los in spel/kern/letters.json): de rug en de vloer zijn een
## streek, en de krul is het puntje van Rana's staart. Eerst ligt er een doek overheen. Dezelfde blauwe wielen als het karretje van de toeter.
##   Kar.kar({"stand": "doek"})      doek (onder het doek), beweeg0 en beweeg1 (er beweegt iets), krult0 en krult1 (er komt een staartje onderuit), glijdt0 en glijdt1 (het doek gaat eraf),
##                                   open (met de krul erin: zo past de letter eroverheen), leeg (Rana is eruit)
## Voetpunt: midden onder, tussen de wielen.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("vel.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const KAAF := [[110, 159], [110, 119], [124, 28], [35, 14], [22, 38]]      ## zijn romp, in letterhonderdsten, y omhoog ...
const KRUL := [[78, 107], [58, 85], [79, 70], [72, 55], [49, 55]]          ## ... en zijn krul
const S := 0.40                        ## kunstpixels per letterhonderdste
const NUL := Vector2(-28.5, -8.6)      ## daar ligt (0, 0) van de letter, vanaf het voetpunt
const VACHT: Array = [Color("#FFE0B0"), Color("#FBC184"), Color("#EFA263"), Color("#D98450"), Color("#B96A48"), Color("#945145"), Color("#704042"), Color("#53313A"), Color("#3C2430"), Color("#2A1A26")]      ## de vacht van Rana
const DOEK: Array = [Color("#EEF6EA"), Color("#D3E8DE"), Color("#B3D6CE"), Color("#93C0BE"), Color("#78A6AC"), Color("#628B98"), Color("#507183"), Color("#42596D"), Color("#354558"), Color("#293445")]

static func punt(q: Array) -> Vector2: return NUL + Vector2(q[0] * S, -q[1] * S)

static func _lijn(rij: Array) -> Array:
	var c := Curve2D.new()
	for i in rij.size():
		var voor := punt(rij[maxi(0, i - 1)])
		var na := punt(rij[mini(rij.size() - 1, i + 1)])
		c.add_point(punt(rij[i]), (voor - na) / 6.0, (na - voor) / 6.0)
	return Array(c.tessellate(5, 3.0)).map(func(q: Vector2) -> Array: return [q.x, q.y])

static func kar(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "doek"))
	var v := Vel.new(-50, -84, 88, 86)
	for x: int in [-14, 13]: _wiel(v, x)
	if not stand in ["doek", "beweeg0", "beweeg1", "krult0", "krult1"]:
		if stand != "leeg": _krul(v)
		_romp(v)
		if stand == "glijdt0": _doek(v, 0.45, 0.0)
		elif stand == "glijdt1": _doek(v, 0.8, 0.0)
		else: _over_de_rug(v)
		return v.klaar()
	_romp(v)
	if stand.begins_with("krult"): _staartje(v, 1.0 if stand == "krult1" else 0.0)
	_doek(v, 0.0, {"beweeg0": -1.0, "beweeg1": 1.0}.get(stand, 0.0))
	return v.klaar()

static func _wiel(v: Vel, x: int) -> void:
	for yy in range(-14, 1): for xx in range(x - 7, x + 8):
		var q := Vector2(xx + 0.5 - x, yy + 0.5 + 6.5)
		var af := q.length()
		if af > 6.6: continue
		if af > 4.6: v.zet(xx, yy, T.DEUR, 4.6 - q.dot(Vector2(0.5, -0.8)) * 0.22)
		elif af < 1.8: v.zet(xx, yy, T.GOUD, 3.2)
		else: v.zet(xx, yy, T.DEUR if absf(sin(q.angle() * 3.0 + 0.6)) < 0.42 else R.HOUT, 3.4 if absf(sin(q.angle() * 3.0 + 0.6)) < 0.42 else 7.4)

## De rug en de vloer: een dikke gebogen plank, met de lijn van de letter door het midden, en een zijplankje waar iemand achter kan zitten.
static func _romp(v: Vel) -> void:
	var l := _lijn(KAAF)
	var bak := punt([112, 30])                                   # de bak: twee planken, van de rug tot het lipje
	var lip := punt([30, 30])
	for y in range(int(bak.y) - 5, int(bak.y) + 3): for x in range(int(lip.x), int(bak.x) + 2): v.zet(x, y, R.HOUT, 4.4 + (1.8 if y == int(bak.y) - 1 else -0.8 if y == int(bak.y) - 5 else 0.0) + (Ruis.punt((x + y * 7) / 6, y, 11) - 0.5) * 1.4)
	var lang := [0.0]
	for i in range(1, l.size()): lang.append(lang[-1] + Vector2(l[i][0], l[i][1]).distance_to(Vector2(l[i - 1][0], l[i - 1][1])))
	for y in range(-80, 0): for x in range(-30, 32):
		var q := Vector2(x + 0.5, y + 0.5)
		var af := 1e9
		var n := Vector2.ZERO
		var langs := 0.0
		for i in l.size() - 1:
			var a := Vector2(l[i][0], l[i][1])
			var c := Geometry2D.get_closest_point_to_segment(q, a, Vector2(l[i + 1][0], l[i + 1][1]))
			if c.distance_to(q) < af:
				af = c.distance_to(q)
				n = (q - c) / maxf(af, 0.001)
				langs = lang[i] + a.distance_to(c)
		if af > 3.9: continue
		var t := 2.6 - n.dot(Vector2(0.55, -0.84)) * af * 0.42
		var nerf := Ruis.punt(floori(langs / 7.0), floori((af * signf(n.x + 0.01) + 6.0) / 1.7), 12)
		t += 0.8 if nerf < 0.2 else -0.4 if nerf > 0.88 else 0.0
		if langs < 5.0: v.zet(x, y, Vel.LINT, t + 0.2)              # een rood handvat
		else: v.zet(x, y, R.HOUT, t)
	for q: Array in [[111, 100], [118, 60]]:                       # twee ijzeren banden om de rug
		var m := punt(q)
		for k in range(-4, 5): for j in 2: v.zet(roundi(m.x) + k, roundi(m.y) + j, T.IJZER, 3.0 + j * 1.4 - k * 0.12)

static func _krul(v: Vel) -> void:
	var l := _lijn(KRUL)
	var voet := punt([49, 55])
	var c := Curve2D.new()                                        # het stuk staart dat de bak in loopt
	c.add_point(punt([64, 24]), Vector2.ZERO, Vector2(-5, -1))
	c.add_point(punt([42, 40]), Vector2(-1, 3), Vector2(0, -3))
	c.add_point(voet, Vector2(-2, 1), Vector2.ZERO)
	var weg: Array = Array(c.tessellate(4, 4.0)).map(func(q: Vector2) -> Array: return [q.x, q.y])
	_staart(v, weg + Array(l).duplicate().slice(0, l.size()) if false else weg, 2.4, 0)
	l.reverse()
	_staart(v, l, 3.3, 3)

## Een stukje staart: oranje, met donkerder ringen en een licht puntje.
static func _staart(v: Vel, l: Array, dik: float, nr: int) -> void:
	var c := Curve2D.new()
	for q: Array in l: c.add_point(Vector2(q[0], q[1]))
	var lang := c.get_baked_length()
	var stappen := int(lang * 2.0)
	for k in stappen + 1:
		var m := c.sample_baked(lang * k / float(stappen))
		var ring := posmod(int(lang * k / float(stappen) / 4.0) + nr, 3) == 0
		for y in range(floori(m.y - dik), ceili(m.y + dik) + 1): for x in range(floori(m.x - dik), ceili(m.x + dik) + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - m) / dik
			if q.length() <= 1.0: v.zet(x, y, VACHT, (3.6 if ring else 2.0) - q.dot(Vector2(0.5, -0.8)) * 1.3)

## Er krult een puntje staart onder het doek uit. k: 0 = net te zien, 1 = helemaal eruit, met een krul.
static func _staartje(v: Vel, k: float) -> void:
	var weg: Array = [[-24, -8], [-33, -7.4], [-38, -10], [-38, -15.4]] if k < 0.5 else [[-24, -8], [-34, -7.4], [-41, -9.6], [-44, -15.6], [-42, -21.6], [-36.6, -22.4], [-35.6, -18.2]]
	var c := Curve2D.new()
	for i in weg.size():
		var voor := Vector2(weg[maxi(0, i - 1)][0], weg[maxi(0, i - 1)][1])
		var na := Vector2(weg[mini(weg.size() - 1, i + 1)][0], weg[mini(weg.size() - 1, i + 1)][1])
		c.add_point(Vector2(weg[i][0], weg[i][1]), (voor - na) / 6.0, (na - voor) / 6.0)
	_staart(v, Array(c.tessellate(4, 4.0)).map(func(q: Vector2) -> Array: return [q.x, q.y]), 2.7, 1)

## Het doek: van de hoge rug schuin omlaag, met plooien en een zoom. weg: 0 = het ligt erover, 1 = het is eraf; bol: -1 of 1, er beweegt iets onder.
const RAND := [[-32, -30], [-26, -36], [-14, -46], [0, -58], [10, -69], [17, -74], [24, -72], [29, -64], [31, -40]]      ## de bovenkant, van links naar rechts
static func _doek(v: Vel, weg: float, bol: float) -> void:
	var c := Curve2D.new()
	for i in RAND.size():
		var q := Vector2(RAND[i][0], RAND[i][1])
		if bol != 0.0: q.y -= 7.0 * exp(-pow((q.x - (-14.0 if bol < 0.0 else -2.0)) / 8.0, 2.0))
		var voor := Vector2(RAND[maxi(0, i - 1)][0], RAND[maxi(0, i - 1)][1])
		var na := Vector2(RAND[mini(RAND.size() - 1, i + 1)][0], RAND[mini(RAND.size() - 1, i + 1)][1])
		c.add_point(q, (voor - na) / 6.0, (na - voor) / 6.0)
	var boven := {}
	var lijn := c.tessellate(5, 2.0)
	for i in lijn.size() - 1:
		for x in range(floori(lijn[i].x), ceili(lijn[i + 1].x) + 1):
			var t := clampf(inverse_lerp(lijn[i].x, lijn[i + 1].x, x + 0.5), 0.0, 1.0) if lijn[i + 1].x > lijn[i].x + 0.01 else 0.0
			boven[x] = minf(lerpf(lijn[i].y, lijn[i + 1].y, t), boven.get(x, 0.0)) if absf(x + 0.5 - lijn[i].x) < 1.0 or x + 0.5 < lijn[i + 1].x else boven.get(x, 0.0)
	var top := -30.0
	for x in range(-34, 33):
		if x < -32 or x > 31: continue
		top = boven.get(x, top)
		var u := (x + 32.5) / 64.0
		var onder := -4.5 + 1.6 * sin(u * 24.0) - (3.0 if u < 0.05 or u > 0.96 else 0.0)
		for y in range(floori(top), ceili(onder) + 1):
			if weg > 0.0 and u < weg * 1.05 - 0.08 * sin(y * 0.2): continue      # het glijdt naar rechts, over de rug heen
			var diep := clampf((y - top) / 60.0, 0.0, 1.0)
			var plooi := sin(u * 25.0 + diep * 1.6 * (0.5 - u) + bol * 0.5)
			var t := 3.3 - 1.2 * u + (0.9 if plooi > 0.55 else -0.6 if plooi < -0.45 else 0.0) * (0.45 + diep) + 0.6 * diep
			if y < top + 1.5: t -= 1.0
			elif y > onder - 2.0: t += 1.0
			var streep := posmod(x + roundi(diep * 3.0 * (0.5 - u)) + 33, 16) in [0, 1, 2]
			v.zet(x, y, R.STREEP if streep else DOEK, floorf(t) + 0.3 + (1.0 if streep else 0.0))
	if weg > 0.0: _over_de_rug(v)

## Het doek hangt achter over de rug, uit de weg van de letter.
static func _over_de_rug(v: Vel) -> void:
	for y in range(-73, -26): for x in range(21, 32):
		var u := (x - 21) / 10.0
		var top := -70.0 + 6.0 * u * u
		if y < top or y > -30.0 + 3.0 * sin(u * 9.0): continue
		if v.vol(x, y) and x < 25: continue
		v.zet(x, y, DOEK, 4.0 + sin(u * 8.0 + y * 0.05) * 1.2 + (y - top) / 40.0)
