# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil op zijn kruk met zijn lijst op schoot en een pen in zijn slurf (verhaal 6, hoofdstukje 5). Net als nabil@kruk: zijn voetpunt is dat van de kruk zelf. Op de lijst staan alleen streepjes: het woord schrijft het spel.
##   schrijft (A en B)   weer een bootje binnen;  laat_zien (_praat)  hij houdt de lijst naar je toe. Waar er dan letters op passen staat in de .json bij `anker` als `lijst` (het midden; 24 bij 18 kunstpixels)
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "schrijftA", "schrijftB", "laat_zien", "laat_zien_praatA", "laat_zien_praatB", "slaaptA", "slaaptB"]
const Zes := preload("res://kern/dieren/nabil6.gd")
const PAPIER := Color("#FFF6DF")
const PLANK := Color("#B98A54")
const INKT := Color("#8E93B8")
const STANDEN := {
	"pen": [[28.5, 20, 7.5], [32.6, 16.0, 8.4], [36.0, 13.6, 9.6], [38.6, 14.8, 10.4], [40.2, 14.0, 10.8]],
	"pen2": [[28.5, 20, 7.5], [32.8, 16.0, 7.6], [36.6, 13.6, 7.6], [39.4, 14.6, 7.4], [41.2, 13.6, 7.2]],
	"pen3": [[28.5, 20, 7.5], [32.6, 16.4, 6.0], [35.8, 16.4, 3.0], [37.0, 20.0, 0.0], [37.4, 24.0, -1.4]],
}

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"rust": {}, "knipper": {"oog": 3}, "kijk": {"oor": "perk", "hx": -1, "hy": 1}, "praatA": {"mond": 3, "oor": "perk", "hy": 1}, "praatB": {}, "blijA": {"oog": 1, "mond": 1, "oor": "perk"}, "blijB": {"oog": 1, "mond": 1, "oor": "perk", "hy": 1},
		"wuifA": {"mond": 1, "oor": "perk"}, "wuifB": {"mond": 1, "oor": "perk"}, "schrijftA": {"oog": -1, "hy": -1}, "schrijftB": {"oog": -1, "hy": -1}, "laat_zien": {"oor": "vooruit"}, "laat_zien_praatA": {"oor": "vooruit", "mond": 3, "hy": 1}, "laat_zien_praatB": {"oor": "vooruit"},
		"slaaptA": {"oog": 3, "oor": "hang", "hy": -3}, "slaaptB": {"oog": 3, "oor": "hang", "hy": -4}}
	g["ook"] = {"schrijft": "schrijftA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	q["kruk"] = true
	q["slurf"] = {"schrijftA": "pen", "schrijftB": "pen2", "wuifA": "wuifA", "wuifB": "wuifB", "slaaptA": "kruk", "slaaptB": "kruk"}.get(naam.trim_suffix("~"), "pen3")
	return q

func _slurfstand(naam: String) -> Array: return STANDEN[naam] if STANDEN.has(naam) else super(naam)

func model() -> void:
	super()
	var naam := str(p["naam"])
	if not naam.begins_with("slaapt"): Zes._vasthouden(self, "pen", _punt["bek"])
	var toont := naam.begins_with("laat_zien")
	# het plankje met zijn lijst: plat op zijn knieen, of rechtop naar je toe
	_T = Transform3D(Basis(Vector3.UP, -0.10) * Basis(Vector3.BACK, -0.92 if toont else -0.30), Vector3(12.0, ZITTING + (8.6 if toont else 8.4), 3.8 if toont else 3.6))
	_doos(Vector3.ZERO, Vector3(5.6, 0.6, 7.2), PLANK, "plank", 0.4)
	_doos(Vector3(0, 0.8, 0), Vector3(4.9, 0.35, 6.4), PAPIER, "papier", 0.2)
	if not toont: for i in 4: for j in 2: _kleur(Vector3(3.0 - i * 2.0, 1.0, -3.0 + j * 5.6), Vector3(0.36, 1.2, 1.9), INKT, "papier")
	_wijs("lijst", Vector3(0, 1.1, 0))
	_T = Transform3D.IDENTITY

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["lijst"] = []
	for r in 4:
		var q := _naar(_punt["lijst"], 0)
		uit["lijst"].append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
	return uit
