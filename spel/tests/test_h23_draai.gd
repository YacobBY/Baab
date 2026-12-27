# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 23 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(23, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("spons", "roep"): await _draai("de bootjes wachten")
	if await _tot("trapje", "schrijf"): await _draai("het kind Djiem in de lucht schrijft")
	if await _tot("dana"):
		if await _wacht(func() -> bool:
				if r._wacht["wat"] == "dana": _tik_op("dana")
				return is_instance_valid(r.figuur) and r.figuur.letter == "dhaal" and r.figuur.toont == 0, "de bal valt"): await _draai("de gouden bal boven Daal valt")
	if await _tot("dana", "schrijf"): await _draai("het kind Dhaal schrijft")
	if await _tot("bord"): await _draai("Dhaal het laddertje op hupt")
	if await _tot("streepje", "tik"):
		if await _wacht(func() -> bool:
				if r._wacht["wat"] == "goudbord": _tik_op("goudbord")
				return r._wacht["wat"] == "streepje", "vegen"): await _draai("het streepje wiebelt")
	if await _tot("kaartje", "schrijf"): await _draai("het kind op het kaartje schrijft")
	await _tot("klaar")
	await _eind()
