# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 29 iets schuift, vaart of wegrolt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(29, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("grijs", "roep"): await _draai("de bootjes wachten")
	if await _tot("varen", "tik"): await _draai("het kind vaart")
	if await _tot("oog", "schrijf"): await _draai("het kind in de mist schrijft")
	if await _tot("gorgel"):
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur) and r.figuur.toont == 0, "de druppel komt"): await _draai("de druppel omhoog spuit")
	if await _tot("schaap", "schrijf"): await _draai("het kind lichtjes kiest")
	if await _tot("vegen"):
		if await _wacht(func() -> bool: return r._wacht["wat"] == "wolken", "vegen"): await _draai("de wolken wegrollen")
	if await _tot("thuis"): await _draai("Qamar vliegt")
	await _tot("klaar")
	await _eind()
