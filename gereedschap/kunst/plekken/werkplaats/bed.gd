# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Je eigen bed (docs/VERHAAL-3.md, hoofdstukje 5): Baba schuurde de oude verfkast, en er zit een rond raampje in. Erboven hangt een leeg bord. En het bed van dichtbij, zo breed als het beeld:
## de nis, met een groot en een heel klein kussen, en los daarvan de deken, want jij en Stip liggen ertussen. Dat zet spel/plekken/werkplaats/bed.gd in elkaar.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const KAST := Vector2i(158, 176)           ## op dezelfde plek als de verfkast
const VAK := [138, 119, 180, 172]
const RUIT := Vector2(159, 139)            ## het midden van het ronde raampje ...
const RUIT_R := 8.4
const BORD := [137, 71, 174, 103]         ## het lege hout: links, boven, rechts, onder. Hij hangt voor het bord van de rivier, en voor geen letter van de borden eromheen
const BORDVOET := Vector2i(159, 176)
const HOUT_VERS: Array = R.HOUT

## stand: "dicht" (het raampje is donker), "licht" (er brandt binnen iets), "kier", "open" (je ziet het bed).
static func kast(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new()
	var l: int = VAK[0]
	var t: int = VAK[1]
	var r: int = VAK[2]
	var o: int = VAK[3]
	var nerf := func(basis: int) -> Callable: return func(x: int, y: int) -> int: return basis + (1 if Ruis.punt(x / 2, y / 11, 8) < 0.12 else 0)
	for x: int in [l + 1, r - 5]: v.blok(x, o, x + 4, o + 4, HOUT_VERS, 5)
	v.vh([[l + 1, t - 11], [r - 1, t - 11], [r + 1, t], [l - 1, t]], HOUT_VERS, 1)
	v.blok(l, t, r, o, HOUT_VERS, nerf.call(2))
	v.blok(l - 1, t - 1, r + 1, t + 3, R.TEAL, 2)                              # een randje van de oude verf bleef zitten
	v.blok(l - 1, o - 3, r + 1, o, R.TEAL, 3)
	if stand == "open": _binnen(v, l + 3, t + 5, r - 3, o - 4)
	if stand in ["dicht", "licht"]:
		v.blok(l + 3, t + 5, r - 3, o - 4, HOUT_VERS, nerf.call(1))
		for x: int in [l + 12, l + 21, l + 30]: v.blok(x, t + 7, x + 1, o - 6, HOUT_VERS, 3, {"kant": false, "lijn": false})
		_raampje(v, RUIT.x, RUIT.y, RUIT_R, stand == "licht")
		v.ov(r - 7.5, t + 33, 2.2, 2.2, R.GOUD, 1, {"bol": true})
	elif stand == "kier":
		v.blok(l + 3, t + 5, r - 3, o - 4, R.IJZER, 6, {"kant": false, "lijn": false})
		v.blok(r - 9, t + 6, r - 3, o - 4, R.KOPER, 4, {"kant": false, "lijn": false})      # een streep licht van binnen
		v.vh([[l + 3, t + 5], [r - 9, t + 7], [r - 9, o - 1], [l + 3, o - 4]], HOUT_VERS, nerf.call(1))
		_raampje(v, RUIT.x - 3.0, RUIT.y + 0.6, RUIT_R - 1.4, true)
		v.ov(r - 12, t + 34, 1.8, 2.2, R.GOUD, 1, {"bol": true})
	else:
		v.vh([[l + 3, t + 4], [l - 11, t + 11], [l - 11, o + 5], [l + 3, o - 3]], HOUT_VERS, 1)      # het deurtje staat open, naar ons toe
		_raampje(v, l - 4.0, t + 23.0, 5.0, false, 0.62)
	v.omlijn(6)
	var pl := v.plaat(KAST, Kamer.licht)
	return pl if not stand in ["licht", "kier"] else _gloed(pl, RUIT - Vector2(KAST), 24.0)

static func _raampje(v: Vel, x: float, y: float, s: float, licht: bool, smal := 1.0) -> void:
	v.ov(x, y, s * smal, s, R.TEAL, 3)
	v.ov(x, y, (s - 2.0) * smal, s - 2.0, R.IJZER, 5, {"kant": false, "lijn": false})
	for i in range(-int(s), int(s) + 1): for j in range(-int(s), int(s) + 1):
		if Vector2(i / smal, j).length() > s - 2.4: continue
		if licht: v.kleur(int(x) + i, int(y) + j, Palet.LICHT if Vector2(i - 1, j + 1).length() < 2.6 else Palet.LICHT_D)
	v.blok(x - 0.5, y - s + 1.0, x + 0.5, y + s - 1.0, R.TEAL, 3, {"kant": false, "lijn": false})
	v.blok(x - (s - 1.0) * smal, y - 0.5, x + (s - 1.0) * smal, y + 0.5, R.TEAL, 3, {"kant": false, "lijn": false})

## Door het open deurtje zie je een kussen en een stukje deken, in warm licht.
static func _binnen(v: Vel, l: int, t: int, r: int, o: int) -> void:
	v.blok(l, t, r, o, R.KERS, 6, {"kant": false, "lijn": false})
	v.ov((l + r) * 0.5, t + 10, 13, 9, R.KERS, 4, {"kant": false, "lijn": false})
	v.blok(l, o - 20, r, o, R.STEEN, 2, {"kant": false, "lijn": false})
	v.blok(l + 3, o - 27, l + 21, o - 17, R.STEEN, 1, {"rond": 4.0})
	v.blok(l + 24, o - 23, l + 33, o - 17, R.ROOD, 2, {"rond": 3.0})
	v.vh([[l, o - 15], [l + 9, o - 17], [l + 20, o - 14], [r, o - 16], [r, o], [l, o]], R.BLAUW, func(x: int, y: int) -> int: return 2 + (x / 6 + y / 6) % 2, {"kant": false})

## Een zachte gloed om een punt heen (vanaf het voetpunt).
static func _gloed(pl: Art.Plaat, m: Vector2, ver: float) -> Art.Plaat:
	var rand := ceili(maxf(ver * 0.5, maxf(ver - minf(m.x - pl.dx, pl.dx + pl.img.get_width() - m.x), ver - minf(m.y - pl.dy, pl.dy + pl.img.get_height() - m.y))))      # zo ruim dat je nergens een rand ziet
	var img := Image.create_empty(pl.img.get_width() + rand * 2, pl.img.get_height() + rand * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(rand, rand))
	for y in img.get_height(): for x in img.get_width():
		var a := snappedf(0.42 * (1.0 - Vector2(x + pl.dx - rand + 0.5, y + pl.dy - rand + 0.5).distance_to(m) / ver) + (0.03 if (x + y) & 1 else -0.03), 0.1)
		if a > 0.0: img.set_pixel(x, y, img.get_pixel(x, y).blend(Color(Palet.LICHT_D, a)))
	return Art.Plaat.new(img, pl.dx - rand, pl.dy - rand)

## Het bord boven je bed: leeg hout in een lijst van touw, aan de kast vast met twee latjes. licht: het geeft licht (het kind schilderde het).
static func bord(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var l: int = BORD[0]
	var t: int = BORD[1]
	var r: int = BORD[2]
	var o: int = BORD[3]
	for x: int in [l + 5, r - 9]: v.blok(x, o, x + 4, o + 8, HOUT_VERS, 4)
	v.blok(l - 3, t - 3, r + 3, o + 3, HOUT_VERS, 2, {"rond": 2.0})
	for q: Array in [[l - 1, t - 1], [r + 1, t - 1], [l - 1, o + 1], [r + 1, o + 1]]: v.ov(q[0], q[1], 2.0, 2.0, R.TEAL, 2, {"bol": true})
	v.omlijn(6)
	for y in range(t - 1, o + 1): for x in range(l - 1, r + 1):
		if x < l or x >= r or y < t or y >= o: v.zet(x, y, R.BORD, 6 if y < t or x >= r else 3)
		else: v.kleur(x, y, Palet.HOUT[6])
	var pl := v.plaat(BORDVOET, Kamer.licht)
	if Kamer.nacht:                                                            # vers hout: ook in het donker zie je dat dit bord nieuw is
		for y in pl.img.get_height(): for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.0: pl.img.set_pixel(x, y, Color(c.r * 0.80, c.g * 0.76, c.b * 0.86, c.a))
	return pl if not p.get("licht", false) else preload("fornuis.gd").schijn(pl, Rect2(Vector2(l - 3, t - 3) - Vector2(BORDVOET), Vector2(r - l + 6, o - t + 6)), -999)

# ------------------------------------------------------------------ van dichtbij

const NIS := Rect2(20, 48, 230, 196)       ## de opening van het bed
static func _bij_het_lampje(x: int, y: int) -> float: return 0.2 + 3.4 * clampf(Vector2((x - 135.0) * 0.8, y - 96.0).length() / 130.0 - 0.18, 0.0, 1.0)

## Je kijkt door het deurtje naar binnen: planken, een groot kussen en een heel klein kussen. Voetpunt: links boven, op rij 30.
static func nis(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var in_nis := func(x: float, y: float) -> float:                           # hoe ver binnen de opening: een ronde bovenkant
		var m := NIS.get_center().x
		if y < NIS.position.y + 60.0: return 60.0 - Vector2(maxf(0.0, absf(x - m) - NIS.size.x * 0.5 + 60.0), NIS.position.y + 60.0 - y).length()
		return NIS.size.x * 0.5 - absf(x - m)
	for y in range(30, 250): for x in 270:
		var d: float = in_nis.call(x + 0.5, y + 0.5)
		if d <= 0.0:                                                           # het hout van de kast, met een randje oude verf om de opening
			if d > -5.0: v.zet(x, y, R.TEAL, 1 if d > -1.4 else 3 if d < -4.0 else 2)
			else: v.zet(x, y, HOUT_VERS, 4 if posmod(x, 34) == 0 else 3 if Ruis.punt(x / 2, y / 13, 5) < 0.12 else 2)
			continue
		var plank := posmod(y - 48, 26)
		v.zet(x, y, R.KERS, (4 if plank == 0 else 2 if plank == 1 else 3) + (1 if Ruis.punt(x / 15, y, 9) < 0.10 else 0) + (2 if d < 4.0 else 1 if d < 9.0 else 0))
	# een touwtje met vier lapjes in de kleuren van de verfpotten, en de haak waar het lantaarntje aan komt
	v.slinger([[38, 84], [90, 100], [135, 104], [180, 100], [232, 84]], 1.4, HOUT_VERS, 4, {"lijn": false})
	for q: Array in [[62, 93, R.ROOD], [96, 101, R.GOUD], [174, 101, R.BLAUW], [208, 93, R.TEAL]]: v.vh([[q[0] - 7, q[1]], [q[0] + 7, q[1]], [q[0], q[1] + 14]], q[2], 2)
	v.st([[135, 50], [135, 58]], 2.0, R.IJZER, 2)
	# het laken, en de twee kussens
	v.vh([[22, 196], [60, 188], [210, 188], [248, 196], [248, 250], [22, 250]], R.STEEN, 1, {"kant": false})
	v.vh([[52, 160], [60, 152], [98, 149], [138, 152], [146, 160], [150, 186], [144, 196], [98, 200], [54, 196], [48, 186]], R.STEEN, func(x: int, y: int) -> int: return 2 if posmod(x + y / 6, 14) < 3 else 0)
	v.vh([[176, 178], [181, 173], [201, 171], [220, 173], [225, 178], [227, 192], [222, 198], [201, 200], [180, 198], [174, 192]], R.ROOD, func(x: int, y: int) -> int: return 0 if (x / 4 + y / 4) % 2 else 2)
	return v.plaat(Vector2i(0, 30), _bij_het_lampje)

## Het hout van de kast boven en onder de nis: dan is er op elk scherm alleen maar kast. De bovenste helft is rij -120 tot 30, de onderste rij 250 tot 400, met twee laden.
static func hout(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	for y in 300: for x in 270:
		var hier := y - 120 if y < 150 else y + 100
		v.zet(x, y, HOUT_VERS, 4 if posmod(x, 34) == 0 else 3 if Ruis.punt(x / 2, floori(hier / 13.0), 5) < 0.12 else 2)
	for y in range(150, 155): for x in 270: if x > 15 and x < 255: v.zet(x, y, R.TEAL, 1 if y == 150 else 3 if y == 154 else 2)
	for l: int in [22, 142]:
		v.blok(l, 164, l + 106, 206, HOUT_VERS, func(x: int, y: int) -> int: return 2 if Ruis.punt(x / 11, y, 6) < 0.14 else 1, {"rond": 2.0})
		v.blok(l + 5, 169, l + 101, 201, HOUT_VERS, func(x: int, y: int) -> int: return 3 if Ruis.punt(x / 9, y, 4) < 0.14 else 2, {"rond": 1.0})
		v.ov(l + 53, 185, 4.4, 4.4, R.GOUD, 2, {"bol": true})
	return v.plaat(Vector2i.ZERO, func(x: int, y: int) -> float: return _bij_het_lampje(x, y - 120 if y < 150 else y + 100))

## De deken van lapjes, met een omgeslagen rand. Hij ligt over jullie heen. Voetpunt: hetzelfde als van de nis.
static func dek(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	const RIJEN := [R.BLAUW, R.GOUD, R.TEAL, R.ROOD, R.STEEN]
	for x in range(22, 249):
		var top := 205.0 + 3.0 * sin(x * 0.045) - 9.0 * exp(-pow((x - 98.0) / 34.0, 2.0)) - 5.0 * exp(-pow((x - 201.0) / 20.0, 2.0))
		for y in range(floori(top), 250):
			var af := y - top
			if af < 9.0: v.zet(x, y, R.STEEN, 0 if af < 2.0 else 1 if af < 7.5 else 3)
			else:
				var i := floori((x - 22) / 23.0)
				var j := floori((af - 9.0) / 19.0)
				var naad := posmod(x - 22, 23) == 0 or fposmod(af - 9.0, 19.0) < 1.0
				var rij: Array = RIJEN[posmod(i * 2 + j * 3, 5)]
				v.zet(x, y, rij, 4 if naad else 3 if (posmod(x - 22, 23) in [3, 11, 19] and int(af) % 6 == 0) else 2)
	return v.plaat(Vector2i(0, 30), _bij_het_lampje)

## Het lantaarntje van de krab: het hangt aan de haak. beeld 0 of 1 = het vlammetje. Voetpunt: het oog bovenaan.
static func lantaarntje(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	v.st([[30, 12], [30, 18]], 1.6, R.IJZER, 2)
	v.vh([[22, 22], [26, 17], [34, 17], [38, 22]], R.KOPER, 2)
	v.blok(23, 22, 37, 39, R.IJZER, 4)
	for y in range(23, 38): for x in range(24, 36): v.kleur(x, y, Palet.LICHT if Vector2(x - 29.5, (y - 31.0) * 0.7).length() < (3.2 if p.get("beeld", 0) == 0 else 4.0) else Palet.LICHT_D)
	v.blok(29.5, 22, 30.5, 39, R.IJZER, 3, {"kant": false, "lijn": false})
	v.blok(21, 38, 39, 41, R.KOPER, 3)
	v.omlijn(6)
	return _gloed(v.plaat(Vector2i(30, 12), func(_x: int, _y: int) -> float: return 1.0), Vector2(0, 19), 40.0)

## De veer van de meeuw, op het kleine kussen. Voetpunt: zijn puntje onderaan.
static func veer(_p := {}) -> Art.Plaat:
	var v := Vel.new(40, 40)
	v.vh([[12, 32], [13, 24], [18, 14], [26, 7], [29, 8], [27, 17], [21, 26], [14, 32]], R.STEEN, 0)
	v.st([[11, 34], [16, 25], [27, 9]], 1.0, R.STEEN, 4, {"kant": false, "lijn": false})
	for q: Array in [[24, 11], [21, 19], [17, 25]]: v.st([[q[0], q[1]], [q[0] + 4, q[1] - 1]], 0.9, R.STEEN, 3, {"kant": false, "lijn": false, "op": true})
	v.omlijn(5)
	return v.plaat(Vector2i(11, 34), func(_x: int, _y: int) -> float: return 0.6)
