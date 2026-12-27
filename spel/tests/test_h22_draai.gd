# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 22 iets zakt, schuift of luidt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(22, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("letters", "roep"): await _draai("het kind Sien van het bord roept")
	if await _tot("chaa", "schrijf"): await _draai("het kind Chaa schrijft")
	if await _tot("bel", "tik"):
		_tik_op("verrebel")
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Djiem komt uit de bel"): await _draai("Djiem in de bel hangt")
		if await _wacht(func() -> bool: return is_instance_valid(r.groot), "Stips snuit komt"): await _draai("Stips snuit groot in beeld staat")
	if await _tot("bel", "schrijf"): await _draai("het kind Djiem schrijft")
	if await _tot("djisr", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("zakt"): await _draai("de brug zakt")
	if await _tot("pad", "tik"):
		_tik_op("hoopbord")
		if await _wacht(func() -> bool: return "rana_mijn_berg_loopt_weg" in zinnen, "het hoopje schuift"): await _draai("het hoopje wegloopt")
	if await _tot("touw", "tik"): await _draai("het touw op het kind wacht")
	if await _tot("mol", "tik"):
		_tik_op("hoopje")
		if await _wacht(func() -> bool: return r.wereld.dier("goudsmid") != null, "de mol"): await _draai("de mol uit zijn hoopje komt")
	await _tot("klaar")
	await _eind()
