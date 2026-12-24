# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De zeilen op de kade van hoofdstukje 6 staan naast elkaar, op zee en binnen: altijd alle vier. Samen mogen ze geen naar of heilig woord zijn, welk bootje er ook al binnen is
## (gereedschap/woorden/grof.txt).

const H6 := preload("res://verhaal/hoofdstuk6.gd")

func test_de_zeilen_zijn_samen_geen_naar_woord() -> void:
	var grof := {"رب": true, "بار": true}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	var boot: Dictionary = Platen.punten("kade")["boot"]
	for binnen: Array in [[], ["noen"], ["raa"], ["noen", "raa"]]:      # Noen en Raa wachten eerst op zee
		var waar_ze_zijn := {}
		for l: String in H6.LIGT: waar_ze_zijn[l] = boot["wacht" if H6.LADING.has(l) and not l in binnen else "lig"][H6.LIGT[l]]
		var rij := waar_ze_zijn.keys()                       # van rechts naar links gelezen
		rij.sort_custom(func(a: String, b: String) -> bool: return waar_ze_zijn[a][0] > waar_ze_zijn[b][0])
		gelijk(rij, ["raa", "alif", "noen", "baa"], "met %s binnen: de volgorde uit VERHAAL-2.md" % [binnen])
		var woord := "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
		for g: String in grof: waar(not g in woord, "met %s binnen: %s" % [binnen, " ".join(rij)])
	var plekken: Array = H6.LIGT.values()
	plekken.sort()
	gelijk(plekken, [0, 1, 2, 3], "vier bootjes, vier plekken")
