# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vuurtoren op zijn rots, plat getekend: hij staat ver weg. Wit met twee brede rode banden, een omloop en een lampenhuis van glas.
## Voetpunt van alles hier: het midden onder aan de toren.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")

const LIJF := 66                   ## zo hoog is de toren tot de omloop
const BREED := 64
const TOP := 100                   ## rijen boven het voetpunt
const LAMP := Vector2i(0, LIJF + 10)      ## het midden van de lamp boven het voetpunt
const RAAM := Vector2i(1, LIJF - 9)       ## het midden van het bovenste raam
const RAAM_LAGER := Vector2i(1, LIJF - 33)      ## en dat van het raam eronder: daar zit het schildpadje in verhaal 2

const ROOD := [Color("#F2A08D"), Color("#E5796A"), Color("#CB5F5B"), Color("#A84D54")]
const WIT := [Color("#FFFEFA"), Color("#FAF3E9"), Color("#E6DCD9"), Color("#C9BECA")]
const IJZER := [Color("#A7A3B8"), Color("#7F7A94"), Color("#5E5876")]

static func _half(y: float) -> float: return lerpf(12.0, 8.0, pow(y / LIJF, 0.85))

## De toon van een rond ding: u = -1 links .. 1 rechts. Het licht komt van rechts.
static func _rond(u: float) -> int: return 0 if u > 0.42 else (1 if u > -0.28 else (2 if u > -0.72 else 3))

static func toren(_p := {}) -> Art.Plaat:
	var t := Penseel.new(BREED, TOP + 4)
	var mx := BREED / 2
	var zet := func(x: int, y: int, k: Color) -> void: t._stip(mx + x, TOP - 1 - y, k)
	for y in LIJF:
		var h := _half(y)
		for x in range(-14, 14):
			var u := (x + 0.5) / h
			if absf(u) > 1.0: continue
			# de banden lopen rond: aan de zijkanten een pixel lager dan in het midden
			var rand := int((y + (1.0 - sqrt(1.0 - u * u)) * 2.5) / (LIJF / 5.0))
			var rij: Array = ROOD if clampi(rand, 0, 4) in [1, 3] else WIT
			var k: Color = rij[_rond(u)]
			if rij == WIT and Ruis.vlek(x * 1.5 + 40, y, 7.0, 4) > 0.74: k = k.lerp(WIT[2], 0.35)
			zet.call(x, y, k)
	# de deur en een raampje halverwege
	for y in 11:
		for x in range(-1, 6): if y < 8 or absf(x - 2.0) < 3.4 - (y - 7) * 0.9: zet.call(x, y, Palet.BLAUW[5] if x == -1 or y > 8 else (Palet.BLAUW[4] if x < 4 else Palet.BLAUW[3]))
	for y in range(31, 37): for x in range(1, 5): zet.call(x, y, WIT[2] if y == 31 else Palet.GROT[4 if x < 3 else 3])
	# het bovenste raam: een witte lijst; wat erin zit is een los ding
	for y in range(RAAM.y - 5, RAAM.y + 6): for x in range(RAAM.x - 5, RAAM.x + 6): zet.call(x, y, WIT[0] if x > -3 else WIT[2])
	for y in range(RAAM.y - 3, RAAM.y + 5): for x in range(RAAM.x - 4, RAAM.x + 5): zet.call(x, y, Palet.GROT[5])
	# de omloop
	for y in 3: for x in range(-11 - y / 2, 11 + y / 2): zet.call(x, LIJF + y, [IJZER[2], WIT[1], WIT[0]][y] if x > -7 else [IJZER[2], WIT[2], WIT[1]][y])
	for x in range(-12, 12):
		if posmod(x, 4) == 0: for y in range(3, 7): zet.call(x, LIJF + y, IJZER[1 if x < 4 else 0])
		zet.call(x, LIJF + 7, IJZER[1 if x < 4 else 0])
	# het lampenhuis: hier alleen de stijlen en het dak; het glas is een los ding
	for y in range(3, 17): for x in range(-7, 7): zet.call(x, LIJF + y, Palet.GROT[4])
	for y in 7:
		var h: float = [9.6, 9.6, 7.6, 5.8, 4.2, 2.8, 1.6][y]
		for x in range(-10, 10): if absf(x + 0.5) < h: zet.call(x, LIJF + 17 + y, ROOD[_rond((x + 0.5) / h)] if y > 0 else ROOD[3])
	for y in 3: for x in range(-1, 1): zet.call(x, LIJF + 24 + y, Palet.GEEL[2 if x == 0 else 3])
	for y in 4: zet.call(0, LIJF + 27 + y, IJZER[2])
	return Art.Plaat.new(t.klaar(), -mx, -TOP)

## De rots onder de toren: grote rustige vlakken, met een randje schuim. voor: de stenen die voor de deur langs liggen.
static func rots(p := {}) -> Art.Plaat:
	var t := Penseel.new(72, 30)
	var ps := func(l: Array) -> Array: return l.map(func(q): return [36 + q[0], 22 - q[1]])
	var r: Array = [Color("#E6D9CC"), Color("#D0C0B6"), Color("#B5A5A1"), Color("#968892"), Color("#776C7E")]
	if not p.get("voor", false):
		t.vh(ps.call([[-32, -1], [-29, 5], [-22, 7], [-17, 12], [-8, 12], [-2, 14], [9, 13], [15, 9], [22, 10], [27, 5], [31, -1]]), r, {"toon": 2})
		t.vh(ps.call([[-30, -1], [-26, 5], [-21, 6], [-17, -1]]), r, {"toon": 3})
		t.vh(ps.call([[14, -1], [17, 7], [22, 9], [26, 5], [29, -1]]), r, {"toon": 1})
	else:
		t.vh(ps.call([[-20, -1], [-17, 4], [-11, 6], [-6, 3], [-3, -1]]), r, {"toon": 2})
		t.vh(ps.call([[-6, -1], [-3, 4], [5, 5], [10, 2], [12, -1]]), r, {"toon": 1})
	var img := t.klaar()
	for x in 72:
		for y in range(23, 30): img.set_pixel(x, y, Color(0, 0, 0, 0))
		if not p.get("voor", false) or x < 5 or x > 67: continue
		if x % 9 not in [3, 4]: img.set_pixel(x, 23, Color(0.95, 1.0, 0.98, 0.9))
		if x % 7 < 4 and absi(x - 36) < 27: img.set_pixel(x + 1, 24, Color(r[4], 0.5))
		if x % 11 < 5 and absi(x - 36) < 22: img.set_pixel(x, 26, Color(r[4], 0.3))
	return Art.Plaat.new(img, -36, -20)

# ------------------------------------------------------------------ wat er in en om de toren beweegt

## Het glas van het lampenhuis, donker. aan: de lamp brandt, met een zachte straal naar beide kanten.
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var half := 118 if aan else 9
	var hoog := 24 if aan else 9
	var img := Image.create_empty(half * 2, hoog * 2, false, Image.FORMAT_RGBA8)
	if aan:
		for x in range(-half, half):
			for y in range(-hoog, hoog):
				var q := Vector2(x + 0.5, y + 0.5)
				var ver := absf(q.x) / half
				var breed := 3.0 + ver * 20.0
				var a := 0.0
				if absf(q.y) < breed: a = (0.60 if absf(q.y) < breed * 0.5 else 0.36) * pow(1.0 - ver, 1.4)
				a = maxf(a, 0.75 * (1.0 - q.length() / 19.0))
				a = snappedf(a + [-0.03, 0.01, 0.03, -0.01][(x & 1) + (y & 1) * 2], 0.08)
				if a > 0.0: img.set_pixel(x + half, y + hoog, Color(Palet.LICHT, minf(a, 0.9)))
	for x in range(-7, 7):
		for y in range(-7, 7):
			var stijl := x in [-7, -3, 2, 6]
			var k: Color
			if stijl: k = Palet.LICHT_D.lerp(WIT[1], 0.5) if aan else WIT[1 if x > 0 else 2]
			elif aan: k = Palet.LICHT if Vector2(x + 0.5, y + 0.5).length() < 4.6 else Palet.LICHT_D
			else:
				k = Palet.GROT[4] if y > -5 else Palet.GROT[3]
				if absf(x + 0.5) < 2.6 and absf(y + 0.5) < 4.5: k = Palet.GROT[2 if x > -1 else 3]        # de lens, dof
				if x in [3, 4] and y < 2 and x + y < 1: k = Palet.GROT[1]                                    # een streepje spiegeling
			if y == -7: k = IJZER[1]
			img.set_pixel(x + half, y + hoog, k)
	return Art.Plaat.new(img, -half, -hoog)

## De lichtjes die vannacht naar de toren vlogen: een wolkje dat zacht om de top draait. Acht beeldjes, rond.
const LICHTJES := 30
static func zwerm(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(64, 56, false, Image.FORMAT_RGBA8)
	var waar: Array = []
	for i in LICHTJES:
		var hoek := i * 2.39996                                           # de gulden hoek: overal even dicht
		var ver := sqrt((i + 1.5) / LICHTJES)
		var t := TAU * (k / 8.0 + Ruis.punt(i, 1, 7))
		waar.append(Vector2(32.0 + cos(hoek) * 24.0 * ver + cos(t) * 2.4, 27.0 + sin(hoek) * 18.0 * ver + sin(t * (1 if i & 1 else -1)) * 1.8))
	# een zachte gloed om het hele wolkje
	for y in 56:
		for x in 64:
			var a := 0.0
			for q: Vector2 in waar: a += 0.16 * maxf(0.0, 1.0 - (Vector2(x + 0.5, y + 0.5) - q).length() / 6.0)
			a = snappedf(minf(a, 0.40) + (0.02 if (x + y) & 1 else -0.02), 0.08)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT, a))
	for i in LICHTJES:
		var m := Vector2i(waar[i])
		var fel := posmod(k + Ruis.heel(i, 2, 7), 8)                       # 7 = even heel klein, 0 tot 2 = groot
		if fel < 7: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixelv(m + d, Palet.LICHT_D)
		if fel < 3: for d: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]: img.set_pixelv(m + d, Palet.VUUR)
		img.set_pixelv(m, Palet.LICHT)
	return Art.Plaat.new(img, -32, -27)

## Het schildpadje in het bovenste raam. 0 kijkt, 1 knippert, 2 zakt weg, 3 weg.
const SCHILDPAD := ["...ssss..", "..sSssSs.", ".gggSsSs.", "gggggsSss", "gogogSsss", "gogoggsss", "ggggg.sSs"]
static func schildpad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var beeld := SCHILDPAD.duplicate()
	if k == 1: beeld[4] = "gggggSsss"
	if k > 1: beeld = beeld.slice(0, 3) if k == 2 else ["."]
	return Teken.vel(beeld, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#B98F62"), "S": Color("#8A6549")}, -4, -beeld.size() + 1)

## Een raam lager, in verhaal 2: het smalle raampje van de toren is dan een echt raam, met het schildpadje erin. doet: "" (hij kijkt), "knipper", "duikt" (nog net te zien) of "leeg".
## Voetpunt: het midden van het raam.
static func schildpad_lager(p := {}) -> Art.Plaat:
	var beeld := SCHILDPAD.duplicate()
	match p.get("doet", ""):
		"knipper":
			beeld[4] = "gggggSsss"
			beeld[5] = "gggggSsss"
		"duikt": beeld = beeld.slice(0, 3)
		"leeg": beeld.clear()
	var img := Image.create_empty(11, 11, false, Image.FORMAT_RGBA8)
	for y in 11: for x in 11: img.set_pixel(x, y, WIT[0] if x > 2 else WIT[2])
	for y in range(1, 9): for x in range(1, 10): img.set_pixel(x, y, Palet.GROT[5])
	var kl := {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#B98F62"), "S": Color("#8A6549")}
	for j in beeld.size(): for i in 9: if beeld[j][i] != ".": img.set_pixel(1 + i, 9 - beeld.size() + j, kl[beeld[j][i]])
	return Art.Plaat.new(img, -5, -5)
