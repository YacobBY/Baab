# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## De tablet draait midden in hoofdstukje 9: terwijl het beeld van dichtbij is, en terwijl het kind schrijft. Even later ligt alles goed, en is te zien waar het op moet tikken.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)
const TELEFOON := Vector2i(360, 640)
const HOGER := Vector2i(360, 780)      ## op een telefoon gaat de balk van de browser weg: dan passen er meer rijen op

func _draai(wat: String, naar := Vector2i.ZERO) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = naar if naar != Vector2i.ZERO else OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.4)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")]))
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)

## Van dichtbij blijft dezelfde rij van de plek precies boven de balk.
func _rij_onderin(rij: float, wat: String) -> void:
	var r: Regie = h.regie
	waar(absf(r.wereld.op_scherm(Vector2(0, rij)).y - r.paneel.position.y) < 6.0, "%s: rij %.0f staat op %.0f, en de balk begint op %.0f" % [wat, rij, r.wereld.op_scherm(Vector2(0, rij)).y, r.paneel.position.y])

## Dit is in beeld, boven de balk, en groot genoeg voor een vinger.
func _te_tikken(knop: String, wat: String) -> void:
	var r: Regie = h.regie
	var v: Dictionary = r.wereld.vlakken()
	if not v.has(knop): return fout("%s: %s is er niet" % [wat, knop])
	var hier: Rect2 = v[knop].intersection(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y))
	waar(hier.size.x >= 44.0 and hier.size.y >= 44.0, "%s: van %s is maar %s te zien" % [wat, knop, hier.size])

func test_bij_de_pet() -> void:
	var r := await _na("nat", TELEFOON)
	await _wacht(func() -> bool: return r._wacht["wat"] == "muurtje", "daar wipt een pet")
	_rij_onderin(322.0, "voor het draaien")
	await _draai("er een pet wipt", HOGER)
	_rij_onderin(322.0, "na het draaien")
	_te_tikken("ding:muurtje", "gedraaid")
	await _tikt("muurtje")
	waar(await _wacht(func() -> bool: return r.wereld.dier("nabil") != null, "Nabil komt"), "")
	await _eind()

func test_bij_het_bankje_en_in_het_vlak() -> void:
	_met_microfoon("goed")
	var r := await _na("wekken", RECHTOP)
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "Yara jojoot")
	await _draai("Yara jojoot")
	_te_tikken("dier:yara", "gedraaid")
	await _tikt("dier:yara")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "schrijf", "wat": "jaa"} and r.vlak != null, "het tekenvlak"):
		var v := r.vlak
		await _draai("het kind Jaa schrijft")
		waar(is_same(v, r.vlak) and Rect2(Vector2.ZERO, r.wereld.size).encloses(v.get_rect()), "het vlak is er nog, helemaal in beeld")
	waar(await _tot("wijzer"), "en het gaat verder")
	await _eind()

## De balk van de browser komt terug terwijl Jaa in de lucht hangt: dan is er boven minder plaats, en zakt hij mee. Zijn ogen blijven in beeld.
func test_terwijl_jaa_in_de_lucht_hangt() -> void:
	_met_microfoon("goed")
	var r := await _na("wekken", HOGER)
	if await _tikt("dier:yara") and await _wacht(func() -> bool: return r._spreekt == "yara_maar_hoe_heet_je", "Ja, maar hoe heet je?"):
		await _draai("Jaa in de lucht hangt", TELEFOON)
		if is_instance_valid(r.figuur) and r.vlak == null:
			var top: float = r.wereld.op_scherm(r.figuur.position).y + r.figuur.ruimte().position.y
			waar(top > -2.0, "zijn ogen zijn te zien: hij begint op %.0f" % top)
		else: fout("Jaa was al weg, dan zegt deze proef niets")
	waar(await _tot("wijzer"), "en het gaat verder")
	await _eind()

func test_terwijl_hij_op_het_bordje_schrijft() -> void:
	_met_microfoon("goed")
	var r := await _na("wijzer", RECHTOP)
	if await _tikt("dier:yara") and await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r.vlak != null and r.vlak.bord != null, "het bordje"):
		await _draai("het kind op het bordje van Yara schrijft")
	waar(await _tot("toeter"), "en het gaat verder")
	await _eind()
