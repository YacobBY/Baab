# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen uit de eerste tekening van het plein: het huis van de bordenschilder, het huis van de bakker, de fontein, een ladder, verre huisjes. Het plein van nu staat in
## plekken/plein/, en gebruikt hiervan alleen nog `huisje`.
## Het huis van de schilder kijkt naar +x (rechtsonder), dat van de bakker naar +z (linksonder).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const WIT: Array = Palet.WITHOUT
const BORD := Color("#4A4566")
const DOF := Color("#5E5979")

static func tabel() -> Dictionary:
	return {"schilder": schilder, "bakker": bakker, "bron": bron, "leiter": leiter, "huisje": huisje, "nest": nest, "bloempot": bloempot, "cipres": cipres, "was": was}

const LANG := 66                     ## van het huis van de schilder, langs z
const HOOG := 40
const DEUR := 28                     ## het midden van de deur, langs z

static func _muur(rij: Array, a: int, y: int, zaad: int) -> Color:
	if Ruis.vlek(a, y, 12.0, zaad) < 0.24: return rij[0].lerp(rij[1], 0.8)
	return rij[1] if Ruis.punt(a / 3, y, zaad) < 0.05 else rij[0]

## Is dit een plek in een deur of raam met een boogje? `half` breed, `recht` hoog tot waar de boog begint.
static func _boog(a: float, y: float, half: float, recht: float) -> bool:
	return absf(a) < half and (y < recht or Vector2(a, y - recht).length() < half + 0.1)

static func schilder(_p := {}) -> Array:
	var v: Array = []
	var muur := [Palet.PLEISTER[0], Palet.PLEISTER[1]]
	var blauw: Array = [Palet.ZEE[2], Palet.ZEE[3], Palet.ZEE[4], Palet.ZEE[5]]
	for z in LANG:
		for y in HOOG:
			var a := z + 0.5 - DEUR
			var raam := absi(z - 9) < 5 and y >= 15 and y < 26
			if _boog(a, y, 8.0, 19.0):                       # de deur, een voxel naar binnen
				var u := absf(a)
				var k: Color = blauw[1]
				if u > 7.0 or y >= 19 and Vector2(a, y - 19.0).length() > 7.0: k = blauw[3]
				elif y >= 20: k = Palet.BLAUW[0] if u > 0.6 else blauw[2]
				elif u < 1.0 or y in [9, 10, 19]: k = blauw[2]
				elif u > 5.6 or y in [1, 2, 8, 11, 18]: k = blauw[1]
				else: k = blauw[0]
				v.append({"x": -1, "y": y, "z": z, "k": k})
				continue
			if raam:
				v.append({"x": -1, "y": y, "z": z, "k": WIT[0] if z == 9 or y == 21 else Palet.BLAUW[1 if (z + y) % 5 else 0]})
				continue
			var k: Color = _muur(muur, z, y, 3)
			if y < 5: k = Palet.ROTS[1] if y == 4 or (z + y / 2 * 4) % 9 else Palet.ROTS[2]
			v.append({"x": 0, "y": y, "z": z, "k": k})
			if _boog(a, y, 10.0, 19.0): v.append({"x": 1, "y": y, "z": z, "k": Palet.ROTS[0] if int(y / 4) % 2 or y > 18 else Palet.ROTS[1]})
	Vorm.bx(v, -1, 9, DEUR - 7, 2, 2, 2, Palet.GEEL[2])      # de knop
	Vorm.bx(v, 1, 0, DEUR - 11, 4, 2, 22, Palet.ROTS[0])     # de stoep
	Vorm.bx(v, 1, 14, 3, 2, 1, 13, WIT[0])                   # vensterbank, luiken en bloemen
	for q: int in [-1, 14]:
		for y in range(15, 26): for z in 4: Vorm.bx(v, 1, y, q + z, 1, 1, 1, blauw[2 if y % 3 == 0 or z in [0, 3] else 1])
	Vorm.bx(v, 1, 11, 4, 3, 3, 11, Palet.DAKPAN[2])
	for z in 11: Vorm.bx(v, 2 + z % 2, 14, 4 + z, 1, 1 + z * 7 % 3, 1, [Palet.LOOF[3], Palet.ROZE[2], Palet.LOOF[2], Palet.ROZE[1]][z * 5 % 4])
	# het bord boven de deur: donker, met twee lichtjes die alvast terugkwamen
	for z in 28:
		for y in 12:
			var rand := z in [0, 27] or y in [0, 11]
			Vorm.bx(v, 1, 30 + y - 1, DEUR - 14 + z, 3 if rand else 2, 1, 1, Palet.HOUT[3] if rand else BORD)
	for q: Array in [[3, 3, 3, 5], [8, 3, 2, 7], [13, 3, 8, 2]]: Vorm.bx(v, 3, 29 + q[1], DEUR - 14 + q[0], 1, q[3], q[2], DOF)
	for q: Array in [[4, 9], [16, 1]]:
		for z in range(-2, 4): for y in range(-2, 4): if Vector2(z - 0.5, y - 0.5).length() < 2.6 and q[1] + y in range(1, 11): Vorm.bx(v, 3, 29 + q[1] + y, DEUR - 14 + q[0] + z, 1, 1, 1, Color("#8D7B80"))
		Vorm.bx(v, 3, 29 + q[1], DEUR - 14 + q[0], 1, 2, 2, Palet.LICHT)
	# het platte dak met een randje, en de schoorsteen
	for x in range(-26, 0): for z in LANG: v.append({"x": x, "y": HOOG - 1, "z": z, "k": Palet.BAKSTEEN[0] if (x + (z / 5 % 2) * 3) % 6 and z % 5 else Palet.BAKSTEEN[1]})
	Vorm.bx(v, -1, HOOG, 0, 2, 3, LANG, WIT[1])
	Vorm.bx(v, -26, HOOG, 0, 26, 3, 2, WIT[1])
	Vorm.bx(v, -12, HOOG, 9, 8, 11, 8, muur[0])
	Vorm.bx(v, -13, HOOG + 11, 8, 10, 2, 10, Palet.DAKPAN[1])
	return v

## Het nest op de schoorsteen, met een ei. In pixels getekend: in voxels worden takjes een koek en het ei een blokje.
static func nest(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(46, 32, false, Image.FORMAT_RGBA8)
	var tak: Array = [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[4], Palet.HOUT[5]]
	var rand := Palet.HOUT[6]
	var kom := func(x: float, y: float) -> bool:          # de kom van opzij, met een ronde bovenkant
		var u := (x - 23.0) / 20.5
		return absf(u) < 1.0 and y > 17.0 - 6.5 * sqrt(1.0 - u * u) and y < 17.0 + 13.0 * sqrt(1.0 - u * u) - 2.0 * u * u
	for y in 32:
		for x in 46:
			var ruw := Ruis.punt(x / 3, y / 2, 3)
			var p := Vector2(x + 0.5 + (ruw - 0.5) * 2.4, y + 0.5 + (Ruis.punt(x / 4, y / 3, 5) - 0.5) * 1.6)
			if not kom.call(p.x, p.y): continue
			var binnen := Vector2((x + 0.5 - 23.0) / 14.5, (y + 0.5 - 16.0) / 4.4).length() < 1.0
			var licht := (x - 23.0) / 20.5 * 1.1 - (y - 18.0) / 12.0 * 1.2
			var streng := Ruis.punt(floori((x + y * (1 if y / 3 % 2 else -1)) / 5.0), y / 2, 7)      # takjes, om en om schuin
			img.set_pixel(x, y, tak[4] if binnen else tak[clampi(roundi(2.0 - licht + (streng - 0.5) * 2.6), 0, 4)])
	for y in range(0, 20):
		for x in range(14, 32):
			var q := Vector2((x + 0.5 - 23.0) / 6.8, (y + 0.5 - 10.0) / (9.2 if y < 10 else 8.0)).length()
			if q > 1.0: continue
			var l := Vector2((x + 0.5 - 25.0) / 6.8, (y + 0.5 - 7.6) / 8.4).length()
			img.set_pixel(x, y, Color("#8E7A86") if q > 0.86 else Color("#FFFEFA") if l < 0.62 else Color("#F6ECE6") if l < 0.92 else Color("#DCCDD6"))
	for x in range(10, 37):                                 # de voorste rand valt over het ei
		for y in range(16, 21):
			var q := Vector2((x + 0.5 - 23.0) / 14.5, (y + 0.5 - 15.2) / 4.6).length()
			if q >= 1.0 or y > 19: img.set_pixel(x, y, tak[clampi(1 + Ruis.heel((x + y) / 4, y, 9) % 3 - (1 if x > 24 else 0), 0, 4)])
	for q: Array in [[2, 20, -1], [43, 17, 1], [38, 26, 1], [8, 27, -1], [36, 11, 1]]: for i in 4: img.set_pixel(clampi(q[0] + i * q[2], 0, 45), clampi(q[1] - i / 2, 0, 31), tak[3])
	var uit := Image.create_empty(48, 34, false, Image.FORMAT_RGBA8)
	uit.blit_rect(img, Rect2i(0, 0, 46, 32), Vector2i(1, 1))
	for y in 34:
		for x in 48:
			if uit.get_pixel(x, y).a > 0.0: continue
			for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(x, y) + q - Vector2i.ONE
				if Rect2i(0, 0, 46, 32).has_point(n) and img.get_pixelv(n).a > 0.0: uit.set_pixel(x, y, Color("#8E7A86") if n.y < 10 and n.x in range(15, 31) else rand)
	return Art.Plaat.new(uit, -24, -25)

static func bakker(_p := {}) -> Array:
	var v: Array = []
	var muur := [Palet.ROZE[0].lerp(Palet.PLEISTER[1], 0.5), Palet.ROZE[1].lerp(Palet.PLEISTER[1], 0.5)]
	for x in 60:
		for y in 38:
			var luik := x in range(20, 42) and y in range(9, 23)
			var k: Color = _muur(muur, x, y, 8)
			if y < 4: k = Palet.ROTS[1]
			elif luik: k = Palet.MINT[4] if x in [20, 41] or y in [9, 22] else Palet.MINT[3] if y % 3 == 0 else Palet.MINT[2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
			if _boog(x + 0.5 - 10, y, 6.0, 16.0): v.append({"x": x, "y": y, "z": 1, "k": Palet.HOUT[2] if absf(x + 0.5 - 10) < 5.0 and y < 16 and x % 3 else Palet.HOUT[3]})
	for x in 24:                                              # een luifel, en een donker bord
		for z in range(1, 6): Vorm.bx(v, 19 + x, 28 - z, z, 1, 1, 1, Palet.GEEL[1] if x / 3 % 2 else WIT[0])
		if x % 3 != 2: Vorm.bx(v, 19 + x, 22, 5, 1, 1, 1, Palet.GEEL[1] if x / 3 % 2 else WIT[0])
	Vorm.bx(v, 22, 30, 1, 18, 6, 1, Palet.HOUT[3])
	Vorm.bx(v, 23, 31, 2, 16, 4, 1, BORD)
	for x in 60: for z in range(-26, 0): v.append({"x": x, "y": 37, "z": z, "k": Palet.BAKSTEEN[0] if (z + (x / 5 % 2) * 3) % 6 and x % 5 else Palet.BAKSTEEN[1]})
	Vorm.bx(v, 0, 38, -1, 60, 3, 2, WIT[1])
	Vorm.bx(v, 0, 38, -26, 2, 3, 26, WIT[1])
	return v

## Een ronde fontein met een rand van blauwe en witte tegeltjes; er hangt een donker bordje aan.
static func bron(_p := {}) -> Array:
	var v: Array = []
	for x in range(-11, 12):
		for z in range(-11, 12):
			var r := Vector2(x, z).length()
			if r > 11.2: continue
			if r > 8.8:
				var n := posmod(floori(Vector2(x, z).angle() / TAU * 30.0), 2)
				for y in 8: v.append({"x": x, "y": y, "z": z, "k": Palet.ROTS[0] if y == 7 else Palet.ROTS[1] if y < 2 or y == 6 else Palet.BLAUW[2] if n == (y / 2) % 2 else WIT[0]})
			else: v.append({"x": x, "y": 5, "z": z, "k": Palet.WATER[0] if int(r * 1.2 + 40) % 4 == 0 else Palet.WATER[2]})
	Vorm.cil(v, 0, 5, 0, 1.6, 9, Palet.ROTS[0])
	for y in 3: Vorm.cil(v, 0, 12 + y, 0, 3.0 + y * 1.0, 1, Palet.ROTS[1 if y < 2 else 0])
	Vorm.cil(v, 0, 15, 0, 3.8, 1, Palet.WATER[1])
	Vorm.bx(v, 0, 16, 0, 1, 5, 1, Palet.WATER[0])
	Vorm.bx(v, -1, 20, -1, 3, 1, 3, Palet.WATER[0])
	for i in 9:
		var h := TAU * i / 9.0
		for j in 9: if (j + i * 3) % 5 != 4: Vorm.bx(v, roundi(cos(h) * (5.0 + sin(j / 8.0 * PI * 0.5) * 1.8)), 14 - j, roundi(sin(h) * (5.0 + sin(j / 8.0 * PI * 0.5) * 1.8)), 1, 1, 1, Palet.WATER[0 if (j + i) % 3 else 1])
	Vorm.bx(v, -4, 1, 11, 9, 6, 1, Palet.HOUT[3])
	Vorm.bx(v, -3, 2, 12, 7, 4, 1, BORD)
	return v

## Een ladder tegen de muur (de muur is x = 0).
static func leiter(_p := {}) -> Array:
	var v: Array = []
	for y in 34:
		var x := 7 - y * 6 / 34
		for z: int in [0, 7]: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.HOUT[1])
		if y % 5 == 3: Vorm.bx(v, x, y, 1, 1, 1, 6, Palet.HOUT[2])
	return v

static func bloempot(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.6, 5, Palet.DAKPAN[2], 3.4)
	Vorm.cil(v, 0, 5, 0, 3.8, 2, Palet.DAKPAN[1])
	Vorm.loof(v, 0, 11, 0, 4.6, 5.2, 4.6, Palet.LOOF, {"zaad": p.get("zaad", 1)})
	for i in 14:
		var q := Vector3(Ruis.punt(i, 1, p.get("zaad", 1)) - 0.3, Ruis.punt(i, 2, p.get("zaad", 1)) - 0.2, Ruis.punt(i, 3, p.get("zaad", 1)) - 0.3).normalized() * 5.0
		Vorm.bx(v, roundi(q.x), 11 + roundi(q.y), roundi(q.z), 1, 1, 1, Palet.ROZE[2 if i % 3 else 1])
	return v

static func cipres(p := {}) -> Array:
	var v: Array = []
	Vorm.loof(v, 0, 15, 0, 3.4, 15.0, 3.4, Palet.NAALD, {"zaad": p.get("zaad", 1), "ruw": 0.25})
	return v

## Een wit huisje in de verte.
static func huisje(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 12)
	var h: int = p.get("h", 12)
	Vorm.bx(v, 0, 0, 0, b, h, b, p.get("k", WIT[0]))
	Vorm.verf(v, 0, b, h - 1, h, 0, b, Palet.DAKPAN[1])
	for y: int in [4, 9]: if y < h - 3:
		for a in range(2, b - 2, 4):
			Vorm.verf(v, b - 1, b - 1, y, y + 2, a, a + 1, Palet.ZEE[4])
			Vorm.verf(v, a, a + 1, y, y + 2, b - 1, b - 1, Palet.ZEE[4])
	return v

## Een waslijn op het dak, langs z.
static func was(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 27, 1, 15, 1, Palet.HOUT[4])
	for z in 28: Vorm.bx(v, 0, 14 - roundi(sin(z / 27.0 * PI) * 2.0), z, 1, 1, 1, WIT[0])
	for q: Array in [[4, Palet.ROOD[1]], [8, Palet.ROOD[1]], [14, Palet.BLAUW[2]], [21, Palet.GEEL[1]]]:
		Vorm.bx(v, 0, 6, q[0], 1, 6, 2, q[1])
		Vorm.bx(v, 0, 6, int(q[0]) + 2, 1, 2, 1, q[1])
	return v
