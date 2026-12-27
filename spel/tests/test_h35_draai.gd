# SPDX-License-Identifier: GPL-3.0-or-later
extends H35proef
## De tablet draait midden in hoofdstukje 35: terwijl het kind op het glas schrijft, terwijl het aan het wiel draait, onder de dans, en met de kwast op het lege bord.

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

func test_aan_het_wiel() -> void:
	var r := await _na("olie", RECHTOP)
	await _tikt("wiel")
	if await _wacht(func() -> bool: return r.groot is LampVlak, "de grote lamp"):
		await _draai("het kind draait")
		gelijk(r.groot.size, Vector2(r.wereld.size.x, roundf(r.paneel.position.y)), "de lamp vult het beeld weer")
		await _wacht(func() -> bool: return r.is_af("wiel"), "en het liedje loopt uit")
	await _eind()

func test_op_het_glas() -> void:
	var r := await _na("lucht_saad", RECHTOP)
	if await _tot("lucht_taa_dik", "schrijf") and await _uitgepraat():
		await _draai("het kind op het glas schrijft")
		waar(r.vlak.size == Vector2(r.wereld.size.x, r.paneel.position.y), "het glas vult het beeld weer")
		_schrijf_zelf(r.vlak, "taa_dik")
		await _wacht(func() -> bool: return r.is_af("lucht_taa_dik"), "de dikke Taa komt thuis")
	await _eind()

func test_onder_de_dans() -> void:
	var r := await _na("trommel", RECHTOP)
	if await _wacht(func() -> bool: return r.wereld.toneel().has_node("schaduwdans"), "ze dansen"):
		await _draai("ze dansen")
		await _wacht(func() -> bool: return r.is_af("dans"), "en ze dansen door")
	await _eind()

func test_op_het_lege_bord() -> void:
	var r := await _na("pot", RECHTOP)
	if await _wacht(func() -> bool: return r.groot is EigenNaam, "het lege bord"):
		_krabbel(r.groot)
		await _draai("het kind zijn naam schrijft")
		waar(r.groot is EigenNaam and not r.groot.leeg(), "wat er stond staat er nog")
		_tik_midden(r.groot.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return r.is_af("naam"), "en het hangt")
	await _eind()
