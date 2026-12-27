# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de avond van verhaal 6 (hoofdstukje 5) op het plein bij komt. Alles staat in een eigen vel, dingen6: het plein van verhaal 1 tot en met 5 merkt er niets van. Getekend zoals overdag; het spel legt
## er zelf de avond overheen, en wat licht geeft (Palet.LICHT) blijft helder.
##   fontein6({"stand": "droog"})      droog (een paar blaadjes op de bodem, en een kurk in de pijp) · gorgel 1 en 2 (de pijp trilt, er komt een druppel) · open: true = de kurk is eruit · vol: 0 tot 3, het
##                                     water loopt weer, en de druppels geven licht. De hoge straal zelf tekent het spelstuk (r.straal): hij komt uit PIJP
##   kurk6({})  ketel6({"vol": false})  kier6({"wie": "raam"})  poot6({"wie": "raam", "beeld": 0})
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vorm := preload("res://kern/vorm.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Bron := preload("res://plekken/plein/bron.gd")
const Huizen := preload("res://plekken/plein/huizen.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

const PIJP := 21.0                     ## zo hoog steekt de pijp boven de grond uit, in voxels
static func licht(_x: int, _y: int) -> float: return 1.0

static func fontein6(p := {}) -> Art.Plaat:
	var gorgel: int = p.get("gorgel", 0)
	var vol: int = p.get("vol", -1)
	var img: Image
	if vol >= 0:
		img = Bron.fontein({"beeld": vol}).img.duplicate()
		for y in Bron.H: for x in Bron.B: if img.get_pixel(x, y).is_equal_approx(Bron.WIT): img.set_pixel(x, y, Palet.LICHT)      # elke druppel geeft licht
		for i in 26:                                             # en er spatten er een paar op
			var a := i * 2.39996
			var r := 9.0 + 20.0 * Ruis.punt(i, 3, 5)
			var q := Vector2(Bron.VOET) + Vector2(cos(a) * r, sin(a) * r * 0.5 - 12.0 - 14.0 * fposmod(Ruis.punt(i, 5, 8) + vol * 0.25, 1.0))
			if img.get_pixelv(Vector2i(q)).a > 0.5: Bron._stip(img, q, Palet.LICHT if (i + vol) % 3 else Palet.LICHT_D)
	else:
		img = Image.create_empty(Bron.B, Bron.H, false, Image.FORMAT_RGBA8)
		Bron._plak(img, Art.bak(Bron._bak_steen()))
		for y in Bron.H: for x in Bron.B:                          # waar anders water staat zie je de bodem: droge steen, donker onder de rand
			var c := img.get_pixel(x, y)
			if not (c.a > 0.0 and c.g < 0.36 and c.r > 0.5 and c.b > 0.5): continue
			var s := y - Bron.VOET.y + 0.5 + 2.0 * Bron.WATER - 1.0
			var u := x - Bron.VOET.x + 0.5
			var q := Vector2((s + u / 2.0) / 2.0, (s - u / 2.0) / 2.0)
			img.set_pixel(x, y, Palet.ROTS[4] if s < -7.0 else Palet.ROTS[3] if q.length() > 6.6 or Ruis.punt(floori(q.x / 3.0), floori(q.y / 3.0), 7) < 0.25 else Palet.ROTS[2])
		for q: Array in [[-13, -10, 0], [9, -4, 1], [-4, -2, 0], [15, -13, 1]]: for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i(1, -1), Vector2i(2, -1)]:      # een paar dorre blaadjes
			img.set_pixelv(Bron.VOET + Vector2i(q[0], q[1]) + d, Palet.HOUT[2] if q[2] else Palet.HOUT[3])
		Bron._plak(img, Art.bak(Bron._zuil(), false))
		Bron._plak(img, Art.bak(Bron._schaal()))
	# de pijp, midden in de schaal, van koper
	if vol < 0:
		var v: Array = []
		var schuif: float = [0.0, 0.35, -0.35][gorgel]
		Vorm.cil(v, schuif, 15, schuif, 1.0, 5, Color("#C98A5E"))
		Vorm.cil(v, schuif, 20, schuif, 1.7, 1, Color("#E3A878"))
		if not p.get("open", false): Vorm.cil(v, schuif, 21, schuif, 1.1, 2 + (1 if gorgel == 1 else 0), Color("#D9B07C"))      # de kurk
		Bron._plak(img, Art.bak(v))
		if gorgel == 2 and p.get("open", false):
			for d: Vector2 in [Vector2(5, -3), Vector2(5, -2), Vector2(6, -2), Vector2(5, -1)]: Bron._stip(img, Bron._px(0.0, PIJP, 0.0) + d, Palet.WATER[0])
	return Art.Plaat.new(img, -Bron.VOET.x, -Bron.VOET.y)

static func kurk6(_p := {}) -> Art.Plaat:
	var v := Vel.new(20, 20)
	v.blok(6, 5, 14, 15, R.RIET, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(x, y, 3) < 0.2 else 0) + (1 if x < 9 else 0), {"rond": 1.5})
	v.ov(10, 5.6, 4.0, 1.6, R.RIET, 1, {})
	v.omlijn(6)
	return v.plaat(Vector2i(10, 15), licht)

## De koperen ketel van Baba, op de grond naast de fontein. vol: er staat water tot aan de rand, en er blinkt een druppel op.
static func ketel6(p := {}) -> Art.Plaat:
	const KOPER: Array = [Color("#FFF0D2"), Color("#FFD6A0"), Color("#F5B072"), Color("#DE8C54"), Color("#C06C46"), Color("#9C523E"), Color("#793F3A"), Color("#5B3135"), Color("#43262E"), Color("#301C26")]
	var v := Vel.new(60, 60)
	var m := Vector2(30, 50)
	v.slinger([[m.x - 11, m.y - 20], [m.x - 9, m.y - 33], [m.x + 9, m.y - 33], [m.x + 11, m.y - 20]], 2.4, R.HOUT, 4)
	v.vh([[m.x + 11, m.y - 9], [m.x + 22, m.y - 19], [m.x + 20, m.y - 22], [m.x + 9, m.y - 16]], KOPER, 3)
	v._vorm(Rect2(m.x - 14, m.y - 24, 28, 24), func(q: Vector2) -> bool: return q.y < m.y and ((q - Vector2(m.x, m.y - 10.0)) / Vector2(14, 13)).length() <= 1.0, KOPER, 3, {"bol": true})
	v.ov(m.x, m.y - 21, 9.0, 2.8, KOPER, 2, {})
	v.ov(m.x, m.y - 21, 7.0, 1.8, R.DRUP if p.get("vol", false) else KOPER, 2 if p.get("vol", false) else 8, {"kant": false, "lijn": false})
	v.omlijn(6)
	if p.get("vol", false):
		for q: Array in [[-5, -21], [3, -22], [12, -8], [-12, -12]]: v.kleur(int(m.x) + q[0], int(m.y) + q[1], Palet.LICHT)
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ licht achter de ramen

## wie: raam (het raam van Baba, dicht, met licht erachter), raam_open (de ruiten staan open), luik (het luik van de bakker op een kier: een warme streep) en luik_open.
static func kier6(p := {}) -> Art.Plaat:
	var wie: String = p.get("wie", "raam")
	var v: Array = []
	var muur: Array = []
	if wie.begins_with("raam"):
		var r := Huizen.RAAM
		var open := wie == "raam_open"
		for x in r.size.x: for y in r.size.y:
			var k: Color = Palet.LICHT_D if x < 3 or y > 10 or (x + y) % 7 == 0 else Palet.LICHT
			if not open and (x in [0, 6, 7, 13] or y in [0, 7, 13]): k = Huizen.WIT[0]
			v.append({"x": r.position.x + x, "y": r.position.y + y, "z": -1, "k": k})
		for x in range(r.position.x - 4, r.end.x + 4): for y in range(r.position.y - 4, r.end.y + 4): if not r.has_point(Vector2i(x, y)): muur.append({"x": x, "y": y, "z": 0})
		return Huizen._in_het_gat(v, muur, true)
	var l := Huizen.LUIK
	for x in l.size.x: for y in l.size.y:
		var hier := {"x": l.position.x + x, "y": l.position.y + y, "z": 0}
		if wie == "luik" and y > 3: hier["k"] = Palet.MINT[3] if y % 3 == 0 else Palet.MINT[2]
		elif y >= l.size.y - 2: hier["k"] = Palet.MINT[3] if y % 2 else Palet.MINT[2]
		else:                                                    # daarachter brandt de oven nog
			hier["z"] = -1
			hier["k"] = Palet.LICHT if y < 5 and x > 4 and x < 16 else Palet.LICHT_D
			if wie == "luik_open" and y in [5, 6] or wie == "luik_open" and y in [7, 8] and x % 6 in [1, 2, 3]: hier["k"] = Palet.HOUT[4]      # een plank met broden
		v.append(hier)
	muur = Huizen._luifel()
	for x in range(l.position.x - 4, l.end.x + 4): for y in range(l.position.y - 4, l.end.y + 6): if not l.has_point(Vector2i(x, y)): muur.append({"x": x, "y": y, "z": 0})
	for x in range(l.position.x - 1, l.end.x + 1): for y in [l.position.y - 1, l.end.y]: muur.append({"x": x, "y": y, "z": 1})
	return Huizen._in_het_gat(v, muur, false)

## De warme streep die uit het luik over de stenen valt. Doorzichtig. Voetpunt: de voet van de muur, onder het midden van het luik.
static func streep6(p := {}) -> Art.Plaat:
	const B := Vector2i(110, 74)
	var ver: float = p.get("ver", 0.7)
	var img := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	for y in B.y: for x in B.x:
		var q := Vector2(x + 0.5 - 62.0, y + 0.5 - 14.0)
		var weg := q.y - q.x * 0.5                                # van de muur af: naar linksonder
		var langs := q.x + weg * 0.9
		if weg < 0.0: continue
		var a := 0.62 * ver * (1.0 - weg / 56.0) * clampf((21.0 + weg * 0.28 - absf(langs)) / (4.0 + weg * 0.2), 0.0, 1.0)
		a = floorf(a * 8.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 8.0
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	return Art.Plaat.new(img, -62, -14)

# ------------------------------------------------------------------ wie voelt er of het regent

const VACHT := {"raam": [Color("#F0B47C"), Color("#DC9561"), Color("#FFF4E4")], "luik": [Color("#FFFDF4"), Color("#E4DCE4"), Color("#FFFDF4")], "dak": [Color("#C2C7D6"), Color("#A2A8BC"), Color("#FFD0CF")], "deur": [Color("#B98E70"), Color("#94704F"), Color("#F4DCC4")]}
## Een poot die naar buiten steekt, met de zool omhoog. wie: raam (rood), luik (de witte vleugel van Chaira), dak (grijs), deur (bruin). beeld 0 en 1: hij voelt. Voetpunt: waar hij uit het gat komt.
static func poot6(p := {}) -> Art.Plaat:
	var wie: String = p.get("wie", "raam")
	var k: Array = VACHT[wie]
	var rij: Array = [k[2], k[0].lightened(0.2), k[0], k[1], k[1].darkened(0.15), k[1].darkened(0.3), k[1].darkened(0.42), k[1].darkened(0.52), k[1].darkened(0.6), k[1].darkened(0.7)]
	var om: float = -1.0 if wie == "luik" else 1.0
	var op := 2.0 if p.get("beeld", 0) == 1 else 0.0
	var v := Vel.new(60, 40)
	var m := Vector2(30, 28)
	var hand := m + Vector2(om * 13.0, -4.0 - op)
	v.st([[m.x, m.y], [m.x + om * 7, m.y + 1 - op * 0.5], [hand.x, hand.y]], 6.4, rij, 2)
	if wie == "luik":
		for i in 3: v.ov(hand.x + om * (1.0 + i * 2.0), hand.y - 2.0 + i * 2.4, 4.6, 2.2, rij, 1 + i % 2, {})
	else:
		v.ov(hand.x + om * 2.0, hand.y - 1.0, 5.0, 3.8, rij, 1, {})
		for i in 3: v.ov(hand.x + om * (-1.0 + i * 3.0), hand.y - 4.0 + absf(i - 1.0), 1.7, 1.7, rij, 0, {"kant": false})
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ de bakker, om het hoekje van haar luik

## Chaira steekt haar kop uit het luik, met meel op haar snavel, en zwaait met een vleugel. beeld 0 en 1. Alleen wat er boven de rand van het luik uitkomt. Voetpunt: midden op die rand.
static func chaira6(p := {}) -> Art.Plaat:
	const WIT: Array = [Color("#FFFFFA"), Color("#FBF6EA"), Color("#EEE6DC"), Color("#DBD0CC"), Color("#C0B4B8"), Color("#A094A0"), Color("#80768A"), Color("#625A70"), Color("#4C4558"), Color("#3A3444")]
	const SNAVEL: Array = [Color("#FFD79A"), Color("#FBB45E"), Color("#F09638"), Color("#D67A30"), Color("#B0602E"), Color("#8A4A2E"), Color("#663828"), Color("#4C2A24"), Color("#38201E"), Color("#281818")]
	var op := 4.0 if p.get("beeld", 0) == 1 else 0.0
	var v := Vel.new(70, 60)
	var m := Vector2(32, 50)
	v.st([[m.x + 7, m.y - 3], [m.x + 15, m.y - 8 - op], [m.x + 20, m.y - 15 - op]], 5.0, WIT, 2)      # haar vleugel
	for i in 3: v.ov(m.x + 19 + i * 1.6, m.y - 16 - op + i * 2.4, 3.6, 2.0, WIT, 1 + i % 2, {})
	v.vh([[m.x - 11, m.y], [m.x - 8, m.y - 7], [m.x + 8, m.y - 7], [m.x + 11, m.y]], WIT, 2)
	v.vh([[m.x - 6, m.y], [m.x - 5, m.y - 6], [m.x + 5, m.y - 6], [m.x + 6, m.y]], R.TEAL, 4)
	v.blok(m.x - 7, m.y - 20, m.x + 7, m.y - 5, WIT, 1, {"rond": 5.0})
	for q: Array in [[-6, -24, 5.4], [5, -25, 5.6], [0, -27, 6.0]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.86, WIT, 1, {})
	v.blok(m.x - 7, m.y - 22, m.x + 7, m.y - 18, R.TEAL, 4, {})
	v.ov(m.x, m.y - 10, 4.8, 3.0, SNAVEL, 2, {})
	for q: Array in [[-3, -11], [-1, -12], [2, -11], [1, -9]]: v.kleur(int(m.x) + q[0], int(m.y) + q[1], Color("#FFFFFF"))      # meel
	for k: int in [-5, 3]: for y in 3: for x in 2: v.kleur(int(m.x) + k + x, int(m.y) - 16 + y, Color("#4A3438"))
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)
