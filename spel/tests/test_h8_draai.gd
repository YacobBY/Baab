# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## De tablet draait midden in hoofdstukje 8: bij de grote letter van je tas, als het kind Daal schrijft, midden in een bord, en als er iemand in het deurtje vastzit. Even later ligt alles goed.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen, en in beeld is.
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

func test_bij_de_planten() -> void:
	_met_microfoon("stil")
	var r := await _na("", RECHTOP)
	if await _tot("wakker", "schrijf"):
		await _draai("het kind bij de planten in de lucht schrijft")
		waar(Rect2(Vector2.ZERO, r.wereld.size).encloses(r.vlak.get_rect()), "het tekenvlak is in beeld")
		await _wacht(func() -> bool:
			if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("wakker"), "en iedereen wordt wakker")
	await _eind()

func test_terwijl_het_kind_daal_schrijft() -> void:
	var r := await _na("ding", RECHTOP)
	if await _tot("daal_gieten", "schrijf") and await _uitgepraat():
		await _draai("het kind Daal schrijft")
		await _wacht(func() -> bool:
			if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("punt"), "Daal is thuis")
	await _eind()

func test_midden_in_een_bord() -> void:
	var r := await _na("naam", RECHTOP)
	if await _tot("noeraa", "schrijf"):
		await _draai("het kind de naam van Noera schrijft")
		await _wacht(func() -> bool:
			if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("noeraa_3"), "het bord is af")
	await _eind()

func test_terwijl_er_iemand_vastzit() -> void:
	var r := await _na("daar", RECHTOP)
	if await _wacht_op("deurtje"):
		await _draai("de tuinman vastzit")
		await _tikt("deurtje")
		await _wacht(func() -> bool: return r.is_af("plop"), "plop, los")
		gelijk(_platen(r), [], "en er steekt niets meer uit het deurtje")
	await _eind()
