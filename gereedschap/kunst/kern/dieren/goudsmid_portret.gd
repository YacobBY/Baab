# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de goudsmid, hoort bij goudsmid.gd: een grijsbruine mol met een grote ronde gouden bril, witte wenkbrauwen, een kruintje, en een leren schort. Zijn ogen zijn groot achter het glas.
## Bij `schrik` ("maadhaa?!") vullen ze de hele bril. Met zand op zijn bril: goudsmid@zand_portret.gd.
const Was := preload("res://kern/dieren/goudsmid.gd")
const Mol := preload("res://kern/dieren/mol_portret.gd")
const INKT := Color("#2E222B")
const R := 12.6                    ## straal van een glas

func zand() -> bool: return false

func maten() -> Dictionary:
	return {"oog": [14.0, 50.0, 6.0, 6.6], "mond": [77.5, 6.5], "hoed": [38.0, 22.0], "hals": [84.0, 18.0], "wang": [21.0, 68.0], "lip": 75.0, "trek": []}

func lijf() -> void:
	d.bol(44, 114, 25, 34, C["b"], {"e": 2.3})
	d.hoeken([[31, 88], [57, 88], [61, 97], [27, 97]], Was.LEER, {"op": true})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 13, 88, 44 + s * 9, 80, Was.LEER_D, 3)
	for i in 6: d.lijn(32 + i * 4.6, 90, 34 + i * 4.6, 90, Was.STIK)

func kop(m: Dictionary) -> void:
	for i in [-1, 1, 0]: d.hoeken([[44 + i * 3 - 3, 31], [44 + i * 3 + 3, 31], [44 + i * 8 + 1.5, 17 + absf(i) * 3], [44 + i * 8 - 1.5, 18 + absf(i) * 3]], Was.HAAR, {"glad": 1, "rand": 0.4, "rond": 2.0})
	d.bol(44, 54, 26, 26, C["b"], {"e": 2.3, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 14, 67, 12, 10, C["b"], {"e": 2.3, "plat": 0.4})
	d.bol(44, 65, 21, 15, (C["b"] as Color).lerp(C["l"], 0.7), {"e": 2.3, "plat": 0.6})
	Mol._molsnuit(d, C["l"], 1.5)
	_mond(m)
	_bril()
	_brauwen()

func _mondkleur() -> Color: return C["d"]

func _bril() -> void:
	d.lijn(39, 47, 49, 47, Was.MONTUUR_D, 2)
	for s: float in [-1.0, 1.0]:
		var x := 44 + s * 14.0
		var y := 50.0
		d.lijn(x + s * R, y - 3, x + s * (R + 3), y - 5, Was.MONTUUR_D, 2)
		d.stip(x, y, R + 1.4, R + 1.4, Was.MONTUUR_D)
		d.stip(x, y, R + 0.4, R + 0.4, Was.MONTUUR)
		d.stip(x, y, R - 1.6, R - 1.6, Color("#E9F4F2"))
		if zand(): _vol(x, y, s)
		else:
			_oogje(x, y, s)
			for i in 4: d.px(int(x - 7 + i), int(y - 4 - i + d.dy), Was.WIT)

## Een groot oog, recht in het glas.
func _oogje(x: float, y: float, s: float) -> void:
	if dicht and not gevoel in ["lacht"]: return d.boog(x, y - 0.5, 7.0, -3.4, INKT, 2)
	var kijk := Vector2(0, 0.4)
	var r := Vector2(6.0, 6.8)
	match gevoel:
		"lacht": return d.boog(x, y + 2.0, 7.4, 5.4, INKT, 2)
		"schrik": r = Vector2(8.6, 9.2)
		"denkt": kijk = Vector2(1.8, -2.6)
		"sip": kijk = Vector2(0, 1.6)
	d.stip(x + kijk.x, y + kijk.y, r.x, r.y, INKT)
	d.stip(x + kijk.x + 2.0, y + kijk.y - r.y * 0.42, 2.2, 2.2, Was.WIT)
	d.stip(x + kijk.x - 2.2, y + kijk.y + r.y * 0.45, 1.2, 1.2, Color("#B9A9AE"))
	var lid := (C["b"] as Color).lerp(C["l"], 0.35)
	if gevoel in ["sip", "boos"]:
		for i in range(-10, 11):
			var hoog := 5.0 + (i * s) * (0.28 if gevoel == "boos" else -0.28) * -1.0
			for j in int(maxf(0, hoog)):
				var q := Vector2(x + i, y - 11 + j)
				if q.distance_to(Vector2(x, y)) < R - 1.8: d.px(int(q.x), int(q.y + d.dy), lid)
	elif gevoel == "blij": d.boog(x, y + 7.4, 8.0, 2.4, Color("#E9F4F2"), 3)

## Zand achter het glas: onderin het meest, met een golf erop.
func _vol(x: float, y: float, s: float) -> void:
	for j in range(-11, 12):
		for i in range(-11, 12):
			if Vector2(i, j).length() > R - 1.8: continue
			var golf := -6.0 + 2.0 * sin(i * 0.55 + s)
			if j < golf: continue
			var k := Was.ZAND
			var n := (i * 7 + j * 13 + int(s) * 3 + 400) % 11
			if n == 0: k = Was.ZAND_D
			elif n == 4 or j < golf + 1.0: k = Was.ZAND.lightened(0.35)
			d.px(int(x + i), int(y + j + d.dy), k)

func _brauwen() -> void:
	for s: float in [-1.0, 1.0]:
		var st: Array = {"sip": [-0.5, 2.4], "schrik": [-3.5, 0.6], "boos": [2.0, -2.6], "denkt": [-3.0, 0.8] if s > 0 else [0.5, 0.8], "lacht": [-2.0, 0.8], "blij": [-2.0, 0.8]}.get(gevoel, [-0.5, 1.0])
		var x := 44 + s * 14.5
		var y: float = 35.5 + st[0]
		d.hoeken([[x - s * 7.5, y - st[1]], [x + s * 1, y - 2.8], [x + s * 9, y + st[1]], [x + s * 10, y + st[1] + 3.0], [x + s * 1, y + 1.4], [x - s * 7, y - st[1] + 3.0]], Was.HAAR, {"glad": 1, "rand": 0.35, "rond": 2.0})

func voor(_m: Dictionary) -> void:
	if gevoel == "denkt": return
	Mol._hand(d, 24, 93 if gevoel != "schrik" else 84, -1.0)
	Mol._hand(d, 64, 93 if gevoel != "schrik" else 84, 1.0)

func _poot() -> void:
	d.dy = 0.0
	Mol._hand(d, 24, 93, -1.0)
	Mol._hand(d, 60, 84, 1.0)
