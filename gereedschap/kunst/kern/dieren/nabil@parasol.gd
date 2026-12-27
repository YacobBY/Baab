# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil met de te kleine parasol van Baba op zijn pet (verhaal 4, hoofdstukje 1): "Zon. Dan wil ik een hoed." De kleuren zijn die van de parasol zelf (plekken/strandpoort/spul.gd). Zo loopt en praat hij.
## Heeft Nabil hem, zet de parasol op de plek dan op parasol#weg: alleen de paal staat er nog.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "juichA", "juichB", "wuifA", "wuifB"]
const ROOD := Color("#F0776C")
const ROOM := Color("#FFF6E4")
const KNOP := Color("#F2C04A")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["los"] = {}
	g.erase("alleen_voor")
	return g

func houdingen() -> Array: return HEEFT

func _hoed() -> void:
	super()
	var scheef: float = {"loopA": 0.05, "loopB": -0.05, "juichA": -0.06, "juichB": 0.06, "blijA": 0.04, "blijB": -0.04}.get(str(p["naam"]), 0.0)
	_T = _T * _stelsel(Vector3(-0.4, 4.0, 0), 0.0, 0.0, scheef)
	_staf(Vector3(0, 0, 0), Vector3(0, 9.0, 0), 0.75, 0.75, Color("#C08A5E"), "paal")
	_bol(Vector3(0, 8.4, 0), Vector3(13.6, 6.0, 13.6), ROOD, "scherm")
	for i in 3: _kleur(Vector3(0, 8.4, 0), Vector3(30, 30, 2.5), ROOM, "scherm", Vector3(0, PI / 3.0 * i + 0.2, 0))      # de banen, als een ster
	_kleur(Vector3(0, 1.6, 0), Vector3(30, 2.2, 30), ROOD.darkened(0.3), "scherm")      # de onderkant ligt in de schaduw
	_bol(Vector3(0, 14.8, 0), Vector3(1.0, 1.5, 1.0), KNOP, "knop")
