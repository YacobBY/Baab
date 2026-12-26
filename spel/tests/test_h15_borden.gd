# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er in de nacht van hoofdstukje 15 van rechts naar links naast elkaar staat: de lantaarns op zee, de zeilen in de haven, de letters in de stad, die op de leuningen met de Jaa van de wijzer, en
## je tas. Samen mag het nooit een naar of heilig woord zijn, in welke volgorde het kind ze ook thuisbrengt (gereedschap/woorden/grof.txt, en docs/VERHAAL-3.md, "Letters naast elkaar").

const H15 := preload("res://verhaal/hoofdstuk15.gd")
const Daknacht := preload("res://plekken/dak/daknacht.gd")

var grof := {"رب": true, "بار": true, "يس": true, "كس": true}

func _lees_lijst() -> void:
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true

func _ar(rij: Array) -> String: return "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))

## Dit rijtje, van rechts naar links gelezen: niets uit de lijst, geen vergif (Sien en Miem zonder Kaaf erachter), en Jaa of Kaaf nooit vlak voor Sien.
func _goed(rij: Array, waar_: String) -> void:
	var woord := _ar(rij)
	for g: String in grof: waar(not g in woord, "%s: daar staat %s" % [waar_, " ".join(rij)])
	for i in rij.size() - 1:
		waar(not (rij[i] in ["jaa", "kaaf"] and rij[i + 1] == "sien"), "%s: %s staat vlak voor Sien: %s" % [waar_, rij[i], " ".join(rij)])
		waar(not (rij[i] == "sien" and rij[i + 1] == "miem" and not (i + 2 < rij.size() and rij[i + 2] == "kaaf")), "%s: Sien vlak voor Miem, zonder Kaaf: %s" % [waar_, " ".join(rij)])

## Alles wat er kan staan als er pas een paar van zijn.
func _elk_deel(rij: Array, waar_: String) -> int:
	var n := 0
	for k in range(1, 1 << rij.size()):
		var over := range(rij.size()).filter(func(i: int) -> bool: return k & (1 << i)).map(func(i: int) -> String: return rij[i])
		if over.size() < 2: continue
		_goed(over, waar_)
		n += 1
	return n

func test_op_zee_en_in_de_haven() -> void:
	_lees_lijst()
	waar(grof.size() > 20, "de lijst is er: %d" % grof.size())
	var boot: Dictionary = Platen.punten("dak")["boot"]
	for q: Array in [["in de haven", func(l: String) -> float: return boot["lig"][Daknacht.PLAATS[l]][0]], ["als ze komen aanvaren", func(l: String) -> float: return boot["wacht"][Daknacht.PLAATS[l]][0]], ["ver op zee", func(l: String) -> float: return boot["ver"][l][0]]]:
		var rij: Array = H15.LETTERS.duplicate()
		rij.sort_custom(func(a: String, b: String) -> bool: return q[1].call(a) > q[1].call(b))
		gelijk(rij, ["miem", "laam", "sien", "kaaf"], "%s, van rechts naar links" % q[0])
		gelijk(_elk_deel(rij, q[0]), 11, "%s: elk deel ervan" % q[0])

## Wie er al thuis is brandt op vier huizen in de stad. Naast elkaar op een rij daken staan ze zo dat je ze samen leest: ook dan nooit iets naars, wie er ook al binnen is.
func test_in_de_stad() -> void:
	_lees_lijst()
	var stad: Dictionary = Platen.punten("dak")["stad"]
	for k in range(1, 16):
		var aan := []
		for i in 4: if k & (1 << i): for p: Array in stad[H15.LETTERS[i]]: aan.append([Vector2(p[0], p[1]), H15.LETTERS[i]])
		aan.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
		for i in aan.size():
			var rij := [aan[i]]
			for q: Array in aan.slice(i + 1): if absf(q[0].y - rij[-1][0].y) <= 9.0 and rij[-1][0].x - q[0].x <= 34.0: rij.append(q)
			var letters := rij.map(func(q: Array) -> String: return q[1])
			for n in range(2, letters.size() + 1): _goed(letters.slice(0, n), "op de daken")

## Bij de trap staan er drie losse letters: Miem en Sien op hun leuning, en Jaa op het bord aan de paal, helemaal links. Jaa komt dus na Sien, en nooit ervoor. Ook als het tekenvlak open is.
func test_bij_de_trap() -> void:
	_lees_lijst()
	var trap: Dictionary = Platen.punten("grotetrap")
	for waar_: String in ["letter", "boven"]:
		var x := {"miem": trap["leuning"]["rechts"][waar_][0], "sien": trap["leuning"]["links"][waar_][0]}
		waar(x["miem"] > x["sien"], "Miem zit rechts, langs de bootjes")
		if waar_ == "letter": waar(x["sien"] > trap["borden"]["wijzer"]["midden"][0] + 20, "en Jaa hangt links van Sien")
		else: waar(trap["borden"]["wijzer"]["midden"][1] - trap["leuning"]["links"]["boven"][1] > 80, "Jaa hangt dan ver onder Sien, achter het tekenvlak")
	gelijk([H15.KANT["miem"], H15.KANT["sien"]], ["rechts", "links"], "elk op zijn eigen leuning")

func test_op_je_tas() -> void:
	_lees_lijst()
	var nieuw: Array = Staat.BEGIN[15]["thuis"].filter(func(l: String) -> bool: return not l in Staat.BEGIN[11]["thuis"])
	gelijk(nieuw, ["kaaf", "laam", "miem", "sien"], "van rechts naar links")
	_goed(nieuw, "op je tas")

func test_van_elke_letter_vraagt_stip_er_een() -> void:
	gelijk([H15.VRAAG.keys(), Daknacht.PLAATS.size()], [H15.LETTERS as Array, 4], "vier letters, vier vragen, vier plekken")
