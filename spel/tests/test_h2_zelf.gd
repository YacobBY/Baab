# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Drie tikken breken de lange stukken van hoofdstukje 2: op het raam waar iemand op klopt, op de deur van Baba, en op de kwast die hij je voorhoudt. Wie niets doet mist niets: dan gaat het vanzelf.

const H2 := preload("res://verhaal/hoofdstuk2.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]

func _wacht_op_het_kind(r: Regie) -> bool: return r.wachten.wacht_nu and r.wachten._los == null and not r.bezig() and r._tussendoor.is_empty() and not zinnen.is_empty()

func test_wie_niets_doet() -> void:
	for q: Array in [["raam", ["hint_bij_de_deur", "zie_je_dat_raam"], "baba_mijn_deur"], ["baba", ["hint_bij_de_deur", "wie_staat_daar"], "groet:baba:marhaban"], ["kwast", ["hint_bij_de_deur", "hint_bij_baba", "baba_jouw_kwast"], "baba_en_verf"]]:
		await _in(2, H2Kind.stand(q[0]))
		var r: Regie = h.regie
		if await _wacht(_wacht_op_het_kind.bind(r), "%s: het verhaal wacht" % q[0]):
			zinnen.clear()
			var begon := tijd
			if await _wacht(func() -> bool: return q[2] in zinnen, "%s: het gaat vanzelf" % q[0]): gelijk(zinnen.slice(0, zinnen.find(q[2])), q[1], "%s: eerst zegt Stip waar, en dan wijst ze het aan" % q[0])
			waar(tijd - begon < 60.0, "%s: na %.0f tellen" % [q[0], tijd - begon])
		await _eind()

## De kwast hangt vrij: helemaal in beeld, en jij en Stip staan er niet voor. Een tik op de kwast zelf is genoeg.
func test_de_kwast_pakken() -> void:
	for maat in MATEN:
		await _in(2, H2Kind.stand("baba"), maat)
		var r: Regie = h.regie
		if await _tot("kwast", "tik") and await _wacht(func() -> bool: return _wacht_op_het_kind(r) and not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()), "Baba houdt hem voor"):
			await _s(0.8)                                     # het beeld schuift nog
			waar(not Staat.heeft("kwast"), "%s: het kind heeft hem nog niet" % maat)
			var kwast: Sprite2D = r.wereld.toneel().get_children().filter(func(k: Node) -> bool: return k is H2.Voorgehouden)[0]
			var maat_kwast: Vector2 = kwast.texture.get_size()
			var hier := Rect2(r.wereld.op_scherm(kwast.position - maat_kwast * 0.5), maat_kwast * r.wereld.maat())
			waar(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y).encloses(hier), "%s: hij is helemaal in beeld: %s" % [maat, hier])
			for id: String in ["speler", "maatje"]:
				var n: Node2D = r.wereld.dier(id)
				var ervoor := 0
				for x in 8: for y in 8: ervoor += int(r.wereld._raakt_plaat(n.lijf(), kwast.position + maat_kwast * (Vector2(x + 0.5, y + 0.5) / 8.0 - Vector2(0.5, 0.5)) - n.voet()))
				waar(ervoor < 7, "%s: %s staat er niet voor: %d van de 64" % [maat, id, ervoor])
			var steel: Vector2 = hier.position + hier.size * Vector2(0.86, 0.14)      # het puntje van de steel, ver van zijn poot
			waar(r.wereld._naar_px(steel).x > r.wereld.dier("baba").vlak().end.x - 6.0, "%s: de steel steekt buiten Baba uit" % maat)
			_tik(r.wereld.get_global_transform() * steel)
			if await _wacht(func() -> bool: return Staat.heeft("kwast"), "%s: een tik op de kwast" % maat): waar(not is_instance_valid(kwast) or kwast.is_queued_for_deletion(), "%s: en hij is van zijn poot" % maat)
		await _eind()

## Er klopt iemand, eerst op het glas en later op de deur, tot het kind opendoet. Daarna is het stil, en blijft het open.
func test_er_klopt_iemand() -> void:
	var klop := [0]
	var hoor := func(naam: String, _db: float) -> void: klop[0] += int(naam == "klop")
	Geluid.begint.connect(hoor)
	for q: Array in [["raam", "raam"], ["baba", "deur"]]:
		await _in(2, H2Kind.stand(q[0]))
		var r: Regie = h.regie
		if await _wacht(_wacht_op_het_kind.bind(r), "%s: het verhaal wacht" % q[0]):
			klop[0] = 0
			var gezien := {}
			var tot := tijd + 7.0
			while tijd < tot:
				await _beeld()
				gezien[str(r.wereld.ding(q[1]).get("naam", ""))] = true
			waar(klop[0] >= 4, "%s: klop klop, en nog eens: %d keer" % [q[1], klop[0]])
			if q[1] == "raam": waar(gezien.has("raam#staart0") and gezien.has("raam#staart1") and gezien.has("raam#dicht"), "er zwiept een staart achter het glas: %s" % [gezien.keys()])
			_tik_op(q[1])
			await _wacht(func() -> bool: return r.wereld.ding(q[1])["naam"] == q[1] + "#open", "%s: het kind doet open" % q[1])
			klop[0] = 0
			await _s(5.0)
			gelijk([klop[0], str(r.wereld.ding(q[1])["naam"])], [0, q[1] + "#open"], "%s: dan klopt er niemand meer, en het blijft open" % q[1])
		await _eind()
	Geluid.begint.disconnect(hoor)
