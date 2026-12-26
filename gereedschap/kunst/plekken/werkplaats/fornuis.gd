# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het fornuis, de ketel die erop staat, en het bordje erboven. Alles is van voren getekend, op zijn plek in de kamer.
##   Fornuis.fornuis({"aan": true, "beeld": 0})      Fornuis.ketel({"doet": "fluit0"})      Fornuis.bord({"licht": true})
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

const VOET := Vector2i(27, 196)            ## het fornuis staat op deze pixel
const PLAAT := 148                         ## hier begint de voorkant; daarboven zie je op de kookplaat
const KETEL := Vector2i(30, 145)           ## hier staat de ketel
const BORD := [19, 70, 45, 98]             ## het lege hout: links, boven, rechts, onder
const BORDVOET := Vector2i(32, 98)
const RUIT := Rect2(13, 158, 20, 17)       ## het ruitje van de vuurdeur

## aan: het vuur brandt; beeld 0 of 1 = de vlammen. na: het vuur is uit en de blokken gloeien nog (de nacht van verhaal 3).
static func fornuis(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	# poten, romp en kookplaat
	for q: Array in [[[7, 186], [13, 186], [11, 191], [12, 196], [6, 196], [8, 191]], [[40, 186], [46, 186], [45, 191], [47, 196], [41, 196], [42, 191]]]: v.vh(q, R.IJZER, 4)
	v.blok(5, PLAAT, 48, 189, R.IJZER, 3, {"rond": 2.0})
	v.vh([[7, 139], [46, 139], [50, PLAAT], [3, PLAAT]], R.IJZER, 1)
	v.blok(3, PLAAT, 50, PLAAT + 4, R.IJZER, 2, {"rond": 1.0})
	v.st([[4, PLAAT + 3.4], [49, PLAAT + 3.4]], 1.0, R.GOUD, 3, {"kant": false, "lijn": false})
	v.ov(30, 144, 12, 2.6, R.IJZER, 4, {"kant": false, "lijn": false})
	v.ov(30, 144, 9.4, 1.8, R.IJZER, 5, {"kant": false, "lijn": false})
	# de vuurdeur met een ruitje, en rechts de knoppen en de la
	v.blok(9, 154, 37, 181, R.IJZER, 3, {"rond": 4.0})
	v.blok(11, 156, 35, 179, R.IJZER, 4, {"rond": 3.0, "lijn": false, "kant": false})
	v.blok(RUIT.position.x - 1, RUIT.position.y - 1, RUIT.end.x + 1, RUIT.end.y + 1, R.GOUD, 3, {"rond": 4.0})
	if p.get("na", false): _gloeit_na(v, k)
	else: _vuur(v, aan, k)
	v.st([[36, 164], [36, 172]], 2.6, R.GOUD, 2, {"lijn": true})
	for y: int in [158, 166, 174]: v.ov(43, y, 2.4, 2.4, R.GOUD, 2, {"bol": true})
	v.blok(10, 183, 42, 187, R.IJZER, 4, {"rond": 1.0, "kant": false})
	v.blok(22, 184, 30, 186, R.GOUD, 3, {"lijn": false, "kant": false})
	v.omlijn(6)
	var pl := v.plaat(VOET, Kamer.licht)
	return _gloed(pl, k) if aan else pl

## De pijp hoort bij de kamer: die beweegt nooit.
static func pijp(v: Vel) -> void:
	v.blok(4, 0, 14, 143, R.IJZER, func(x: int, _y: int) -> int: return [6, 3, 3, 2, 1, 1, 2, 3, 4, 6][x - 4], {"kant": false, "lijn": false})
	for y: int in [34, 84, 128]: v.blok(3, y, 15, y + 5, R.IJZER, func(x: int, q: int) -> int: return 6 if q in [y, y + 4] or x in [3, 14] else [3, 3, 2, 2, 1, 1, 0, 1, 2, 3][x - 4], {"kant": false, "lijn": false})

## En boven het beeld, op een doek van `hoog` rijen.
static func pijp_boven(v: Vel, hoog: int) -> void:
	v.blok(4, 0, 14, hoog, R.IJZER, func(x: int, _y: int) -> int: return [6, 3, 3, 2, 1, 1, 2, 3, 4, 6][x - 4], {"kant": false, "lijn": false})
	var y := hoog - 16
	v.blok(3, y, 15, y + 5, R.IJZER, func(x: int, q: int) -> int: return 6 if q in [y, y + 4] or x in [3, 14] else [3, 3, 2, 2, 1, 1, 0, 1, 2, 3][x - 4], {"kant": false, "lijn": false})

## Achter het ruitje: as en een paar houtblokken, of een vuur.
static func _vuur(v: Vel, aan: bool, k: int) -> void:
	var m := RUIT.get_center()
	for y in range(int(RUIT.position.y), int(RUIT.end.y)):
		for x in range(int(RUIT.position.x), int(RUIT.end.x)):
			var d := (Vector2(x + 0.5, y + 0.5) - m).abs() - RUIT.size * 0.5 + Vector2(3, 3)
			if minf(d.x, d.y) > 0.0 and d.length() > 3.0: continue
			if not aan:
				v.zet(x, y, R.IJZER, 6 if y < RUIT.end.y - 4 else 5)
				continue
			var hoog := RUIT.end.y - y
			var vlam: float = [6, 9, 13, 10, 7, 11, 14, 9, 6, 8][posmod(int((x - RUIT.position.x) / 2.0) + k * 3, 10)] + (1.0 if (x + k) % 2 else 0.0)
			v.kleur(x, y, Color("#FFF6C8") if hoog < vlam * 0.42 else Palet.LICHT_D if hoog < vlam * 0.72 else Palet.VUUR if hoog < vlam else Color("#C8553E") if hoog < vlam + 3 else Color("#7C3640"))
	if not aan:
		v.st([[16, 172.5], [26, 170.5]], 3.0, R.HOUT, 5, {"lijn": false})
		v.st([[20, 173.5], [30, 172.5]], 3.0, R.HOUT, 4, {"lijn": false})
	for x: int in [19, 26]: for y in range(int(RUIT.position.y), int(RUIT.end.y)): v.zet(x, y, R.IJZER, 4)      # de spijlen

## Rode kooltjes onder een laagje as; bij beeld 1 gloeien er een paar feller.
static func _gloeit_na(v: Vel, k: int) -> void:
	var m := RUIT.get_center()
	for y in range(int(RUIT.position.y), int(RUIT.end.y)):
		for x in range(int(RUIT.position.x), int(RUIT.end.x)):
			var d := (Vector2(x + 0.5, y + 0.5) - m).abs() - RUIT.size * 0.5 + Vector2(3, 3)
			if minf(d.x, d.y) > 0.0 and d.length() > 3.0: continue
			var hoog := RUIT.end.y - y - 1.0
			var top: float = [4, 5, 7, 8, 8, 7, 6, 7, 6, 4][clampi(int((x - RUIT.position.x) / 2.0), 0, 9)]
			if hoog > top: v.kleur(x, y, Color("#7C3640") if hoog < top + 3 + k else Color("#542E35") if hoog < top + 6 + k else Color("#402530"))
			else:
				var kool := posmod(x * 3 + y * 5 + (x / 4) * 7, 11)
				v.kleur(x, y, Color("#542E35") if hoog >= top and kool % 3 else Palet.VUUR if kool in [0, 4] or k == 1 and kool == 7 else Palet.LICHT_D if kool == 8 and hoog < top * 0.6 else Color("#E5824A") if kool in [2, 5, 9] else Color("#C8553E"))
	for x: int in [19, 26]: for y in range(int(RUIT.position.y), int(RUIT.end.y)): v.zet(x, y, R.IJZER, 4)

## Het vuur schijnt op de romp, en op de vloer ervoor.
static func _gloed(pl: Art.Plaat, k: int) -> Art.Plaat:
	const RUIM := 26
	var img := Image.create_empty(pl.img.get_width() + RUIM * 2, pl.img.get_height() + 22, false, Image.FORMAT_RGBA8)
	var hoek := Vector2(VOET) + Vector2(pl.dx - RUIM, pl.dy)
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x + 0.5, y + 0.5) + hoek
			if q.y < Kamer.voet(q.x) + 6.0 or q.x < 0.0: continue
			var a := 0.46 * (1.0 - Vector2((q.x - 26.0) / (46.0 + k * 2.0), (q.y - 194.0) / 22.0).length())
			a = snappedf(a + (0.03 if (x + y) & 1 else -0.03), 0.08)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(RUIM, 0))
	for y in range(int(150 - hoek.y), int(188 - hoek.y)):
		for x in range(int(6 - hoek.x), int(48 - hoek.x)):
			var c := img.get_pixel(x, y)
			var af: float = (Vector2(x + 0.5, y + 0.5) + hoek - RUIT.get_center()).length() + [0.0, 1.5, 2.0, 0.5][(x & 1) + (y & 1) * 2] + k
			if c.a < 1.0 or c.r > 0.75 or af > 25.0: continue
			img.set_pixel(x, y, c.lerp(Palet.VUUR, 0.36 if af < 14.0 else 0.24 if af < 18.0 else 0.12))
	return Art.Plaat.new(img, pl.dx - RUIM, pl.dy)

## Het bordje boven het fornuis: het hangt aan twee kettinkjes aan een stang. licht: het geeft licht (het kind schreef het).
static func bord(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var l: int = BORD[0]
	var t: int = BORD[1]
	var r: int = BORD[2]
	var o: int = BORD[3]
	v.blok(12, 58, 50, 61, R.IJZER, 2)
	v.ov(50.5, 59.5, 2.4, 2.4, R.GOUD, 2, {"bol": true})
	for x: int in [23, 40]: for y in range(61, t - 3): v.zet(x + (1 if y / 2 % 2 else 0), y, R.GOUD, 4 if y % 2 else 2)
	v.blok(l - 4, t - 4, r + 4, o + 4, R.KOPER, 3, {"rond": 2.0})
	v.blok(l - 2, t - 2, r + 2, o + 2, R.KOPER, 4, {"lijn": false, "kant": false})
	for q: Array in [[l - 3, t - 3], [r + 1, t - 3], [l - 3, o + 1], [r + 1, o + 1]]: v.blok(q[0], q[1], q[0] + 2, q[1] + 2, R.GOUD, 1, {"lijn": false, "kant": false})
	v.omlijn(6)
	for y in range(t - 1, o + 1):
		for x in range(l - 1, r + 1):
			if x < l or x >= r or y < t or y >= o: v.zet(x, y, R.BORD, 6 if y < t or x >= r else 3)
			else: v.kleur(x, y, Palet.HOUT[6])
	var pl := v.plaat(BORDVOET, Kamer.licht)
	return pl if not p.get("licht", false) else schijn(pl, Rect2(Vector2(l - 4, t - 4) - Vector2(BORDVOET), Vector2(r - l + 8, o - t + 8)), 15 - BORDVOET.x)

## Een zachte gloed om `vak` heen (vanaf het voetpunt), maar niet links van `vanaf`: daar loopt de pijp.
static func schijn(pl: Art.Plaat, vak: Rect2, vanaf: int, ver := 13.0) -> Art.Plaat:
	var rand := ceili(ver)
	var img := Image.create_empty(pl.img.get_width() + rand * 2, pl.img.get_height() + rand * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x + pl.dx - rand + 0.5, y + pl.dy - rand + 0.5)
			if q.x < vanaf: continue
			var a := snappedf(0.62 * (1.0 - q.distance_to(q.clamp(vak.position, vak.end)) / ver) + (0.03 if (x + y) & 1 else -0.03), 0.11)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(rand, rand))
	return Art.Plaat.new(img, pl.dx - rand, pl.dy - rand)

## De koperen ketel. doet: "" staat stil, "rammel0" en "rammel1" hij is leeg en wipt, "fluit0" en "fluit1" er komt stoom uit de tuit.
static func ketel(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "")
	var wip := 1 if doet.begins_with("rammel") else 0
	var v := Vel.new()
	var x := float(KETEL.x)
	var y := float(KETEL.y)
	# het hengsel, de tuit en de buik
	v.slinger([[x - 10, y - 18], [x - 9, y - 28], [x, y - 33], [x + 9, y - 28], [x + 10, y - 18]], 2.2, R.KOPER, 3)
	v.slinger([[x - 5, y - 31.6], [x, y - 33], [x + 5, y - 31.6]], 3.6, R.HOUT, 4)
	v.vh([[x + 9, y - 9], [x + 15, y - 14], [x + 16, y - 20], [x + 20.5, y - 20], [x + 20, y - 11], [x + 12, y - 3]], R.KOPER, 1)
	v.vh([[x - 12, y - 3], [x - 14, y - 8], [x - 12, y - 15], [x - 7, y - 19], [x + 7, y - 19], [x + 12, y - 15], [x + 14, y - 8], [x + 12, y - 3], [x + 9, y], [x - 9, y]], R.KOPER, 2, {"bol": true})
	v.st([[x - 12.4, y - 5.5], [x, y - 4.2], [x + 12.4, y - 5.5]], 1.0, R.KOPER, 4, {"kant": false, "op": true})
	# het deksel wipt op als hij rammelt
	v.ov(x, y - 19 - wip * 3, 7.4, 2.6, R.KOPER, 1)
	v.ov(x, y - 22.4 - wip * 3, 2.0, 2.0, R.GOUD, 2, {"bol": true})
	v.blok(x + 4, y - 14, x + 7, y - 9, R.KOPER, 0, {"rond": 1.0, "lijn": false, "kant": false})
	v.omlijn(6)
	var pl := v.plaat(KETEL, Kamer.licht)
	if wip == 1: pl = _kantel(pl, -0.12 if doet.ends_with("0") else 0.12)
	return _stoom(pl, 1 if doet.ends_with("1") else 0) if doet.begins_with("fluit") else pl

## Schuif elke rij een stukje: hij wipt op een kant.
static func _kantel(pl: Art.Plaat, scheef: float) -> Art.Plaat:
	var b := pl.img.get_width()
	var h := pl.img.get_height()
	var uit := Image.create_empty(b + 12, h + 2, false, Image.FORMAT_RGBA8)
	for y in h: uit.blit_rect(pl.img, Rect2i(0, y, b, 1), Vector2i(6 + roundi((y + pl.dy) * scheef), y))
	return Art.Plaat.new(uit, pl.dx - 6, pl.dy - 1)

## Wolkjes stoom uit de tuit, steeds groter, met een lichte rand: ze zijn te zien op de muur en voor het raam.
static func _stoom(pl: Art.Plaat, k: int) -> Art.Plaat:
	const RUIM := 26
	var img := Image.create_empty(pl.img.get_width() + 24, pl.img.get_height() + RUIM, false, Image.FORMAT_RGBA8)
	var bollen: Array = [[[21, -24, 2.2], [25, -30, 3.0], [28, -29, 2.2], [23, -38, 3.8], [27, -37, 2.8], [30, -47, 3.0], [28, -48, 2.4]],
		[[22, -26, 2.4], [26, -33, 3.2], [23, -34, 2.4], [28, -42, 4.0], [24, -42, 2.8], [26, -52, 2.6]]][k]
	for rand in 2:
		for q: Array in bollen:
			var m := Vector2(q[0], q[1])
			var r: float = q[2] + (1.0 if rand == 0 else 0.0)
			for y in range(floori(m.y - r), ceili(m.y + r) + 1): for x in range(floori(m.x - r), ceili(m.x + r) + 1):
				var w := Vector2i(x - pl.dx, y - pl.dy + RUIM)
				if Vector2(x, y).distance_to(m) > r or not Rect2i(Vector2i.ZERO, img.get_size()).has_point(w): continue
				img.set_pixelv(w, Color("#BFB3D2") if rand == 0 else Color("#E3DBE8") if (Vector2(x, y) - m).dot(Vector2(-0.6, 0.8)) > r * 0.45 else Color("#FFFDF6"))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, RUIM))
	return Art.Plaat.new(img, pl.dx, pl.dy - RUIM)
