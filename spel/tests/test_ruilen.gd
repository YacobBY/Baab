# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Twee lichtjes ruilen (r.ruil_lichtjes in kern/regie/tuinwerk.gd): het kind zet er een bij het eerste tandje, en het andere vliegt zelf naar het tweede.

const GOUD := ["goud", "goud", "goud", "goud"]

## Tikt onder of boven het eerste tandje: "o" of "b" per keer. Het schrijft niets: het tandje staat er al.
func _kiest(keus: String, keer: Array) -> Callable:
	return func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lichtjes.is_empty(): return true
		var boven: bool = keus[mini(keer[0], keus.length() - 1)] == "b"
		keer[0] += 1
		_tikje(v, v._op_vlak() * Vector2(26.0, -128.0 if boven else 44.0))
		return true

func test_meteen_goed() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _tuin(maat)
		var keer := [0]
		var af: Variant = await _kind(r, r.ruil_lichtjes.bind("nabaat", "banaat", {"zinnen": ["een_boven_een_onder", "wie_hoor_je_hier"], "helpt": "noen"}), _kiest("b", keer))
		gelijk([af, keer[0]], [0, 1], "een keer kiezen")
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak, r.bord.scale], ["nabaat", GOUD, null, Vector2.ONE], "het bord hangt er groot, met planten erop")
		for z: String in ["stuk_na", "een_boven_een_onder", "stip"]: waar(z in _gezegd, "%s: %s" % [z, _gezegd])
		gelijk(_gezegd[0], "stuk_na", "eerst fluistert het bord zijn eerste stukje")
		var hoe: Variant = await _kind(r, r.lees.bind("nabaat", false))
		waar(hoe in ["goed", "stem", "hand"], "en het is te lezen")
		await _weg()

## Twee keer meisjes, en dan planten. Na elke keer zegt het verhaal iets, en na de tweede keer staat Noen naast het bord. Het bord mag intussen dicht.
func test_eerst_twee_keer_meisjes() -> void:
	var r := await _tuin()
	var keer := [0]
	var bij := []
	var af: Variant = await _kind(r, r.ruil_lichtjes.bind("nabaat", "banaat", {"helpt": "noen", "zeg": func(nr: int) -> void:
		bij.append([nr, r.bord.woord, r.bord.stand()["standen"] == GOUD, r.vlak == null, r.bordwerk()._erbij is LetterFiguur])
		if nr == 1: r.sluit_bord()
		await r.zeg("yara_ja_hoor")}), _kiest("oob", keer))
	gelijk([af, keer[0]], [2, 3], "twee keer iets anders")
	gelijk(bij, [[1, "banaat", true, true, false], [2, "banaat", true, true, true]], "elke keer staat er meisjes; na twee keer komt Noen kijken")
	gelijk([r.bord.woord, r.bordwerk()._erbij, r.tuinwerk("ruilen")._los], ["nabaat", null, []], "en dan planten, en verder hangt er niets meer los")
	gelijk(_gezegd.count("stip"), 1, "Stip zegt pas haar naam als het klopt: %s" % [_gezegd])
	await _weg()

## Na drie keer gloeit er een zacht plekje. En altijd: het tweede lichtje gaat naar de andere kant dan het eerste.
func test_het_andere_lichtje_gaat_naar_de_andere_kant() -> void:
	var r := await _tuin()
	var keer := [0]
	var wenk := []
	var kanten := []
	var kies := _kiest("ooob", keer)
	await _kind(r, r.ruil_lichtjes.bind("nabaat", "banaat", {}), func(r_: Regie, v: TekenVlak) -> bool:
		if _mag(v) and v._lichtjes.is_empty(): wenk.append(v.wenk)
		var uit: bool = kies.call(r_, v)
		if v is TuinRuilen.Ruilvlak and v.tweede != null and not v._lichtjes.is_empty() and v.tweede.naar != Vector2.INF:
			var hier := [v._lichtjes[0].naar.y < v.tweede.naar.y, absf(v._lichtjes[0].naar.x - v.tweede.naar.x) > 12.0]
			if kanten.size() < keer[0]: kanten.append(hier)
		return uit)
	gelijk(wenk, [false, false, false, true], "het plekje gloeit pas na drie keer")
	gelijk(kanten, [[false, true], [false, true], [false, true], [true, true]], "onder en boven, elk bij een eigen tandje")
	await _weg()

## Het kind pakt een van de twee lichtjes op en brengt het erheen: welk van de twee maakt niet uit.
func test_een_lichtje_oppakken() -> void:
	for welk in 2:
		var r := await _tuin()
		var deed := [false]
		var af: Variant = await _kind(r, r.ruil_lichtjes.bind("nabaat", "banaat", {}), func(_r: Regie, v: TekenVlak) -> bool:
			if not _mag(v) or deed[0]: return true
			deed[0] = true
			var van: Vector2 = v._zwever.position if welk == 0 else (v as TuinRuilen.Ruilvlak).tweede.position
			var naar := v._op_vlak() * Vector2(30.0, -120.0)
			_pen_neer(v, van)
			for i in 12: _pen_naar(v, van.lerp(naar, i / 11.0))
			_pen_op(v)
			return true)
		gelijk([af, deed[0]], [0, true], "lichtje %d" % welk)
		await _weg()

func test_stoppen_middenin() -> void:
	var r := await _tuin()
	var uit := _start(r.ruil_lichtjes.bind("nabaat", "banaat", {}))
	await _tot(func() -> bool: return _mag(r.vlak), "het vlak")
	Hoofd.nu.stop_verhaal()
	await beelden(6)
	gelijk(uit, [-1, true], "min een: gestopt")
	ruim_op()

## Het hele woord staat onder de hand, en de lichtjes zweven erboven: niets valt buiten het vlak.
func test_het_hele_woord_past() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(360, 779), Vector2i(600, 800)]:
		var r := await _tuin(maat)
		var uit := _start(r.ruil_lichtjes.bind("nabaat", "banaat", {}))
		await _tot(func() -> bool: return _mag(r.vlak), "het vlak")
		var v := r.vlak as TuinRuilen.Ruilvlak
		var alles := Rect2(Vector2.ZERO, v.bord.size)
		for i in 4: waar(alles.encloses(v.bord.vlak_van(i)), "%s: letter %d %s in %s" % [maat, i, v.bord.vlak_van(i), alles])
		for l: TekenLicht.Lichtje in [v._zwever, v.tweede]: waar(Rect2(Vector2.ZERO, v.size).grow(-10.0).has_point(l.position) and l.position.y < v.bord.vlak_van(0).position.y, "%s: een lichtje zweeft op %s" % [maat, l.position])
		_tikje(v, v._op_vlak() * Vector2(26.0, -128.0))
		await _tot(func() -> bool: return uit[1], "klaar")
		await _weg()

## Later is het bord van het kind: het kiest een keer, en je weet wat het werd. Het verhaal wacht intussen op iets anders.
func test_zomaar_ruilen() -> void:
	for keus: String in ["o", "b"]:
		var r := await _tuin()
		var wat := []
		r.grapjes["bloembed"] = func() -> void: wat.append(await r.ruil_lichtjes("nabaat", "banaat", {"vrij": true}))
		var verhaal := _start(r.tik.bind("regenton", ["hint_regenton"]))
		await beelden(2)
		r.wereld.getikt.emit("bloembed")
		await _tot(func() -> bool: return _mag(r.vlak), "het bord")
		waar(r.vlak.has_node("toeter_klaar"), "met een vinkje")
		_tikje(r.vlak, r.vlak._op_vlak() * Vector2(26.0, -128.0 if keus == "b" else 44.0))
		await _tot(func() -> bool: return not wat.is_empty(), "het is gekozen")
		await beelden(3)
		gelijk([wat, r.bord, r.vlak, verhaal[1]], [[1 if keus == "o" else 0], null, null, false], "keus " + keus)
		r.wereld.getikt.emit("bloembed")
		await _tot(func() -> bool: return _mag(r.vlak), "nog eens")
		r.vlak.get_node("toeter_klaar").pressed.emit()
		await _tot(func() -> bool: return wat.size() > 1 and r.vlak == null and r.bord == null, "met het vinkje is het klaar, ook als er niets gekozen is")
		await _weg()

## Het kind speelt met het bloembed, en tikt dan op wat het verhaal wil. Wanneer dat ook is: het tekenvlak van het verhaal blijft liggen, en het bord van het spelen gaat weg.
func test_het_verhaal_gaat_voor() -> void:
	for na in range(1, 30):
		var r := await _tuin()
		r.grapjes["bloembed"] = r.ruil_lichtjes.bind("nabaat", "banaat", {"vrij": true})
		var verhaal := func() -> void:
			await r.tik("regenton", ["hint_regenton"])
			await r.veeg("taa")
		verhaal.call()
		await beelden(2)
		r.wereld.getikt.emit("bloembed")
		await beelden(na)
		r.wereld.getikt.emit("regenton")
		if await _tot(func() -> bool: return r.vlak is Damp and _mag(r.vlak), "na %d beelden: het raam" % na, 200):
			var v := r.vlak
			await beelden(20)
			waar(is_instance_valid(v) and r.vlak == v and not v.is_queued_for_deletion() and r.bord == null, "na %d beelden blijft het raam open, en is het bord weg: %s" % [na, r.stand()])
		await _weg()
