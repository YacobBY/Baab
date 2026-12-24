# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Baba, hoort bij baba.gd: de poes van portret.gd, met vollere wangen, een witte kin, lichte wenkbrauwen en zijn schort.
const Baba := preload("res://kern/dieren/baba.gd")
const NEUSJE := Color("#DE8788")

func maten() -> Dictionary:
	return {"oog": [13.0, 58.0, 4.5, 5.1], "mond": [70.5, 6.0], "hoed": [42.0, 21.0], "hals": [84.0, 20.0], "wang": [20.5, 67.0]}

func lijf() -> void:
	kind = "poes"                                 # dan krijgt hij de neus en de mond van een poes
	d.bol(44, 119, 34, 42, C["b"], {"e": 2.5})
	d.bol(44, 104, 15, 26, C["l"], {"e": 2.4, "plat": 0.3})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 15, 78], [44 + s * 20, 79], [44 + s * 16.5, 94], [44 + s * 11.5, 94]], Baba.SCHORT_D, {"op": true, "rond": 1.5, "rand": 0.4})
	d.hoeken([[26, 90], [62, 90], [66, 99], [22, 99]], Baba.SCHORT, {"op": true, "rond": 3.0, "rand": 0.5, "val": 0})
	d.bol(53, 94, 2.0, 1.6, Baba.VERF[1], {"op": true})
	d.bol(33, 95.5, 1.6, 1.4, Baba.WIT, {"op": true})

func kop(m: Dictionary) -> void:
	_puntoren(17, 41, 12, 19, C["b"], C["e"], C["b"])
	d.bol(44, 58, 27, 21, C["b"], {"e": 2.5, "val": 4})
	for s: float in [-1.0, 1.0]:                  # ronde wangen: een kater, en geen vos
		d.bol(44 + s * 15.5, 67.5, 14.8, 11.5, C["b"], {"e": 2.5, "plat": 0.55})
		d.hoeken([[44 + s * 29.5, 62], [44 + s * 30.5, 65.5], [44 + s * 23.5, 65]], C["d"], {"op": true})
		d.hoeken([[44 + s * 30.5, 69], [44 + s * 30, 72.5], [44 + s * 23.5, 70]], C["d"], {"op": true})
		d.hoeken([[44 + s * 5.5, 37], [44 + s * 10.5, 38], [44 + s * 7.4, 48]], C["d"], {"op": true})
	d.hoeken([[41.4, 37], [46.6, 37], [45.2, 50], [42.8, 50]], C["d"], {"op": true})
	var kin := open_ * 0.45                       # die zakt mee als hij praat
	d.bol(44, 73.2 + kin * 0.5, 13.4, 9.2 + kin * 0.5, C["l"], {"e": 2.1, "plat": 0.05, "val": 1})
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 6.4, 69.5, 8.4, 6.4, C["l"], {"plat": 0.55})
	d.bol(44, 73.5, 9, 5.0, C["l"], {"plat": 0.55})
	_neus(44, 64.8, 3.7, 2.3, NEUSJE)
	_mond(m)
	_snorharen(m)

## Lichte boogjes: ze staan altijd wat omhoog, want hij is een vriendelijke poes. Alleen de binnenkant gaat mee met wat hij voelt.
func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"sip": [-6.0, 3.6, 1.6], "schrik": [-8.0, 1.0, 2.6], "boos": [-3.2, -3.4, 0.6], "denkt": [-6.4, 0.4, 2.2], "lacht": [-5.6, 0.0, 2.6], "blij": [-5.8, 0.0, 2.6]}.get(gevoel, [-4.6, 0.4, 2.2])
	for s: float in [-1.0, 1.0]:
		var hoog: float = st[0] + (2.0 if gevoel == "denkt" and s < 0 else 0.0)
		for i in 11:
			var t := (i - 5) / 5.0                  # -1 = buitenkant, 1 = kant van de neus
			var x: float = 44 + s * (float(q[0]) - t * 5.2)
			var y: float = q[1] - q[3] + hoog - (1.0 - t * t) * float(st[2]) - t * float(st[1]) * 0.5
			for k in (2 if absi(i - 5) < 5 else 1): d.px(floori(x), roundi(y + d.dy) + k, C["l"])
