# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 19 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(19, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("boten", "roep"): await _draai("de bootjes op zee wachten")
	if await _tot("mand", "tik"):
		_tik_op("bootje:zaaj")
		if await _wacht(func() -> bool: return r._stap == "mand" and not r.wachten.wacht_nu, "de mand wipt om"): await _draai("de was door de lucht vliegt")
	if await _tot("hut", "tik"):
		_tik_op("hut")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Haa komt"): await _draai("de ingang de letter wordt")
	if await _tot("hut", "schrijf"): await _draai("het kind Haa schrijft")
	if await _tot("rana"): await _draai("de hut omvalt")
	if await _tot("eerste", "schrijf"): await _draai("het kind kiest tussen Waaw en Jaa")
	if await _tot("tweede"): await _draai("er een deurtje openvloog")
	if await _tot("kater"): await _draai("het bord net omdraaide")
	if await _tot("spetter"): await _draai("het spettert")
	await _tot("klaar")
	await _eind()
