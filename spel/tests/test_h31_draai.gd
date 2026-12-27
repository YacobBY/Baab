# SPDX-License-Identifier: GPL-3.0-or-later
extends H31Echt
## De tablet draait precies terwijl er in hoofdstukje 31 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(31, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("begin"): await _draai("de walvis de boot aanduwt")
	if await _tot("bootjes", "roep"): await _draai("Qaaf geroepen wordt")
	if await _tot("deur", "roep"): await _draai("het bord zonder hokjes hangt")
	if await _tot("open"): await _draai("de deur opengaat")
	if await _tot("tree"): await _draai("de wachter zijn poot op de tree zet")
	if await _wacht(func() -> bool:
		if r._wacht["soort"] == "tik" and r.wachten.wacht_nu: _tik_op(str(r._wacht["wat"]))
		return r.op_plek() and r.wereld.dier("wachter") != null and r.wereld.dier("wachter").offset_lucht.y < -30.0, "de mand gaat omhoog"): await _draai("de mand omhooggaat")
	if await _tot("lampje", "tik"): await _draai("het lampje schijnt")
	if await _tot("dun", "roep"): await _draai("Sien geroepen wordt")
	if await _tot("slak", "tik"):
		_tik_op("slak")
		if await _wacht(func() -> bool: return r._wacht["wat"] == "snuit_dik", "de twee snuiten"): await _draai("Stip dun en dik voordoet")
	if await _tot("saad", "schrijf"): await _draai("het kind Saad schrijft")
	if await _tot("daad"): await _draai("Daad om de hoek kijkt")
	if await _tot("sajf", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("kamer"): await _draai("de deur van de zomer openzwaait")
	await _tot("klaar")
	await _eind()
