# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 27 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(27, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("begin"): await _draai("Qamar uit de lucht valt")
	if await _tot("nek", "tik"):
		await _s(0.5)
		_tik_op("dier:ooievaar")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Qaaf komt"): await _draai("Qaaf uit haar nek komt")
	if await _tot("nek", "schrijf"): await _draai("het kind Qaaf schrijft")
	if await _tot("honing", "schrijf"): await _draai("het kind in de damp veegt")
	if await _tot("kaartje", "schrijf"): await _draai("het kind de twee streepjes schrijft")
	if await _tot("plons"): await _draai("de boot glijdt")
	if await _tot("mand", "schrijf"): await _draai("Kaaf en Qaaf naast het bordje zitten")
	if await _tot("zeil"): await _draai("Qamar van haar paal springt")
	await _tot("klaar")
	await _eind()
