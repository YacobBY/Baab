# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## De tablet draait midden in hoofdstukje 15: terwijl het kind zijn trap kiest, terwijl het in de lucht schrijft, als het raam in de toren groot in beeld is, en als je bord naar zijn plek vliegt.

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

## De letters op de leuning gaan mee, blijven even groot op het scherm, en blijven boven het tekenvlak.
func test_bij_het_kiezen() -> void:
	var r := await _na("", "rechts", RECHTOP)
	if await _tot("kies", "schrijf") and await _uitgepraat():
		await _s(1.0)
		await _draai("het kind zijn trap kiest")
		for l: String in ["miem", "sien"]:
			var hij: Control = r.wereld.toneel().get_node("leuning_" + l)
			var v := Rect2(hij.get_global_transform() * Vector2.ZERO, Vector2.ZERO).expand(hij.get_global_transform() * hij.size)
			waar(not r.vlak.get_global_rect().has_point(v.get_center()) and Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).has_point(v.get_center()) and v.size.x >= 47.9, "%s zit er nog, boven het vlak: %s" % [l, v])
		_schrijf_in_het_gat(r.vlak, "sien")
		await _wacht(func() -> bool: return r.is_af("links"), "en het kiest gewoon verder")
	await _eind()

func test_in_de_lucht() -> void:
	var r := await _na("halverwege", "rechts", RECHTOP)
	if await _tot("lucht_kaaf", "schrijf") and await _uitgepraat():
		var v := r.vlak
		await _draai("het kind in de lucht schrijft")
		waar(is_same(r.vlak, v) and v.size == Vector2(r.wereld.size.x, r.paneel.position.y), "de lucht vult het beeld weer")
		waar(r.wereld.omhoog() < 2.0, "en het beeld kijkt nog omhoog: %s" % r.wereld.omhoog())
		_schrijf_zelf(r.vlak, "kaaf")
		await _wacht(func() -> bool: return r.is_af("lucht_kaaf"), "Kaaf komt thuis")
	await _eind()

func test_bij_het_raam_in_de_toren() -> void:
	_met_microfoon("goed")
	var r := await _na("toren", "rechts", RECHTOP)
	await _tikt("tas:leeuwenbord")
	if await _wacht(func() -> bool: return r._spreekt == "hij_hoorde_je", "het raam"):
		await _draai("het raam in de toren groot in beeld is")
		waar(r.wereld.toneel().has_node("torenraam"), "het raam is er nog")
		await _wacht(func() -> bool: return r.is_af("vraag"), "en het verhaal gaat verder")
		waar(not r.wereld.toneel().has_node("torenraam") or r.wereld.toneel().get_node("torenraam").is_queued_for_deletion(), "dan is het weer weg")
	await _eind()

func test_terwijl_je_bord_naar_zijn_plek_vliegt() -> void:
	_met_microfoon("goed")
	var r := await _na("verf", "rechts", RECHTOP)
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return r.is_af("bord"), "geschilderd en gelezen")
	await _draai("je bord naar zijn plek vliegt")
	await _wacht(func() -> bool: return "baba_dus_woon_jij_hier" in zinnen, "dus woon jij hier")
	gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), 1, "het hangt boven je deur")
	waar(r.bord == null and r._boven.get_children().filter(func(n: Node) -> bool: return n is Bord and not n.is_queued_for_deletion()).is_empty(), "en het grote is weg")
	await _eind()
