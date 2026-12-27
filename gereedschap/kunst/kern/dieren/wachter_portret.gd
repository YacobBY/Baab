# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de wachter, hoort bij wachter.gd: een brede oude kop op een rimpelnek, grote witte wenkbrauwen, vlekjes op zijn kruin, het schild met zijn ronde platen als een heuvel achter hem, en zijn bril op
## zijn voorhoofd (bij wachter@bril op zijn neus). Hij heeft geen oren: zijn wenkbrauwen en zijn nek doen het werk. Schrikt hij, dan zakt zijn kop in zijn schild. Erbij: `slaap`.
const W := preload("res://kern/dieren/wachter.gd")
const LENS := Color("#DDF1F6")

func _op_neus() -> bool: return false

func maten() -> Dictionary:
	return {"oog": [12.5, 53.0, 4.7, 5.4], "mond": [69.5, 8.5], "hoed": [34.0, 18.0], "hals": [85.5, 15.0], "wang": [21.0, 64.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 100, 42.5, 52, W.SCHILD, {"e": 2.15})
	for q: Array in [[44, 55, 13, 8], [17, 65, 11, 10], [71, 65, 11, 10], [5, 86, 9, 12], [83, 86, 9, 12], [26, 84, 9, 9], [62, 84, 9, 9]]:
		d.bol(q[0], q[1], q[2], q[3], W.PLAAT, {"op": true, "e": 2.1, "rand": 0.4})
		d.bol(q[0] + 1.5, q[1] - 2.0, q[2] * 0.5, q[3] * 0.45, W.PLAAT_L, {"op": true, "plat": 0.4})
	d.bol(44, 115, 41, 24, W.RAND, {"e": 2.3, "rand": 0.4, "val": 1})      # de rand om de opening, met zijn schouders erin
	d.bol(44, 119, 33, 25, C["b"], {"e": 2.3, "rand": 0.5})
	d.bol(44, 108, 13, 14, C["l"], {"op": true, "e": 2.2, "plat": 0.3})
	d.hoeken([[33, 60], [55, 60], [56, 80], [61, 97], [27, 97], [32, 80]], C["b"], {"glad": 2, "rond": 6.0, "rand": 0.4})
	for i in 4: d.boog(44, 80.5 + i * 4.6, 10.0 + i * 0.9, -2.4, C["d"])

func kop(m: Dictionary) -> void:
	if gevoel == "schrik": d.dy += 9.0
	d.bol(44, 61.5, 26.0, 15.5, C["b"], {"e": 2.05, "val": 4})
	d.bol(44, 50, 23.0, 21, C["b"], {"e": 2.1})
	d.bol(44, 62, 25.0, 14.0, C["b"], {"e": 2.05, "op": true, "plat": 0.6})
	for q: Array in [[33, 34.5, 2.6, 1.9], [55.5, 33.6, 2.9, 2.1], [44, 38.5, 2.2, 1.6]]: d.bol(q[0], q[1], q[2], q[3], C["d"], {"op": true, "plat": 0.6})
	for s: float in [-1.0, 1.0]:
		d.lijn(43.5 + s * 19.5, 70, 43.5 + s * 17.0, 73, C["d"])
		d.lijn(43.5 + s * 22.5, 56, 43.5 + s * 20.0, 57.5, C["d"])
	if _op_neus(): for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["oog"][0], m["oog"][1] + 0.5, 10.2, 9.8, W.BRIL.darkened(0.34))
		d.stip(44 + s * m["oog"][0], m["oog"][1] + 0.5, 9.2, 8.8, W.BRIL)
		d.stip(44 + s * m["oog"][0], m["oog"][1] + 0.5, 7.8, 7.4, LENS if not (dicht or slaapt or gevoel == "lacht") else LENS.lerp(C["b"], 0.72))
	_ogen(m)
	if open_ > 2.0: d.bol(44, 70.5 + open_ * 0.45, 10.0, 6.0, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 67.0, 15.0, 8.6, C["l"], {"e": 2.0, "plat": 0.05})
	d.bol(44, 61.5, 6.0, 4.0, C["l"], {"e": 2.0, "toon": Doek.GEWOON})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 2.6, 62.0, 1.0, 1.1, Color("#5E8F5C"))
	if _op_neus():
		d.boog(44, m["oog"][1] - 1.0, 3.6, 1.6, W.BRIL.darkened(0.2), 2)
		for s: float in [-1.0, 1.0]: d.lijn(44 + s * 21.8, m["oog"][1] - 0.5, 44 + s * 25.5, m["oog"][1] - 1.5, W.BRIL.darkened(0.25))
	_mond(m)

## Nadenken: een poot met drie nagels tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 82], [65, 80], [73, 97], [57, 97]], C["b"], {"rand": 0.5, "rond": 3.0, "glad": 1})
	d.bol(57.5, 78.5, 7.0, 6.0, C["b"], {"e": 2.0, "rand": 0.6, "val": 1})
	for i in 3: d.bol(53.5 + i * 3.6, 74.5 - (0.8 if i == 1 else 0.0), 1.5, 1.7, W.NAGEL, {"rand": 0.3})

## Zijn wenkbrauwen: groot en wit, van binnen iets hoger. En erboven zijn bril, op zijn voorhoofd.
func voor(m: Dictionary) -> void:
	var st: Array = {"sip": [1.0, 24.0], "schrik": [-3.0, 10.0], "boos": [1.5, -16.0], "denkt": [0.0, 6.0], "lacht": [-1.6, 12.0], "blij": [-1.4, 12.0]}.get(gevoel, [0.0, 10.0])
	for s: float in [-1.0, 1.0]:
		var y: float = m["oog"][1] - (12.0 if _op_neus() else 10.0) + st[0]
		if gevoel == "denkt": y += -3.0 if s > 0 else 1.5
		d.bol(44 + s * (m["oog"][0] + 0.5), y, 7.6, 2.8, W.WIT, {"hoek": s * float(st[1]), "rand": 0.5, "e": 2.0})
		d.bol(44 + s * (m["oog"][0] + 6.0), y + signf(st[1]) * 1.6, 2.8, 2.3, W.WIT, {"rand": 0.3})
	if _op_neus(): return
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 10.0, 29.0, 9.4, 8.4, W.BRIL.darkened(0.30), {"e": 2.0, "toon": 3})
		d.stip(44 + s * 10.0, 29.0, 8.4, 7.4, W.BRIL)
		d.stip(44 + s * 10.0, 29.0, 6.8, 5.8, W.GLAS)
		d.stip(44 + s * 10.0 + 2.2, 26.8, 2.2, 1.6, Color.WHITE)
		d.lijn(44 + s * 18.5, 31, 44 + s * 21.5, 37, W.BRIL.darkened(0.3))
	d.boog(44, 28.6, 3.0, 1.4, W.BRIL.darkened(0.2), 2)

func _wenkbrauwen(_q: Array) -> void: pass
