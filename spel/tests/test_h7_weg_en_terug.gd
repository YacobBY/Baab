# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## Midden in hoofdstukje 7 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: zijn planten, de koppen in het bed, de bloemen, de boom.

const STRIKKEN := ["strik_rood", "strik_geel", "strik_blauw"]

## Wat er te zien is: welke planten er staan, welke strikken en koppen er in het bed zitten, hoe het bed, de boom en de klimop erbij staan, wat er op het bord staat, en wie er zijn.
func _zie(r: Regie) -> Array:
	var gaten: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat and not n.is_queued_for_deletion())
	return [["1", "2", "3", "4"].filter(func(nr: String) -> bool: return is_instance_valid(r._opschriften.get("plant_" + nr))).size(),
		STRIKKEN.filter(func(s: String) -> bool: return r.wereld.ding(s)["s"].visible).size(), gaten.reduce(func(n: int, g: Node) -> int: return n + g.get_child_count(), 0),
		str(r.wereld.ding("bloembed")["naam"]).get_slice("#", 1), str(r.wereld.ding("moerbeiboom")["naam"]).get_slice("#", 1), r._opschriften["bloembed"].woord, r._opschriften.has("boom"),
		["tuinman", "rana", "noera", "yara"].filter(func(id: String) -> bool: return r.wereld.dier(id) != null)]

func test_alles_staat_er_nog() -> void:
	for q: Array in [
			["zusjes", 0, 3, 0, "slap", "dorst", "banaat", false, ["tuinman"]],
			["zoek", 0, 3, 0, "slap", "dorst", "banaat", false, ["tuinman"]],
			["baa", 2, 3, 0, "slap", "dorst", "banaat", false, ["tuinman"]],
			["waaw", 4, 3, 0, "slap", "dorst", "banaat", false, ["tuinman"]],
			["banaat", 4, 3, 0, "slap", "dorst", "banaat", false, ["tuinman"]],
			["koppen", 4, 0, 3, "slap", "dorst", "banaat", false, ["tuinman"]],
			["ruilen", 4, 0, 3, "slap", "dorst", "nabaat", false, ["tuinman"]],
			["dorst", 4, 0, 3, "slap", "dorst", "banaat", false, ["tuinman"]],
			["plons", 4, 0, 0, "fris", "dorst", "nabaat", false, ["tuinman", "rana", "noera", "yara"]],
			["schud", 4, 0, 0, "fris", "dorst", "nabaat", false, ["tuinman", "noera", "yara"]],
			["kriebel", 4, 0, 0, "fris", "dorst", "nabaat", false, ["tuinman", "noera", "yara"]],
			["blad", 4, 0, 0, "fris", "dorst", "nabaat", false, ["tuinman", "noera", "yara"]],
			["boom", 4, 0, 0, "fris", "vol", "nabaat", true, ["tuinman", "noera", "yara"]]]:
		var r := await _na(q[0])
		gelijk(_zie(r), q.slice(1), "na %s" % q[0])
		await _eind()

## Het pijltje terug, het spel dicht, en later verder waar het was. (Welke deur daarheen gaat hangt ervan af welke hoofdstukjes er zijn: dat kijkt test_titel.gd na.)
func _weg_en_terug() -> Regie:
	for i in 2:
		_tik_midden(h.regie.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	h.speel(7)
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	return h.regie

## Wat het kind schreef groeit er straks nog net zo, met zijn eigen hand.
func test_de_planten_zijn_van_het_kind() -> void:
	var r := await _na("taa")
	if await _tot("waaw", "schrijf"):
		var streken := func() -> Array: return ["1", "2", "3"].map(func(nr: String) -> Array: return [Staat.gegevens["planten"][nr]["wie"], Staat.gegevens["planten"][nr]["lijnen"]])
		var was: Array = streken.call()
		r = await _weg_en_terug()
		gelijk([streken.call(), _zie(r)[0]], [was, 3], "ze staan er nog, met dezelfde streken")
		await _tot("waaw", "schrijf")
		gelijk(r._wacht["wat"], "waaw", "en het verhaal gaat verder met Waaw")
		waar(not "zusjes_in_de_tuin" in zinnen, "Stip begint niet opnieuw: %s" % [zinnen])
	await _eind()

## Het verhaal wacht op een tik, en het kind gaat weg. Terug doet het dat nog, en klinkt eerst nog eens waar het verhaal was.
func test_weg_bij_een_tik() -> void:
	for q: Array in [["zusjes", "strik_rood", "zusjes_in_de_tuin", "zoek"], ["banaat", "strik_rood", "banaat_dat_zijn_meisjes", "koppen"], ["koppen", "dier:tuinman", "bloemen_hebben_dorst", "dorst"], ["dorst", "bloembed", "de_bloemen_weten_het", "ruilen"],
			["ruilen", "dier:tuinman", "tuinman_planten_krijgen_water", "plons"], ["plons", "dier:yara", "tuinman_daar_waren_ze", "schud"], ["blad", "dier:maatje", "kriebelt_op_mijn_neus", "kriebel"], ["kriebel", "moerbeiboom", "en_deze_boom", "boom"], ["boom", "moerbeiboom", "toet_net_als_op_de_deur", "bessen"],
			["bessen", "klimop", "tuinman_dus_drink_ik_thee", "paadje"]]:
		var r := await _na(q[0])
		var wacht := func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": q[1]} and h.regie._spreekt == ""
		if await _wacht(wacht, "het verhaal wacht op %s" % q[1]):
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return q[2] in zinnen, "Stip zegt waar het verhaal was")
			await _tikt(q[1])
			gelijk(r._stap, q[3], "en het gaat verder")
		await _eind()

## Midden in het schrijven, midden in de plons, en terwijl de zusjes weer in het bed zitten: na het terugkomen klopt alles weer.
func test_weg_midden_in_een_stuk() -> void:
	var r := await _na("ruilen")
	await _tikt("dier:tuinman")
	if await _wacht(func() -> bool: return str(r.wereld.ding("bloembed")["naam"]) == "bloembed#fris", "splasj"):
		r = await _weg_en_terug()
		gelijk(_zie(r).slice(1, 6), [0, 3, "slap", "dorst", "nabaat"], "de koppen zitten er weer, en de plons moet nog komen")
	await _eind()
	r = await _na("kriebel")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "moerbeiboom"}, "het verhaal wacht op de boom") and await _uitgepraat():
		_tik_op("bloembed")
		if await _kies_kant(false):
			await _wacht(func() -> bool: return r._opschriften["bloembed"].woord == "banaat" and r.wereld.dier("noera") == null, "de zusjes zitten weer in het bed")
			r = await _weg_en_terug()
			gelijk(_zie(r).slice(2), [0, "fris", "dorst", "nabaat", false, ["tuinman", "noera", "yara"]], "en nu staan ze weer gewoon bij de boom")
	await _eind()
