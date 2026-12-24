# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het nagemaakte hoofdstukje (roepstukje.gd) van begin tot eind, met elk soort kind. In de rust-stand.

const STAPPEN := ["praten", "wekken", "schrijven", "alleen", "fluisteren", "bootjes", "klaar"]

func _stukje(antwoorden: Array, daarna: String, mag := true) -> Dictionary:
	Oor.set_script(load("res://kern/oor.gd"))
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = antwoorden
	Oor.daarna = daarna
	Oor.mag = mag
	var h := await hoofd()
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 2
	var stukje: RefCounted = load("res://tests/roepstukje.gd").new()      # vasthouden: anders is het weg zodra het moet wachten
	stukje.speel(r)
	var wakker := {}
	for i in 3000:
		await beelden()
		if r.gestopt: break
		if r._stap == "bootjes": wakker = RoepPlek.wakker(r)
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	var uit := {"stappen": r.stappen, "wakker": wakker, "geteld": Staat.gegevens["geteld"].duplicate(), "beurten": Oor.gevraagd.size(), "liggen": r.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.doek])}
	ruim_op()
	Oor.set_script(load("res://kern/oor.gd"))
	return uit

func _heel(u: Dictionary, wat: String) -> void:
	gelijk(u["stappen"], STAPPEN, wat + ": van begin tot eind")
	gelijk(u["wakker"], {"a": "baa", "b": "noen alif", "c": "alif", "d": "alif baa"}, wat + ": alle letters wakker")
	gelijk(u["liggen"], [["alif", false], ["raa", false]], wat + ": allebei de bootjes binnen")

func test_goed() -> void:
	var u := await _stukje([], "goed")
	_heel(u, "goed")
	gelijk([u["beurten"], u["geteld"].get("schrijf_keer"), u["geteld"].get("roep_goed")], [6, 1.0, 5.0], "zes keer geroepen, en alleen Noen geschreven")

func test_stem() -> void:
	var u := await _stukje([], "stem")
	_heel(u, "stem")
	gelijk([u["beurten"], u["geteld"].get("schrijf_keer")], [12, 1.0], "elke keer een tweede kans, en niemand hoeft te schrijven")

func test_stil() -> void:
	var u := await _stukje([], "stil")
	_heel(u, "stil")
	gelijk([u["geteld"].get("schrijf_keer"), u["geteld"].get("roep_hand"), u["geteld"].get("roep_zelf")], [4.0, 3.0, 2.0], "een per rijtje, een alleen, en Noen; de andere roepen zelf")

func test_geen_microfoon() -> void:
	var u := await _stukje([], "goed", false)
	_heel(u, "geen microfoon")
	gelijk([u["beurten"], u["geteld"].get("schrijf_keer")], [0, 4.0], "er wordt nooit geluisterd")

## Een beetje van alles door elkaar, en halverwege valt de microfoon weg.
func test_van_alles() -> void:
	var u := await _stukje(["stil", "goed", "weg", "stem", "goed", "stil", "geen", "geen"], "geen")
	_heel(u, "van alles")

## Wat er klaargezet wordt terwijl het spel nog laadt.
func test_vooruit() -> void:
	var h := await hoofd()
	var onder := Control.new()
	h.add_child(onder)
	for stuk: Callable in load("res://tests/roepstukje.gd").vooruit(): stuk.call(onder)
	await beelden(2)
	gelijk(onder.get_child_count(), 4, "drie letters en een bord")
	ruim_op()
