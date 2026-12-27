# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 21 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(21, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("luik"): await _draai("het luik opengaat")
	if await _tot("zaaj", "roep"): await _draai("Zayn op het bord zit")
	if await _tot("slaap"):
		if await _wacht(func() -> bool: return r.wereld.dier("bakker").plaat == "bakker@slaap", "ze slaapt"): await _draai("het bolletje valt")
	if await _tot("gans", "tik"):
		_tik_op("dier:bakker")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur) and r.figuur.toont == 0, "Chaa heeft nog geen lichtje"): await _draai("Chaa verschijnt")
	if await _wacht(func() -> bool: return is_instance_valid(r.groot), "Stips snuit komt"): await _draai("Stips snuit in beeld is")
	if await _tot("gans", "schrijf"): await _draai("het kind Chaa schrijft")
	if await _tot("brood", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("deur"): await _draai("de deur openzwaait")
	if await _tot("vlaggetje", "schrijf"): await _draai("het lichtje boven het vlaggetje zweeft")
	if await _tot("dag"): await _draai("de zon opkomt")
	await _tot("klaar")
	await _eind()
