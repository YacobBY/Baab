# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/nep_oor.gd"
## Een oor voor een kind dat even nadenkt. In echte tijd komt een antwoord pas na `na_s` tellen, en "stil" pas als de beurt om is; in de rust-stand meteen.
##   Oor.antwoorden = ["stil", "goed:naam_raa"]      met een naam erbij hoorde het dat kaartje; anders het eerste
##   Oor.daarna = "wacht"                            het kind denkt nog na: het oor blijft open tot iets de beurt afbreekt
## stop() breekt de beurt af, net als bij het echte oor: het antwoord blijft dan liggen voor de volgende.
var na_s := 0.6
var mag := true                        ## false = er is geen microfoon
var seconden: Array = []               ## zo lang wilde het verhaal luisteren, per beurt
var _loopt := false
var _weg := false
func kan() -> bool: return mag
func vraag_microfoon() -> bool: return mag
func stop() -> void: _weg = _loopt
func beurt(verwacht: PackedStringArray, s: float) -> Dictionary:
	gevraagd.append(Array(verwacht))
	seconden.append(s)
	var zegt: String = antwoorden.pop_front() if not antwoorden.is_empty() else daarna
	var soort := zegt.get_slice(":", 0)
	_loopt = true
	_weg = false
	nu = "luistert"
	toestand.emit(nu)
	await get_tree().process_frame
	if tijdens.is_valid(): tijdens.call()
	var over := (s if soort == "stil" else na_s) if not Hoofd.rust else 0.0
	while (over > 0.0 or soort == "wacht") and not _weg:
		await get_tree().process_frame
		if not Geluid.praat(): over -= get_process_delta_time()      # zegt het spel iets, dan is het oor dicht
	_loopt = false
	nu = "klaar"
	toestand.emit(nu)
	if _weg:
		antwoorden.push_front(zegt)
		return {"soort": "weg", "wie": ""}
	return {"soort": soort, "wie": (zegt.get_slice(":", 1) if ":" in zegt else verwacht[0]) if soort == "goed" and not verwacht.is_empty() else ""}
