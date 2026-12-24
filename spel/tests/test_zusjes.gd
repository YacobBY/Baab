# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Noera en Yara horen bij elkaar: een naam zet ze allebei neer, en ze lopen, zitten en groeten samen. Rana lijkt op ze: wie van de drie praat stapt naar voren. En de sprong, met een
## boog. In echte tijd, op de kade en de heuvel, met een lege regie.

var r: Regie

## Een regie zonder hoofdstukje, op deze plek. `plekken`: wat het hoofdstukje kent.
func _op(plek: String, plekken: Array = ["kade", "heuvel"]) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	Staat.kies(6)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 6
	for p: String in plekken: r.reis.plekken[p] = func() -> void: pass
	await r.begin(plek)
	await _wacht(func() -> bool: return r.paneel != null and not h._wisselt, "op " + plek)

func _plek_van(id: String) -> Array: return [r.reis.dieren[id].get("plek", ""), r.reis.dieren[id].get("staplek", "")]
func _staat_op(id: String, staplek: String) -> bool: return r.wereld.dier(id) != null and r.wereld.dier(id).voxel.distance_to(r.wereld.staplek(staplek)) < 0.1

func test_een_naam_voor_allebei() -> void:
	await _op("kade")
	r.zet("zusjes", "kade", {"houding": "blij"})
	gelijk([_plek_van("noera"), _plek_van("yara")], [["kade", "noera_kade"], ["kade", "yara_kade"]], "elk op haar eigen plekje")
	waar(_staat_op("noera", "noera_kade") and _staat_op("yara", "yara_kade"), "en daar staan ze ook")
	r.houding("zusjes", "zit")
	gelijk(["noera", "yara"].map(func(w: String) -> String: return r.wereld.dier(w).houding), ["zit", "zit"], "ze gaan allebei zitten")
	r.zet("zusjes", "", {"houding": ""})
	waar(_staat_op("noera", "noera_kade") and r.wereld.dier("yara").houding == "", "zonder plek blijven ze waar ze zijn")
	r.weg("zusjes")
	waar(r.wereld.dier("noera") == null and r.wereld.dier("yara") == null, "en ze zijn allebei weg")
	r.zet("zusjes", "heuvel/muur")
	gelijk([_plek_van("noera"), _plek_van("yara"), r.wereld.dier("noera")], [["heuvel", "noera_muur"], ["heuvel", "yara_muur"], null], "op een andere plek: hier zie je ze niet")
	await r.reis.ga("heuvel")
	waar(_staat_op("noera", "noera_muur") and _staat_op("yara", "yara_muur"), "maar daar wel")
	await _eind()

func test_ze_lopen_samen_en_gaan_door_dezelfde_deur() -> void:
	await _op("kade")
	r.zet("zusjes", "kade")
	var klaar := [false]
	var loop := func() -> void:
		await r.loopt("zusjes", "heuvel")
		klaar[0] = true
	loop.call()
	await _wacht(func() -> bool: return r.wereld.dier("noera") != null and r.wereld.dier("noera").loopt() and r.wereld.dier("yara") != null and r.wereld.dier("yara").loopt(), "ze lopen allebei")
	waar(not klaar[0], "en het verhaal wacht op ze")
	await _wacht(func() -> bool: return klaar[0], "tot ze er allebei door zijn")
	gelijk([r.wereld.dier("noera"), r.wereld.dier("yara")], [null, null], "dan zijn ze weg")
	await _eind()

func test_samen_wacht_op_de_langzaamste() -> void:
	await _op("kade")
	var deed: Array[String] = []
	var doe := func() -> void:
		await r.samen([func() -> void:
			await r.pauze(1.0)
			deed.append("lang"), func() -> void: deed.append("kort")])
		deed.append("verder")
	doe.call()
	gelijk(deed, ["kort"], "ze beginnen tegelijk")
	await _wacht(func() -> bool: return deed.size() == 3, "en het gaat pas verder als alles klaar is")
	gelijk(deed, ["kort", "lang", "verder"], "in deze volgorde")
	await _eind()

## Met een boog, van waar het dier in zit tot zijn plekje. Eerst staat het daar nog niet, ook geen beeld lang.
func test_een_sprong() -> void:
	await _op("heuvel")
	var klaar := [false]
	var spring := func() -> void:
		await r.springt("rana", "karretje", "rana_muur")
		klaar[0] = true
	spring.call()
	var d: Node2D = r.wereld.dier("rana")
	var van: Vector2 = r.wereld.vlak_van("karretje").get_center()
	waar(d.lijf().position.distance_to(van - d.voet()) < 2.0, "ze begint bij het karretje: %s, en dat is %s" % [d.lijf().position + d.voet(), van])
	gelijk([d.houding, d._schaduw.visible], ["springt", false], "ze springt, en haar schaduw ligt nog nergens")
	var hoogst := 0.0
	while not klaar[0] and is_instance_valid(d):
		var recht: Vector2 = van - d.voet()
		if recht.x != 0.0: hoogst = maxf(hoogst, recht.y * (d.offset_lucht.x / recht.x) - d.offset_lucht.y)
		await _beeld()
	waar(hoogst > 8.0, "ze gaat er met een boog heen: %.1f" % hoogst)
	gelijk([d.offset_lucht, d.houding, d._schaduw.visible], [Vector2.ZERO, "", true], "en dan staat ze er gewoon")
	gelijk(_plek_van("rana"), ["heuvel", "rana_muur"], "en dat weet het spel ook")
	await r.springt("zusjes", Vector2(40, 200), "muur")
	waar(_staat_op("noera", "noera_muur") and _staat_op("yara", "yara_muur"), "samen springen kan ook, van een punt")
	await _eind()

## Wie er praat staat zes kunstpixels naar voren. Is ze klaar, dan staat ze weer op haar plek.
func test_wie_er_praat_stapt_naar_voren() -> void:
	await _op("heuvel")
	r.zet("rana", "heuvel/rana_muur")
	r.zet("zusjes", "heuvel/muur")
	var thuis := {}
	for w: String in Praten.DRIE: thuis[w] = r.wereld.dier(w).position
	var ver := {"rana": 0.0, "noera": 0.0, "yara": 0.0}
	r.zeg(["noera_ik_ben_noera", "yara_ik_ben_yara"])
	var zag: Array[String] = []
	await _wacht(func() -> bool:
		for w: String in Praten.DRIE: if r.wereld.dier(w).position.y - thuis[w].y > 4.0:
			ver[w] = maxf(ver[w], r.wereld.dier(w).position.y - thuis[w].y)
			if zag.is_empty() or zag[-1] != w: zag.append(w)
		return zinnen.size() == 2 and r._spreekt == "" and Praten.DRIE.all(func(w: String) -> bool: return r.wereld.dier(w).position == thuis[w]), "allebei uitgepraat, en weer op hun plek")
	gelijk(ver, {"rana": 0.0, "noera": 6.0, "yara": 6.0}, "Noera en Yara stapten naar voren, Rana niet")
	gelijk(zag.slice(0, 1) + zag.slice(-1), ["noera", "yara"], "eerst Noera, dan Yara: %s" % [zag])
	r.weg("zusjes")
	r.zeg("rana_een_tuin")
	await _wacht(func() -> bool: return r._spreekt == "rana_een_tuin", "Rana praat")
	await _s(0.5)
	gelijk(r.wereld.dier("rana").position, thuis["rana"], "is er maar een, dan blijft die gewoon staan")
	await _eind()

func test_ze_groeten_samen() -> void:
	await _op("heuvel")
	r.zet("rana", "heuvel/rana_muur")
	r.zet("zusjes", "heuvel/muur")
	r.praten.is_er = func(id: String) -> bool: return id in ["ar/groet_hajjaa_zusjes", "ar/groet_hajjaa_rana"]
	gelijk(["zusjes", "noera", "yara", "rana"].map(func(w: String) -> String: return r.praten.opname("hajjaa", w)), ["ar/groet_hajjaa_zusjes", "ar/groet_hajjaa_zusjes", "ar/groet_hajjaa_zusjes", "ar/groet_hajjaa_rana"], "de zusjes hebben samen een stem, en Rana haar eigen")
	r.groet("zusjes", "hajjaa")
	var deed := {}
	await _wacht(func() -> bool:
		for w: String in Praten.DRIE: if r.wereld.dier(w).beeld().begins_with("juich"): deed[w] = true
		return deed.size() == 3, "alle drie springen ze op")
	gelijk(r.paneel.hoofd.wie, "noera", "Noera staat naast de ballon")
	gelijk(["noera", "yara", "rana"].map(func(w: String) -> String: return r.praten.laatste.get(w, "")), ["groet:zusjes:hajjaa", "groet:zusjes:hajjaa", "groet:zusjes:hajjaa"], "en een tik op een van de drie laat het nog eens horen")
	await _wacht(func() -> bool: return r._spreekt == "", "klaar")
	gelijk(r.praten._voorop, "", "en niemand stapte naar voren: ze zeiden het samen")
	await _eind()

## Zitten ze in huis, dan zijn ze een plaatje in hun raam: ook daar gaan hun monden, allebei. En iets wat naar de zusjes toe vliegt komt tussen ze in.
func test_ze_zijn_binnen() -> void:
	await _op("heuvel")
	var ging := {}
	for w: String in ["noera", "yara", "zusjes"]: r.laat_praten(w, func(ja: bool) -> void: if ja: ging[w] = true)
	r.praten.is_er = func(id: String) -> bool: return id == "ar/groet_laa_zusjes"
	r.groet("zusjes", "laa")
	await _wacht(func() -> bool: return ging.size() == 3, "alle monden gaan: %s" % [ging.keys()])
	await _wacht(func() -> bool: return r._spreekt == "", "klaar")
	ging.clear()
	r.zeg("yara_ik_ben_yara")
	await _wacht(func() -> bool: return zinnen.size() > 0 and zinnen[-1] == "yara_ik_ben_yara" and r._spreekt == "", "Yara zegt iets")
	gelijk(ging.keys(), ["yara"], "dan gaat alleen haar mond")
	r.zet("zusjes", "heuvel/muur")
	var tussen: Vector2 = (r.reis._op_scherm("noera") + r.reis._op_scherm("yara")) * 0.5
	gelijk(r.reis._op_scherm("zusjes"), tussen, "tussen ze in")
	await _eind()

## De poort op de kade: in verhaal 1 ligt het plein erachter, in verhaal 2 de heuvel. Er is er altijd maar een.
func test_twee_uitgangen_op_een_plaats() -> void:
	for q: Array in [[["kade", "plein"], "plein"], [["kade", "heuvel"], "heuvel"], [["kade"], "plein"]]:
		await _op("kade", q[0])
		gelijk(r.wereld.vlakken().keys().filter(func(k: String) -> bool: return k.begins_with("uitgang:")), ["uitgang:" + q[1]], "%s: deze is er" % [q[0]])
		gelijk(r.reis.uitgangen("kade").map(func(u: Dictionary) -> String: return u["id"]), [q[1]], "%s: en de regie weet het ook" % [q[0]])
		gelijk(r.reis.is_open(q[1]), q[0].size() > 1, "%s: open als het hoofdstukje daar komt" % [q[0]])
		await _eind()
	await _op("kade", ["kade"])
	r.sluit("heuvel", "eerst_de_zusjes")
	gelijk(r.reis.uitgangen("kade").map(func(u: Dictionary) -> String: return u["id"]), ["heuvel"], "ook als hij nog dicht is")
	await _eind()

## Tikt het kind op wie er net praat en dus een stukje naar voren staat, dan loopt het naar de plek die daarvoor uitgezocht is, en niet om iedereen heen.
func test_een_tik_op_wie_naar_voren_stapte() -> void:
	await _op("heuvel")
	r.zet("zusjes", "heuvel/muur")
	r.zeg("noera_ik_ben_noera")
	var noera: Node2D = r.wereld.dier("noera")
	await _wacht(func() -> bool: return noera.voxel.distance_to(r.wereld.staplek("noera_muur") + Praten.NAAR_VOREN) < 0.1, "ze stapt naar voren")
	var hier: Array = r.wereld.plek["bij"]["noera_muur"]
	gelijk(r.wereld._plek_bij(noera, r.wereld.dier("speler")), Vector2(hier[0], hier[1]), "daar sta je als je met haar praat")
	await _eind()
