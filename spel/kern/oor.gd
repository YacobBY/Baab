# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het oor: luistert of het kind iets zegt.  (Plaatsvervanger: er is geen microfoon; van: oor.)
signal toestand(naam: String)
var nu := "geen"          ## uit laadt klaar luistert geen
var sterkte := 0.0        ## 0 tot 1: hoe hard het nu klinkt
func laad() -> void: pass
func kan() -> bool: return false
func vraag_microfoon() -> bool: return false
func beurt(_verwacht: PackedStringArray, _seconden: float) -> Dictionary: return {"soort": "geen", "wie": ""}
func stop() -> void: pass
