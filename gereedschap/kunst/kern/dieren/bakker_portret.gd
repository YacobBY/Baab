# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de bakker, hoort bij bakker.gd: een witte gans met een brede oranje snavel, een hoge muts, oogleden die half hangen, en meel op haar wang.
## Er is een gevoel meer: `slaap`, met haar muts scheef. Met het vlaggetje in haar muts: bakker@vlag_portret.gd.
const Was := preload("res://kern/dieren/bakker.gd")

func vlag() -> bool: return false

func maten() -> Dictionary:
	return {"oog": [13.0, 56.0, 4.8, 5.4], "mond": [68.0, 9.0], "hoed": [42.0, 22.0], "hals": [86.0, 16.0], "wang": [21.0, 64.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 124, 30, 36, C["b"], {"e": 2.4})
	d.hoeken([[35, 74], [53, 74], [56, 97], [32, 97]], C["b"], {"rand": 0.5})
	d.hoeken([[29, 93], [59, 93], [62, 97], [26, 97]], Was.SCHORT, {"op": true})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 13, 93, 44 + s * 10, 84, Was.SCHORT_D, 3)
	for q: Array in [[38, 95.5, 2.6, 1.6], [50, 95, 1.8, 1.4]]: d.stip(q[0], q[1], q[2], q[3], Was.MEEL)

func kop(m: Dictionary) -> void:
	d.bol(44, 58, 23.5, 21, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 66, 25, 13, C["b"], {"e": 2.2, "plat": 0.4})
	for q: Array in [[61.5, 70.5, 3.2, 2.0], [65.0, 67.0, 1.4, 1.2], [57.5, 73.4, 1.2, 1.0]]: d.stip(q[0], q[1], q[2], q[3], Was.MEEL)
	_ogen(m)
	_mond(m)
	_muts()

## De muts: een zeegroene band, een steel met plooien, en een grote zachte bol. Slaapt ze of is ze sip, dan zakt hij opzij.
func _muts() -> void:
	var zak: float = {"slaap": 1.0, "sip": 0.6, "denkt": 0.25, "schrik": -0.3}.get(gevoel, 0.0)
	var x := 44.0 + zak * 9.0
	var y := 18.5 + zak * 5.0
	if vlag(): _vlaggetje(44.0 + zak * 4.0, y)
	for q: Array in [[-17, 3, 11], [17, 3, 11], [-8, -4, 12], [9, -5, 12]]: d.bol(x + q[0], y + q[1], q[2], q[2] * 0.92, Was.MUTS, {"rand": 0.35, "e": 2.1})
	d.hoeken([[24, 40], [64, 40], [x + 20, y + 4], [x - 20, y + 4]], Was.MUTS, {"rand": 0.3, "rond": 5.0})
	d.bol(x, y + 3, 21, 11, Was.MUTS, {"op": true, "e": 2.2})
	for q: float in [-11.0, -1.0, 10.0]: d.lijn(44 + q, 37, lerpf(44 + q, x + q * 1.1, 0.6), y + 11, Was.MUTS_D, 1)
	d.hoeken([[21, 37], [44, 34.5], [67, 37], [66.5, 44], [44, 41.5], [21.5, 44]], Was.SCHORT, {"glad": 1, "rand": 0.45, "val": 1})

func _vlaggetje(x: float, y: float) -> void:
	d.lijn(x + 15, y + 2, x + 20, y - 16, Was.HOUT, 2, false)
	d.hoeken([[x + 20, y - 16], [x + 39, y - 14], [x + 38, y - 4], [x + 18, y - 6]], Was.VLAG, {"rand": 0.5, "rond": 1.5})
	for q: Array in [[23, -10.5], [28, -9.5], [33, -9]]: d.stip(x + q[0] + 0.5, y + q[1], 1.6, 1.5, Color("#C98B2F"))

## Altijd een beetje dicht, met kringen eronder: ze is doodmoe, en merkt het zelf niet.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal", "denkt"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.28, 0.8, Color("#DCC9B0"))
	if not gevoel in ["schrik", "lacht", "blij"]: d.boog(x, y + ry + 2.6, rx * 0.9, -1.4, Color("#CDAE98"), 1)      # de kringen onder haar ogen

## Een brede platte snavel van voren, die ver open kan.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.3
	if gevoel == "schrik": zak = 5.0 + mond * 3.0
	if zak > 1.0:
		d.hoeken([[33, y + 1], [55, y + 1], [53, y + 5 + zak], [44, y + 8 + zak], [35, y + 5 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
		d.stip(44, y + 2.4 + zak * 0.5, 8.0, 1.6 + zak * 0.5, Was.KEEL)
		if zak > 3.0: d.stip(44, y + 3.0 + zak * 0.86, 5.0, 1.2 + zak * 0.16, TONG)
	else: d.hoeken([[34, y + 1], [54, y + 1], [50, y + 7], [44, y + 8.5], [38, y + 7]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	var op := -1.5 if zak > 6.0 else 0.0
	d.hoeken([[44, y - 12 + op], [50, y - 10 + op], [53, y - 4 + op], [58.5, y + 1 + op], [54, y + 4.6 + op], [44, y + 5.6 + op], [34, y + 4.6 + op], [29.5, y + 1 + op], [35, y - 4 + op], [38, y - 10 + op]], e, {"glad": 1, "rond": 4.0, "val": 1})
	d.lijn(45, y - 9 + op, 48, y - 7 + op, e.lightened(0.45))
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 4.0, y - 3.4 + op, 1.2, 1.0, e.darkened(0.42))
	if zak <= 1.0:
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(44, y + 4.0, 10.5, 3.0, k)
			"boos": d.boog(44, y + 3.5, 10.5, 1.4, k)
			"denkt": d.lijn(34, y + 3.5, 54, y + 1.0, k)
			"blij": d.boog(44, y + 1.0, 12.5, -4.0, k)
			_: d.boog(44, y + 2.0, 12.0, -2.6, k)

## Nadenken: een vleugel tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [60, 79], [77, 97], [54, 97]], C["b"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(56 + i * 4, 87 + i * 3, 61 + i * 4, 92 + i * 3, C["d"])
