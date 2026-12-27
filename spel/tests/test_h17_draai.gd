# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 17 iets schuift, springt of landt, of iets groot in beeld staat. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.0)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank, r.groot].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale")])) + [r.wereld.position]
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)
	waar(Rect2(Vector2.ZERO, r.wereld.size).grow(1.0).encloses(r.paneel.get_global_rect()), "gedraaid terwijl %s: de balk is in beeld" % wat)

func test_draaien() -> void:
	_met_microfoon("goed")
	await _in(17, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("wek", "roep"): await _draai("Waaw groot in beeld staat")
	if await _tot("uilen", "tik"):
		_tik_op("deken")
		if await _wacht(func() -> bool: return Beerhut.er_zijn_uilen(r), "de uilen komen"): await _draai("de uilen onder de deken vandaan komen")
	if await _tot("sjien", "schrijf"): await _draai("het kind Sjien schrijft")
	if await _tot("ijsje", "tik"):
		_tik_op("ijsje")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur) and r.figuur.toont == 2, "de derde bol valt"): await _draai("de derde bol valt")
		if await _wacht(func() -> bool: return is_instance_valid(r.groot), "Stips snuit komt"): await _draai("Stips snuit groot in beeld staat")
	if await _tot("knoflook", "tik"):
		_tik_op("knoflook")
		if await _wacht(func() -> bool: return str(r.wereld.ding("raampje")["naam"]) == "raampje#open", "het luik gaat open"): await _draai("de uilen wegvliegen")
	if await _tot("bed", "schrijf"): await _draai("het kind lichtjes kiest")
	await _tot("klaar")
	await _eind()
