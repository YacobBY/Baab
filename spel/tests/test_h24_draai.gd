# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 24 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	await _s(0.4)                                            # wat er net bij kwam ligt nu op zijn plek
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
	if is_instance_valid(r.groot): waar(r._vak_vlak().grow(2.0).encloses(r.groot.get_global_rect()), "gedraaid terwijl %s: de bakplaat ligt in zijn vak" % wat)

func test_draaien() -> void:
	_met_microfoon("goed")
	await _in(24, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("dhaal", "schrijf"): await _draai("het kind in het deeg schrijft")
	if await _tot("strooien", "tik"): await _draai("de bakplaat er ligt")
	if await _wacht(func() -> bool:
			if is_instance_valid(r.groot) and r.groot._fase == "strooit": r.groot.bak()
			return is_instance_valid(r.groot) and r.groot._fase == "bakt", "de plaat gaat de oven in"): await _draai("het brood bakt")
	if await _tot("pet", "tik"): await _draai("de pet zweeft")
	if await _tot("slurf"):
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Faa komt van de slurf"): await _draai("Faa van de slurf komt")
	if await _tot("fie", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("moe"):
		if await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Taa stapt uit het boekje"): await _draai("Taa uit het boekje stapt")
	if await _tot("naam", "tik"): await _draai("het vlaggetje glinstert")
	await _tot("klaar")
	await _eind()
