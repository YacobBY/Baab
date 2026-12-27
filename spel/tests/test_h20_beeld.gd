# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## Wat het kind ziet in de warme nacht, op telefoons en tablets: wat Stip noemt is helemaal in beeld en telt helemaal, Baba steekt alleen met zijn kop uit het luik, en als hij zwaait staan jij en Stip
## ertegenover, zonder iets te bedekken.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const DE_TRAP := [Vector2(150, 190), Vector2(200, 185), Vector2(205, 160), Vector2(207, 130), Vector2(207, 110), Vector2(206, 85), Vector2(182, 110), Vector2(186, 145), Vector2(150, 164)]      ## treden, luik en leuning

func test_de_wand() -> void:
	for maat in MATEN:
		var r := await _na("wand", maat)
		await _wacht(func() -> bool: return r._wacht["wat"] == "winkelbord", "het verhaal wacht op het bord van het winkeltje")
		await _s(1.5)
		for b: String in ["wand_1", "wand_2", "wand_6", "winkel", "rivier", "bed"]:
			_te_zien(r, _bordvak(r, b), "%s: het bord %s" % [maat, b])
			for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().grow(-4.0).intersects(_bordvak(r, b)), "%s: %s staat voor het bord %s" % [maat, id, b])
		gelijk([r._opschriften["winkel"].standen, r._opschriften["rivier"].standen], [["goud", "kaal", "goud", "goud"] as Array[String], ["goud", "goud", "goud"] as Array[String]], "%s: alleen het tekentje op Kaaf mist nog, en de rivier is wakker" % maat)
		await _eind()

## "Kom, de trap op": een tik op elke tree, op de leuning en op het luik telt. En op een telefoon is dat allemaal te zien.
func test_elk_stuk_van_de_trap() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		for px: Vector2 in DE_TRAP if maat.x == 360 else DE_TRAP.slice(0, 5):
			var r := await _na("winkel", maat)
			await _wacht(func() -> bool: return r._wacht["wat"] == "trap", "het verhaal wacht op de trap")
			await _uitgepraat()
			await _s(1.0)
			_te_zien(r, Rect2(px, Vector2.ZERO), "%s: %s" % [maat, px])
			_tik_px(px)
			await _wacht(func() -> bool: return r.reis.plek == "dak", "%s: een tik op %s, en jullie gaan naar boven" % [maat, px])
			await _eind()

func test_baba_in_het_luik() -> void:
	for maat in MATEN:
		var r := await _na("boven", maat)
		await _tot("lucht_sjien", "schrijf")
		var hij: Node2D = r.wereld.dier("baba")
		waar(hij.get_parent() is Control and hij.get_parent().clip_contents, "%s: Baba staat in het trapgat" % maat)
		var top: float = hij.vlak().position.y
		waar(286.0 - top >= 28.0 and 286.0 - top <= 46.0, "%s: alleen zijn kop komt erboven uit: %s rijen" % [maat, 286.0 - top])
		gelijk(hij.houding, "dut", "%s: met zijn ogen dicht" % maat)
		await _eind()

func test_de_potten() -> void:
	for maat in MATEN:
		var r := await _na("zoekt", maat)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
		await _s(1.2)
		for p: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			var pot: Rect2 = r.wereld.vlakken()["ding:" + p]
			waar(pot.end.y <= r.paneel.position.y + 1.0 and minf(pot.size.x, pot.size.y) >= 48.0, "%s: %s staat er helemaal op: %s, en de balk begint op %s" % [maat, p, pot, r.paneel.position.y])
		await _eind()

## Het moment: hij zwaait uit zijn raam, en onderaan staan jij en Stip op de rug gezien. Je ziet hem helemaal, en jullie ook. Tik waar je wilt, ook op hem, en jij zwaait terug.
func test_hij_zwaait() -> void:
	for maat in MATEN:
		var r := await _na("hangt", maat)
		await _tikt("hierbord")
		if await _wacht(func() -> bool: return r._wacht["wat"] == "dier:speler", "%s: jij mag terugzwaaien" % maat):
			await _s(0.8)
			var t: Control = r.wereld.toneel().get_node("torenzwaai")
			waar(t.zwaait_nu, "%s: hij zwaait" % maat)
			var hij := Rect2(67, 82 + t.omlaag, 135, 96)
			_te_zien(r, hij, "%s: het raam met hem erin" % maat)
			for id: String in ["speler", "maatje"]:
				var d: Node2D = r.wereld.dier(id)
				waar(d.z_index > t.z_index and d.kant() in [1, 2], "%s: %s staat ervoor, met zijn rug naar ons" % [maat, id])
				_te_zien(r, d.vlak().grow_individual(-9, -4, -9, -10), "%s: %s" % [maat, id])
				waar(not d.vlak().intersects(hij), "%s: %s staat niet voor hem: %s" % [maat, id, d.vlak()])
			_tik_px(Vector2(135, 140 + t.omlaag))
			await _s(0.4)
			waar(r.wereld.dier("speler").beeld().begins_with("wuif"), "%s: en jij zwaait terug: %s" % [maat, r.wereld.dier("speler").beeld()])
			await _wacht(func() -> bool: return r.is_af("zwaait"), "%s: het raam gaat weer dicht" % maat)
			waar(["speler", "maatje"].all(func(id: String) -> bool: return r.wereld.dier(id).z_index < 4000 and r.wereld.dier(id).modulate.a == 1.0), "%s: en jullie staan weer gewoon op het dak" % maat)
		await _eind()

func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _na("slapen", maat)
		await _tot("klaar")
		await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "%s: de letters staan er" % maat)
		waar(r.wereld._zoom.x < 1.05, "%s: het beeld is weer gewoon" % maat)
		_te_zien(r, _bordvak(r, "hier"), "%s: jouw bord" % maat)
		var slot: Slot = r._boven.get_node("slot")
		gelijk(slot.letters.map(func(f: LetterFiguur) -> String: return f.letter), ["sjien", "thaa", "zaaj", "haa"], "%s: de vier van dit verhaal zwaaien" % maat)
		for f in slot.letters:
			var v := Rect2(f.position + f.vlak().position, f.vlak().size)
			waar(not v.intersects(_hier(r, _bordvak(r, "hier"))), "%s: %s hangt voor jouw bord" % [maat, f.letter])
			for b: Bootje in r.bootjes: if is_instance_valid(b) and b.visible: waar(not v.intersects(_hier(r, Rect2(b.zeil() - Vector2(8, 9), Vector2(16, 16)))), "%s: %s hangt over het zeil van %s" % [maat, f.letter, b.letter])
		await _eind()
