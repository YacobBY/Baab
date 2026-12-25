# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Wat het kind ziet in de nacht, op een telefoon en een tablet: niemand staat voor het raam met de zusjes of voor een bord, de potten staan er helemaal op, en in het laatste beeld zie je het luikje in
## de toren, alle acht de bootjes en de derde deur.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720)]

func _hier(r: Regie, px: Rect2) -> Rect2:
	var a: Vector2 = r.wereld.op_scherm(px.position)
	return Rect2(a, r.wereld.op_scherm(px.end) - a)

func _te_zien(r: Regie, px: Rect2, wat: String) -> void:
	var v := _hier(r, px)
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(v), "%s is helemaal te zien: %s" % [wat, v])

func _bordvak(r: Regie, b: String) -> Rect2:
	var q: Dictionary = r.kade["borden"][b]
	return Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])

## Wie er staat bedekt geen bord, en de koppen in het raam zijn vrij.
func test_niemand_staat_ervoor() -> void:
	for maat in MATEN: for q: Array in [["wens", ""], ["gapen", "raam"], ["vuur_uit", "raam"], ["luiken", ""], ["baba", "raam"], ["welterusten", ""], ["meisjes", ""]]:
		var r := await _na(q[0], maat)
		await _wacht(func() -> bool: return r._wacht["soort"] in ["tik", "schrijf"] or r._spreekt == "baba_welterusten_zeggen", "het verhaal wacht")
		await _s(1.2)
		var wie: Dictionary = r.wereld.dieren()
		for id: String in wie:
			var v: Rect2 = wie[id].vlak().grow(-4.0)
			for b: String in ["huis", "lantaarn", "noera", "yara", "bankje"]: waar(not v.intersects(_bordvak(r, b)), "%s, na '%s': %s staat voor het bord %s" % [maat, q[0], id, b])
			if q[1] == "raam" and id != "baba": waar(not v.intersects(Rect2(114, 256, 50, 24)), "%s, na '%s': %s staat voor de zusjes" % [maat, q[0], id])
		if q[0] == "welterusten": for p: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			var pot: Rect2 = r.wereld.vlakken()["ding:" + p]
			waar(pot.end.y <= r.paneel.position.y + 1.0, "%s: %s staat er helemaal op: %s, en de balk begint op %s" % [maat, p, pot, r.paneel.position.y])
		await _eind()

## Het laatste beeld van dichtbij: eerst het raampje in de toren, dan de derde deur in de stad. En daarna jullie drie, met je bord en alle bootjes.
func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _na("daar", maat)
		await _wacht(func() -> bool: return r.wereld.ding("toren")["naam"] == "toren#luikje", "het luikje gaat dicht")
		_te_zien(r, Rect2(r.kade["toren"]["raam"][0] - 6, r.kade["toren"]["raam"][1] - 8, 12, 12), "%s: het raampje" % maat)
		await _wacht(func() -> bool: return str(r.wereld.ding("trapdeur")["naam"]).begins_with("trapdeur"), "de derde deur")
		_te_zien(r, Rect2(211, 184, 10, 12), "%s: de derde deur" % maat)
		await beelden(2)
		waar(r.wereld.toneel().has_node("deur_van_licht"), "%s: er brandt licht achter: het is een deur, en niet alleen een schittering" % maat)
		await _tot("klaar")
		await _s(0.8)
		for id: String in ["baba", "speler", "maatje"]: _te_zien(r, r.wereld.dier(id).vlak(), "%s: %s" % [maat, id])
		waar(not r.wereld.vlakken().has("ding:leitje") and not r._opschriften.has("leitje"), "%s: Stip zit nergens achter: het leitje is weg, en zijn Raa ook" % maat)
		for b: Bootje in r.bootjes: if is_instance_valid(b): _te_zien(r, Rect2(b.zeil() - Vector2(6, 6), Vector2(12, 12)), "%s: het zeil van %s" % [maat, b.letter])
		_te_zien(r, _bordvak(r, "bankje"), "%s: je eigen bord" % maat)
		await _eind()

## Waar het verhaal op wacht licht op, ook in de nacht. Van donkerblauw zie je maal 1,3 niet: daarom komt er licht bij (avond.gdshader). Dat rekent de grafische kaart uit, en die is er hier niet;
## de proef kijkt of de regel er nog staat, en of het ding een kleur boven wit krijgt.
func test_wat_gloeit_zie_je_ook_in_het_donker() -> void:
	var r := await _na("vuur_uit")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r.wereld._gloeit == ["luiken"], "de luiken gloeien")
	r.wereld._gloei_t = 0.0
	r.wereld._gloei(0.9)
	var s: CanvasItem = r.wereld.ding("luiken")["s"]
	waar(s.self_modulate.r > 1.25 and s.material is ShaderMaterial, "de luiken krijgen een kleur boven wit: %s" % s.self_modulate)
	waar("uit += max(meng.rgb - 1.0, vec3(0.0)) * BIJ_GLOEIEN" in (load("res://schermen/wereld/avond.gdshader") as Shader).code, "en in het donker komt er licht bij")
	await _eind()

## Komt Baba welterusten zeggen, dan komt het beeld dichterbij: hij, de drie koppen in het raam, jij en Stip staan er helemaal op, een stuk groter dan anders. Daarna is het weer gewoon.
func test_welterusten_van_dichtbij() -> void:
	for maat in MATEN:
		var r := await _na("baba", maat)
		await _tikt("luiken")
		await _wacht(func() -> bool: return r._spreekt == "groet:baba:toesbihoena_alaa_chajr", "%s: Baba zegt welterusten" % maat)
		waar(r.wereld._zoom.x > 1.6, "%s: van dichtbij: %.2f" % [maat, r.wereld._zoom.x])
		for id: String in ["baba", "speler"]: _te_zien(r, r.wereld.dier(id).vlak().grow(-2.0), "%s: %s" % [maat, id])
		_te_zien(r, r.wereld.dier("maatje").vlak().grow_individual(-9.0, -2.0, -2.0, -2.0), "%s: Stip, op het puntje van haar staart na" % maat)
		for id: String in ["speler", "maatje"]: waar(r.wereld.dier(id).voxel.distance_to(r.wereld.staplek(id + "_vuur")) < 0.5, "%s: %s bleef staan waar hij stond: %s" % [maat, id, r.wereld.dier(id).voet()])
		_te_zien(r, Rect2(114, 256, 50, 24), "%s: de drie koppen" % maat)
		gelijk(r.wereld.dier("baba").kijkt, 3, "%s: hij kijkt naar jullie" % maat)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "%s: hij vraagt een kleur" % maat)
		await _s(1.0)
		waar(r.wereld._zoom.x < 1.05, "%s: en dan zie je de potten weer: %.2f" % [maat, r.wereld._zoom.x])
		await _eind()

## De tuinman sjokt weg voor het bankje langs. Erachter liep hij door de koppen heen die uit het raam hangen.
func test_de_tuinman_loopt_voor_het_bankje_langs() -> void:
	var r := await _na("gapen")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "kring", "het verhaal wacht op het vuurtje"):
		await _uitgepraat()
		_tik_op("kring")
		await _wacht(func() -> bool: return r.is_af("vuur_uit"), "het vuurtje is uit")
		var t: Node2D = r.wereld.dier("tuinman")
		var raam := Rect2(114, 256, 50, 24)
		var koppen: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and str(n.naam).begins_with("zusjes"))
		var erlangs := 0
		var jij: Vector2 = r.wereld.dier("speler").voet()
		for i in 400:
			await beelden()
			if not is_instance_valid(t) or t.is_queued_for_deletion(): break
			if r._wacht["wat"] == "luiken" and erlangs == 0: _tik_op("luiken")      # een vlot kind tikt meteen, als de tuinman net langs jou loopt
			if r.wereld.dier("speler").voet().distance_to(jij) > 2.0: fout("jij springt voor hem opzij, naar %s" % r.wereld.dier("speler").voet())
			if not t.loopt() or absf(t.voet().x - raam.get_center().x) > 28.0: continue      # opzij van het raam mag hij nog achter de punt van het bankje staan
			erlangs += 1
			if is_instance_valid(koppen[0]) and t.z_index <= koppen[0].z_index: fout("hij loopt achter de koppen door, op %s" % t.voet())
		waar(erlangs > 0, "hij kwam er langs")
	await _eind()

## "Nog twintig in het donker", zegt Stip. Die zie je dan ook: twintig puntjes ver op zee, de hele nacht. En nooit een boven een zeil: een lichtje boven Raa is een andere letter.
func test_nog_twintig_in_het_donker() -> void:
	for stuk: String in ["wens", "lucht", "daar"]:
		var r := await _na(stuk)
		var ver: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is VerreLantaarn.Andere)
		gelijk(ver.size(), 1, "na %s: ze zijn er" % stuk)
		gelijk(VerreLantaarn.Andere.WAAR.size(), 20, "twintig")
		for keer in 40:
			ver[0]._t = keer * 1.7
			for i in 20:
				var p: Vector2 = ver[0].waar(i)
				if not (p.y > r.kade["einder"] and p.x > 36.0 and p.x < 268.0): fout("na %s: puntje %d drijft niet op zee: %s" % [stuk, i, p])
				for q: Array in r.kade["boot"]["lig"]: if absf(p.x - q[0]) < 9.0: fout("na %s: puntje %d hangt boven een zeil: %s" % [stuk, i, p])
		await _eind()

## Aan het eind hangt er geen letter over een zeil, op geen enkel scherm. Hing het lichtje van Baa op het zeil van Raa, dan stond daar een andere letter.
func test_aan_het_eind_hangt_geen_letter_over_een_zeil() -> void:
	for maat: Vector2i in MATEN + [Vector2i(768, 1024)]:
		var r := await _na("daar", maat)
		await _tot("klaar")
		await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "%s: de letters staan er" % maat)
		var slot: Slot = r._boven.get_node("slot")
		gelijk(slot.letters.size(), 8, "%s: alle acht" % maat)
		var lijn := {}                                        # letter -> waar zijn lijn loopt ...
		var lichtjes := {}                                    # ... en waar zijn lichtjes hangen
		for f in slot.letters:
			var midden: Vector2 = f._midden()
			lijn[f.letter] = []
			lichtjes[f.letter] = Array(f._punten).map(func(p: Vector2) -> Vector2: return f.position + (p - midden) * LetterFiguur.PX)
			for l in Schrijver.lees(LetterFiguur._streken[f.letter + "_los"]): if l.size() > 1: for q in Schrijver.verdeel(l, 24): lijn[f.letter].append(f.position + q * (f.hoog / 102.0) - midden * LetterFiguur.PX)
		for b: Bootje in r.bootjes: if is_instance_valid(b):
			var zeil := _hier(r, Rect2(b.zeil() - Vector2(8, 9), Vector2(16, 16)))      # zijn bovenrand loopt schuin
			for l: String in lijn:
				waar(not lijn[l].any(func(p: Vector2) -> bool: return zeil.grow(4.0).has_point(p)), "%s: %s hangt over het zeil van %s" % [maat, l, b.letter])      # zo dik is de lijn aan een kant ...
				waar(not lichtjes[l].any(func(p: Vector2) -> bool: return zeil.grow(8.0).has_point(p)), "%s: een lichtje van %s hangt op het zeil van %s" % [maat, l, b.letter])      # ... en zo ver schijnt een lichtje
		await _eind()

## Tikt het kind ergens op terwijl een bootje binnenvaart, dan loopt het daarheen. Bij de volgende letter komen jullie terug naar het vuurtje: anders staat Stip voor de tuinman. En een tablet
## blijft omhoog kijken, ook als je dier dan nog loopt: anders valt Jaa over de haven, met zijn lichtjes op de borden.
func test_lopen_tussen_twee_letters() -> void:
	var r := await _na("lucht_waaw", Vector2i(480, 640))
	if await _tot("lucht_daal", "schrijf") and await _uitgepraat():
		_schrijf_zelf(r.vlak, "daal")
		await _wacht(func() -> bool: return r.is_af("lucht_daal") and r.vlak == null, "Daal is thuis")
		r.wereld.loop("speler", "speler_brievenbus")
		await _tot("lucht_jaa", "schrijf")
		await _wacht(func() -> bool: return ["speler", "maatje"].all(func(id: String) -> bool: return r.wereld.dier(id).voxel.distance_to(r.wereld.staplek(id + "_vuur")) < 0.5), "jullie komen terug bij het vuurtje")
		await _s(0.5)
		r.wereld.loop("speler", "speler_brievenbus")            # en nu loopt het terwijl de letter er al staat
		var laag := 0.0
		var liep := false
		for i in 90:
			await beelden()
			liep = liep or r.wereld.dier("speler").loopt()
			laag = maxf(laag, r.wereld.omhoog())
		waar(liep and laag < 2.0, "het beeld blijft omhoog kijken: %.1f (het konijn liep: %s)" % [laag, liep])
	await _eind()
