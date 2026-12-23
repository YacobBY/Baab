# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het oor aan de kant van het spel, met een nagedane pagina: wat het spel stuurt komt in `gestuurd`, en `zeg()` is wat de pagina terugzegt.
## Het luisteren zelf wordt getoetst in oor/proef/.

const Echt := preload("res://kern/oor.gd")
var gestuurd: Array = []
var praat := [false]
var klaar: Array = []

func _oor(mag := true) -> Node:
	Staat.bewaart = false
	Staat.begin_opnieuw()
	var o := Echt.new()
	o.stuur = func(soort: String, gegevens := {}) -> void: gestuurd.append([soort, gegevens])
	o.met_pagina = func() -> bool: return true
	o.spel_praat = func() -> bool: return praat[0]
	boom().root.add_child(o)
	if mag: o._op_bericht("oor.mic", {"stand": "mag"})
	return o

func _soorten() -> Array: return gestuurd.map(func(g: Array) -> String: return g[0])
## Begint een beurt zonder erop te wachten; de uitkomst komt in `klaar`.
func _begin(o: Node, verwacht := PackedStringArray(["naam_baa"]), s := 6.0) -> int:
	klaar.clear()
	(func() -> void: klaar.append(await o.beurt(verwacht, s))).call()
	return o._nr

func test_zonder_pagina_is_er_geen_oor() -> void:
	var o := Echt.new()
	boom().root.add_child(o)
	o.met_pagina = func() -> bool: return false
	gelijk(o.nu, "uit", "in het begin")
	o.laad()
	gelijk(o.nu, "geen", "na laden")
	waar(not o.kan(), "kan niet")
	waar(not await o.vraag_microfoon(), "vragen heeft geen zin")
	gelijk(await o.beurt(PackedStringArray(["naam_baa"]), 6.0), {"soort": "geen", "wie": ""}, "beurt")
	o.free()

func test_laden() -> void:
	var o := _oor(false)
	var gezien: Array = []
	o.toestand.connect(func(n: String) -> void: gezien.append(n))
	o.laad()
	o.laad()
	gelijk(_soorten(), ["laad"], "maar een keer ophalen")
	o._op_bericht("oor.toestand", {"naam": "laadt", "deel": 0.4})
	gelijk([o.nu, o.voortgang], ["laadt", 0.4], "onderweg")
	o._op_bericht("oor.toestand", {"naam": "klaar", "deel": 1.0})
	gelijk(gezien, ["laadt", "klaar"], "toestanden")
	waar(not o.kan(), "geladen is nog geen microfoon")
	o._op_bericht("oor.mic", {"stand": "mag"})
	gelijk([gezien, o.kan()], [["laadt", "klaar", "klaar"], true], "het signaal komt ook als kan() verandert")
	o.free()

func test_microfoon_mag_en_mag_niet() -> void:
	var o := _oor(false)
	var uit: Array = []
	var vraag := func() -> void: uit.append(await o.vraag_microfoon())
	vraag.call()
	await beelden(2)
	o._op_bericht("oor.mic", {"stand": "vraagt"})
	await beelden(2)
	gelijk([_soorten(), uit], [["mic"], []], "nog geen antwoord")
	o._op_bericht("oor.mic", {"stand": "nee", "waarom": "geweigerd"})
	await beelden(2)
	gelijk([uit, o.nu, o.kan()], [[false], "geen", false], "geweigerd")
	vraag.call()                                   # het oortje met het streepje: nog eens vragen mag altijd
	o._op_bericht("oor.mic", {"stand": "mag"})
	await beelden(2)
	gelijk([uit, o.nu, o.kan()], [[false, true], "uit", true], "en nu wel")
	o.free()

func test_niemand_antwoordt() -> void:
	var o := _oor(false)
	o.vraag_s = 0.1
	var t := Time.get_ticks_msec()
	waar(not await o.vraag_microfoon(), "geen antwoord is nee")
	waar(Time.get_ticks_msec() - t < 1000, "op tijd")
	waar(o.nu != "geen", "maar nog niet geweigerd")
	o._op_bericht("oor.mic", {"stand": "mag"})
	waar(o.kan(), "een laat ja telt ook")
	o.free()

func test_een_beurt() -> void:
	var o := _oor()
	var nr := _begin(o)
	gelijk(gestuurd[-1], ["beurt", {"nr": nr, "verwacht": ["naam_baa"], "seconden": 6.0}], "vraag aan de pagina")
	gelijk(o.nu, "luistert", "toestand")
	o._op_bericht("oor.open", {"nr": nr})
	o._op_bericht("oor.sterkte", {"nr": nr, "hard": 0.5})
	gelijk(o.sterkte, 0.5, "sterkte")
	o._op_bericht("oor.uitslag", {"nr": nr + 7, "hoe": "stil", "wie": ""})
	gelijk(klaar, [], "de uitslag van een andere beurt telt niet")
	o._op_bericht("oor.uitslag", {"nr": nr, "hoe": "goed", "wie": "naam_baa", "na": 0.3})
	gelijk(klaar, [{"soort": "goed", "wie": "naam_baa"}], "uitslag")
	gelijk([o.nu, o.sterkte], ["uit", 0.0], "daarna")
	for soort: String in ["stem", "stil", "stil", "weg", "geen"]:
		nr = _begin(o)
		o._op_bericht("oor.uitslag", {"nr": nr, "hoe": soort, "wie": ""})
		gelijk(klaar, [{"soort": soort, "wie": ""}], soort)
	var g: Dictionary = Staat.gegevens["geteld"]
	gelijk([g.get("oor_goed"), g.get("oor_stem"), g.get("oor_stil"), g.has("oor_weg")], [1.0, 1.0, 2.0, false], "geteld")
	waar(o.kan(), "een keer geen microfoon kan pech zijn")
	nr = _begin(o)
	o._op_bericht("oor.uitslag", {"nr": nr, "hoe": "geen", "wie": ""})
	gelijk([o.kan(), o.nu], [false, "geen"], "twee keer achter elkaar niet")
	o._op_bericht("oor.mic", {"stand": "mag"})
	waar(o.kan(), "tot hij weer mag")
	nr = _begin(o, PackedStringArray())
	o._op_bericht("oor.uitslag", {"nr": nr, "hoe": "goed", "wie": ""})
	gelijk([klaar, g.get("oor_goed")], [[{"soort": "goed", "wie": ""}], 1.0], "zeg eens hoi: goed, maar het telt niet mee")
	o.free()

func test_stoppen_en_opnieuw() -> void:
	var o := _oor()
	_begin(o)
	o.stop()
	gelijk([klaar, _soorten()[-1], o.nu], [[{"soort": "weg", "wie": ""}], "stop", "uit"], "stop")
	o.stop()
	gelijk(_soorten().count("stop"), 1, "nog eens stoppen doet niets")
	_begin(o)
	_begin(o)
	gelijk(klaar, [{"soort": "weg", "wie": ""}], "een nieuwe beurt breekt de vorige af")
	klaar.clear()
	o._op_bericht("oor.mic", {"stand": "nee"})
	gelijk([klaar, o.nu, o.kan()], [[{"soort": "geen", "wie": ""}], "geen", false], "de toestemming ging weg, midden in een beurt")
	o.free()

## Zegt het spel zelf iets, dan hoort de pagina dat voor de beurt begint, en ook midden in een beurt.
func test_het_spel_hoort_zichzelf_niet() -> void:
	var o := _oor()
	praat[0] = true
	await beelden(2)
	gelijk(gestuurd, [["dicht", {"ja": true}]], "het spel praat")
	praat[0] = false
	_begin(o)
	gelijk(_soorten(), ["dicht", "dicht", "beurt"], "eerst: het is weer stil; dan pas de beurt")
	gelijk(gestuurd[1], ["dicht", {"ja": false}], "stil")
	praat[0] = true
	await beelden(2)
	praat[0] = false
	await beelden(2)
	gelijk(_soorten().slice(3), ["dicht", "dicht"], "midden in een beurt, een keer per verandering")
	gelijk(klaar, [], "en de beurt loopt door")
	o.free()

func test_een_pagina_die_hangt() -> void:
	var o := _oor()
	o.hartslag_s = 0.15
	var nr := _begin(o)
	for i in 6:
		await boom().create_timer(0.05).timeout
		o._op_bericht("oor.sterkte", {"nr": nr, "hard": 0.0})
	gelijk(klaar, [], "zolang ze iets laat horen loopt de beurt")
	await boom().create_timer(0.3).timeout
	gelijk(klaar, [{"soort": "weg", "wie": ""}], "anders is hij afgebroken")
	o._op_bericht("oor.toestand", {"naam": "geen"})
	gelijk([o.nu, o.kan()], ["geen", false], "de brug zegt dat er geen oor is")
	o.free()
