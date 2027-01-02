# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Een oor voor proeven: geeft na elkaar de antwoorden uit `antwoorden`, en daarna altijd `daarna`.
signal toestand(naam: String)
var nu := "klaar"
var sterkte := 0.0
var waarom := ""                       ## dat vraagt "Voor grote mensen" als er geen microfoon is
var antwoorden: Array = []
var daarna := "goed"
var gevraagd: Array = []               ## wat het verhaal verwachtte, per beurt
var tijdens: Callable                  ## doe dit terwijl er geluisterd wordt
func laad() -> void: pass
func kan() -> bool: return true
func vraag_microfoon() -> bool: return true
func stop() -> void: pass
func laat_maar() -> void: pass
func beurt(verwacht: PackedStringArray, _seconden: float) -> Dictionary:
	gevraagd.append(Array(verwacht))
	nu = "luistert"
	toestand.emit(nu)
	await get_tree().process_frame
	if tijdens.is_valid(): tijdens.call()
	nu = "klaar"
	toestand.emit(nu)
	var komt: Variant = antwoorden.pop_front() if not antwoorden.is_empty() else daarna
	if komt is Dictionary: return komt                       # {"soort": "goed", "wie": "naam_miem"}: dit kind roept een van de andere die ook goed zijn
	var soort: String = komt
	return {"soort": soort, "wie": verwacht[0] if soort == "goed" and not verwacht.is_empty() else ""}
## Het kiesscherm van de spelletjes vraagt dit ook: er staat geen vraag meer open, en de herkenner is binnen.
func vraagt() -> bool: return false
func herkent() -> bool: return true
