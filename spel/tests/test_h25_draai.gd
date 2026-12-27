# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## De tablet draait midden in hoofdstukje 25: terwijl het kind in de lucht schrijft, als het goud over de daken loopt, als de poot uit de toren komt, en als je bordje naar zijn plek vliegt.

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

func test_in_de_lucht() -> void:
	var r := await _na("lamp", RECHTOP)
	if await _tot("lucht_chaa", "schrijf") and await _uitgepraat():
		await _draai("het kind in de lucht schrijft")
		_schrijf_zelf(r.vlak, "chaa")
		await _wacht(func() -> bool: return r.is_af("lucht_chaa"), "Chaa komt thuis")
	await _eind()

func test_het_goud_over_de_daken() -> void:
	_met_microfoon("goed")
	var r := await _na("goud", RECHTOP)
	if await _wacht(func() -> bool: return r.wereld != null and r.wereld.toneel().has_node("stadgoud"), "het goud loopt"):
		await _draai("het goud over de daken loopt")
		await _wacht(func() -> bool: return r.is_af("naam"), "en het verhaal gaat verder")
		waar(not r.wereld.toneel().has_node("stadgoud") and r._boven.get_node_or_null("vonken") == null, "dan is het weer weg")
	await _eind()

func test_de_poot_uit_de_toren() -> void:
	var r := await _na("cadeau", RECHTOP)
	await _tikt("toren5")
	if await _wacht(func() -> bool: return r.wereld.toneel().has_node("torenpoot"), "het raam in de toren"):
		await _draai("de poot uit de toren komt")
		await _wacht(func() -> bool: return r.is_af("wie"), "hij heeft het")
		waar(not r.wereld.toneel().has_node("torenpoot"), "en het raam is weer weg")
	await _eind()

func test_je_bordje_vliegt() -> void:
	_met_microfoon("goed")
	var r := await _na("verf", RECHTOP)
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return r.is_af("cadeau"), "geschilderd en gelezen")
	await _draai("je bordje naar zijn plek vliegt")
	await _wacht(func() -> bool: return r._stap == "wie" and r._wacht["soort"] == "tik", "voor wie is het?")
	gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), 1, "het hangt bij het pakje")
	await _eind()
