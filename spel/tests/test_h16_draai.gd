# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 16 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(16, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("pan", "roep"): await _draai("Sien boven de pan zweeft")
	if await _tot("druppels"):
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur) and r.figuur.toont == 1, "het eerste lichtje landt"): await _draai("de druppels landen")
	if await _tot("druppels", "schrijf"): await _draai("het kind Sjien schrijft")
	if await _tot("thee", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("schenk"): await _draai("Baba schenkt")
	if await _tot("open"): await _draai("de poort openzwaait")
	if await _tot("hoed", "tik"):
		_tik_op("parasol")
		if await _wacht(func() -> bool: return r.wereld.dier("maatje") != null and not r.wereld.dier("maatje")._zat.is_empty(), "Stip springt"): await _draai("Stip op jouw hoofd springt")
	await _tot("klaar")
	await _eind()
