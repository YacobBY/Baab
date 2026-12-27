# SPDX-License-Identifier: GPL-3.0-or-later
extends H32Echt
## De tablet draait precies terwijl er in hoofdstukje 32 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(32, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("spoor", "schrijf"): await _draai("het kind op het natte raam schrijft")
	if await _tot("tik", "tik"): await _draai("Taa het gat in vliegt")
	if await _tot("trommel"):
		if await _wacht(func() -> bool:
				if r._wacht["wat"] == "trommel" and r.wachten.wacht_nu: _tik_op("trommel")
				return is_instance_valid(r.groot), "de snuiten"): await _draai("de twee snuiten in beeld zijn")
	if await _tot("dik", "schrijf"): await _draai("het kind de dikke Taa schrijft")
	if await _tot("druppels"):
		if await _wacht(func() -> bool:
				if r._wacht["wat"] == "plank" and r.wachten.wacht_nu: _tik_op("plank")
				return r.groot is DruppelVang and r.groot.nr == 2, "de derde druppel"): await _draai("er een druppel hangt")
	if await _tot("roep", "roep"): await _draai("Miem boven het raam slaapt")
	if await _tot("qitt", "schrijf"): await _draai("het kind op het lege bord schrijft")
	if await _tot("droog", "tik"): await _draai("Baba in het luikje zit")
	await _tot("klaar")
	await _eind()
