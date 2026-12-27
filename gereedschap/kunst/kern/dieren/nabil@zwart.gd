# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil na een hap van het zwarte brood (verhaal 5, hoofdstukje 1): zijn tong is zwart van de inkt. Zijn slurf gaat opzij omhoog, dan zie je zijn mond.
##   tong (A en B)   hij steekt hem uit, en kijkt er scheel naar;  likt (A en B)  met zijn kop omlaag, over de toonbank;  dicht  zijn slurf voor zijn mond: hij vertrouwt het nieuwe brood niet
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "tongA", "tongB", "tong_praatA", "tong_praatB", "liktA", "liktB", "dicht", "dicht_praatA", "dicht_praatB"]
const INKT := Color("#35304A")
const INKT_L := Color("#6B6690")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"tongA": {"tong": 3.4, "scheel": 1, "oor": "vooruit"}, "tongB": {"tong": 2.6, "scheel": 1, "oor": "vooruit", "hy": -1}, "tong_praatA": {"tong": 2.4, "mond": 3, "oor": "vooruit", "hy": 1}, "tong_praatB": {"tong": 2.8, "scheel": 1, "oor": "vooruit"},
		"liktA": {"tong": 4.0, "hy": -5, "hx": 2, "oog": 3}, "liktB": {"tong": 2.4, "hy": -4, "hx": 2, "oog": 3},
		"dicht": {"oor": "hang", "hx": -1}, "dicht_praatA": {"oor": "vooruit", "hx": -1, "hy": 1}, "dicht_praatB": {"oor": "hang", "hx": -1}}
	g["ook"] = {"tong": "tongA", "likt": "liktA"}
	g["los"] = {}
	g["alleen_voor"] = (g["eigen"] as Dictionary).keys()
	return g

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if naam.begins_with("tong"): q["slurf"] = "op"
	elif naam.begins_with("likt"): q["slurf"] = "op2"
	elif naam.begins_with("dicht"): q["slurf"] = "voormond"
	return q

func _slurfstand(naam: String) -> Array: return [[28.5, 20, 7.5], [34.0, 16.4, 7.5], [36.4, 12.0, 7.4], [34.6, 9.6, 6.0], [32.2, 11.0, 4.4], [31.6, 13.4, 4.0]] if naam == "voormond" else super(naam)

func _oren() -> void:
	super()
	var t := float(p.get("tong", 0.0))
	if t <= 0.0: return
	# zijn mond open, en de tong eruit: breed, plat en zwart, met een glans
	_bol(Vector3(26.8, 12.8, 7.5), Vector3(3.9, 2.2, 4.4), MOND, "mondje")
	_bol(Vector3(26.0, 10.8, 7.5), Vector3(4.0, 1.7, 4.4), C["l"], "kaak")
	var a := Vector3(29.0, 13.0, 8.4)
	var b := a + Vector3(2.8, -0.9 - t * 0.5, 0.4)
	_staf(a, b, 2.0, 2.3, INKT, "tong", 0.0)
	_staf(b, b + Vector3(0.8, -t * 0.62, 0.3), 2.3, 2.0, INKT, "tong", 0.0)
	_kleur(b + Vector3(1.6, -t * 0.2, 0.8), Vector3(1.4, t * 0.34, 0.6), INKT_L, "tong")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if not p.get("scheel", 0): return
	var K := {"X": Color("#4A3F52"), "w": Color.WHITE}
	_erop(img, z, "oog_ver", [".XXX.", "XwwwX", "XXXwX", "XXXwX", ".XXX."], K, o, spiegel)
	_erop(img, z, "oog", [".XXXX.", "XwwwwX", "XwwXXX", "XwwXXX", "XwwwwX", ".XXXX."], K, o, spiegel)
