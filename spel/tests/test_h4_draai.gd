# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## De tablet draait precies terwijl er iets op het glas ligt: de letter in de lucht, de toeter, het bord. Even later ligt alles goed, en het verhaal gaat gewoon verder.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.0)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank, r.bordwerk()._toeter].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")])) + [r.wereld.position]
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)
	for c: Variant in [r.vlak, r.bordwerk()._toeter]: if is_instance_valid(c): waar(Rect2(Vector2.ZERO, Vector2(_vp.size)).grow(1.0).encloses(c.get_global_rect()), "%s ligt in beeld terwijl %s: %s" % [c.get_class(), wat, c.get_global_rect()])

func test_terwijl_het_kind_in_de_lucht_schrijft() -> void:
	await _vanaf_stuk("nog_een_bootje", RECHTOP)
	if await _tot("nog_een_bootje", "schrijf"):
		await _draai("het kind in de lucht schrijft")
		if await _wacht(func() -> bool:
				if h.regie.vlak != null and is_instance_valid(h.regie.vlak): _schrijf(h.regie.vlak)
				return h.regie._wacht["soort"] == "zelf", "de letter staat er"): await _draai("de letter in de lucht staat")
		await _tot("van_wie")
	await _eind()

## Ook als het tekenvlak van een stil kind onder de toeter ligt.
func test_met_de_toeter() -> void:
	_met_microfoon("stil")
	await _vanaf_stuk("toeter", RECHTOP)
	if await _tot("toeter", "schrijf"):
		waar(h.regie.roep.in_de_lucht(), "het kind schrijft wie erop staat")
		await _draai("het kind Raa naschrijft")
		if await _tot("toeter_lang", "schrijf"): await _draai("de toeter er staat")
		await _tot("hutbord", "tik")
	await _eind()

func test_met_het_bord_van_de_hut() -> void:
	_met_microfoon("goed")
	await _vanaf_stuk("hutbord", RECHTOP)
	if await _tot("hutbord", "schrijf"):
		await _draai("het bord onder de hand ligt")
		await _tot("geheim")
	await _eind()

func test_terwijl_baba_de_trap_op_komt() -> void:
	await _vanaf_stuk("baba", RECHTOP)
	await _tot("baba", "tik")
	await _s(1.0)
	_tik_op("luik")
	if await _wacht(func() -> bool: return _hangt(h.regie, func(k: Node) -> bool: return k == h.regie.wereld.dier("baba")), "Baba in het trapgat"):
		await _draai("Baba op de trap staat")
		await _tot("donker")
		await _wacht(func() -> bool: return h.regie.wereld.avond, "het wordt donker")
		await _draai("het donker wordt")
		await _tot("klaar")
	await _eind()
