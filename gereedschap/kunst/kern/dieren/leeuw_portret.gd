# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de leeuw, hoort bij leeuw.gd: een krans van lokken om een groot, zacht gezicht, gouden ogen, zijn leesbrilletje laag op zijn neus, en kruimels in zijn manen.
## Hij heeft een gevoel meer dan de anderen: `sst`, met zijn mond klein en rond en een poot voor zijn lippen. (`slaap` heeft hij ook: ERBIJ en SLAAP in kern/portret.gd.)
const Leeuw := preload("res://kern/dieren/leeuw.gd")

const NEUSJE := Color("#8A5247")
const MONTUUR := Color("#5B3B45")
const KRUIMELS := [[14, 38], [73, 50], [11, 59], [22, 78], [68, 76], [40, 10], [59, 15]]

func maten() -> Dictionary:
	return {"oog": [11.5, 49.5, 5.6, 6.4], "mond": [70.5, 7.0], "hoed": [38.0, 20.0], "hals": [82.0, 21.0], "wang": [18.5, 64.0], "lip": 66.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 120, 36, 40, Leeuw.VEST, {"e": 2.6})
	d.hoeken([[35, 78], [53, 78], [48, 97], [40, 97]], Leeuw.HEMD, {"op": true})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 12, 78], [44 + s * 8, 78], [44 + s * 2, 97], [44 + s * 7, 97]], Leeuw.VEST_D, {"op": true})

## Een lok: a = de hoek (0 = boven, met de klok mee), ver = hoe ver zijn midden van het midden van zijn kop zit.
func _lok(a: float, ver: float, breed: float, lang: float, k: Color, zak: float) -> void:
	d.bol(44 + sin(a) * ver, 47.5 + zak - cos(a) * ver * 0.96, breed, lang, k, {"hoek": rad_to_deg(a + 0.14), "rand": 0.45, "e": 2.1})

func kop(m: Dictionary) -> void:
	var f: float = {"schrik": 1.06, "sip": 0.96, "lacht": 1.02}.get(gevoel, 1.0)
	var zak: float = 1.5 if gevoel == "sip" else 0.0
	d.bol(44, 47.5 + zak, 32 * f, 32 * f, C["m2"], {"e": 2.1})
	for i in 13: _lok(TAU * (i + 0.5) / 13.0, 28.5 * f, 8.6, 12.0 + 0.7 * sin(i * 2.4), C["m"], zak)
	for i in 12: _lok(TAU * i / 12.0, 21.0 * f, 7.2, 10.0, C["m3"], zak)
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [21.5, 20.5], "hang": [26, 32], "plat": [25, 28]}.get(st, [23, 23.5])
		d.bol(44 + s * q[0], q[1], 8.6, 8.6, C["b"], {"rand": 0.4, "val": 1})
		d.bol(44 + s * q[0], q[1] + 0.8, 5.2, 5.2, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 53.5, 23, 22, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11, 63, 11.5, 10.5, C["b"], {"e": 2.2, "plat": 0.45})
	_ogen(m)
	_snuit(44, 68.5, 14, 8.6, C["l"])
	for s: float in [-1.0, 1.0]:
		for q: Array in [[7, 67], [10, 69], [7, 71]]: d.px(floori(43.5 + s * q[0]), int(q[1] + d.dy), C["d"])
	d.hoeken([[38, 60.5], [50, 60.5], [47.5, 64.5], [44, 66.5], [40.5, 64.5]], NEUSJE, {"glad": 1, "plat": 0.4})
	d.lijn(41, 61, 44, 61, NEUSJE.lightened(0.38))
	_mond(m)
	_bril()
	# een kuifje op zijn voorhoofd
	d.bol(50, 32.5 + zak, 10.5, 5.4, C["m"], {"hoek": 30.0, "rand": 0.45})
	d.bol(39.5, 33.0 + zak, 13.5, 6.2, C["m3"], {"hoek": 24.0, "rand": 0.45, "val": 1})
	for q: Array in KRUIMELS:
		var x := roundi(44 + (q[0] - 44) * f)
		var y := roundi(47.5 + (q[1] - 47.5) * f + zak + d.dy)
		for r: Array in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 0]]: d.px(x + r[0], y + r[1], [Color("#FFE9BC"), Color("#D9A25B")][r[2]])

## Goud, met een grote pupil: aan zijn ogen herken je hem in het donker. Zijn oogleden hangen een beetje: hij sliep al drie nachten niet.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht or gevoel == "lacht": return super(x, y, rx, ry, s)
	var lid := (C["b"] as Color).darkened(0.12)
	var groot_ := 1.0 if gevoel == "schrik" else 0.0
	d.stip(x, y, rx + groot_, ry + groot_, OOG)
	d.stip(x, y, rx - 1.0 + groot_, ry - 1.0 + groot_, Leeuw.GOUD)
	var p := Vector2(rx - 1.0, ry - 1.0) * (0.46 if gevoel == "schrik" else 0.80)
	var waar := Vector2(1.2, -1.6) if gevoel == "denkt" else Vector2(0, 0.2)
	d.stip(x + waar.x, y + waar.y, p.x, p.y, OOG)
	d.stip(x + waar.x + 1.6, y + waar.y - p.y * 0.42, 1.6, 1.6, GLANS)
	if gevoel != "schrik": d.px(int(x + waar.x - 2), int(y + waar.y + p.y * 0.5 + d.dy), GLANS.lerp(OOG, 0.35))
	match gevoel:
		"sip": _ooglid(x, y, rx, ry, s, -ry * 0.42, 2.0, lid)
		"boos": _ooglid(x, y, rx, ry, s, -ry * 0.5, -1.6, lid)
		"blij": d.boog(x, y + ry + 0.6, rx * 1.05, 1.8, C["b"], 1)
		"schrik": pass
		_: _ooglid(x, y, rx, ry, s, -ry * 0.62, 0.7, lid)

func _wenkbrauwen(q: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var st: Array = {"sip": [-3.0, 2.6], "schrik": [-5.0, 1.0], "boos": [-2.0, -2.0], "denkt": [-5.0, 0.6] if s > 0 else [-2.6, 0.6], "lacht": [-3.0, 0.8], "blij": [-3.4, 0.8]}.get(gevoel, [-2.8, 0.9])
		var x: float = 44 + s * (q[0] + 0.5)
		var y: float = q[1] - q[3] + st[0]
		d.lijn(x - s * 3.5, y - st[1] * 0.5, x + s * 3.5, y + st[1] * 0.5, C["m2"], 2)

## Twee halve maantjes met een bruggetje: door het glas zie je zijn vacht.
func _bril() -> void:
	const TOP := 57
	for s: float in [-1.0, 1.0]:
		var mx := 44.0 + s * 12.0
		for y in range(TOP, TOP + 8):
			for x in range(int(mx) - 9, int(mx) + 10):
				var u := (x + 0.5 - mx) / 8.6
				var w := (y + 0.5 - TOP) / 7.4
				if u * u + w * w > 1.0: continue
				var i := (y + int(d.dy)) * Doek.B + x
				if i < 0 or i >= d.kl.size() or d.kl[i] < 0: continue
				var rand_ := y == TOP or pow((absf(x + 0.5 - mx) + 1.0) / 8.6, 2) + w * w > 1.0 or u * u + pow((y + 1.5 - TOP) / 7.4, 2) > 1.0
				var was := Color.hex((d.kl[i] << 8) | 255)
				d.px(x, y + int(d.dy), MONTUUR if rand_ else was.lerp(Color("#E8F6FA"), 0.85 if (x - int(mx)) + (y - TOP) in [2, 3] and y < TOP + 5 else 0.40))
		d.lijn(mx + s * 9.0, TOP, mx + s * 13.0, TOP - 1.4, MONTUUR)
	d.lijn(40, TOP + 0.4, 47, TOP + 0.4, MONTUUR)

func _mond_zelf(m: Dictionary, laag: float) -> void:
	if gevoel != "sst": return super(m, laag)
	var y: float = m["mond"][0]
	d.lijn(43.5, m["lip"], 43.5, y - 1, _mondkleur())
	var o := 3.9 - mond * 0.5
	d.stip(44, y + 2.4, o, o + 0.2, _mondkleur())
	d.stip(44, y + 2.4, o - 1.0, o - 0.8, MOND_D)

## Een strikje: het zit onder zijn baard, en je ziet er in de balk net de bovenkant van.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	if gevoel in ["denkt", "sst"]: return
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 1, 90], [44 + s * 11, 85], [44 + s * 13, 90], [44 + s * 11, 96], [44 + s * 1, 92]], Leeuw.STRIK, {"glad": 1, "rand": 0.5, "rond": 3.0, "val": 1})
	d.bol(44, 91, 3.4, 3.8, Leeuw.STRIK.darkened(0.16), {"rand": 0.5})

func _bouw(stukken: Array, zak: float) -> void:
	super(stukken, zak)
	if gevoel == "sst": _vinger()

## Nadenken: een poot tegen zijn kin, uit een vest.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[56, 90], [71, 88], [77, 97], [58, 97]], Leeuw.VEST_D, {"rand": 0.5, "rond": 3.0})
	d.bol(58, 84, 8.5, 6.6, C["b"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 3: d.bol(52.5 + i * 4.4, 80.0 + absf(i - 1), 2.6, 2.6, C["l"], {"rand": 0.3})

## Sst: een teen voor zijn lippen.
func _vinger() -> void:
	d.dy = 0.0
	d.hoeken([[14, 97], [18, 86], [33, 89], [35, 97]], Leeuw.VEST_D, {"rand": 0.5, "rond": 3.0})
	d.bol(30, 85, 9.0, 6.8, C["b"], {"e": 2.4, "rand": 0.6, "val": 1})
	for q: Array in [[23.5, 81.5], [28, 80]]: d.bol(q[0], q[1], 2.8, 2.6, C["l"], {"rand": 0.3})
	d.bol(35.6, 75.0, 3.1, 8.0, C["b"], {"hoek": 16.0, "rand": 0.6})
	d.bol(37.4, 69.6, 1.9, 1.9, C["l"], {"op": true})
