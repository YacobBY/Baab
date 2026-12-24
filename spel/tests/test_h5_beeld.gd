# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Wat het kind ziet in de nacht: niemand staat in het theeblad, wie er praat is groot en helemaal in beeld, en aan het eind hangt er niets over de bootjes en je eigen bord.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640)]

## Dit stuk van de plek (kunstpixels), op het scherm.
func _hier(r: Regie, px: Rect2) -> Rect2:
	var a: Vector2 = r.wereld.op_scherm(px.position)
	return Rect2(a, r.wereld.op_scherm(px.end) - a)

func _te_zien(r: Regie, px: Rect2, wat: String) -> void:
	var v := _hier(r, px)
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(v), "%s is helemaal te zien: %s" % [wat, v])

func _stil() -> void: await _wacht(func() -> bool: return absf((h.regie.wereld.op_scherm(Vector2.RIGHT) - h.regie.wereld.op_scherm(Vector2.ZERO)).x - h.regie.wereld.maat()) < 0.03, "het beeld ligt stil")

## Op haar gewone plek stond Stip midden in het theeblad.
func test_niemand_staat_in_het_theeblad() -> void:
	for stuk: String in ["", "rana_slaapt", "dank"]:
		var r := await _na(stuk)
		await _s(1.5)
		for wie: String in ["speler", "maatje"]:
			var ver := absf(r.wereld.dier(wie).voet().x - r.wereld.ding_px("theeblad").x)
			waar(ver > 30.0, "na '%s' staat %s naast het blad: %.0f kunstpixels ernaast" % [stuk, wie, ver])
		await _eind()

func test_nabil_en_zijn_bord_van_dichtbij() -> void:
	for maat in MATEN:
		var r := await _na("rana_slaapt", maat)
		await _tikt("rand")
		var punt: Array = r.kade["rand"]["hoofd"]
		if await _wacht(func() -> bool: return r._spreekt == "nabil_niemand_schreef", "Nabil vertelt"):
			await _stil()
			gelijk(r.wereld._zoom.z, 2.0, "van dichtbij")
			_te_zien(r, Rect2(punt[0] - 28, punt[1] - 38, 56, 38), "%s: zijn hoofd" % maat)
		await _wacht(func() -> bool: return r._spreekt == "baba_een_bord_voor_nabil", "en dan Baba")
		await _stil()
		_te_zien(r, r.wereld.dier("baba").vlak(), "%s: Baba" % maat)
		await _eind()
		r = await _na("bord", maat)
		if await _wacht(func() -> bool: return r._spreekt == "nabil_naab_dat_ben_ik", "Nabil heeft zijn bord"):
			gelijk(r.wereld._zoom.z, 2.0, "van dichtbij")
			_te_zien(r, Rect2(punt[0] - 21, punt[1] - 60, 50, 24), "%s: het bord dat het kind schilderde" % maat)
		await _eind()

## Het beeld zakt naar de kade: daar hangt je bord, met Nabil eronder.
func test_je_bord_boven_zijn_kruk() -> void:
	for maat in MATEN:
		var r := await _na("briefje", maat)
		if await _wacht(func() -> bool: return r.reis.plek == "kade" and not h._wisselt and r._stap == "poort", "op de kade"):
			await _s(0.4)
			gelijk(r.bord, null, "het grote bord komt pas straks")
			var b: Dictionary = r.kade["borden"]["kruk"]
			var m := Vector2(b["midden"][0], b["midden"][1])
			_te_zien(r, Rect2(m - Vector2(24, 24), Vector2(48, 48)), "%s: je bord, met zijn lijst" % maat)
			var n: Rect2 = r.wereld.dier("nabil").vlak()
			_te_zien(r, Rect2(n.position, Vector2(n.size.x, n.size.y * 0.6)), "%s: Nabil op zijn kruk, met zijn slurf" % maat)
		await _eind()

## Aan het eind van het verhaal zwaaien de letters in de lucht, en niet over de zeilen en de borden heen.
func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _na("poort", maat)
		if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "het is uit"):
			await _s(1.0)
			for f: LetterFiguur in r._boven.get_node("slot").letters:
				var v := Rect2(f.position + f.vlak().position, f.vlak().size)
				waar(v.position.y >= 12.0, "%s: %s is helemaal in beeld, ook met de gloed om zijn lichtje: %s" % [maat, f.letter, v])
				waar(f.position.y + f.ruimte().position.y - f.vrij_boven >= 0.0, "%s: ook als %s springt blijven zijn ogen in beeld" % [maat, f.letter])
				if not r.wereld.ruim(): for o: Opschrift in r.borden(): waar(not v.has_point(r.wereld.op_scherm(o.position)), "%s: %s staat niet voor %s" % [maat, f.letter, o.woord])      # op een tablet is er minder lucht: daar raakt Noen het bord van de poort
				for b: Bootje in r.bootjes: waar(not v.has_point(r.wereld.op_scherm(b.zeil())), "%s: %s staat niet voor het zeil van %s" % [maat, f.letter, b.letter])
				waar(not v.has_point(r.wereld.op_scherm(Vector2(29, 126))), "%s: %s staat niet voor je eigen bord" % [maat, f.letter])
		await _eind()
