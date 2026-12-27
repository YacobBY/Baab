# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Qamar, hoort bij ooievaar.gd: een smalle witte kop op een lange hals, een lange rode snavel die naar beneden wijst, haar blauwe reissjaal, en aan de zijkant de zwarte punt van een vleugel.
## Haar bovenste oogleden staan een beetje laag, met drie wimpers: ze is waardig. Erbij: `slaap`, en `klepper` (haar snavel naar de lucht, open en dicht).
const Q := preload("res://kern/dieren/ooievaar.gd")

func maten() -> Dictionary:
	return {"oog": [11.5, 48.0, 4.6, 5.2], "mond": [60.0, 8.0], "hoed": [34.0, 18.0], "hals": [84.0, 13.0], "wang": [16.5, 57.0], "trek": ["blos", "wimper"]}

func lijf() -> void:
	var z := {"rand": 0.5, "e": 2.0}
	for i in 3: d.bol(80 - i * 6, 106 - i * 3, 6.5, 17, Q.ZWART if i != 1 else Q.ZWART_L, z.merged({"hoek": 16.0 - i * 5.0}))
	d.bol(44, 118, 33, 26, C["b"], {"e": 2.4})
	d.bol(16, 114, 11, 19, C["d"], {"rand": 0.5, "hoek": 10.0})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35) if STAND.has(gevoel) else 0.0
	d.hoeken([[32, 56], [56, 56], [58, 82], [62, 100], [26, 100], [30, 82]], C["b"], {"glad": 1, "rond": 5.0})
	# haar sjaal
	d.bol(44, 88, 19.5, 7.6, Q.SJAAL, {"e": 2.6, "val": 2})
	d.hoeken([[50, 90], [61, 88], [64, 106], [53, 108]], Q.SJAAL, {"glad": 1, "rond": 2.0, "val": 2})
	d.lijn(54, 102, 63, 100, Color("#FFF6E0"), 2)
	d.bol(53, 89, 5.0, 4.6, Q.SJAAL_D, {"val": 1})

func kop(m: Dictionary) -> void:
	# een kuifje: drie veertjes die naar achteren wijzen; schrikt ze, dan staan ze rechtop
	var op: float = {"perk": 5.0, "hang": -4.0, "plat": -5.0}.get(oor, 0.0)
	for i in 3: d.bol(44 + (i - 1) * 5.0, 30.5 - (4.0 if i == 1 else 1.0) - op * 0.5, 3.2, 6.5 + op * 0.4, C["b"], {"hoek": (i - 1) * 24.0, "rand": 0.45, "e": 1.8})
	d.bol(44, 48, 20.5, 19.5, C["b"], {"e": 2.2, "val": 3})
	d.bol(44, 57, 20.0, 11.5, C["b"], {"e": 2.2, "plat": 0.5})
	_ogen(m)
	_mond(m)

func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, kleur: Color) -> void:
	if gevoel == "neutraal": super(x, y, rx, ry, s, -ry * 0.55, -0.7, kleur)
	else: super(x, y, rx, ry, s, af, scheef, kleur)

## Klepperen: haar kop ligt in haar nek, haar ogen dicht, en haar snavel wijst naar de lucht.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "klepper": return d.boog(x, y + 5, rx * 1.15, 3.6, OOG, 2)
	super(x, y, rx, ry, s)

func _omhoog(y: float) -> void:
	var wijd: float = [0.0, 2.6, 5.4][mond]
	d.hoeken([[36, y - 2], [52, y - 2], [50 + wijd * 0.4, y - 20], [45.0 + wijd * 1.3, y - 47], [43.6 + wijd * 1.3, y - 47], [38, y - 20]], Q.ROOD_D, {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[36, y], [51, y], [48 - wijd * 0.6, y - 20], [44.4 - wijd * 1.3, y - 47], [43 - wijd * 1.3, y - 47], [37 - wijd * 0.4, y - 20]], C["e"], {"glad": 1, "rond": 2.0, "val": 1})

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	if gevoel == "klepper": return _omhoog(y)
	var e: Color = C["e"]
	var zak := open_ * 1.1
	if gevoel == "schrik": zak = 4.0 + mond * 2.6
	if zak > 1.0:                              # de onderkant gaat omlaag, en je ziet haar keel
		d.hoeken([[37.0, y - 1], [51.0, y - 1], [49.4, y + 13 + zak], [44.6, y + 27 + zak], [43.4, y + 27 + zak], [38.6, y + 13 + zak]], Q.ROOD_D, {"glad": 1, "rond": 2.0, "val": 1})
		d.hoeken([[39.5, y], [48.5, y], [47.0, y + 11 + zak], [44, y + 19 + zak], [41.0, y + 11 + zak]], MOND_D, {"glad": 1, "rond": 2.0})
	var kort := minf(zak * 0.9, 7.0)
	d.hoeken([[44, y - 8], [50, y - 4], [52.5, y + 1], [49.0, y + 13 - kort], [44.8, y + 26 - kort], [43.2, y + 26 - kort], [39.0, y + 13 - kort], [35.5, y + 1], [38, y - 4]], e, {"glad": 1, "rond": 3.0, "val": 1})
	d.lijn(45, y - 4, 46, y + 8 - kort, e.lightened(0.35))
	for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 3.5, y, 43.5 + s * 3.2, y + 2, e.darkened(0.42))
	if zak <= 1.0:                             # haar mondhoeken lachen, of niet
		var k := e.darkened(0.42)
		for s: float in [-1.0, 1.0]:
			var h: float = {"blij": -3.0, "neutraal": -1.2, "sip": 2.6, "boos": 1.4}.get(gevoel, -0.6)
			d.lijn(44 + s * 8.4, y + 2.0, 44 + s * 12.0, y + 2.0 + h, k)

## Nadenken: een vleugel tegen haar hals.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[56, 86], [63, 80], [78, 97], [58, 97]], C["b"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(60 + i * 4, 90 + i * 2, 64 + i * 4, 95 + i * 2, Q.ZWART)
