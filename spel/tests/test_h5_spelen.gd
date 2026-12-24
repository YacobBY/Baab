# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Zomaar spelen op het dak bij nacht, terwijl Baba met zijn potten wacht: met Nabil achter het muurtje, bij de hut waar iemand slaapt, en op de toeter.

func _bij_de_potten(maat := Vector2i(360, 640)) -> Regie:
	var r := await _na("rana_slaapt", maat)
	await _tikt("rand")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
	await _uitgepraat()
	zinnen.clear()
	return r

## Een tik op Nabil: hij duikt weg, komt weer boven, en zegt nog eens wat hij het laatst zei. Zo vaak het kind wil.
func test_kiekeboe() -> void:
	var r := await _bij_de_potten()
	var gat: Kijkgat = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat)[0]
	var kop: Node2D = gat.get_child(0)
	var hier := kop.position.y
	for keer in 2:
		zinnen.clear()
		_tik_op("rand")
		await _wacht(func() -> bool: return kop.position.y > hier + 25.0, "hij duikt weg")
		await _wacht(func() -> bool: return kop.position.y == hier and "nabil_niemand_schreef" in zinnen, "en daar is hij weer")
		await _uitgepraat()
	await _eind()

## Stip telt de vier letters en dan de vier bootjes, op haar tenen en met een pootje erbij, en daarna praat ze weer gewoon.
func test_stip_telt() -> void:
	var r := await _na("boten")
	_vaart(2.0)                                           # elk beeldje duurt maar 0,2 tel
	var zag: Array[String] = []
	if await _wacht(func() -> bool:
		var m: Node2D = r.wereld.dier("maatje") if r.op_plek() else null
		if m != null and m.houding.begins_with("telt") and (zag.is_empty() or zag[-1] != m.houding): zag.append(m.houding)
		return r._spreekt == "nog_vierentwintig", "nog vierentwintig"):
		gelijk(zag, ["teltA", "teltB", "teltA", "teltB", "teltA", "teltB", "teltA", "teltB", "teltA", "teltB", "teltA", "teltB", "teltA", "teltB", "teltA", "teltB"], "twee keer vier tellen")
		waar(r.wereld.dier("maatje").houding in ["", "praat"], "en dan is ze klaar met tellen: %s" % r.wereld.dier("maatje").houding)
	await _eind()

## Wie net terug is in het spel, en eerst naar de toren en het roepbord liep, kan ook kiekeboe spelen: Nabil weet nog wat hij zei, en het konijn gaat voor zijn neus weg.
func test_kiekeboe_na_een_tijdje() -> void:
	var r := await _na("nabil")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
	await _uitgepraat()
	_tik_op("toren")                                          # van daar loopt het konijn straks tot vlak voor het roepbord
	await _s(1.0)
	await _wacht(func() -> bool: return not r.wereld.dier("speler").loopt(), "het konijn kijkt naar de toren")
	await _uitgepraat()
	_tik_op("roepbord")
	await _wacht(func() -> bool: return r.bord != null, "het roepbord leest zich voor")
	await _wacht(func() -> bool: return r.bord == null and r.wereld._zoom.x <= 1.0, "en gaat weer weg")
	await _uitgepraat()
	await _s(0.5)                                             # het grote bord is dan ook echt weg
	var gezicht := Rect2(r.kade["rand"]["hoofd"][0] - 14, r.kade["rand"]["hoofd"][1] - 16, 28, 14)
	waar(r.wereld.dier("speler").vlak().intersects(gezicht), "daar staat het konijn nu voor zijn neus")
	zinnen.clear()
	_tik_op("rand")
	await _wacht(func() -> bool: return "nabil_niemand_schreef" in zinnen, "Nabil zegt nog eens wat hij het laatst zei")
	await _s(1.0)
	await _wacht(func() -> bool: return not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt(), "ze staan weer op hun plek")
	for id: String in ["speler", "maatje"]: waar(not r.wereld.dier(id).vlak().grow(-3.0).intersects(gezicht), "%s staat niet voor zijn ogen: %s" % [id, r.wereld.dier(id).vlak()])      # -3: hij wiebelt
	await _eind()

## Een tik op de hut: daar slaapt iemand.
func test_de_hut_blijft_dicht() -> void:
	var r := await _bij_de_potten()
	_tik_op("hut")
	var gezien := {}
	for i in 15:
		gezien[str(r.wereld.ding("hut")["naam"]).left(10)] = true
		await _s(0.1)
	gelijk([zinnen, gezien.keys()], [[], ["hut#slaapt"]], "het laken blijft dicht, en niemand zegt iets")
	await _eind()

## De borden die licht geven lezen zichzelf voor, net als in hoofdstukje 4: eerst de namen, dan de stukjes, dan het woord. Zo vaak het kind wil, en Baba wacht gewoon.
func test_de_borden_lezen_zich_voor() -> void:
	var r := await _bij_de_potten()
	for q: Array in [["hutbord", "ranaa", "naam_raa"], ["roepbord", "baabaa", "naam_baa"], ["roepbord", "baabaa", "naam_baa"]]:
		stemmen.clear()
		_tik_op(q[0])
		await _wacht(func() -> bool: return r.bord != null, "%s komt naar je toe" % q[0])
		var baba := [false]
		await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
		await _wacht(func() -> bool:
			baba[0] = baba[0] or not r.wereld.dier("baba")._rij.is_empty()
			return baba[0] or q[1] != "baabaa", "Baba zwaait als hij zijn naam hoort")
		gelijk([stemmen.find("ar/" + q[2]), stemmen.back()], [0, "ar/woord_" + q[1]], "%s leest zich voor: %s" % [q[0], stemmen])
		gelijk(r._wacht["soort"], "tik", "Baba wacht gewoon")
		await _s(0.5)                                         # het grote bord is dan ook echt weg
	await _s(4.5)
	waar(not "hint_op_het_dak" in zinnen, "wie een bord liet voorlezen is niet stil: Stip hoeft nog niet te helpen")
	_tik_op("verfpot_3")
	await _wacht(func() -> bool: return r.is_af("verf"), "blauw")
	await _eind()

## Een letter en een streepje: "ba!" Het is nacht, dus dat klinkt zacht, en Rana snurkt er doorheen. Met het vinkje is het klaar, en de drie potten staan er nog.
func test_op_de_toeter() -> void:
	var r := await _bij_de_potten()
	var hoort := {}
	var hoor := func(naam: String, db: float) -> void: hoort[naam.get_file()] = db
	Geluid.begint.connect(hoor)
	_tik_op("toeter")
	if await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "een leeg leitje"):
		var v := r.vlak
		for wat: String in ["baa_los", "streepje_boven"]:
			if await _wacht(func() -> bool: return v.teken == wat and v._fase == "schrijft", "schrijf %s" % wat):
				await _wacht(func() -> bool:
					if v.teken == wat: _schrijf(v)
					return v.teken != wat or v._fase != "schrijft", "%s staat er" % wat)
		await _wacht(func() -> bool: return "stuk_ba" in zinnen, "ba!")
		waar(hoort.get("stuk_ba", 0.0) <= Toeter.ZACHT_STEM, "'s nachts zacht: %s" % hoort)
		gelijk(r._wacht["soort"], "tik", "Baba wacht gewoon")
		hoort.erase("snurk")
		_tik_midden(r.bordwerk()._toeter.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return r.bordwerk()._toeter == null and r.vlak == null, "een tik op het vinkje, en hij is weg")
		await _wacht(func() -> bool: return hoort.has("snurk"), "Rana slaapt gewoon door")
		await _s(0.3)
		_tik_op("verfpot_2")
		await _wacht(func() -> bool: return r.is_af("verf"), "geel")
	Geluid.begint.disconnect(hoor)
	await _eind()

## Op een tablet steken de potten naast het leitje uit. Een tik daarop, en het spelen is klaar.
func test_van_de_toeter_naar_de_verf() -> void:
	var r := await _bij_de_potten(Vector2i(540, 720))
	_tik_op("toeter")
	if await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "een leeg leitje"):
		r.wereld.getikt.emit("verfpot_1")
		if await _tot("bord", "schrijf"):
			gelijk([r.bordwerk()._toeter, r.vlak.kwast], [null, EigenBord.KLEUR["rood"]], "de toeter is weg, en het lege bord is er, met rood")
	await _eind()

## Op een tablet ligt de balk over de rand van het dak. De potten staan er toch helemaal op, en een tik onderin telt ook.
func test_de_potten_op_een_tablet() -> void:
	for maat: Vector2i in [Vector2i(540, 720), Vector2i(480, 640)]:
		var r := await _bij_de_potten(maat)
		await _s(1.5)
		var pot: Rect2
		for p: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			pot = r.wereld.vlakken()["ding:" + p]
			waar(pot.end.y <= r.paneel.position.y, "%s staat er helemaal op: %s, en de balk begint op %s" % [p, pot, r.paneel.position.y])
		_tik(r.wereld.get_global_transform() * (pot.get_center() + Vector2(0, pot.size.y * 0.3)))
		await _wacht(func() -> bool: return r.is_af("verf"), "blauw")
		await _eind()
