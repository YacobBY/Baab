# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## "Voor grote mensen": wat het spel onthield staat er per hoofdstukje en per letter, en alles past in de breedte.

func _teksten(k: Node) -> PackedStringArray:
	var uit: PackedStringArray = []
	for c in k.get_children():
		if c is Label: uit.append(c.text)
		uit.append_array(_teksten(c))
	return uit

func test_wat_er_geteld_is() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var h := await hoofd(maat)
		Staat.gegevens["geteld"] = {"keer_1": 2.0, "duur_1": 185.0, "keer_3": 1.0, "duur_3": 330.0, "oor_goed": 4.0, "andere_bekend": 1.0, "andere_puntje": 2.0}
		Staat.gegevens["geschreven"] = {"baa": {"gleuf": 1.0, "pijlen": 2.0, "hoofd": 1.0}, "alif": {"gleuf": 1.0, "pijlen": 0.0, "hoofd": 0.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["Hoofdstukje 1: 2 keer gespeeld, de laatste keer in 3 minuten en 5 tellen.", "Hoofdstukje 3: 1 keer gespeeld", "Baa: 4 keer geschreven, waarvan 1 uit het hoofd.", "Alif: 1 keer geschreven.", "Een andere letter dan bedoeld: 3.", "meteen gehoord: 4"]: waar(q in t, q)
		waar(not "Hoofdstukje 2:" in t and not "Noen:" in t, "wat er nog niet gebeurde staat er niet")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= maat.x, "past in de breedte: %s" % k)
		ruim_op()

## Zit het tweede verhaal erin, dan staat er ook wat dat leert, met de namen van de twee nieuwe klinkertekens. Zit het er niet in, dan noemt de bladzijde het niet.
func test_het_tweede_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {6: "res://tests/nep/hoofdstuk6.gd" if er else "res://tests/nep/nog_niet.gd"}
		var h := await hoofd()
		if er:
			Staat.gegevens["geteld"] = {"keer_5": 1.0, "duur_5": 60.0, "keer_6": 2.0, "duur_6": 185.0}
			Staat.gegevens["geschreven"] = {"waaw": {"gleuf": 1.0}, "krul": {"gleuf": 1.0, "hoofd": 1.0}, "istreepje": {"pijlen": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["Taa, Waaw, Daal en Jaa", "damma", "kasra", "Rana, Nabil, Noera, Yara en de tuinman: VoxCPM2", "Hoofdstukje 5: 1 keer", "Verhaal 2, hoofdstukje 1: 2 keer gespeeld, de laatste keer in 3 minuten", "Waaw: 1 keer geschreven.", "Het krulletje: 2 keer geschreven, waarvan 1 uit het hoofd.", "Het streepje eronder: 1 keer geschreven."]:
			gelijk(q in t, er, "tweede verhaal %s: %s" % ["erin" if er else "nog niet", q])
		waar("fatha" in t and ("Baba, Rana en Nabil:" in t) != er, "en wat er over het eerste staat blijft")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

func _muis(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if neer else 0
	e.position = p
	e.global_position = p
	e.pressed = neer
	_vp.push_input(e, true)

## De bladzijde is langer dan een telefoon. Begint de vinger op een knop, dan rolt hij ook, en is dat geen tik op die knop. Een gewone tik doet het nog.
func test_vegen_vanaf_een_knop() -> void:
	var h := await hoofd()
	var s: Scherm = await h.ga("ouder")
	await beelden(3)
	var rol: ScrollContainer = s.find_children("*", "ScrollContainer", true, false)[0]
	var knop: Control = s._lijst.get_node("ondertitel_regel")
	var p := knop.get_global_rect().get_center()
	_muis(p, true)
	for i in 10:
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.relative = Vector2(0, -12)
		e.position = p + Vector2(0, -12 * (i + 1))
		e.global_position = e.position
		_vp.push_input(e, true)
		await beelden()
	_muis(p + Vector2(0, -120), false)
	await beelden(3)
	waar(rol.scroll_vertical > 90, "de bladzijde rolt mee: %d" % rol.scroll_vertical)
	gelijk(Staat.instelling("ondertitel"), null, "en er is niets gekozen")
	rol.scroll_vertical = 0
	await beelden(20)
	rol.scroll_vertical = 0
	await beelden(2)
	knop = s._lijst.get_node("ondertitel_regel")
	for neer: bool in [true, false]: _muis(knop.get_global_rect().get_center(), neer)
	await beelden(3)
	gelijk(Staat.instelling("ondertitel"), "regel", "een tik kiest hem wel")
	ruim_op()
