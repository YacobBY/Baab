# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## De tablet draait midden in hoofdstukje 30: terwijl de straal spuit, terwijl het kind in de lucht schrijft, bij het briefje, en als je bord naar de plank vliegt.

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

func test_bij_de_straal() -> void:
	var r := await _na("bord", RECHTOP)
	if await _wacht(func() -> bool: return r._wacht["wat"] == "straal", "de straal"):
		await _draai("de straal spuit")
		waar(r._zee_("straal").hangt(), "hij spuit nog")
		await _wacht(func() -> bool: return r.is_af("straal"), "en het verhaal gaat verder")
	await _eind()

func test_in_de_lucht() -> void:
	var r := await _na("lucht_haa_dik", RECHTOP)
	if await _tot("lucht_qaaf", "schrijf") and await _uitgepraat():
		await _draai("het kind in de lucht schrijft")
		waar(r.vlak.size == Vector2(r.wereld.size.x, r.paneel.position.y), "de lucht vult het beeld weer")
		_schrijf_zelf(r.vlak, "qaaf")
		await _wacht(func() -> bool: return r.is_af("lucht_qaaf"), "Qaaf komt thuis")
	await _eind()

func test_bij_het_briefje() -> void:
	var r := await _na("lijst", RECHTOP)
	await _tikt("tas:briefje")
	if await _wacht(func() -> bool: return r._spreekt == "waaw_en_dan_het_vogeltje", "het briefje"):
		await _draai("het briefje groot in beeld is")
		await _wacht(func() -> bool: return r.is_af("briefje"), "en het gaat weer in je tas")
		gelijk(Staat.tas, ["boekje", "kwast", "briefje_hamza"], "met het vogeltje wakker")
	await _eind()

func test_terwijl_je_bord_naar_de_plank_vliegt() -> void:
	_met_microfoon("goed")
	var r := await _na("verf", RECHTOP)
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return r.is_af("plank"), "geschilderd en gelezen")
	await _draai("je bord naar de plank vliegt")
	await _wacht(func() -> bool: return r.is_af("omhoog"), "het hangt")
	gelijk(_eigen_borden(r).size(), 1, "een keer")
	waar(r.bord == null and r._boven.get_children().filter(func(n: Node) -> bool: return n is Bord and not n.is_queued_for_deletion()).is_empty(), "en het grote is weg")
	await _eind()
