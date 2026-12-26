# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## De tablet draait midden in hoofdstukje 12: met het boek open, met de toeter in beeld, en als de trommel van dichtbij te zien is. Even later ligt alles goed.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen, en in beeld is.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.2)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.plank, r.toeter_in_beeld()].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")]))
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)

func test_met_het_boek_open() -> void:
	_met_microfoon("goed")
	var r := await _na("boek", RECHTOP)
	if await _wacht(func() -> bool: return r._spreekt == "roep_je_letters_wakker", "roep je letters wakker"):
		await _draai("het boek openligt")
		waar(r.boek().is_open(), "het boek is nog open")
		await _wacht(func() -> bool: return "leeuw_hoera" in zinnen, "en de zaal gaat aan")
	await _eind()

func test_met_de_toeter() -> void:
	var r := await _na("toeter", RECHTOP)
	if await _tot("rondje", "schrijf") and await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "het rondje"):
		await _draai("het kind een rondje schrijft")
		await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("rondje"), "en het schrijft gewoon verder")
	await _eind()

func test_bij_de_trommel() -> void:
	var r := await _na("trommel", RECHTOP)
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "koektrommel"}, "de koekjes"):
		await _draai("de trommel van dichtbij te zien is")
		waar(_beeld_vrij().encloses(_hier(r.wereld.vlak_van("koektrommel"))), "de trommel is in beeld")
		await _wacht(func() -> bool: return "leeuw_ik_dus_ook_niet" in zinnen, "en iedereen krijgt nee")
	await _eind()
