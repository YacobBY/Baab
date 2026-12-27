# SPDX-License-Identifier: GPL-3.0-or-later
extends H28Echt
## De tablet draait precies terwijl er in hoofdstukje 28 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(28, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("letters", "roep"): await _draai("Djiem op de kist wacht")
	if await _tot("haa", "schrijf"): await _draai("het kind in het gat schrijft")
	if await _tot("boot", "tik"):
		_tik_op("boot")
		if await _wacht(func() -> bool: return r.wachten._bezig > 0 and not r.wachten.wacht_nu, "jullie springen"): await _draai("jullie in de boot springen")
	if await _tot("oog", "tik"):
		_tik_op("dier:walvis")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Ajn komt"): await _draai("het oog Ajn wordt")
	if await _tot("oog", "schrijf"): await _draai("het kind Ajn schrijft")
	if await _tot("sleep"):
		if await _wacht(func() -> bool: return r.groot is Sleep.Greep, "de sleep"): await _draai("de walvis trekt")
	if await _tot("grijs"): await _draai("de wolken komen")
	await _tot("klaar")
	await _eind()
