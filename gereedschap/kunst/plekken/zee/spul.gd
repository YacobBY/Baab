# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los op zee is.
##   haven({"ver": 0, "zwaait": 0})      de haven die achterblijft: ver 0 = dichtbij, met Baba op de muur (hij zwaait met zijn lap: 0 en 1), 1 = kleiner, 2 = heel ver    voetpunt M.HAVEN
##   torenvoet({"beeld": 0})             ver weg de voet van de toren; de rest zit in een grijze wolk die een beetje schuift (0 en 1)      M.VOET
##   kring({"beeld": 0})                 een kringetje op het water, 0 tot 3
##   touw({"strak": 0, "kaal": false})   van de boeg naar de walvis: 0 = slap in het water, 1 en 2 = strak, het trilt. Het bordje hangt eraan, met "licht"       M.BOOT
##   oogbord({"licht": false})           een bord van licht op het water, naast het oog
##   nestkaart({"licht": false})         het kaartje van Qamar: het hangt aan een touwtje over de rand van de boot      M.BOOT
##   lichtkrans()                        zachte gloed om het nest
##   vlokje({"soort": 0})                een los wolkje, 0 tot 2: zo rollen de wolken weg, een voor een
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Verte := preload("res://plekken/dak/toren.gd")
const R := preload("res://plekken/zee/rijen.gd")
const M := preload("res://plekken/zee/maten.gd")

const TOUWBORD := Rect2i(24, -35, 40, 36)      ## vanaf de kiel van de boot
const TOUWHOUT := Rect2i(28, -32, 32, 30)
const OOGBORD := Rect2i(-29, -20, 58, 40)      ## vanaf zijn midden
const OOGHOUT := Rect2i(-24, -15, 48, 30)

static func licht(_x: int, _y: int) -> float: return 1.0

static func haven(p := {}) -> Art.Plaat:
	var ver: int = p.get("ver", 0)
	var f: float = [1.0, 0.6, 0.3][ver]
	var v := Vel.new(120, 80)
	var o := Vector2(50, 60)
	var q := func(x: float, y: float) -> Array: return [o.x + x * f, o.y + y * f]
	var huis := func(x0: float, x1: float, hoog: float, rij: Array, koepel: bool) -> void:
		v.vh([q.call(x0, 0), q.call(x0, -hoog), q.call(x1, -hoog), q.call(x1, 0)], rij, 2)
		if koepel: v.ov(o.x + (x0 + x1) / 2 * f, o.y - hoog * f, (x1 - x0) * 0.42 * f, 6.0 * f, R.PETROL, 3)
		if ver < 2: for i in 2: v.blok(o.x + (x0 + 3 + i * 6) * f, o.y - (hoog - 4) * f, o.x + (x0 + 6 + i * 6) * f, o.y - (hoog - 9) * f, R.DIEP, 3, {"lijn": false, "kant": false})
	huis.call(-34, -20, 21, R.BLOK, false)
	huis.call(-22, -8, 29, R.KALK, true)
	huis.call(-10, 4, 20, R.OKER, false)
	huis.call(2, 16, 25, R.KALK, false)
	huis.call(14, 26, 17, R.KLAP, false)
	v.vh([q.call(-38, 0), q.call(-38, -9), q.call(34, -9), q.call(34, 0)], R.BLOK, func(x: int, y: int) -> int: return 3 + (1 if (x + y * 3) % 7 == 0 else 0))
	v.vh([q.call(-5, 0), q.call(-5, -7), q.call(0, -10), q.call(5, -7), q.call(5, 0)], R.DIEP, 4)      # de zeepoort, open
	v.omlijn(6)
	if ver == 0:                                              # Baba op de muur, met zijn lap omhoog
		var b := Vector2i(o) + Vector2i(24, -10)
		v.stempel(b.x - 3, b.y - 11, [".b.b..", ".bbbb.", ".boob.", ".bnnb.", ".sssb.", "bsssb.", "bsss..", ".sss..", ".sss..", ".b.b.."] if p.get("zwaait", 0) == 0 else [".b.b..", ".bbbb.", ".boob.", ".bnnbb", ".sss.b", "bsss..", "bsss..", ".sss..", ".sss..", ".b.b.."],
			{"b": Color("#9A6748"), "o": Color("#3E2F38"), "n": Color("#E9CBA2"), "s": Color("#4F9FA6")})
		var lap := [["..ww", ".www", ".ww."], ["w...", "www.", ".ww."]][p.get("zwaait", 0)] as Array
		v.stempel(b.x + 1, b.y - 13 if p.get("zwaait", 0) == 0 else b.y - 12, lap, {"w": Color("#FFFDF2")})
	if ver > 0:                                               # nevel ervoor: verder weg is bleker
		return _bleek(v.plaat(Vector2i(o), licht), [0.0, 0.28, 0.5][ver])
	return v.plaat(Vector2i(o), licht)

static func _bleek(pl: Art.Plaat, deel: float) -> Art.Plaat:
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.0: pl.img.set_pixel(x, y, c.lerp(Color("#CDE8F0"), deel))
	return pl

## Bollen tegen elkaar, met een lichte bovenkant: een wolk. bollen = [[x, y, straal], ...]; plat = onder deze rij is er niets.
static func _wolk(v: Vel, bollen: Array, plat: int, rij: Array, toon := 1) -> void:
	for q: Array in bollen:
		for y in range(int(q[1] - q[2]), mini(plat, int(q[1] + q[2]) + 1)): for x in range(int(q[0] - q[2]), int(q[0] + q[2]) + 1):
			var beste := -9.0
			var op := 0.0
			for w: Array in bollen:
				var d: float = 1.0 - Vector2(x + 0.5 - w[0], (y + 0.5 - w[1]) * 1.12).length() / w[2]
				if d > beste: beste = d; op = (w[1] - y) / w[2] + 0.35 * (x - w[0]) / w[2]
			if beste < 0.0: continue
			var t := toon + (0 if op > 0.25 else 1 if op > -0.35 else 2)
			if y > plat - 3: t = toon + 2
			v.zet(x, y, rij, t)

static func torenvoet(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(150, 90)
	var o := Vector2i(84, 80)
	var t := Verte.toren({"raam": "leeg"})
	for y in range(-26, 1): for x in range(-14, 14):
		var q := Vector2i(x - t.dx, y - t.dy)
		if Rect2i(Vector2i.ZERO, t.img.get_size()).has_point(q) and t.img.get_pixelv(q).a > 0.5: v.kleur(o.x + x, o.y + y - 3, t.img.get_pixelv(q))
	v.ov(o.x, o.y - 1, 20, 4, R.ROTS, 3, {"lijn": false})
	# een lange lage bank tot buiten beeld, en geen losse wolk op een steel: dat leek op een ontploffing
	var s := k * 2
	_wolk(v, [[o.x - 62 + s, o.y - 20, 8], [o.x - 48 + s, o.y - 24, 12], [o.x - 30 + s, o.y - 27, 14], [o.x - 10 + s, o.y - 29, 15], [o.x + 10 + s, o.y - 31, 16], [o.x + 28 + s, o.y - 28, 15], [o.x + 46 + s, o.y - 30, 16]], o.y - 13, R.GRIJS, 0)
	_wolk(v, [[o.x - 52 - s, o.y - 13, 6], [o.x - 40 - s, o.y - 14, 8], [o.x - 26 - s, o.y - 13, 7]], o.y - 8, R.GRIJS, 1)
	_wolk(v, [[o.x + 22 - s, o.y - 13, 7], [o.x + 36 - s, o.y - 14, 9], [o.x + 52 - s, o.y - 13, 9]], o.y - 7, R.GRIJS, 1)
	return v.plaat(o, licht)

static func vlokje(p := {}) -> Art.Plaat:
	var v := Vel.new(150, 90)
	var o := Vector2i(75, 70)
	var vorm: Array = [[[-34, -12, 14], [-14, -22, 20], [12, -25, 23], [35, -14, 15], [0, -10, 16]], [[-26, -10, 12], [-6, -19, 19], [18, -13, 15], [4, -8, 12]], [[-18, -9, 11], [2, -14, 15], [20, -8, 10]]][p.get("soort", 0)]
	_wolk(v, vorm.map(func(q: Array) -> Array: return [o.x + q[0], o.y + q[1], q[2]]), o.y, R.VACHT, 0)
	return v.plaat(o, licht)

static func kring(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(64, 24, false, Image.FORMAT_RGBA8)
	for y in 24: for x in 64:
		var d := Vector2((x - 31.5) / 2.7, y - 11.5).length()
		for r: float in [2.0 + k * 2.6, -4.0 + k * 2.6]: if r > 0.0 and absf(d - r) < 0.55 and (k < 3 or (x / 3) % 2 == 0): img.set_pixel(x, y, Color("#F6FFFC"))
	return Art.Plaat.new(img, -32, -12)

static func touw(p := {}) -> Art.Plaat:
	var k: int = p.get("strak", 0)
	var kaal: bool = p.get("kaal", false)                       # in de wolken en bij de rots hangt er geen bordje meer aan
	var v := Vel.new(200, 130)
	var o := Vector2i(40, 90)
	var langs := func(q: Array) -> Array: return [o.x + q[0], o.y + q[1]]
	# langs de rand van de boot, om de boeg, en dan naar de walvis (zijn anker `touw`)
	v.slinger([[22, -37], [36, -40 + (3 if k == 0 else 0)], [52, -41 + (2 if k == 0 else 0)], [67, -46]].map(langs), 3.0, R.RIET, _streng)
	v.slinger(([[67, -46], [70, -26], [76, -10], [84, -3], [92, -2]] if k == 0 else [[67, -46], [75, -32 + (k - 1) * 2], [84, -17 - (k - 1) * 2], [92, -2]]).map(langs), 3.2, R.RIET, _streng)
	v.ov(o.x + 67, o.y - 46, 3.4, 3.4, R.OKER, 4)
	var b := TOUWBORD
	if not kaal:
		for x: int in [b.position.x + 7, b.end.x - 8]: v.st([[o.x + x, o.y + b.position.y + 2], [o.x + x, o.y - 39]], 1.4, R.RIET, 4, {"lijn": false})
		v.blok(o.x + b.position.x, o.y + b.position.y, o.x + b.end.x, o.y + b.end.y, R.OKER if p.get("licht", false) else R.HOUT, 1 if p.get("licht", false) else 2, {"rond": 3.0})
	v.omlijn(7)
	var h := TOUWHOUT
	if not kaal: for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(o.x + x, o.y + y, R.BORD[4])
	return v.plaat(o, licht)
static func _streng(x: int, y: int) -> int: return 2 + (2 if posmod(x + y, 4) == 0 else 0)

const KAART := Rect2i(19, -53, 50, 40)         ## vanaf de kiel van de boot
const KAARTHOUT := Rect2i(23, -47, 42, 30)
static func nestkaart(p := {}) -> Art.Plaat:
	var v := Vel.new(200, 130)
	var o := Vector2i(40, 90)
	var b := KAART
	for x: int in [b.position.x + 7, b.end.x - 8]: v.st([[o.x + x, o.y + b.position.y + 2], [o.x + b.get_center().x + 10, o.y + b.position.y - 9]], 1.4, R.RIET, 4, {"lijn": false})
	v.blok(o.x + b.position.x, o.y + b.position.y, o.x + b.end.x, o.y + b.end.y, R.OKER if p.get("licht", false) else R.RIET, 0 if p.get("licht", false) else 2, {"rond": 3.0})
	v.omlijn(7)
	var h := KAARTHOUT
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(o.x + x, o.y + y, R.BORD[4])
	return v.plaat(o, licht)

## Een bord van licht, plat op het water: donker van binnen, zodat de letters erop te lezen zijn, met een rand die gloeit.
static func oogbord(p := {}) -> Art.Plaat:
	var v := Vel.new(90, 70)
	var o := Vector2i(45, 35)
	var r := OOGBORD
	var fel: bool = p.get("licht", false)
	v.blok(o.x + r.position.x, o.y + r.position.y, o.x + r.end.x, o.y + r.end.y, R.DRUP, 0 if fel else 2, {"rond": 7.0})
	v.blok(o.x + r.position.x + 2, o.y + r.position.y + 2, o.x + r.end.x - 2, o.y + r.end.y - 2, R.DRUP, 1 if fel else 3, {"rond": 6.0, "lijn": false})
	var h := OOGHOUT
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(o.x + x, o.y + y, Color("#2A4A72"))
	for i in 5:
		var x := o.x - 26 + i * 11
		for k in 6: v.kleur(x + k, o.y + 23 + (i % 2) * 2, Color("#EAFBFF"))
	return v.plaat(o, licht)

static func lichtkrans(p := {}) -> Art.Plaat:
	var groei: float = [0.0, 2.0][p.get("beeld", 0)]
	var img := Image.create_empty(80, 60, false, Image.FORMAT_RGBA8)
	for y in 60: for x in 80:
		var d := Vector2((x - 39.5) / 1.25, y - 29.5).length()
		var a := 0.62 if d < 16.0 + groei else 0.38 if d < 22.0 + groei else 0.18 if d < 28.0 else 0.0
		if a > 0.0 and (d < 22.0 + groei or (x + y) % 2 == 0): img.set_pixel(x, y, Color(Palet.LICHT, a))
	return Art.Plaat.new(img, -40, -30)
