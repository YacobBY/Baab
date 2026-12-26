# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het slotscherm in echte tijd, en weggaan: dan is het stil. Hier is hoofdstukje 2 er nog niet; hoe het van 1 naar 2 gaat staat in test_titel.gd.

func _slot() -> bool:
	Hoofd.boek = {2: "res://tests/nep/bestaat_niet.gd"}
	await _begin({"kent_stip": true})
	_leg_duim(DUIM)                                           # hier telt ook de duim als een tik: hij ligt er dus al voor het scherm opengaat
	Staat.gegevens["thuis"] = ["baa", "alif"]
	h.ga("kijkje", {"zin": "wie_staat_daar", "straks": "die_komt_later"})
	return await _wacht(func() -> bool: return h.naam == "kijkje" and not h._wisselt, "het slotscherm")

## Wat er nu klinkt.
func _klinkt() -> Array:
	return Geluid._spelers.filter(func(p: AudioStreamPlayer) -> bool: return p.playing).map(func(p: AudioStreamPlayer) -> String: return p.stream.resource_path.get_file()) + ([Geluid._id] if Geluid.praat() else [])

## Een speldje, een letter en Stip zeggen iets terug. En "Die komt later." klinkt helemaal, ook als het kind net op een letter tikte.
func test_het_slotscherm_antwoordt() -> void:
	if await _slot():
		var k := h.scherm
		var stil := func() -> bool: return not k._praat
		waar(not k._paneel._oor.visible, "hier wordt niet geluisterd: dan ook geen oortje")
		await _wacht(func() -> bool: return not stemmen.is_empty() and stil.call(), "wie_staat_daar")
		_vaart(1.0)
		_tik_midden(k._paneel.vakje("speld/baa"))
		await _wacht(func() -> bool: return k._letters.size() == 2, "de letters")
		await _s(1.4)                                         # ze zwaaiden allebei, en over drie tiende tel wil Stip iets zeggen
		_tik(k._letters[1].position)
		_vaart(SNEL)
		await _wacht(func() -> bool: return k.get_node_or_null("verder") != null, "de knoppen")
		_tik_midden(k._paneel.hoofd)
		await _wacht(stil, "Stip is uitgesproken")
		gelijk(stemmen, ["nl/wie_staat_daar", "ar/naam_baa", "ar/klank_baa", "ar/naam_alif", "ar/klank_alif", "nl/die_komt_later", "nl/die_komt_later"], "wat er klonk")
		_tik_midden(k.get_node("verder"))
		if Hoofd.is_er(2): await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.nummer == 2, "hoofdstukje 2")
		else: await _wacht(func() -> bool: return h.naam == "titel", "de deur")
	await _eind()
	Hoofd.boek = {}

## Bij de deur is het stil, waar het kind ook vandaan komt. `weg` = zo gaat het weg, terwijl er iets klinkt.
func _stil_bij_de_deur(wat: String, weg: Callable) -> void:
	var klonk := _klinkt()
	weg.call()
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	_vaart(SNEL)
	await _s(Geluid.UIT_S + 0.1)                          # wat er klonk sterft uit
	var hoort := {}
	for i in 60:
		for g: String in _klinkt(): hoort[g] = true
		await _s(0.1)
	waar(not klonk.is_empty(), wat + ": er klonk iets toen het kind wegging")
	gelijk(hoort.keys(), [], "%s, daar klonk %s; en bij de deur" % [wat, klonk])

func test_weg_van_het_slotscherm() -> void:
	for wat: String in ["nl/wie_staat_daar", "einde.ogg"]:
		if await _slot() and await _wacht(func() -> bool: return wat in _klinkt(), wat):
			_vaart(1.0)
			await _stil_bij_de_deur("weg van het slotscherm", func() -> void: _tik_midden(h.scherm._paneel._deur))
		await _eind()
	Hoofd.boek = {}

## Twee keer op de terugknop van het toestel.
func _weg() -> void: for i in 2: h.terug()

func test_weg_uit_het_verhaal() -> void:
	await _begin({"kent_stip": true})
	h.speel(1)
	if await _tot("film_nacht"): await _stil_bij_de_deur("weg uit de film", _weg)
	await _eind()
	await _vanaf("alif")
	if await _tot("bord"):
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r._boven.get_children().any(func(n: Node) -> bool: return n is Sprite2D or n is LetterWissel), "Baa springt uit de tas")
		await _stil_bij_de_deur("weg terwijl Baa uit de tas springt", _weg)
	await _eind()

## Weg terwijl het tekenvlak nog openschuift: dan schuift er niets meer. Liep die beweging door zonder het vlak, dan gaf dat een motorfout.
func test_weg_terwijl_het_tekenvlak_komt() -> void:
	await _vanaf("")
	if await _tot("baa_gieten", "schrijf"):
		_vaart(0.3)
		_weg()
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
		await _s(0.3)
	await _eind()
