# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de haan, hoort bij haan.gd: een gouden kop met een hoge kam, twee rode lellen, een kraag van spitse veren, en achter zijn schouder zijn staart.
## Zijn oogleden staan altijd een beetje laag: hij is trots, en hij kijkt nooit. Bij de zeven gevoelens komen `slaap`, `kraait` (zijn snavel naar de lucht, en alles eruit) en `duizelig`.
const Haan := preload("res://kern/dieren/haan.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 54.0, 4.7, 5.2], "mond": [66.0, 9.0], "hoed": [38.0, 22.0], "hals": [84.0, 22.0], "wang": [19.5, 63.5], "trek": ["blos", "slaperig"]}

# ------------------------------------------------------------------------------ staart, borst en kraag

## Een lange veer: een boog van a naar b, met een spitse punt.
func _veer(a: Vector2, k1: Vector2, k2: Vector2, b: Vector2, breed: float, kleur: Color) -> void:
	var een: Array = []
	var twee: Array = []
	var was := a
	for i in 11:
		var t := i / 10.0
		var q := a.bezier_interpolate(k1, k2, b, t)
		var n := ((a.bezier_interpolate(k1, k2, b, minf(t + 0.02, 1.0)) - was).normalized()).orthogonal() if i > 0 else (k1 - a).normalized().orthogonal()
		var w: float = breed * [0.55, 0.72, 0.86, 0.95, 1.0, 1.0, 0.96, 0.88, 0.72, 0.46, 0.10][i]
		een.append([q.x + n.x * w, q.y + n.y * w])
		twee.push_front([q.x - n.x * w, q.y - n.y * w])
		was = q
	d.hoeken(een + twee, kleur, {"rond": 3.2, "rand": 0.45})

func lijf() -> void:
	var op: float = {"sip": 9.0, "slaap": 7.0, "schrik": -4.0, "blij": -2.0, "lacht": -2.0, "kraait": -3.0}.get(gevoel, 0.0)
	var st: Array = Haan.STAART
	for q: Array in [[st[1], 21.0, 26.0, 3.0], [st[4], 24.0, 62.0, 10.0], [st[3], 12.0, 27.0, -3.0], [st[2], 13.0, 40.0, -1.0], [st[0], 15.0, 53.0, 3.0]]:      # [kleur, waar hij op zijn hoogst is (x, y), waar hij eindigt]
		var top := Vector2(q[1], q[2] + op)
		_veer(Vector2(34, 100), Vector2(top.x + 13, top.y + 26), top + Vector2(3, -9), Vector2(q[3], top.y + 25), 5.6, q[0])
	d.bol(44, 122, 31, 42, C["b"], {"e": 2.4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 30, 108, 9, 18, C["d"], {"rand": 0.5, "hoek": s * -10.0})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_kraag()

## Twee rijen spitse veren, de onderste met oranje punten.
func _kraag() -> void:
	for rij in 2:
		var n := 9 - rij
		for i in n:
			var u := (i - (n - 1) / 2.0) / ((n - 1) / 2.0)
			var x := 44 + u * (25.0 - rij * 4.0)
			var y := 86.0 - absf(u) * 4.5 - rij * 8.0
			var h := u * -26.0
			d.bol(x, y, 4.9, 10.5, C["g"], {"hoek": h, "rand": 0.45, "e": 1.8})
			if rij == 0: d.bol(x + sin(deg_to_rad(-h)) * 7.4, y + cos(deg_to_rad(h)) * 7.4, 3.6, 4.0, C["o"], {"op": true, "e": 2.0})
	d.bol(44, 74, 19, 12, C["g"], {"e": 2.4, "plat": 0.4})

# ------------------------------------------------------------------------------ de kop

func kop(m: Dictionary) -> void:
	_kam()
	d.bol(44, 53.5, 24.5, 22.5, C["g"], {"e": 2.25, "val": 4})
	d.bol(44, 60, 25.5, 14.5, C["g"], {"e": 2.2, "plat": 0.4})                                   # bolle wangen
	var was := C                         # zijn oogleden horen bij zijn gouden kop, en zijn wenkbrauwen ook
	C = C.merged({"b": C["g"], "d": Color("#C9803A")}, true)
	_ogen(m)
	C = was
	_mond(m)

## Zijn kam: vijf punten. Trots staat hij rechtop; is hij sip of slaapt hij, dan hangt hij om, en is hij boos, dan ligt hij plat.
func _kam() -> void:
	var scheef: float = {"hang": 34.0, "plat": -14.0, "scheef": 12.0}.get(oor, 0.0)
	var hoog: float = {"hang": 0.72, "plat": 0.66, "perk": 1.10}.get(oor, 1.0)
	d.bol(44, 35, 18, 8, C["k"], {"e": 2.4})
	for i in [0, 4, 1, 3, 2]:
		var u: float = i - 2.0
		var h := deg_to_rad(u * 13.0 + scheef)
		var l: float = [9.0, 12.5, 14.5, 12.5, 9.0][i] * hoog
		d.bol(44 + u * 7.4 + sin(h) * l * 0.62, 33.5 + absf(u) * 1.3 - cos(h) * l * 0.62, 5.0, l * 0.78, C["k"], {"hoek": rad_to_deg(h), "rand": 0.35, "e": 2.0})

## Alleen een smal, zwaar ooglid, naar het midden toe wat lager: trots, niet slaperig.
func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, kleur: Color) -> void:
	if gevoel == "neutraal": super(x, y, rx, ry, s, -ry * 0.48, -0.9, kleur)
	else: super(x, y, rx, ry, s, af, scheef, kleur)

## Kraaien doet hij met zijn ogen stijf dicht. Is hij duizelig, dan draait er een krul in zijn ogen; praat hij, dan draait die door.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "kraait": return d.boog(x, y + 2, rx * 1.15, 3.6, OOG, 2)
	if gevoel != "duizelig" or dicht: return super(x, y, rx, ry, s)
	d.stip(x, y, 7.2, 7.2, OOG)
	d.stip(x, y, 6.2, 6.2, WIT)
	for i in 90:
		var t := i / 89.0
		var h := t * TAU * 1.75 + mond * 2.1
		var r := 0.4 + t * 5.0
		d.px(floori(x + cos(h) * r * s), floori(y + sin(h) * r + d.dy), OOG)

## Zijn snavel naar de lucht: je kijkt er van onderen in.
func _naar_de_lucht(y: float) -> void:
	var e: Color = C["e"]
	var wijd: float = [0.0, 1.5, 3.0][mond]
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 6.0, y + 17.0 + wijd, 4.8, 7.6, C["k"], {"rand": 0.5, "hoek": s * -12.0, "val": 1, "e": 2.0})
	d.hoeken([[31.5, y - 3], [56.5, y - 3], [53, y + 8 + wijd], [44, y + 14 + wijd], [35, y + 8 + wijd]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
	d.stip(44, y + 2.0 + wijd * 0.4, 8.4, 7.4 + wijd * 0.7, MOND_D)
	d.stip(44, y + 6.0 + wijd * 0.8, 5.4, 2.8, TONG)
	d.hoeken([[44, y - 19 - wijd], [50, y - 12 - wijd], [57, y - 2 - wijd * 0.5], [50, y - 4 - wijd * 0.7], [44, y - 5 - wijd], [38, y - 4 - wijd * 0.7], [31, y - 2 - wijd * 0.5], [38, y - 12 - wijd]], e, {"glad": 1, "rond": 4.0, "val": 1})

## De snavel van voren, met twee lellen eronder. Hij kan heel ver open: hij is de omroeper.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	if gevoel == "kraait": return _naar_de_lucht(y)
	var e: Color = C["e"]
	var zak := open_ * 1.55
	if gevoel == "schrik": zak = 5.0 + mond * 3.5
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 5.4, y + 11.0 + zak * 0.85, 4.8, 7.8, C["k"], {"rand": 0.5, "hoek": s * -7.0, "val": 1, "e": 2.0})
	if zak > 1.0:
		d.hoeken([[34, y], [54, y], [51, y + 4 + zak], [44, y + 7 + zak], [37, y + 4 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
		d.stip(44, y + 1.0 + zak * 0.52, 7.0, 1.2 + zak * 0.52, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.6 + zak * 0.86, 4.4, 1.2 + zak * 0.15, TONG)
	else: d.hoeken([[36, y + 1], [52, y + 1], [44, y + 7.5]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	var op := -1.5 if zak > 6.0 else 0.0
	d.hoeken([[44, y - 11 + op], [51, y - 6 + op], [56.5, y + 0.5 + op], [50, y + 2.5 + op], [44, y + 4.5 + op], [38, y + 2.5 + op], [31.5, y + 0.5 + op], [37, y - 6 + op]], e, {"glad": 1, "rond": 4.0, "val": 1})
	d.lijn(44, y - 7 + op, 46, y - 5 + op, e.lightened(0.45))
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 3.5), int(y - 4.0 + op + d.dy), e.darkened(0.42))
	if zak <= 1.0:                       # de lijn van de snavel lacht of pruilt
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(44, y + 2.5, 9.0, 3.0, k)
			"boos": d.boog(44, y + 2.0, 9.0, 1.4, k)
			"denkt": d.lijn(36, y + 2.5, 53, y - 0.5, k)
			"blij": d.boog(44, y + 0.5, 10.0, -3.6, k)
			_: d.boog(44, y + 1.5, 9.5, -2.4, k)

## Nadenken: een vleugel tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 84], [60, 80], [74, 97], [55, 97]], C["d"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 88 + i * 2, 61 + i * 4, 93 + i * 2, Haan.STAART[0] if i % 2 == 0 else Haan.STAART[3])
