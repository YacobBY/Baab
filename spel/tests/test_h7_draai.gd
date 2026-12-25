# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## De tablet draait midden in hoofdstukje 7: terwijl het kind op een bordje schrijft, terwijl het de lichtjes ruilt, en als de koppen net van dichtbij te zien zijn. Even later ligt alles goed.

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

func test_op_een_bordje() -> void:
	var r := await _na("noen", RECHTOP)
	if await _tot("baa", "schrijf") and await _wacht(func() -> bool: return r.vlak._fase == "schrijft", "het bordje"):
		var v := r.vlak
		_pen_neer(v, v._punt[0])
		for p in v._punt: _pen_naar(v, p)
		_pen_op(v)
		await _wacht(func() -> bool: return v._romp, "de romp van Baa")
		await _draai("het kind op een bordje schrijft")
		waar(is_same(r.vlak, v) and v._romp, "de romp staat er nog")
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("baa"), "met een lichtje erbij groeit Baa")
	await _eind()

func test_bij_de_lichtjes() -> void:
	_met_microfoon("goed")
	var r := await _na("dorst", RECHTOP)
	await _tikt("bloembed")
	if await _wacht(func() -> bool: return r.vlak is TuinRuilen.Ruilvlak and r.vlak._fase == "schrijft" and r.vlak.tweede != null, "de lichtjes zweven"):
		await _s(0.5)
		await _draai("het kind de lichtjes ruilt")
		var v := r.vlak as TuinRuilen.Ruilvlak
		for l: Node2D in [v._zwever, v.tweede]: waar(Rect2(Vector2.ZERO, v.size).has_point(l.position), "het lichtje hangt in het vlak: %s in %s" % [l.position, v.size])
		await _kies_kant(true)
		await _wacht(func() -> bool: return "nabaat_dat_zijn_planten" in zinnen, "en het kind kiest gewoon")
	await _eind()

func test_met_de_koppen_van_dichtbij() -> void:
	var r := await _na("banaat", RECHTOP)
	if await _wacht(func() -> bool: return r._spreekt == "noera_er_staat_meisjes", "Noera praat"):
		await _draai("Noera praat")
		var bed := Rect2(r.wereld.op_scherm(Vector2(88, 238)), Vector2(98, 34) * r.wereld.maat())
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(bed) or r.wereld._zoom.z < 1.01, "de koppen zijn in beeld: %s" % bed)
		await _wacht(func() -> bool: return r.is_af("koppen"), "en het gaat verder")
	await _eind()
