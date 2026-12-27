# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 34 iets schuift of loopt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(34, {}, RECHTOP)
	if await _tot("donker", "schrijf"): await _draai("het kind Zaa schrijft")
	if await _tot("lijn", "schrijf"): await _draai("het bord er hangt")
	if await _tot("muur"): await _draai("de muur oplicht")
	if await _tot("briefje"): await _draai("het briefje uit de tas komt")
	if await _tot("noeqta", "schrijf"): await _draai("het kind het bordje schildert")
	if await _tot("deur", "roep"): await _draai("het kind roept")
	if await _tot("daad", "tik"): await _draai("het puntje donker is")
	await _tot("klaar")
	await _eind()
