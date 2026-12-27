# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de laatste nacht (verhaal 7, hoofdstukje 35) op de kade bij komt: vlaggetjes en lampionnen, achtentwintig bootjes, een trommel, een kist vol slingers, en licht op een lege muur. Alles staat in
## een eigen vel, dingen7, en is al nachtkleurig: de verhalen ervoor merken er niets van.
##   slingers7({})                   de paal op de hoek, en twee lijnen vanaf het dak van de poort: een met vlaggetjes, een voor de lampionnen. Voetpunt: linksboven in beeld
##   lampion7({"kleur": 0, "lang": false})      een lampion; voetpunt: waar hij aan de lijn hangt
##   vlootje7({"wie": "baa"})        een bootje met zijn letter op het zeil. Zijn lantaarn hangt laag aan de achterkant: boven een letter zou hij een lichtje zijn
##   vlootglans7({})                 het licht van alle lantaarns op het water
##   muurlicht7({"beeld": -1})       het licht van de lamp op de lege muur, met twee kleine schaduwen: jij en Stip; beeld 0 en 1: ze dansen
##   toren7({"beeld": 0})            in het hoogste raam zwaait de wachter (0 1 2), en in het zomerraam zitten er twee aan de thee
##   trommel7({"stand": "rust"})     de trommel (die van de dieren) op een krukje; "tok" = het vel veert
##   slingerkist7({"beeld": 0})      de kist van het bootje van Saad, vol slingers
## En voor de schaduwdans van dichtbij (spel/plekken/kade/schaduwdans.gd):
##   dansmuur7({})  danslicht7({})  dansvloer7({})  dansslinger7({})
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Nacht5 := preload("nacht5.gd")
const Nacht6 := preload("nacht6.gd")
const Dakstad := preload("res://plekken/dak/stad.gd")
const Tuinstad := preload("res://plekken/tuinhuis/stad.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

const PAAL := Vector2i(264, 246)                ## de paal op de hoek van de kade
const PAALTOP := 40
const VLAGLIJN := [[108, 60], [150, 64], [196, 62], [236, 51], [264, 40]]
const LAMPLIJN := [[108, 64], [146, 71], [190, 70], [232, 61], [264, 50]]
const MUURLIJN := [[52, 88], [38, 102], [18, 114], [-4, 120]]      ## van het dak van de poort langs de muur, boven het licht
const LAMPIONNEN := [[126, 68, 1, 0], [149, 71, 0, 1], [172, 71, 2, 0], [197, 69, 3, 0], [221, 64, 1, 0], [243, 58, 0, 0]]      ## x, y, kleur, lang
const VLAG := [Color("#F7A08C"), Color("#FFE08A"), Color("#9FE0C8"), Color("#A9C8FF"), Color("#F9BFD6")]
const ZEIL := [Color("#FFF3CC"), Color("#FFE6A8"), Color("#F5CE84")]
const INKT := Color("#33244F")
const MUUR := Vector2i(29, 171)                 ## het midden van het licht op de stadsmuur
const TROMMEL := Vector2i(42, 262)
const KIST := Vector2i(146, 204)

## Van dag naar nacht, met warm licht van de lijn erboven.
static func _n(v: Vel, voet: Vector2i, lampen: Array, straal := 60.0, sterk := 0.9) -> Art.Plaat: return Nacht5._vel(v, voet, lampen, straal, sterk)

# ------------------------------------------------------------------ slingers en lampionnen

static func _punten(lijn: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Variant in Vel.vloeiend(lijn): p.append(Vector2(q[0], q[1]))
	return p

## Vlaggetjes aan een lijn: driehoekjes, om en om van kleur. `los` = zoveel kunstpixels tussen twee.
static func _vlaggetjes(img: Image, lijn: Array, los := 11.0, groot := 7) -> void:
	var p := _punten(lijn)
	var over := los * 0.6
	var nr := 0
	for i in p.size() - 1:
		var s := p[i].distance_to(p[i + 1])
		while over <= s:
			var m := (p[i].lerp(p[i + 1], over / s)).round()
			var k: Color = VLAG[nr % VLAG.size()]
			for y in range(0, groot + 1):
				var half := roundi((groot * 0.5) * (1.0 - y / float(groot + 1)))
				for x in range(-half, half + 1):
					var q := Vector2i(m) + Vector2i(x, y + 1)
					if not Rect2i(Vector2i.ZERO, img.get_size()).has_point(q): continue
					var c := k if y < groot - 1 and absi(x) < half else k.darkened(0.22)
					if y == 0: c = k.lightened(0.25)
					img.set_pixelv(q, Color(c.r * 0.80, c.g * 0.76, c.b * 0.86))
			nr += 1
			over += los
		over -= s

static func slingers7(_p := {}) -> Art.Plaat:
	var v := Vel.new(276, 300)
	v.st([[PAAL.x, PAAL.y], [PAAL.x, PAALTOP]], 3.6, R.HOUT, 2)
	v.ov(PAAL.x, PAALTOP - 3, 3.6, 3.6, R.OKER, 1)
	for l: Array in [VLAGLIJN, LAMPLIJN, MUURLIJN]: v.slinger(l, 1.2, R.RIET, 4, {"lijn": false, "kant": false})
	var pl := _n(v, Vector2i.ZERO, LAMPIONNEN.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1] + 8)), 30.0, 0.9)
	var img := Image.create_empty(270, 300, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy))
	_vlaggetjes(img, VLAGLIJN)
	_vlaggetjes(img, MUURLIJN, 11.0, 7)
	return Art.Plaat.new(img, 0, 0)

## Een ronde, of een lange met ribbels. Altijd aan.
static func lampion7(p := {}) -> Art.Plaat:
	if not p.get("lang", false): return Nacht5.lampion5({"kleur": p.get("kleur", 0)})
	var k: Color = Nacht5.KLEUREN[p.get("kleur", 0)]
	var v := Vel.new(40, 44)
	v.st([[20, 4], [20, 7]], 1.0, R.IJZER, 5)
	v.blok(17, 7, 23, 9, R.HOUT, 5, {})
	for y in range(9, 26): for x in range(14, 26):
		var half := 4.6 + (0.9 if posmod(y, 4) < 2 else 0.0)
		if absf(x + 0.5 - 20.0) > half: continue
		var c := k if posmod(y, 4) < 2 else k.darkened(0.14)
		if absf(x + 0.5 - 20.0) < 2.4 and y in range(12, 23): c = Palet.LICHT
		v.kleur(x, y, c)
	v.blok(17, 26, 23, 28, R.HOUT, 5, {})
	v.st([[20, 28], [20, 32]], 1.0, R.KORAAL, 3, {"lijn": false})
	return Nacht5._gloed(v.plaat(Vector2i(20, 4), func(_x: int, _y: int) -> float: return 3.0), Rect2(-4, 6, 8, 15), 9, k)

# ------------------------------------------------------------------ achtentwintig bootjes

const NIEUW := {
	"saad": [".......gg.", "....g.g..g", "g...gggggg", "g...g.....", "g...g.....", ".ggg......"],
	"taa_dik": ["..g....", "..g....", "..g....", "..g.gg.", "..gg..g", "ggggggg"],
	"dhaa_dik": ["..g....", "..g..L.", "..g....", "..g.gg.", "..gg..g", "ggggggg"],
	"daad": [".......L..", "..........", ".......gg.", "....g.g..g", "g...gggggg", "g...g.....", "g...g.....", ".ggg......"],
}
## Zes rijen, van ver weg naar dichtbij: [y, x van rechts, naar links]. Links van x 182 staat de meerpaal ervoor: die is zelf een letter.
const RIJEN := [[112, [248, 233, 218, 203, 188]], [128, [255, 240, 225, 210, 195]], [145, [250, 234, 218, 202]], [161, [255, 239, 223, 207, 191]], [178, [250, 234, 218, 202, 186]], [195, [255, 239, 223, 207]]]
static func vloot() -> Array:
	var uit: Array = []
	for r: Array in RIJEN: for x: int in r[1]: uit.append([x, r[0]])
	return uit
## Alle achtentwintig, in de volgorde van het alfabet: je leest ze van rechts naar links.
const ALFABET := ["alif", "baa", "taa", "thaa", "djiem", "haa_dik", "chaa", "daal", "dhaal", "raa", "zaaj", "sien", "sjien", "saad", "daad", "taa_dik", "dhaa_dik", "ajn", "ghajn", "faa", "qaaf", "kaaf", "laam", "miem", "noen", "haa", "waaw", "jaa"]

static func rijen_van(wie: String) -> Array:
	for bron: Dictionary in [NIEUW, Nacht6.MINI, Nacht5.MINI, Dakstad.MINI, Tuinstad.KLEIN]: if bron.has(wie): return bron[wie]
	return []

static func vlootje7(p := {}) -> Art.Plaat:
	var rijen: Array = rijen_van(p.get("wie", "baa"))
	const M := Vector2i(14, 26)                                # midden op de waterlijn
	var img := Image.create_empty(29, 30, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: img.set_pixel(M.x + x, M.y + y, k)
	# het zeil: bol, licht van binnen, en breed genoeg voor elke letter. Elk vierde bootje heeft een andere kleur
	var tint: Color = [Color("#FFFFFF"), Color("#FFE9DC"), Color("#FFFFFF"), Color("#EAF6E8")][ALFABET.find(p.get("wie", "baa")) % 4]
	for y in range(-20, -5):
		var u := (y + 20) / 14.0
		var van := -4 - int(3.4 * sqrt(minf(1.0, u * 1.6)))
		var tot := 5 + int(sin(u * PI * 0.9) * 2.6)
		for x in range(van, tot + 1):
			var rand := x == van or x == tot or y == -20 or y == -6
			zet.call(x, y, Color("#8E6B86") if rand else (ZEIL[0] if x > 1 and y < -13 else ZEIL[2] if y > -9 or x < van + 2 else ZEIL[1]) * tint)
	for y in range(-23, -20): zet.call(0, y, Color("#6E5878"))
	for q: Vector2i in [Vector2i(1, -23), Vector2i(2, -23), Vector2i(1, -22)]: zet.call(q.x, q.y, VLAG[ALFABET.find(p.get("wie", "baa")) % VLAG.size()])      # een wimpel
	for y in range(-5, -4): zet.call(0, y, Color("#5B4668"))
	# de romp
	for y in range(-4, 1):
		var half := 9 - (y + 4) / 2 - (1 if y == 0 else 0)
		for x in range(-half, half + 1): zet.call(x, y, Color("#C98A78") if y == -4 else Color("#8D5A68") if y < -1 else Color("#5A3F60"))
	# de letter: donker op het lichte zeil
	var b: int = rijen[0].length()
	var hoek := Vector2i(-(b / 2), -13 - rijen.size() / 2)
	for j in rijen.size(): for i in b: if rijen[j][i] != ".": zet.call(hoek.x + i, hoek.y + j, INKT)
	# de lantaarn, laag aan de achterkant
	for q: Vector2i in [Vector2i(10, -6), Vector2i(10, -7), Vector2i(9, -6), Vector2i(11, -6), Vector2i(10, -5)]: zet.call(q.x, q.y, Palet.LICHT if q == Vector2i(10, -6) else Palet.LICHT_D)
	return Art.Plaat.new(img, -M.x, -M.y)

## Onder elk bootje een streepje goud op het water. `waar` = de voetpunten.
static func vlootglans7(p := {}) -> Art.Plaat:
	var img := Image.create_empty(130, 110, false, Image.FORMAT_RGBA8)
	const O := Vector2i(140, 88)
	for q: Array in p.get("waar", []):
		for y in range(1, 9): for x in range(-9, 10):
			if Ruis.punt(floori((x + q[0] + Ruis.heel(y + q[1], 1, 3) % 5) / 4.0), y + q[1], 7) < 0.45: continue
			var a := snappedf(0.46 * (1.0 - y / 9.0) * (1.0 - absf(x) / 12.0), 0.1)
			var w := Vector2i(q[0] + x, q[1] + y) - O
			if a > 0.0 and Rect2i(Vector2i.ZERO, img.get_size()).has_point(w) and img.get_pixelv(w).a < a: img.set_pixelv(w, Color(Palet.LICHT_D, a))
	return Art.Plaat.new(img, 0, 0)

# ------------------------------------------------------------------ de lege muur

static func _van_het_spel(pad: String) -> Image: return Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../../spel/" + pad))
static func _uit_vel(pad: String, naam: String) -> Art.Plaat:
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../spel/" + pad + ".json")))["platen"][naam]
	return Art.Plaat.new(_van_het_spel(pad + ".png").get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])), q["dx"], q["dy"])

const DANSERS := [["jij", 18, 17, 0.34], ["stip", 42, 17, 0.32]]      ## wie, waar op de muur, hoe laag, hoe groot
static func muurlicht7(p := {}) -> Art.Plaat:
	var beeld: int = p.get("beeld", -1)
	var img := Image.create_empty(58, 100, false, Image.FORMAT_RGBA8)
	const O := Vector2i(0, 120)
	for y in 100: for x in 57:
		var q := Vector2(x + 0.5 - MUUR.x, (y + O.y) - (MUUR.y - 0.5 * (x - MUUR.x)))      # recht op de muur
		var d := Vector2(q.x / 30.0, q.y / 29.0).length()
		var a := floorf(0.95 * clampf((1.06 - d) * 2.6, 0.0, 1.0) * 6.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 6.0
		if a > 0.0: img.set_pixel(x, y, Color(Color("#FFE9B4").lerp(Color("#F7C879"), clampf(d, 0.0, 1.0)), minf(a, 0.9)))
	for i in DANSERS.size():
		var w: Array = DANSERS[i]
		var pl := _uit_vel("beeld/figuren20", "schaduw/%s#%d" % [w[0], maxi(beeld, 0)])
		var s: float = w[3]
		var hup := 0 if beeld < 0 else (3 if (beeld + i) % 2 == 0 else 0)
		for y in range(floori(pl.dy * s), ceili((pl.dy + pl.img.get_height()) * s)): for x in range(floori(pl.dx * s), ceili((pl.dx + pl.img.get_width()) * s)):
			var vol := 0
			for sy in 3: for sx in 3:
				var u := Vector2i(floori((x + (sx + 0.5) / 3.0) / s) - pl.dx, floori((y + (sy + 0.5) / 3.0) / s) - pl.dy)
				if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(u) and pl.img.get_pixelv(u).a > 0.5: vol += 1
			if vol < 5: continue
			var hier := Vector2i(w[1] + x, MUUR.y + w[2] + y - hup - roundi(0.5 * (w[1] + x - MUUR.x)) - O.y)
			if Rect2i(0, 0, 57, 100).has_point(hier) and img.get_pixelv(hier).a > 0.3: img.set_pixelv(hier, Color("#5A4470"))
	return Art.Plaat.new(img, O.x, O.y)

# ------------------------------------------------------------------ in de toren

static func toren7(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(41, 70, false, Image.FORMAT_RGBA8)
	const M := Vector2i(20, 64)                                # het voetpunt van de toren
	for w: Array in [[57, 13.0], [33, 10.0]]:
		for y in 70: for x in 41:
			var a := snappedf(0.6 * (1.0 - Vector2(x - M.x - 1, y - M.y + w[0]).length() / w[1]) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, maxf(a, img.get_pixel(x, y).a)))
	var teken := func(rijen: Array, hoog: int) -> void:
		for j in rijen.size(): for i in rijen[j].length():
			var c: String = rijen[j][i]
			if c != ".": img.set_pixel(M.x + 1 - rijen[j].length() / 2 + i, M.y - hoog - rijen.size() / 2 + j, {"r": Color("#8A8FB8"), "l": Palet.LICHT, "d": Palet.LICHT_D, "g": Color("#5E8F62"), "G": Color("#3F6B52"), "w": Color("#FFFFFF"), "z": Color("#3A2B4E"), "b": Color("#6A7FC8"), "p": Color("#8E88A8")}[c])
	# de wachter: een groene kop met witte wenkbrauwen, een rond schild, en een poot die heel langzaam gaat
	teken.call([
		["rrrrrrrrrrr", "rllllllllgr", "rllgggllggr", "rlgwgwgllGr", "rlgzgzglGGr", "rllgggllGlr", "rlGGGGGGGlr", "rGGgGgGGllr", "rrrrrrrrrrr"],
		["rrrrrrrrrgg", "rllllllllgg", "rllgggllgGr", "rlgwgwgllGr", "rlgzgzglGGr", "rllgggllGlr", "rlGGGGGGGlr", "rGGgGgGGllr", "rrrrrrrrrrr"],
		["rrrrrrrrrrr", "rlllllllllr", "rllgggllllr", "rlgwgwgllgg", "rlgzgzglGGg", "rllgggllGlr", "rlGGGGGGGlr", "rGGgGgGGllr", "rrrrrrrrrrr"]][k], 57)
	# het zomerraam: een schild en een sjaal, met een kopje ertussen
	teken.call(["rrrrrrrrrrr", "rllllllplpr", "rlggllllppr", "rGggllllppr", "rGGlwwllbbr", "rGGlwwlbbbr", "rGGGllllpbr", "rrrrrrrrrrr"] if k != 1 else
		["rrrrrrrrrrr", "rllllllplpr", "rlggllllppr", "rGggwwllppr", "rGGlwwllbbr", "rGGlllllbbr", "rGGGlllbpbr", "rrrrrrrrrrr"], 33)
	return Art.Plaat.new(img, -M.x, -M.y)

# ------------------------------------------------------------------ op de kade

static func trommel7(p := {}) -> Art.Plaat:
	const HOOG := 17                                           # zo hoog is het krukje
	var v := Vel.new(80, 60)
	var m := Vector2(40, 50)
	for q: Array in [[-17, -14], [17, 14], [0, 0]]: v.st([[m.x + q[1], m.y - HOOG + 4], [m.x + q[0] * 1.15, m.y + (2 if q[0] == 0 else 0)]], 4.0, R.HOUT, 4)
	v.ov(m.x, m.y - HOOG + 1, 25, 5.4, R.HOUT, 2)
	v.ov(m.x, m.y - HOOG - 1, 25, 5.0, R.HOUT, 1)
	v.omlijn(6)
	var kruk := v.plaat(Vector2i(m), func(_x: int, _y: int) -> float: return 1.0)
	var bron: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../spel/beeld/dieren/trommel.json")))
	var naam := "trommel/%s/0" % ("tokA" if p.get("stand", "rust") == "tok" else "rust")
	var q: Dictionary = bron["platen"][naam]
	var tr := _van_het_spel("beeld/dieren/trommel.png").get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
	var img := Image.create_empty(90, 90, false, Image.FORMAT_RGBA8)
	const M := Vector2i(45, 80)
	img.blend_rect(kruk.img, Rect2i(Vector2i.ZERO, kruk.img.get_size()), M + Vector2i(kruk.dx, kruk.dy))
	img.blend_rect(tr, Rect2i(Vector2i.ZERO, tr.get_size()), M + Vector2i(q["dx"], q["dy"] - HOOG))
	var r := img.get_used_rect()
	return Nacht5._nacht(Art.Plaat.new(img.get_region(r), r.position.x - M.x, r.position.y - M.y), [Vector2(0, -78)], 96.0, 1.0)

static func slingerkist7(p := {}) -> Art.Plaat:
	var wip: int = p.get("beeld", 0)
	var v := Vel.new(80, 70)
	var m := Vector2(40, 58)
	v.vh([[m.x - 20, m.y - 20], [m.x + 20, m.y - 20], [m.x + 17, m.y - 35], [m.x - 17, m.y - 35]], R.HOUT, 4)      # het deksel, open naar achteren
	v.st([[m.x - 18, m.y - 27], [m.x + 18, m.y - 27]], 2.0, R.IJZER, 4, {"op": true})
	for q: Array in [[-13, -21, 5.6], [-4, -23, 6.4], [6, -22, 6.0], [14, -20, 5.0]]: v.ov(m.x + q[0], m.y + q[1] - (2 if wip and int(q[0]) % 2 else 0), q[2], q[2], [R.KORAAL, R.OKER, R.PETROL, R.WIT][absi(int(q[0])) % 4], 2, {"bol": true})
	v.blok(m.x - 20, m.y - 20, m.x + 20, m.y, R.HOUT, func(x: int, y: int) -> int: return 3 + (1 if posmod(y - int(m.y), 7) == 0 else 0) + (1 if x < m.x - 14 else 0), {"rond": 1.0})
	for x: int in [-13, 13]: v.blok(m.x + x - 2, m.y - 20, m.x + x + 2, m.y, R.IJZER, 3, {})
	v.omlijn(6)
	var pl := _n(v, Vector2i(m), [Vector2(0, -50)], 74.0, 1.0)
	var img := Image.create_empty(90, 90, false, Image.FORMAT_RGBA8)
	const M := Vector2i(45, 76)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), M + Vector2i(pl.dx, pl.dy))
	_vlaggetjes(img, [[M.x - 12, M.y - 21], [M.x - 22, M.y - 16 - wip], [M.x - 27, M.y - 5], [M.x - 24, M.y - 1]], 9.0, 6)      # er hangt er een overheen
	_vlaggetjes(img, [[M.x + 4, M.y - 22], [M.x + 10, M.y - 15 + wip], [M.x + 21, M.y - 15], [M.x + 27, M.y - 4]], 9.0, 6)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - M.x, r.position.y - M.y)

# ------------------------------------------------------------------ de schaduwdans, van dichtbij

## Een stuk van de muur dat naar alle kanten doorloopt: grote, gladde stenen, bij nacht.
static func dansmuur7(_p := {}) -> Art.Plaat:
	const S := [Color("#6F76A6"), Color("#666C9C"), Color("#5E6493"), Color("#50557F")]
	var img := Image.create_empty(90, 60, false, Image.FORMAT_RGBA8)
	for y in 60: for x in 90:
		var rij := y / 15
		var u := posmod(x + (15 if rij % 2 else 0), 30)
		var steen := Ruis.heel(posmod(x + (15 if rij % 2 else 0), 90) / 30, rij, 5) % 3
		var k: Color = S[3] if y % 15 == 14 or u == 29 else S[0] if y % 15 == 0 and steen != 1 else S[[1, 2, 1][steen]]
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, 0, 0)

## Het licht van de lamp: een groot rond vlak, warm, met een rand van stipjes. Voetpunt: het midden.
static func danslicht7(_p := {}) -> Art.Plaat:
	const B := Vector2i(290, 236)
	var img := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	for y in B.y: for x in B.x:
		var d := ((Vector2(x + 0.5, y + 0.5) - Vector2(B) * 0.5) / Vector2(B) * 2.0).length()
		var a := floorf(clampf((1.0 - d) * 4.5, 0.0, 1.0) * 5.0 + [0.0, 0.5, 0.75, 0.25][(x % 2) + 2 * (y % 2)]) / 5.0
		if a > 0.0: img.set_pixel(x, y, Color(Color("#FFE6AE") if d < 0.52 + (0.03 if (x + y) % 2 else 0.0) else Color("#FBD694") if d < 0.8 + (0.03 if (x + y) % 2 else 0.0) else Color("#EDBB78"), minf(a, 0.88)))
	return Art.Plaat.new(img, -B.x / 2, -B.y / 2)

## De kade onder de muur: een strook, die naar opzij doorloopt. Voetpunt: linksboven, op de lijn waar de muur ophoudt.
static func dansvloer7(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(90, 130, false, Image.FORMAT_RGBA8)
	for y in 130: for x in 90:
		var rij := 0 if y < 9 else 1 if y < 24 else 2 if y < 46 else 3 if y < 76 else 4
		var tot: int = [9, 24, 46, 76, 130][rij]
		var breed: int = [30, 45, 45, 90, 90][rij]
		var u := posmod(x + rij * 13, breed)
		var k := Color("#5B5F8E") if (Ruis.heel(posmod(x + rij * 13, 90) / breed, rij, 8) % 2) else Color("#545886")
		if y < 2: k = Color("#3D3F69")
		elif y == tot - 1 or u == 0: k = Color("#454970")
		elif y == (0 if rij == 0 else [9, 24, 46, 76][rij - 1]): k = Color("#676BA0")
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, 0, 0)

## Een slinger met vlaggetjes over de hele breedte. Voetpunt: linksboven.
static func dansslinger7(_p := {}) -> Art.Plaat:
	const LIJN := [[-6, 4], [60, 21], [135, 27], [210, 21], [276, 4]]
	var img := Image.create_empty(270, 44, false, Image.FORMAT_RGBA8)
	var pt := _punten(LIJN)
	for i in pt.size() - 1:
		for s in 24:
			var q := Vector2i(pt[i].lerp(pt[i + 1], s / 24.0).round())
			if Rect2i(0, 0, 270, 44).has_point(q): img.set_pixelv(q, Color("#4A3A5C"))
	_vlaggetjes(img, LIJN, 15.0, 10)
	return Art.Plaat.new(img, 0, 0)
