# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## De tablet draait midden in hoofdstukje 20: terwijl Haa naar de ezel springt, terwijl het kind in de lucht schrijft, als hij uit zijn raam zwaait, en als Baba het bord over het dak draagt.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.2)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")]))
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)

func test_haa_springt_naar_de_ezel() -> void:
	_met_microfoon("goed")
	var r := await _na("", RECHTOP)
	var wissel := func() -> bool: return r._boven != null and r._boven.get_children().any(func(n: Node) -> bool: return n is LetterWissel)
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return wissel.call(), "Haa springt van het tekenvlak")
	await _draai("Haa naar de ezel springt")
	await _wacht(func() -> bool: return r.is_af("wand"), "hij landt gewoon op het bord")
	gelijk([r.wereld.ding("rivierbord")["naam"], wissel.call()], ["rivierbord#licht", false], "en dat geeft licht")
	await _eind()

func test_in_de_lucht() -> void:
	var r := await _na("boven", RECHTOP)
	if await _tot("lucht_sjien", "schrijf") and await _uitgepraat():
		var v := r.vlak
		await _draai("het kind in de lucht schrijft")
		waar(is_same(r.vlak, v) and v.size == Vector2(r.wereld.size.x, r.paneel.position.y), "de lucht vult het beeld weer")
		_schrijf_zelf(r.vlak, "sjien")
		await _wacht(func() -> bool: return r.is_af("lucht_sjien"), "Sjien komt thuis")
	await _eind()

func test_baba_met_het_bord() -> void:
	var r := await _na("bord", RECHTOP)
	await _wacht(func() -> bool: return r.wereld.dier("baba").loopt(), "Baba loopt over het dak")
	await _draai("Baba het bord over het dak draagt")
	await _wacht(func() -> bool: return r.is_af("hangt"), "en hangt het op")
	gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord and not n.is_queued_for_deletion()).size(), 1, "het hangt er een keer")
	await _eind()

func test_hij_zwaait() -> void:
	var r := await _na("hangt", RECHTOP)
	await _tikt("hierbord")
	if await _wacht(func() -> bool: return r._spreekt == "hij_zwaait_naar_ons", "hij zwaait"):
		await _draai("hij uit zijn raam zwaait")
		waar(r.wereld.toneel().has_node("torenzwaai"), "het raam is er nog")
		await _wacht(func() -> bool: return r.is_af("zwaait"), "en het verhaal gaat verder")
		waar(not r.wereld.toneel().has_node("dakrand"), "en jullie staan weer gewoon op het dak")
	await _eind()
