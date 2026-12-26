# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## De tablet draait midden in hoofdstukje 13: terwijl het kind een lichtje kiest, bij het bord van de viskraam, en van dichtbij bij de pan. Even later ligt alles goed.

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

func test_bij_de_lichtjes() -> void:
	_met_microfoon("goed")
	var r := await _na("nee", false, RECHTOP)
	if await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "de lichtjes zweven"):
		await _s(0.5)
		await _draai("het kind een lichtje kiest")
		await _zet_lichtjes(2)
		await _wacht(func() -> bool: return "tamr_dat_zijn_dadels" in zinnen, "en het kind kiest gewoon")
	await _eind()

func test_bij_het_bord_van_de_viskraam() -> void:
	_met_microfoon("goed")
	var r := await _na("pan", true, RECHTOP)
	if await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and r._wacht["wat"] == "kaaf", "Kaaf"):
		await _draai("het kind Kaaf schrijft")
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return "nabil_samak_vis" in zinnen, "en dan is er vis")
	await _eind()

func test_van_dichtbij_bij_de_pan() -> void:
	_met_microfoon("goed")
	var r := await _na("dadels", false, RECHTOP)
	await _tikt("pan")
	if await _wacht(func() -> bool: return r._spreekt == "hij_heet_sien", "Sien"):
		await _draai("Sien uit de pan komt")
		await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "en het kind schrijft hem")
	await _eind()
