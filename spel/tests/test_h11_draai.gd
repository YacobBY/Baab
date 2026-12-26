# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 11 iets schuift, springt of opstaat. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.0)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale")])) + [r.wereld.position]
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)
	waar(Rect2(Vector2.ZERO, r.wereld.size).grow(1.0).encloses(r.paneel.get_global_rect()), "gedraaid terwijl %s: de balk is in beeld" % wat)

func test_draaien() -> void:
	_met_microfoon("goed")
	await _in(11, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("boekje", "tik"):
		_tik_op("dier:baba")
		if await _wacht(func() -> bool: return r.paneel.get_children().any(func(n: Node) -> bool: return n is Boekje.Los), "het boekje vliegt"): await _draai("het boekje naar je tas vliegt")
	if await _tot("klop", "tik"):
		_tik_op("boekdeur")
		if await _wacht(func() -> bool: return r.wereld.dier("leeuw") != null, "de ogen"): await _draai("de ogen door het luikje kijken")
	if await _tot("kar", "tik"):
		_tik_op("kar")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Kaaf"): await _draai("Kaaf uit de kar komt")
	if await _tot("kar", "schrijf"): await _draai("het kind Kaaf schrijft")
	if await _tot("in_je_boekje", "schrijf"): await _draai("het kind in zijn boekje schrijft")
	if await _tot("bord"):
		if await _wacht(func() -> bool: return is_instance_valid(r.bord), "het bord"): await _draai("Kaaf in het bord stapt")
	if await _tot("bord", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("open", "tik"):
		_tik_op("dier:leeuw")
		if await _wacht(func() -> bool: return r.wereld.dier("maatje") != null and r.wereld.dier("maatje").z_index == r.wereld.dier("speler").z_index - 1, "Stip springt"): await _draai("Stip achter jouw oren springt")
	await _tot("klaar")
	await _eind()
