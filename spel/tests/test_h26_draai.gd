# SPDX-License-Identifier: GPL-3.0-or-later
extends H26Echt
## De tablet draait precies terwijl er in hoofdstukje 26 iets schuift, springt of landt. Even later ligt alles goed, en het verhaal gaat door.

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
	await _in(26, {}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("wakker", "roep"): await _draai("Baa geroepen wordt")
	if await _tot("poets"): await _draai("Baba de haak poetst")
	if await _tot("haak", "tik"):
		_tik_op("haak")
		if await _wacht(func() -> bool: return r.groot is Snuit and (r.groot as Snuit).wat == "keel_haa_dik" and (r.groot as Snuit).gedaan > 0, "de diepe Haa klonk"): await _draai("Stip de twee Haa's voordoet")
	if await _tot("haa", "schrijf"): await _draai("het kind de diepe Haa schrijft")
	if await _tot("schelpen", "tik"): await _draai("de schelpen er liggen")
	if await _tot("poort", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("open"): await _draai("de poort openzwaait")
	if await _tot("palm"): await _draai("de kar binnenrijdt")
	if await _tot("honing", "tik"):
		_tik_op("honingpot")
		if await _wacht(func() -> bool: return r._wacht["wat"] == "lichtje", "het lichtje zit los"): await _draai("het lichtje los zit")
	if await _tot("rana"): await _draai("Rana het zeil hijst")
	await _tot("klaar")
	await _eind()
