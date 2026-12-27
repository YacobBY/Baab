# SPDX-License-Identifier: GPL-3.0-or-later
extends H33Echt
## De tablet draait precies terwijl er in hoofdstukje 33 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

const ZAA := "dhaa_dik"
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
	await _in(33, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("begin"):
		if await _wacht(func() -> bool: return r.wereld.dier("wachter") != null, "de mand komt"): await _draai("de mand voor het raam hangt")
	if await _tot("tok", "schrijf"): await _draai("het kind de dikke Taa schrijft")
	if await _tot("tok", "tik"): await _draai("het kind op de trommel slaat")
	if await _tot("zoemt"): await _draai("de schaduw over de muur glijdt")
	if await _tot("dun", "roep"): await _draai("Dhaal geroepen wordt")
	if await _tot("dun", "tik"): await _draai("Dhaal het trapgat in vliegt")
	if await _tot("zaa"):
		if await _wacht(func() -> bool: return r.figuur != null and is_instance_valid(r.figuur) and r.figuur.letter == ZAA, "de trommel is een letter"): await _draai("het lichtje landt")
	if await _tot("zaa", "tik"): await _draai("de twee snuiten er staan")
	if await _tot("doos", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("ajn", "roep"): await _draai("Ajn geroepen wordt")
	if await _tot("baba"): await _draai("Baba opstaat")
	if await _tot("snoep", "tik"): await _draai("het kind snoep uitdeelt")
	await _tot("klaar")
	await _eind()
