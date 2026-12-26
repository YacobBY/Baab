# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Anta of anti (kern/regie/jij.gd; docs/VERHAAL-3.md, "Zo zegt iedereen jij"): het kind zet het laatste streepje boven of onder, of niet. Alles is goed, en er wordt niets van geteld.

func _bij_de_leeuw(maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, 14)
	Staat.gegevens["thuis"] = Staat.BEGIN[14]["thuis"].duplicate()
	Staat.gegevens["jij"] = ""
	r.paneel.leg()
	return r

## Een streepje boven of onder Taa, een eindje naast het midden: zoals een kind het doet.
func _zet_streepje(v: TekenVlak, onder: bool, opzij := 0.0) -> void:
	var p: Vector2 = v._waar_het_teken_hoort()[1 if onder else 0] + Vector2(opzij, 0.0)
	var half := 11.0 * v._schaal
	_pen_neer(v, p + Vector2(half, -2.0))
	for i in 9: _pen_naar(v, p + Vector2(half - half * i * 0.25, -2.0 + i * 0.5))
	_pen_op(v)

func _doet(wat: Array) -> Callable:
	var over := wat.duplicate()
	return func(r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lijnen.is_empty() or r._spreekt != "" or over.is_empty(): return true
		var nu: Variant = over.pop_front()
		if nu is Callable: nu.call(v)
		else: _zet_streepje(v, nu == "onder")
		return true

## Het kind doet niets: de proef spoelt die tellen door.
func _doet_niets(r: Regie, v: TekenVlak) -> bool:
	if _mag(v) and r._spreekt == "": r._van_jij()._stil += 1.0
	return true

func _krul(v: TekenVlak) -> void: _streek(v, "krul_boven")

func test_boven_of_onder() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		for q: Array in [["boven", "anta", "man_anta"], ["onder", "anti", "man_anti"]]:
			var r := await _bij_de_leeuw(maat)
			var af: Variant = await _kind(r, r.vraag_jij, _doet([q[0]]))
			gelijk([af, r.bord.woord, r.bord.stand()["standen"], r.vlak], [q[1], q[2], ["goud", "goud", "goud", "goud", "goud"], null], "%s op %s" % [q[0], maat])
			gelijk([Staat.jij(), r.jij(), r.jij("man_anta", "man_anti")], [q[1], q[1], q[2]], "vanaf nu zegt iedereen het zo")
			for zin: String in ["anta_aan_een_jongen", "anti_aan_een_meisje", "leeuw_jongen_of_meisje", "zet_het_streepje_zelf"]: gelijk(_gezegd.count(zin), 1, zin)
			waar(not "boven_jongen_onder_meisje" in _gezegd, "wie meteen kiest krijgt geen hint")
			await _weg()

## Onder de hand passen de twee plekjes er allebei op, en de gezichten staan ernaast: niet eroverheen.
func test_allebei_even_goed_te_zien() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		var r := await _bij_de_leeuw(maat)
		var gezien := []
		await _kind(r, r.vraag_jij, func(_r: Regie, v: TekenVlak) -> bool:
			if not _mag(v): return true
			if not gezien.is_empty():
				gezien.append(0)
				if gezien.size() == 5:                           # hoe lang het ook duurt: er licht er nooit alleen een op, en er komt geen pijl
					gelijk([v.hulp, v._schim, v._vliegje()], ["hoofd", 0.0, Vector2.INF], "%s: niets wijst naar een van de twee" % maat)
					_zet_streepje(v, true)
				return true
			gezien.append(v._waar_het_teken_hoort())
			gelijk(gezien[0].size(), 2, "%s: er gloeien twee plekjes" % maat)
			for n in 2:
				var p: Vector2 = gezien[0][n]
				waar(p.y > 14.0 and p.y < v.size.y - 14.0, "%s: plekje %d ligt op het vlak: %s van %s" % [maat, n, p, v.size])
				var g: Sprite2D = v._gezichten[n]
				var vak := Rect2(g.position - g.texture.get_size() * g.scale * 0.5, g.texture.get_size() * g.scale)
				waar(Rect2(Vector2.ZERO, v.size).encloses(vak), "%s: gezicht %d staat helemaal op het vlak: %s van %s" % [maat, n, vak, v.size])
				waar(vak.end.x < p.x - 8.0, "%s: gezicht %d staat niet waar het kind schrijft: %s, %s" % [maat, n, vak, p])
			v._stil = 30.0
			return true)
		waar(not gezien.is_empty(), "het vlak kwam")
		await _weg()

## Een kind dat niets doet krijgt een keer te horen hoe het gaat. Dan hupt het streepje vanzelf naar boven, en zegt niemand er iets van. Het wordt niet nog eens gevraagd.
func test_niets_kiezen_mag() -> void:
	var r := await _bij_de_leeuw()
	var af: Variant = await _kind(r, r.vraag_jij, _doet_niets)
	gelijk([af, r.bord.woord, Staat.jij(), Staat.gegevens["jij"]], ["anta", "man_anta", "anta", "anta"], "het blijft anta")
	gelijk(_gezegd.count("boven_jongen_onder_meisje"), 1, "een hint, en niet meer: %s" % [_gezegd])
	gelijk(_gezegd.filter(func(z: String) -> bool: return not z.begins_with("woord_"))[-1], "boven_jongen_onder_meisje", "en daarna zegt niemand er nog iets van: %s" % [_gezegd])
	r.sluit_bord()
	_gezegd.clear()
	gelijk(await _kind(r, r.vraag_jij), "anta", "nog eens hetzelfde stuk")
	waar(not "leeuw_jongen_of_meisje" in _gezegd, "en niemand vraagt het nog eens: %s" % [_gezegd])
	await _weg()

## Een krul, een rondje of een kras in het midden waait weg, zonder dat iemand er iets van zegt. Een stukje ernaast is goed.
func test_iets_anders_waait_weg() -> void:
	for q: Array in [[_krul, "onder", "anti"], [_krul, "boven", "anta"]]:
		var r := await _bij_de_leeuw()
		var af: Variant = await _kind(r, r.vraag_jij, _doet([q[0], q[1]]))
		gelijk(af, q[2], "daarna mag het gewoon nog eens")
		waar(not Staat.gegevens["geteld"].has("ander_teken"), "en het wordt niet geteld")
		await _weg()
	for opzij: float in [-18.0, 18.0]: for onder: bool in [true, false]:
		var r := await _bij_de_leeuw()
		gelijk(await _kind(r, r.vraag_jij, _doet([_zet_streepje.bind(onder, opzij)])), "anti" if onder else "anta", "een eindje ernaast is ook goed: %s" % opzij)
		await _weg()

## Wat het kind koos staat nergens als iets van het kind: niet bij wat het schreef en niet bij wat er geteld is. Alleen het woord dat het spel zegt wordt bewaard.
func test_er_wordt_niets_van_geteld() -> void:
	var staten := []
	for hoe: String in ["boven", "onder", ""]:
		var r := await _bij_de_leeuw()
		Staat.gegevens["geteld"] = {}
		Staat.gegevens["geschreven"] = {}
		await _kind(r, r.vraag_jij, _doet([hoe]) if hoe != "" else _doet_niets)
		staten.append([Staat.gegevens["geteld"].duplicate(true), Staat.gegevens["geschreven"].duplicate(true)])
		await _weg()
	gelijk(staten[0], staten[1], "boven of onder: er is niets van te zien")
	gelijk(staten[0], staten[2], "en ook niet of het iets koos")

## Tegen de leeuw is het anta: dan hupt het streepje omhoog. Stond het daar al, dan gebeurt er niets, en zegt Stip ook niets.
func test_tegen_de_leeuw() -> void:
	for q: Array in [["anti", 1], ["anta", 0]]:
		var r := await _bij_de_leeuw()
		Staat.kies_jij(q[0])
		r.toon_bord(r.jij("man_anta", "man_anti"), ["goud", "goud", "goud", "goud", "goud"])
		await _kind(r, r.jij_hupt.bind("anta", "leeuw_is_een_hij"))
		gelijk([r.bord.woord, r.bord.letter_stand(4), _gezegd.count("leeuw_is_een_hij")], ["man_anta", "goud", q[1]], "van %s" % q[0])
		gelijk(Staat.jij(), q[0], "wat het kind koos blijft zo")
		await _weg()

## Het bord in de plek leest eerst voor. Nog een tik, en het streepje mag eraf: wat het kind dan zet blijft zo, en doet het niets, dan staat er weer wat er stond.
func test_nog_een_tik_op_het_bord() -> void:
	for q: Array in [["onder", "anta", "anti"], ["boven", "anti", "anta"], ["", "anti", "anti"]]:
		var r := await _bij_de_leeuw()
		Staat.kies_jij(q[1])
		var klaar := [false]
		r.plekken = {"tuin": func() -> void: pass}
		var verhaal := func() -> void:
			await r.taken([r.taak("leeuw", "tuin", "tik:bloembed", func() -> void: klaar[0] = true, [])])
		verhaal.call()
		await _tot(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht op een tik")
		await _kind(r, r.jij_bord.bind("baliebord"))
		gelijk([Staat.jij(), r.bord], [q[1], null], "de eerste tik leest voor")
		var doet: Callable = _doet([q[0]]) if q[0] != "" else _doet_niets
		var af := _start(r.jij_bord.bind("baliebord"))
		for i in 4000:
			if af[1]: break
			if r.vlak != null and is_instance_valid(r.vlak): doet.call(r, r.vlak)
			await beelden()
		gelijk([af[1], Staat.jij(), r.bord, r.vlak], [true, q[2], null, null], "en de tweede laat het kind het zetten: %s" % [q])
		waar(r.wachten.wacht_nu and not klaar[0], "het verhaal wacht nog")
		gelijk(_gezegd.count("leeuw_jongen_of_meisje"), 0, "niemand vraagt iets")
		await _weg()

## Een bewaard spel van voor dit bestond, een half bestand, en helemaal opnieuw beginnen.
func test_bewaren() -> void:
	var was: Dictionary = Staat.gegevens
	for q: Array in [[{}, "", "anta"], [{"jij": "anti"}, "anti", "anti"], [{"jij": "anta"}, "anta", "anta"], [{"jij": "meisje"}, "", "anta"]]:
		Staat.neem({"hoofdstuk": 14.0}.merged(q[0]))
		gelijk([Staat.gegevens["jij"], Staat.jij()], [q[1], q[2]], "uit een bestand met %s" % [q[0]])
	Staat.kies_jij("anti")
	Staat.neem(JSON.parse_string(JSON.stringify(Staat.gegevens)))
	gelijk(Staat.jij(), "anti", "het blijft op dit toestel bewaard")
	Staat.kies_jij("iets anders")
	gelijk(Staat.jij(), "anti", "en het is altijd een van de twee")
	Staat.begin_van(14)
	gelijk(Staat.jij(), "anti", "ook wie het hoofdstukje nog eens speelt")
	Staat.begin_opnieuw()
	gelijk(Staat.gegevens["jij"], "", "maar begint alles opnieuw, dan speelt er misschien een ander kind")
	Staat.gegevens = was
