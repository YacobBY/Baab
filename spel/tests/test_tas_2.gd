# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tas vanaf verhaal 2: altijd twee rijen, met de letters van nu onderaan, en even hoog wat er ook in zit. En het verhaal kan wachten op een tik op iets in de tas.

const NIEUW: Array[String] = ["taa", "waaw", "daal", "jaa"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 690), Vector2i(360, 779), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720)]
var r: Regie

## De kade met een lege regie, in dit hoofdstukje.
func _toneel(nummer := 6, maat := Vector2i(360, 640), tas: Array = ["kwast", "briefje"]) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nummer
	Staat.begin_van(nummer)
	await r.begin("kade", {"staplek": "speler"})
	_vol(0, tas)
	zinnen.clear()

func _vol(nieuwe: int, tas: Array) -> void:
	Staat.gegevens["thuis"] = Staat.BEGIN[6]["thuis"] + NIEUW.slice(0, nieuwe)
	Staat.gegevens["tas"] = tas.duplicate()
	Staat.veranderd.emit()

func _vakken() -> Dictionary:
	var uit := {}
	for k: Control in r.paneel._rij.get_children(): uit[str(k.get_meta("wat"))] = k.get_global_rect()
	return uit

func test_alles_past_en_niets_verspringt() -> void:
	for maat in MATEN:
		await _toneel(6, maat)
		var hoog := r.paneel.nodig(h.size.x)
		for nieuwe in 5: for tas: Array in [[], ["kwast"], ["kwast", "briefje"], ["kwast", "briefje", "koffer"]]:
			_vol(nieuwe, tas)
			await beelden(2)
			var wat := "%s, %d nieuwe letters en %d spullen" % [maat, nieuwe, tas.size()]
			gelijk(r.paneel.nodig(h.size.x), hoog, wat + ": de balk blijft even hoog")
			var balk := r.paneel.get_global_rect()
			var vakken := _vakken()
			gelijk(vakken.size(), 4 + nieuwe + tas.size(), wat + ": alles is er")
			for naam: String in vakken:
				waar(balk.encloses(vakken[naam]) and vakken[naam].end.x <= maat.x - 6.0, "%s: %s valt buiten de balk: %s" % [wat, naam, vakken[naam]])
				for knop: Control in [r.paneel._deur, r.paneel._oor, r.paneel.hoofd, r.paneel._ballon]: waar(not vakken[naam].intersects(knop.get_global_rect().grow(-1.0)), "%s: %s ligt over %s" % [wat, naam, knop.name])
				for ander: String in vakken: if ander > naam: waar(not vakken[naam].intersects(vakken[ander]), "%s: %s en %s liggen los van elkaar" % [wat, naam, ander])
			waar(r.paneel._ballon.size.y >= 90.0 and r.paneel._ballon.position.y >= 2.0, wat + ": de ballon houdt zijn plaats")
		await _eind()

## Van rechts naar links in de volgorde waarin ze thuiskwamen, elk verhaal op zijn eigen rij; de spullen rechts van de bovenste.
func test_wie_ligt_waar() -> void:
	await _toneel(9)
	_vol(4, ["kwast", "briefje", "pakje"])
	await beelden(2)
	var v := _vakken()
	var rij := func(boven: bool) -> Array:
		var namen: Array = v.keys().filter(func(n: String) -> bool: return (v[n].position.y < r.paneel._rij.global_position.y - 1.0) == boven)
		namen.sort_custom(func(a: String, b: String) -> bool: return v[a].position.x > v[b].position.x)
		return namen
	gelijk(rij.call(false), ["speld/taa", "speld/waaw", "speld/daal", "speld/jaa"], "onderaan de letters van dit verhaal")
	gelijk(rij.call(true), ["tas/pakje", "tas/briefje", "tas/kwast", "speld/baa", "speld/alif", "speld/noen", "speld/raa"], "erboven die van verhaal 1, en dan de spullen")
	await _eind()

## In verhaal 1 is er niets veranderd: een rij, tot het niet meer past.
func test_verhaal_1_heeft_een_rij() -> void:
	await _toneel(5, Vector2i(360, 640), ["kwast"])
	gelijk([r.paneel._twee, r.paneel.nodig(360.0), Paneel.rijen().size()], [false, 160.0, 1], "in hoofdstukje 5")
	await _eind()

## Een nieuwe letter vliegt naar waar hij blijft liggen, en iets nieuws in de tas ook.
func test_erin() -> void:
	await _toneel(6)
	_vol(1, ["kwast", "briefje"])
	await beelden(2)
	_vaart(1.0)
	var laatst := [Vector2.ZERO]
	var volg := func() -> void: for n: Node in r.paneel.get_children(): if n is Sprite2D and not n.is_queued_for_deletion(): laatst[0] = n.global_position
	r.paneel.speld("waaw", Rect2(180, 200, 60, 60))
	await _wacht(func() -> bool:
		volg.call()
		return Staat.is_thuis("waaw"), "Waaw is thuis")
	waar(laatst[0].distance_to(r.paneel.vakje("speld/waaw").get_global_rect().get_center()) < 14.0, "Waaw landt waar hij blijft: %s, %s" % [laatst[0], r.paneel.vakje("speld/waaw").get_global_rect()])
	r.krijg("koffer", Vector2(135, 200))
	await _wacht(func() -> bool:
		volg.call()
		return "koffer" in Staat.tas, "de koffer zit erin")
	waar(laatst[0].distance_to(r.paneel.vakje("tas/koffer").get_global_rect().get_center()) < 14.0, "en de koffer ook: %s, %s" % [laatst[0], r.paneel.vakje("tas/koffer").get_global_rect()])
	await _eind()

# ------------------------------------------------------------------ een tik op de tas

func test_het_verhaal_wacht_op_een_tik_in_de_tas() -> void:
	await _toneel(6)
	var uit := [""]
	(func() -> void: uit[0] = await r.tik("tas:briefje", ["hint_op_je_tas"])).call()
	await _wacht(func() -> bool: return r.wachten.wacht_nu and r.stand()["wacht"]["soort"] == "tik", "het verhaal wacht")
	gelijk([r.stand()["wacht"]["wat"], r.stand()["kan"]], ["tas:briefje", ["tas:briefje"]], "zo heet het voor de proefspeler")
	waar(h.stand()["knoppen"].has("tas:briefje") and h.stand()["knoppen"]["tas:briefje"][2] >= 46.0, "en hij weet waar het ligt: %s" % [h.stand()["knoppen"].get("tas:briefje")])
	gelijk([r.paneel.vakje("tas/briefje").gloeit, r.paneel.vakje("tas/kwast").gloeit], [true, false], "het gloeit, en alleen dat")
	_tik_op("tas:kwast")
	await _s(0.5)
	gelijk(uit[0], "", "iets anders in de tas geeft een hupje, meer niet")
	_tik_op("tas:briefje")
	await _wacht(func() -> bool: return uit[0] != "", "en hier wachtte het op")
	gelijk([uit[0], r.paneel.vakje("tas/briefje").gloeit], ["tas:briefje", false], "daarna gloeit er niets meer")
	await _eind()

## Als taak, met iets anders ernaast: elk ding hoort bij zijn eigen stuk. Zit het er nog niet in, dan is die taak er nog niet.
func test_een_taak_op_de_tas() -> void:
	await _toneel(6)
	r.plekken = {"kade": func() -> void: pass}
	var gedaan: Array[String] = []
	r.taken([r.taak("kwast", "kade", "tas:kwast", func() -> void: gedaan.append("kwast")).gloeit(), r.taak("pakje", "kade", ["tik:paal", "tas:pakje"], func() -> void: gedaan.append("pakje")).hoeft_niet(),
		r.taak("briefje", "kade", "tas:briefje", func() -> void: gedaan.append("briefje")).na("kwast")])
	await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht")
	gelijk([r.wachten.mogelijk(), r.paneel.vakje("tas/kwast").gloeit, r.paneel.vakje("tas/briefje").gloeit], [["tas:kwast", "ding:paal"], true, false], "de kwast eerst, en het pakje zit nog niet in de tas")
	_tik_op("tas:briefje")
	await _s(0.4)
	gelijk(gedaan, [], "het briefje is nog niet aan de beurt")
	_tik_op("tas:kwast")
	await _wacht(func() -> bool: return "kwast" in gedaan and r.wachten.wacht_nu, "de kwast")
	gelijk(r.stand()["wacht"]["wat"], "tas:briefje", "en dan het briefje")
	_tik_op("tas:briefje")
	await _wacht(func() -> bool: return "briefje" in gedaan, "het briefje")
	await _eind()

## Een stuk dat om iets in de tas gaat komt pas als het erin zit: eerst pakken.
func test_eerst_pakken() -> void:
	await _toneel(6, Vector2i(360, 640), ["kwast"])
	r.plekken = {"kade": func() -> void: pass}
	r.taken([r.taak("koffer", "kade", "tas:koffer", func() -> void: pass), r.taak("pak", "kade", "tik:paal", func() -> void: Staat.pak("koffer"))])
	await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht")
	var kan := func() -> Array: return r.wachten.kan().map(func(t: Variant) -> String: return t.naam)
	gelijk([kan.call(), r.wachten.mogelijk()], [["pak"], ["ding:paal"]], "de koffer zit nog niet in de tas")
	_tik_op("ding:paal")
	await _wacht(func() -> bool: return r.is_af("pak") and r.wachten.wacht_nu, "hij is gepakt")
	gelijk([kan.call(), r.wachten.mogelijk()], [["koffer"], ["tas:koffer"]], "en nu gaat het daarover")
	await _eind()

## Blijft het stil, dan wijst Stip naar beneden, en laat het ding zich zien.
func test_stip_wijst_in_de_tas() -> void:
	await _toneel(6)
	r.plekken = {"kade": func() -> void: pass}
	r.taken([r.taak("briefje", "kade", "tas:briefje", func() -> void: pass, ["hint_op_je_tas"])])
	await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht")
	waar(not r.paneel.vakje("tas/briefje").gloeit, "het gloeit nog niet")
	_tik_op("dier:maatje")
	await _wacht(func() -> bool: return "hint_op_je_tas" in zinnen and r._spreekt == "", "eerst de hint")
	_tik_op("dier:maatje")
	await _wacht(func() -> bool: return r.paneel.vakje("tas/briefje").gloeit, "dan gloeit het")
	await _eind()

## Zit het er niet in (het script klopt niet), dan staat er een fout, en gaat het verhaal zonder verder. Een kind zit nooit vast.
func test_wat_er_niet_in_zit() -> void:
	verwacht_fout()
	await _toneel(6, Vector2i(360, 640), ["kwast"])
	var uit := [""]
	(func() -> void: uit[0] = await r.tik("tas:briefje")).call()
	await _wacht(func() -> bool: return uit[0] != "", "het gaat vanzelf verder")
	await _eind()

# ------------------------------------------------------------------ het kleintje

## Het kruipt van hier naar daar, in beeld, en laat niets liggen.
func test_het_kleintje_kruipt() -> void:
	await _toneel(6)
	for q: Array in [["toren", "paal", false], [Vector2(200, 60), Vector2(90, 220), true], ["dier:", r.paneel, true]]:
		var van: Variant = q[0] if not q[0] is String or q[0] != "dier:" else "maatje"
		var klaar := [false]
		(func() -> void:
			await r.kleintje(van, q[1], q[2])
			klaar[0] = true).call()
		var er: Array = r._boven.get_children().filter(func(n: Node) -> bool: return n is Kleintje)
		gelijk(er.size(), 1, "%s: daar is het" % [q])
		var ver := [0.0, er[0].position]
		await _wacht(func() -> bool:
			if is_instance_valid(er[0]):
				ver[0] = maxf(ver[0], er[0].position.distance_to(ver[1]))
				ver[1] = er[0].position
			return klaar[0], "%s: het is er" % [q])
		waar(ver[0] < 90.0, "%s: het springt nergens: %.0f" % [q, ver[0]])
		await _wacht(func() -> bool: return not is_instance_valid(er[0]), "%s: en daarna is het weg" % [q])
	await _eind()
