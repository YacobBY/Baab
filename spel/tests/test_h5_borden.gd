# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De vier zeilen naast elkaar mogen samen geen naar of heilig woord zijn, ook niet als er al een paar binnen zijn (gereedschap/woorden/grof.txt).

const H5 := preload("res://verhaal/hoofdstuk5.gd")

## Alle rijtjes die overblijven als er een paar zeilen weg zijn, van rechts naar links gelezen.
func _rijtjes(wie: Dictionary, punten: Array) -> Array:
	var rij := H5.LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return punten[wie[a]][0] > punten[wie[b]][0])
	var uit := []
	for k in range(1, 16):
		var over := range(4).filter(func(i: int) -> bool: return k & (1 << i)).map(func(i: int) -> String: return rij[i])
		if over.size() > 1: uit.append(over)
	return uit

func test_de_zeilen_zijn_samen_geen_naar_woord() -> void:
	var grof := {"رب": true, "بار": true}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	for q: Array in [["dak", "wacht", H5.OP_ZEE], ["dak", "lig", H5.OP_ZEE], ["kade", "lig", H5.AAN_DE_KADE]]:
		for rij: Array in _rijtjes(q[2], Platen.punten(q[0])["boot"][q[1]]):
			var woord := "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
			for g: String in grof: waar(not g in woord, "%s, %s: %s" % [q[0], q[1], " ".join(rij)])

## Elk bootje heeft zijn eigen plek, en elke lantaarn dobbert op zee: onder de einder, en boven de stad.
func test_elk_bootje_zijn_eigen_plek() -> void:
	for wie: Dictionary in [H5.OP_ZEE, H5.AAN_DE_KADE]:
		var plekken: Array = wie.values()
		plekken.sort()
		gelijk(plekken, [0, 1, 2, 3], "vier bootjes, vier plekken")
	for l: String in H5.LETTERS: waar(H5.VER[l][1] > 190 and H5.VER[l][1] < 197, "de lantaarn van %s dobbert op zee" % l)
