# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip.gd"
## Stip met haar eigen bordje om haar hals (verhaal 7, vanaf hoofdstukje 4, stap 3): een klein houten bordje aan een touwtje. Ze doet er alles mee wat ze anders ook doet, ook op haar plank (daar heet het
## stip@bordje/plank_rust ..., en onder de naam stip@bordjeplank/rust). Het hout is leeg: wat het kind schreef komt erop, en waar staat bij `anker` als `bord` (het midden; 12 bij 6 beeldpunten). Van achteren zie je alleen het touwtje.
##   leest             ze kijkt omlaag naar haar bordje, en houdt het vast
##   zwaait            haar staart heel hoog achter zich: ze haalt uit;  tikt  en daar tikt de stip precies op het puntje van de letter. Waar de stip is staat, zoals altijd, bij `anker` als `stip`
const HOUTJE := [Color("#E9C48C"), Color("#A9744C")]
const KOORD := Color("#8C6240")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"].merge({"leest": {"oog": -1, "oor": "vooruit"}, "zwaait": {"oog": 1, "oor": "perk"}, "tikt": {"oor": "perk", "mond": 1}})
	var ook := {}
	for h: String in g["ook"]: ook[h.replace("stip@plank/", "stip@bordjeplank/")] = g["ook"][h]
	g["ook"] = ook
	return g

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	match naam:
		"leest":
			s.merge({"knik": 0.24, "kop": [0.2, 0.0], "armv": [2.2, -0.6, 1.4, 3.6, -1.6, 0.6], "armd": [2.2, -0.6, 1.4, 3.6, -1.6, 0.6]}, true)
		"zwaait": s.merge({"heup": [-0.6, 6.2], "schuin": -0.04, "knik": -0.10, "staart": "na3", "zwiep": [-1.0, 5.0, 0.0], "beenv": LAAG, "beend": LAAG}, true)
		"tikt": s.merge({"heup": [-0.5, 7.9], "schuin": 0.10, "knik": -0.14, "staart": "stijf", "zwiep": [-3.0, 6.0, 0.0], "beenv": HOOG, "beend": HOOG}, true)
	return s

func _sjaal(m: Vector3) -> void:
	super(m)
	for kant: float in [-1.0, 1.0]: _staf(m + Vector3(2.4, 0.6, kant * 3.0), m + Vector3(4.6, -2.0, kant * 1.5), 0.42, 0.42, KOORD, "koord")
	var t := _T
	_T = t * Transform3D(Basis(Vector3.UP, PI / 4.0 + 0.06) * Basis(Vector3.RIGHT, -0.18), m + Vector3(4.6, -3.7, 0.7))
	_doos(Vector3.ZERO, Vector3(4.1, 2.4, 0.55), HOUTJE[1], "lijstje", 0.5)
	_doos(Vector3(0, 0, 0.4), Vector3(3.4, 1.7, 0.5), HOUTJE[0], "bordje", 0.3)
	_wijs("bord", Vector3(0, 0, 0.9))
	_T = t

## Waar het midden van haar bordje is, per houding en per kant, net als bij haar stip.
var _bij_het_bord := {}
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if _punt.has("bord"):
		var q := _naar(_punt["bord"], zicht)
		_bij_het_bord.get_or_add(p["naam"], [null, null, null, null])[[[0, 3], [1, 2]][zicht][int(spiegel)]] = [roundi(-q.x if spiegel else q.x), roundi(q.y)]
	return pl

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if _bij_het_bord.has(naam): uit["bord"] = _bij_het_bord[naam].map(func(q: Variant) -> Array: return q if q != null else _bij_het_bord[naam][0])
	return uit
