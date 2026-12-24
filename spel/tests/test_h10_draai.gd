# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## De tablet draait midden in hoofdstukje 10: terwijl het kind in de lucht schrijft, als het briefje groot in beeld is, en als je bord naar zijn plek vliegt. Even later ligt alles goed.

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

## Het beeld kijkt nog steeds omhoog, wat het kind schreef draait mee, en het kan gewoon verder.
func test_in_de_lucht() -> void:
	var r := await _na("lantaarn", RECHTOP)
	if await _tot("lucht_taa", "schrijf") and await _uitgepraat():
		var v := r.vlak
		_pen_neer(v, v._punt[0])
		for p in v._punt: _pen_naar(v, p)
		_pen_op(v)
		await _wacht(func() -> bool: return v._romp, "de romp van Taa")
		await _draai("het kind in de lucht schrijft")
		waar(is_same(r.vlak, v) and v._romp and v.size == Vector2(r.wereld.size.x, r.paneel.position.y), "de lucht vult het beeld weer, en de romp staat er nog")
		waar(Rect2(Vector2.ZERO, v.size).encloses(Schrijver.kader(v._romp_lijnen())), "helemaal in beeld")
		waar(r.wereld.omhoog() < 2.0, "en het beeld kijkt nog omhoog: %s" % r.wereld.omhoog())
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("lucht_taa"), "met twee lichtjes erbij is het Taa")
	await _eind()

func test_met_het_briefje() -> void:
	_met_microfoon("goed")
	var r := await _na("meisjes", RECHTOP)
	await _tikt("tas:briefje")
	if await _wacht(func() -> bool: return r._spreekt == "er_is_er_een_wakker", "het briefje"):
		await _draai("het briefje groot in beeld is")
		var groot: Array = r._boven.get_children().filter(func(n: Node) -> bool: return n.has_method("beweeg"))
		gelijk(groot.size(), 1, "het is er nog")
		var s: float = groot[0].size.x / groot[0].WAAW.size.x
		var vak := Rect2(groot[0].position - groot[0].WAAW.position * s, groot[0].MAAT * s)
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(vak), "helemaal in beeld: %s" % vak)
		await _wacht(func() -> bool: return "briefje_waaw" in Staat.tas, "en dan gaat het weer in de tas")
	await _eind()

func test_terwijl_je_bord_naar_zijn_plek_vliegt() -> void:
	_met_microfoon("goed")
	var r := await _na("verf", RECHTOP)
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return r.is_af("bord"), "geschilderd en gelezen")
	await _draai("je bord naar zijn plek vliegt")
	await _wacht(func() -> bool: return "baba_dan_sta_ik_op" in zinnen, "Baba springt op")
	gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), 1, "het hangt boven het bankje")
	waar(r.bord == null and r._boven.get_children().filter(func(n: Node) -> bool: return n is Bord and not n.is_queued_for_deletion()).is_empty(), "en het grote is weg")
	await _eind()
