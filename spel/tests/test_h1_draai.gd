# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er iets schuift. Even later ligt alles goed.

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

func test_draaien_als_het_bord_komt_en_gaat() -> void:
	await _vanaf("alif", RECHTOP)
	if await _tot("bord") and await _wacht(func() -> bool: return h.regie.bord != null, "het bord"):
		var r: Regie = h.regie
		await _draai("het bord komt")
		if await _tot("bord_alif") and await _wacht(func() -> bool: return r._klein, "het bord wordt klein"): await _draai("het bord klein wordt")
		if await _tot("bord_schrijven"):
			waar(r.plank.position.y > r.bord.get_global_rect().end.y and r.stip.position.y == r.plank.position.y, "Stip staat op haar plank, onder het bord (%s, %s)" % [r.plank.position, r.bord.get_global_rect()])
		if await _tot("bord_schrijven", "schrijf"): await _draai("het tekenvlak komt")
		if await _wacht(func() -> bool:
				if r.vlak != null: _schrijf(r.vlak)
				return not r._klein, "het bord wordt weer groot"): await _draai("het bord weer groot wordt")
	await _eind()

func test_draaien_als_de_film_net_uit_is() -> void:
	await _begin({"kent_stip": true}, RECHTOP)
	h.speel(1)
	if await _tot("film_ochtend") and await _wacht(func() -> bool: return not h.regie.leg_anders.is_valid(), "de film is uit"): await _draai("de balk komt")
	await _eind()
