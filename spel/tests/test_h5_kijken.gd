# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Wat een kind ziet in hoofdstukje 5: het bord dat naar Nabil gaat, wie er wijst en telt, en waar iedereen naar kijkt.

const H5 := preload("res://verhaal/hoofdstuk5.gd")

## Het grote bord van dichtbij; null = het is er niet, of het is niet te zien.
func _groot_bord(r: Regie) -> Bord:
	for n: Node in r._boven.get_children(): if n is Bord and not n.is_queued_for_deletion() and n.is_visible_in_tree() and n.modulate.a > 0.5: return n
	return null

## Nabils bord: het hout in zijn slurf.
func _in_zijn_slurf(r: Regie) -> Node2D:
	for n: Node in r.wereld.toneel().find_children("*", "Sprite2D", true, false): if n is Kijkgat.Stuk and n.naam == "nabil/bord": return n
	return null

## Het bord is af en gelezen: dan wordt het klein, en vliegt het naar Nabils slurf. Eerst was het in een beeld weg, want tussen twee stukken van het verhaal wordt alles opgeruimd.
func test_het_bord_gaat_naar_nabil() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		_met_microfoon("goed")
		var r := await _na("verf", maat)
		if await _tot("bord_lezen", "roep"):
			var klein := [1.0, 0, Vector2.INF]
			await _wacht(func() -> bool:
				var b := _groot_bord(r)
				if b != null and b.scale.x < klein[0]: klein.assign([b.scale.x, klein[1] + 1, b.get_global_transform() * Vector2(b.size.x * 0.5, b.size.y)])
				return _in_zijn_slurf(r) != null, "Nabil heeft het vast")
			waar(klein[0] < 0.6 and klein[1] >= 4, "%s: het wordt langzaam klein: %s" % [maat, klein])
			if _in_zijn_slurf(r) != null:
				var daar: Vector2 = r.wereld.get_global_transform() * r.wereld.op_scherm(r.kade["rand"]["hoofd"][0] * Vector2.RIGHT + Vector2(4, r.kade["rand"]["hoofd"][1] - 35))
				waar(klein[2].distance_to(daar) < 40.0, "%s: en het komt bij zijn slurf uit: %s, en daar is %s" % [maat, klein[2], daar])
			waar(r.is_af("bord"), "het bord is dan al bewaard")
		await _eind()

## Wie weggaat terwijl Nabil het aanpakt ziet het straks gewoon in zijn slurf.
func test_terug_met_het_bord_in_zijn_slurf() -> void:
	var r := await _na("bord")
	await _wacht(func() -> bool: return _in_zijn_slurf(r) != null, "Nabil heeft het vast")
	await _wacht(func() -> bool: return "nabil_naab_dat_ben_ik" in zinnen, "en hij is er blij mee")
	await _eind()

## "Daar, in de toren." Baba wijst zolang hij dat zegt, en daarna niet meer.
func test_baba_wijst_naar_de_toren() -> void:
	var r := await _na("")
	var zo := {}
	await _wacht(func() -> bool:
		if r._spreekt in ["baba_lichtjes_in_de_toren", "baba_ze_zien_ons_niet"]: zo.get_or_add(r._spreekt, {})[r.wereld.dier("baba").houding] = r.wereld.dier("baba").kijkt
		return r._wacht["soort"] == "schrijf", "het kind mag schrijven")
	gelijk(zo["baba_lichtjes_in_de_toren"], {"wijs": 3}, "naar de kant van de toren")
	waar(not zo["baba_ze_zien_ons_niet"].has("wijs"), "en dan praat hij weer gewoon: %s" % zo)
	await _eind()

## Stip telt op een rijtje af, zoals je leest: eerst de speldjes op de tas, dan de bootjes. Intussen snuffelt ze niet aan de vloer.
func test_stip_telt() -> void:
	var r := await _na("boten")
	var speldjes := []
	var bootjes := []
	var stip := {}
	await _wacht(func() -> bool:
		if r._spreekt in ["vier_letters_thuis", "vier_bootjes_binnen"]: stip[r.wereld.dier("maatje").houding] = true
		for l: String in H5.LETTERS:
			if _tas(l).groei > 1.02 and not l in speldjes: speldjes.append(l)
			var b: Bootje = r.bootjes.filter(func(q: Bootje) -> bool: return q.letter == l)[0]
			if b.position.y < float(r.kade["boot"]["lig"][H5.OP_ZEE[l]][1]) - 0.5 and not l in bootjes: bootjes.append(l)
		return r._spreekt == "nog_vierentwintig", "ze telt")
	gelijk(speldjes, ["baa", "alif", "noen", "raa"], "van de kant waar je begint, zoals ze op de tas zitten")
	gelijk(bootjes, ["noen", "baa", "raa", "alif"], "zoals ze in de haven liggen, ook van de kant waar je begint")
	gelijk(stip, {"teltA": true, "teltB": true} if Hup.kan(Stipje.PLAAT) else {"wijs": true}, "en haar pootje telt mee")
	gelijk(r.wereld.dier("maatje").houding, "", "daarna staat ze weer gewoon")
	await _eind()

## Het briefje hangt groot in de lucht: daar kijken jij en Stip naar, en niet naar het blad waar het landde. Baba houdt zijn kop scheef.
func test_iedereen_kijkt_naar_het_briefje() -> void:
	var r := await _na("dank")
	var kijkt := {}
	var baba := {}
	await _tikt("theeblad")
	await _wacht(func() -> bool:
		if r._spreekt.begins_with("baba_"): for id: String in ["speler", "maatje"]: kijkt[r.wereld.dier(id).kijkt] = true
		if r._spreekt.begins_with("baba_"): baba[r.wereld.dier("baba").houding] = true
		return r._spreekt == "wie_woont_daar", "wie woont daar")
	waar(not kijkt.has(0) and not kijkt.has(3) and not kijkt.is_empty(), "met hun rug naar ons, omhoog: %s" % kijkt)
	gelijk(baba.keys(), ["kijk", "sip"], "Baba")
	await _eind()

## Het papiertje dwarrelt, en het kind tikt op het nest. Dan wiebelt alleen het ei: Noen komt pas als het verhaal wacht.
func test_het_nest_terwijl_er_iets_gebeurt() -> void:
	var r := await _na("dank")
	await _wacht(func() -> bool: return r._stap == "papiertje", "er komt een briefje")
	_konijn_bij("nest")
	_tik_op("nest")
	var gezien := [false]
	await _wacht(func() -> bool:
		if r.figuur != null: gezien[0] = true
		return r._spreekt == "een_briefje", "een briefje")
	waar(not gezien[0] and not "naam_noen" in zinnen, "geen letter over het verhaal heen: %s" % [zinnen])
	await _eind()

## "Wie woont daar eigenlijk?" Het raam van de toren is dan groot in beeld, met niets ervoor, en je ziet wie zich terugtrekt.
func test_wie_woont_daar() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var r := await _na("dank", maat)
		await _tikt("theeblad")
		var toren := []
		var groot := [0.0, Vector2.ZERO]
		await _wacht(func() -> bool:
			var naam: String = r.wereld.ding("toren")["naam"]
			if naam != "" and (toren.is_empty() or toren[-1] != naam.get_slice("#", 1)): toren.append(naam.get_slice("#", 1))
			if r._spreekt == "wie_woont_daar": groot.assign([r.wereld.maat(), r.wereld.op_scherm(Vector2(r.kade["toren"]["raam"][0], r.kade["toren"]["raam"][1]))])
			return "duikt" in toren and naam == "toren#0", "iemand trekt zich terug")
		waar(groot[0] >= 5.0, "%s: groot genoeg om te zien: %.1f" % [maat, groot[0]])
		waar(r.wereld.ding("zwerm")["s"].z_index < r.wereld.ding("toren")["s"].z_index, "de lichtjes vliegen achter de toren langs")
		var om := Rect2(groot[1], Vector2.ZERO).grow(6.0 * groot[0])
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(om), "%s: het raam is in beeld: %s" % [maat, om])
		for n: Node in r._boven.get_children(): if n is Sprite2D:
			var q: Vector2 = (n as Sprite2D).texture.get_size() * n.scale
			waar(not Rect2(n.position - q * 0.5, q).intersects(om), "%s: het briefje hangt er niet voor" % maat)
		await _eind()

## Wat er van Nabils pet en zijn kop boven de rand te zien is, op het scherm. (Zijn oren niet: die steken achter het nest en de toeter uit.)
func _boven_de_rand(r: Regie) -> Rect2:
	var punt: Array = r.kade["rand"]["hoofd"]
	var hoog: float = -Platen.plaat("figuren", "nabil/rand#0").schuif.y
	for n: Node in r.wereld.toneel().get_children(): if n is Kijkgat and n.get_child_count() > 0:
		hoog -= (n.get_child(0) as Node2D).position.y - n.get_child(0).get_meta("kijkgat").y
		return _op_scherm(r, Rect2(punt[0] - 14.0, punt[1] - hoog, 28.0, hoog))
	return Rect2()

func _op_scherm(r: Regie, px: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(px.position), px.size * r.wereld.maat())

func _stil(r: Regie) -> void: await _wacht(func() -> bool: return _beeld_ligt_stil(r.wereld) and not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()), "alles staat stil")

## Een punt op de gekko waar niemand voor staat. Stip staat er soms met een oor half voor, en een tik op haar geeft een hint.
func _op_de_gekko(r: Regie) -> Vector2:
	var vak: Rect2 = r.wereld.get_global_transform() * (r.wereld.vlakken()["ding:gekko"] as Rect2)
	for y in 5: for x in 5:
		var p := vak.position + vak.size * Vector2(0.1 + 0.2 * x, 0.1 + 0.2 * y)
		if not ["speler", "maatje"].any(func(wie: String) -> bool: return _op_scherm(r, r.wereld.dier(wie).vlak()).has_point(p)): return p
	return vak.get_center()

## Plof, plof, en dan wipt er een pet boven het muurtje. Hij is er pas half, tot het kind erop tikt: dan komt Nabil eronder vandaan. De gekko zit daar vlak onder; wie die raakt bedoelt de pet.
func test_wie_staat_daar() -> void:
	for q: Array in [[Vector2i(360, 640), "rand"], [Vector2i(360, 780), "gekko"], [Vector2i(480, 640), "rand"], [Vector2i(540, 720), "gekko"]]:
		var r := await _na("rana_slaapt", q[0])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "rand"} and r._spreekt == "", "het verhaal wacht op het kind"):
			gelijk([zinnen.slice(-1), zinnen.has("nabil_dat_bord"), r.wereld._zoom.z], [["wie_staat_daar"], false, 2.0], "%s: Stip ziet hem, van dichtbij, en hij zegt nog niets" % q[0])
			await _stil(r)
			_vaart(2.0)
			var hoogte := [INF, 0.0]                             # in kunstpixels
			await _wacht(func() -> bool:
				var nu: float = _boven_de_rand(r).size.y / r.wereld.maat()
				hoogte.assign([minf(hoogte[0], nu), maxf(hoogte[1], nu)])
				return hoogte[1] > hoogte[0] + 2.5, "de pet wipt")
			_vaart(SNEL)
			var pet := _boven_de_rand(r)
			waar(hoogte[0] > 8.0 and hoogte[1] < 17.0, "%s: je ziet alleen zijn pet en zijn oren: %s" % [q[0], hoogte])
			waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(pet), "%s: en die is in beeld: %s" % [q[0], pet])
			for wie: String in ["speler", "maatje"]: waar(not _op_scherm(r, r.wereld.dier(wie).vlak().grow(-3.0)).intersects(pet), "%s: %s staat er niet voor" % [q[0], wie])
			var begon := tijd
			for keer in 3:                                       # schuift het beeld net nog een stukje, dan tikt een kind nog eens
				if q[1] == "gekko": _tik(_op_de_gekko(r))
				else: _tik_op(q[1])
				await _s(1.0)
				if r._wacht != {"soort": "tik", "wat": "rand"}: break
			if await _wacht(func() -> bool: return r._spreekt == "nabil_dat_bord", "Nabil vertelt"):
				waar(tijd - begon < 9.0, "%s: meteen, en niet pas omdat het kind niets deed: na %.0f tellen" % [q[0], tijd - begon])
				waar(_boven_de_rand(r).size.y > 28.0 * r.wereld.maat(), "%s: nu zie je zijn ogen" % q[0])
			waar(not r.grapjes.has("gekko"), "%s: en de gekko is weer gewoon de gekko" % q[0])
		await _eind()

## Het briefje ligt op het theeblad, van dichtbij en met niemand ervoor, en het kind pakt het zelf. Het ritselt daar, en blijft liggen tot het kind het pakt.
func test_het_briefje_ligt_er() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("dank", maat)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "theeblad"} and r._spreekt == "", "het verhaal wacht op het kind"):
			await _stil(r)
			var papier: Node2D = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is H5.Papier)[0]
			var vak := _op_scherm(r, Rect2(papier.position + papier.offset, papier.texture.get_size()))
			waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(vak) and vak.size.x > 24.0, "%s: het is in beeld, en groot genoeg om te pakken: %s" % [maat, vak])
			waar(vak.intersects(r.wereld.vlakken()["ding:theeblad"]), "%s: een tik op het briefje is een tik op het blad" % maat)
			for wie: String in ["speler", "maatje", "baba"]: waar(not _op_scherm(r, r.wereld.dier(wie).vlak().grow(-3.0)).intersects(vak), "%s: %s staat er niet voor" % [maat, wie])
			await _s(5.0)
			waar(not r.is_af("briefje") and is_instance_valid(papier), "%s: het blijft liggen" % maat)
			_tik(vak.get_center())
			await _wacht(func() -> bool: return r._spreekt == "baba_kan_het_niet_lezen", "groot in beeld")
			waar(not is_instance_valid(papier), "%s: en het ligt niet ook nog op het blad" % maat)
		await _eind()

## Eerst kijkt iedereen naar Nabil, en als Baba iets zegt naar Baba. Ook 's nachts op de kade.
func test_iedereen_kijkt_naar_wie_er_praat() -> void:
	for q: Array in [["rana_slaapt", "baba_van_mijn_leerling", ["speler", "maatje"]], ["poort", "baba_ook_een_bord", ["speler", "maatje", "nabil"]],
			["poort", "goedenacht_baba", ["speler", "maatje", "nabil"]]]:
		var r := await _na(q[0])
		if q[0] == "rana_slaapt": await _tikt("rand")
		var fout_ := {}
		await _wacht(func() -> bool:
			if r._spreekt == q[1]:
				var hij: Vector2 = r.wereld.dier("baba").voet()
				for id: String in q[2]:
					var n: Node2D = r.wereld.dier(id)
					if n.kijkt != (0 if hij.x > n.voet().x else 3): fout_[id] = n.kijkt
			return r._wacht["soort"] == "tik" or r._stap == "klaar", "Baba is uitgepraat")
		gelijk([fout_, q[1] in zinnen], [{}, true], "na %s kijkt iedereen naar Baba, met zijn gezicht naar ons" % q[0])
		await _eind()

## Twee keer zegt Baba hier iets in het Arabisch dat het kind nog niet kent: wie is dat? en welterusten. Meteen daarna zegt Stip iets waaruit blijkt wat het is. In de ballon staat hoe je het zegt, met
## zijn kop ernaast. Bij welterusten zwaait hij erbij, en pas als Stip goedenacht heeft gezegd gaan jullie liggen.
func test_wat_baba_in_het_arabisch_zegt() -> void:
	for q: Array in [["rana_slaapt", "groet:baba:man_hoewa", "wie_staat_daar", "man hoewa?"], ["poort", "groet:baba:toesbihoena_alaa_chajr", "goedenacht_baba", "toesbihoena 'alaa chajr"]]:
		var r := await _na(q[0])
		var ballon := {}
		var doet := {}
		await _wacht(func() -> bool:
			if r._spreekt == q[1]:
				ballon[[r.paneel.hoofd.wie, r.paneel.tekst()]] = true
				doet[r.wereld.dier("baba").beeld().trim_suffix("A").trim_suffix("B")] = true
			if r._spreekt == q[2]: for id: String in ["speler", "maatje"]: doet[id + " " + r.wereld.dier(id).houding] = true
			return zinnen.has(q[2]) and r._spreekt == "", "Stip zegt er iets bij")
		gelijk(ballon.keys(), [["baba", q[3]]], "%s: zo zeg je het, met de kop van Baba ernaast" % q[1])
		gelijk(zinnen.slice(zinnen.find(q[1]), zinnen.find(q[1]) + 2), [q[1], q[2]], "%s: en dan Stip, meteen erna" % q[1])
		if q[0] == "poort": waar(doet.has("wuif") and not doet.keys().any(func(d: String) -> bool: return d.ends_with(" slaapt")), "hij zwaait, en jullie slapen dan nog niet: %s" % [doet.keys()])
		await _eind()

## Dank je wel: Nabil knikt, met zijn bord, en daarna hangt alles weer waar het hing. Wat hij zei vertelt Stip aan jou.
func test_nabil_bedankt() -> void:
	var r := await _na("bord")
	var hoog := {}
	var stip := {}
	await _wacht(func() -> bool:
		var b := _in_zijn_slurf(r)
		if b != null and r._spreekt in ["nabil_naab_dat_ben_ik", "groet:nabil:sjoekran", "boven_zijn_kruk"]: hoog.get_or_add(r._spreekt, {})[roundi(b.position.y)] = true
		if r._spreekt == "boven_zijn_kruk": stip[r.wereld.dier("maatje").kijkt] = true
		return r._stap == "papiertje", "Nabil gaat naar beneden")
	waar(hoog["groet:nabil:sjoekran"].size() > 2, "hij knikt: %s" % hoog)
	gelijk(hoog["boven_zijn_kruk"].keys(), hoog["nabil_naab_dat_ben_ik"].keys(), "en dan is het bord weer waar het was")
	gelijk(stip.keys(), [0], "Stip kijkt naar jou")
	await _eind()
