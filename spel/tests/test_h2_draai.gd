# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait terwijl er iets beweegt: van dichtbij, met het bord, met het tekenvlak, en terwijl Nabil wegsjokt. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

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

func test_draaien_bij_nabil() -> void:
	await _in(2, H2Kind.stand("nabil"), RECHTOP)
	var r: Regie = h.regie
	if await _tot("nabil", "tik"):
		_tik_op("dier:nabil")
		if await _wacht(func() -> bool: return r.bord != null, "het bord komt"): await _draai("het bord komt")
		if await _wacht(func() -> bool: return r._spreekt == "baba_mijn_deur", "Baba roept"):
			await _draai("Baba roept")
			var punt: Array = r.kade["raam"]["wie"]
			var b: Node2D = r.wereld.toneel().get_children().filter(func(k: Node) -> bool: return k is Kijkgat.Stuk).pop_back()
			waar(b != null and absf(b.position.x - punt[0]) < 1.0 and absf(b.position.y - punt[1]) < 3.0, "Baba hangt nog in zijn raam")
		await _tot("nest", "tik")
	await _eind()

func test_draaien_bij_de_deur() -> void:
	await _in(2, H2Kind.stand("deur", ["pet"]), RECHTOP)
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.vlak != null and r._wacht["soort"] == "schrijf", "het tekenvlak"): await _draai("het tekenvlak komt")
	if await _wacht(func() -> bool:
			if r.vlak != null and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
			return r.wereld.dier("nabil") != null and r.wereld.dier("nabil").loopt(), "Nabil sjokt opzij"): await _draai("Nabil opzij sjokt")
	if await _tot("pet", "tik"): gelijk(r.wereld.dier("nabil").voxel, r.wereld.staplek("nabil_opzij"), "en hij komt aan waar hij heen ging")
	await _tot("klaar")
	await _eind()

## Op een tablet past niet het hele plein boven de balk. Zolang Noen op de schoorsteen staat is hij helemaal te zien, ook als hij stuitert, en is het nest weg. Daarna is het er weer.
func test_noen_is_te_zien() -> void:
	for maat: Vector2i in [RECHTOP, OP_ZIJN_KANT, Vector2i(600, 800), Vector2i(360, 640)]:
		_met_microfoon("goed")
		await _in(2, H2Kind.stand("nest"), maat)
		var r: Regie = h.regie
		var nest: Sprite2D = r.wereld.ding("nest")["s"]
		await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig(), "het verhaal wacht")
		_tik_op("nest")
		if await _wacht(func() -> bool: return "hij_heet_noen" in zinnen and not nest.visible, "Noen, en het nest is weg"):
			while r._spreekt != "naam_noen" and r.figuur != null:
				var f := r.figuur
				var vak := Rect2(r.wereld.op_scherm(f.position + f.vlak().position * f.scale), f.vlak().size * f.scale * r.wereld.maat())
				if vak.position.y < 0.0 or vak.end.y > r.paneel.position.y or nest.visible:
					fout("op %s: Noen is niet goed te zien: %s, en het nest %s" % [maat, vak, "staat er nog" if nest.visible else "is weg"])
					break
				await _beeld()
			await _wacht(func() -> bool: return r.vlak != null, "het tekenvlak")
			waar(nest.visible, "op %s: het nest is er weer" % maat)
		await _eind()
