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
	gelijk(stip, {"wijs": true}, "en ze wijst erbij")
	gelijk(r.wereld.dier("maatje").houding, "", "daarna staat ze weer gewoon")
	await _eind()

## Het briefje hangt groot in de lucht: daar kijken jij en Stip naar, en niet naar het blad waar het landde. Baba houdt zijn kop scheef.
func test_iedereen_kijkt_naar_het_briefje() -> void:
	var r := await _na("dank")
	var kijkt := {}
	var baba := {}
	await _wacht(func() -> bool:
		if r._spreekt == "een_briefje": for id: String in ["speler", "maatje"]: kijkt[r.wereld.dier(id).kijkt] = true
		if r._spreekt.begins_with("baba_"): baba[r.wereld.dier("baba").houding] = true
		return r._spreekt == "wie_woont_daar", "wie woont daar")
	waar(not kijkt.has(0) and not kijkt.has(3) and not kijkt.is_empty(), "met hun rug naar ons, omhoog: %s" % kijkt)
	gelijk(baba.keys(), ["kijk", "sip"], "Baba")
	await _eind()

## Het papiertje dwarrelt, en het kind tikt op het nest. Dan wiebelt alleen het ei: Noen komt pas als het verhaal wacht.
func test_het_nest_terwijl_er_iets_gebeurt() -> void:
	var r := await _na("dank")
	await _wacht(func() -> bool: return r._stap == "briefje", "er komt een briefje")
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

## Eerst kijkt iedereen naar Nabil, en als Baba iets zegt naar Baba. Ook 's nachts op de kade.
func test_iedereen_kijkt_naar_wie_er_praat() -> void:
	for q: Array in [["rana_slaapt", "baba_van_mijn_leerling", ["speler", "maatje"]], ["poort", "baba_ook_een_bord", ["speler", "maatje", "nabil"]]]:
		var r := await _na(q[0])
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

## Dank je wel: Nabil knikt, met zijn bord, en daarna hangt alles weer waar het hing. Wat hij zei vertelt Stip aan jou.
func test_nabil_bedankt() -> void:
	var r := await _na("bord")
	var hoog := {}
	var stip := {}
	await _wacht(func() -> bool:
		var b := _in_zijn_slurf(r)
		if b != null and r._spreekt in ["nabil_naab_dat_ben_ik", "groet:nabil:sjoekran", "boven_zijn_kruk"]: hoog.get_or_add(r._spreekt, {})[roundi(b.position.y)] = true
		if r._spreekt == "boven_zijn_kruk": stip[r.wereld.dier("maatje").kijkt] = true
		return r._stap == "briefje", "Nabil gaat naar beneden")
	waar(hoog["groet:nabil:sjoekran"].size() > 2, "hij knikt: %s" % hoog)
	gelijk(hoog["boven_zijn_kruk"].keys(), hoog["nabil_naab_dat_ben_ik"].keys(), "en dan is het bord weer waar het was")
	gelijk(stip.keys(), [0], "Stip kijkt naar jou")
	await _eind()
