# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De zeilen naast elkaar bij het tuinhuis: op zee vier, en in de haven acht. Samen mogen ze geen naar of heilig woord zijn, wie er ook al binnen is (gereedschap/woorden/grof.txt).

const H10 := preload("res://verhaal/hoofdstuk10.gd")

## Alle rijtjes die overblijven als er een paar zeilen weg zijn, van rechts naar links gelezen.
func _rijtjes(wie: Dictionary, punten: Array) -> Array:
	var rij := wie.keys()
	rij.sort_custom(func(a: String, b: String) -> bool: return punten[wie[a]][0] > punten[wie[b]][0])
	var uit := []
	for k in range(1, 1 << rij.size()):
		var over := range(rij.size()).filter(func(i: int) -> bool: return k & (1 << i)).map(func(i: int) -> String: return rij[i])
		if over.size() > 1: uit.append(over)
	return uit

func test_de_zeilen_zijn_samen_geen_naar_woord() -> void:
	var grof := {"رب": true, "بار": true, "ديوت": true}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	var boot: Dictionary = Platen.punten("tuinhuis")["boot"]
	var rijen: Array = ["wacht", "ver"].map(func(k: String) -> Array: return _rijtjes(H10.PLAATS, boot[k])).reduce(func(a: Array, b: Array) -> Array: return a + b, [])
	## In de haven liggen de vier van verhaal 1 er altijd al: daar komen er een paar bij.
	rijen += _rijtjes(H10.ER_AL.merged(H10.PLAATS), boot["lig"]).filter(func(rij: Array) -> bool: return H10.ER_AL.keys().all(func(l: String) -> bool: return l in rij))
	waar(rijen.size() > 30, "%d rijtjes" % rijen.size())
	for rij: Array in rijen:
		var woord := "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
		for g: String in grof: waar(not g in woord, "daar staat %s" % " ".join(rij))

func test_elk_bootje_zijn_eigen_plek() -> void:
	var plekken: Array = H10.PLAATS.values() + H10.ER_AL.values()
	plekken.sort()
	gelijk(plekken, [0, 1, 2, 3, 4, 5, 6, 7], "acht bootjes, acht plekken")
	gelijk(H10.PLAATS.keys().all(func(l: String) -> bool: return l in H10.LETTERS and l in H10.VRAAG), true, "van elke letter vraagt Stip er een")
