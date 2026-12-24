# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 3 in echte tijd, met een vinger op het glas: van begin tot eind, elke zin in de volgorde van het verhaal, overal op tikken, en Rana die van de leuning glijdt.

const KIJKT := 25.0                    ## tellen: langer kijkt het kind nergens achter elkaar alleen maar toe
const HAAL := ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert", "fornuis", "lijstje"]
const VIER := ["baa", "alif", "noen", "raa"]
const WIE_WAAR := {"baba": {"plek": "werkplaats", "staplek": "baba"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}

## De zinnen van het verhaal zelf, zoals ze in docs/VERHAAL.md onder hoofdstukje 3 bij "Stap voor stap" staan, op volgorde. Zonder dat bestand (in een bouw) niets.
func _uit_het_verhaal() -> Array:
	var pad := ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL.md")
	if not FileAccess.file_exists(pad): return []
	var stuk := FileAccess.get_file_as_string(pad).get_slice("## Hoofdstukje 3.", 1).get_slice("### Stap voor stap", 1).get_slice("### Waar alles is", 0)
	var id_van := {}
	for id: String in Zinnen.alle(): if not id_van.has(Zinnen.tekst(id)): id_van[Zinnen.tekst(id)] = id
	var uit := []
	for deel in stuk.split("«").slice(1): uit.append(id_van.get(deel.get_slice("»", 0), "geen zin: " + deel.get_slice("»", 0)))
	return uit

func test_van_begin_tot_eind() -> void:
	_met_microfoon()
	await _in(3)
	var k := Kijkt.new()
	await _tot("klaar", "", func(r: Regie) -> void: k.van(r, tijd))
	print("het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	var verhaal := _uit_het_verhaal()
	waar(verhaal.size() > 35, "de zinnen van het verhaal: %d" % verhaal.size())
	gelijk(zinnen.filter(func(z: String) -> bool: return z in verhaal), verhaal, "elke zin, in de volgorde van het verhaal")
	gelijk(zinnen.filter(func(z: String) -> bool: return ":" in z), ["groet:baba:jaa_salaam", "groet:rana:anaa_hoenaa", "fluister:naar:fornuis", "groet:baba:jaa_salaam", "groet:nabil:marhaban", "groet:rana:hajjaa"], "en wat er in het Arabisch gezegd wordt")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "niemand praat door een ander heen")
	if await _wacht(func() -> bool: return h.regie._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind"):
		var r: Regie = h.regie
		gelijk([r.wereld.ding("fornuis")["naam"].begins_with("fornuis#aan"), r.wereld.ding("ketel")["naam"].begins_with("ketel#fluit"), r.wereld.ding("trap")["naam"], r.wereld.dier("rana")], [true, true, "trap#open", null], "het vuur brandt, de ketel fluit, het luik is open, en Rana is al boven")
		gelijk([Staat.tas, Staat.gegevens["thuis"], Staat.gegevens["klaar"]], [["kwast"], VIER, [3]], "en alles is bewaard")
	await _eind()

## Het kind tikt steeds op iets anders terwijl er gepraat wordt. Het verhaal blijft heel, en er komen nooit meer dan twee opmerkingen achter elkaar.
func test_overal_op_tikken() -> void:
	await _in(3, {"af": ["binnen"], "plek": "werkplaats", "dieren": WIE_WAAR})
	var laatst := [0, ""]
	await _tot("fluistert", "tik", func(r: Regie) -> void:
		if r._spreekt == laatst[1] or r._spreekt == "" or r._wacht["soort"] in ["schrijf", "tik"] or h._wisselt: return
		laatst[0] += 1
		laatst[1] = r._spreekt
		r._zei_bij.clear()
		var knop: String = ["ding:wand", "ding:ketel", "ding:mand", "ding:raam", "ding:verfpotten", "dier:baba"][laatst[0] % 6]
		if r.wereld.vlakken().has(knop): _tik_op(knop))
	var verhaal := _uit_het_verhaal()
	var hier := []
	for z: String in verhaal.slice(1, verhaal.find("het_fluistert")): if not z in hier: hier.append(z)      # "Roep zijn naam!" vraagt Stip twee keer
	var eerst := []
	for z in zinnen: if z in hier and not z in eerst: eerst.append(z)      # Baba zegt zijn laatste zin nog eens als je op hem tikt
	gelijk(eerst, hier, "de zinnen van het verhaal blijven heel")
	var rij := 0
	for z in zinnen:
		rij = rij + 1 if z == "die_slapen_nog" else 0
		if rij > 2: fout("meer dan twee opmerkingen achter elkaar: %s" % [zinnen])
	await _eind()

## Ze glijdt langs de leuning, van boven tot de vloer, en komt nergens buiten beeld. Raa gaat achter haar aan, en is er daarna weer.
func test_rana_en_raa_glijden() -> void:
	await _in(3, {"af": ["binnen", "wand", "rana"], "plek": "werkplaats", "dieren": WIE_WAAR.merged({"rana": {"plek": "werkplaats", "staplek": "rana_trap"}})})
	var r: Regie = h.regie
	if await _tot("leuning", "zelf") and await _wacht(func() -> bool: return r._wacht["soort"] == "", "het kind zei hem na"):
		_vaart(2.0)
		var laagst := [INF, -INF]
		var raa := [INF, -INF]
		var ver := [0.0]
		await _tot("raa_gieten", "", func(_r: Regie) -> void:
			var n: Node2D = r.wereld.dier("rana")
			if n.houding == "glijdt":
				_rek_uit(laagst, n.position.y)
				var op := INF
				for p: Array in r.kade["glijbaan"]: op = minf(op, n.position.distance_to(Vector2(p[0], p[1])))
				ver[0] = maxf(ver[0], op)
			if r.figuur != null and is_instance_valid(r.figuur): _rek_uit(raa, r.figuur.position.y))
		waar(laagst[0] < 104.0 and laagst[1] > 180.0, "Rana gaat van boven naar beneden: %s" % [laagst])
		waar(ver[0] < 14.0, "en blijft op de leuning: hoogstens %.1f ernaast" % ver[0])
		waar(raa[0] < 90.0 and raa[1] > 150.0, "Raa ook: %s" % [raa])
		_vaart(SNEL)
		await _wacht(func() -> bool: return r.wereld.dier("rana").hoogte > 0.0, "en dan zit ze weer boven")
		waar(is_instance_valid(r.vlak), "intussen kan het kind al schrijven")
	await _eind()

static func _rek_uit(van_tot: Array, y: float) -> void:
	van_tot[0] = minf(van_tot[0], y)
	van_tot[1] = maxf(van_tot[1], y)

## Geen tik valt dood. In de bocht van de leuning (daar zie je de lege kast) glijdt Rana ook, de lege mand kraakt, Stip wipt even op het bankje, en wie er uit het luik van de bakker
## zwaait is dan ook te zien.
func test_elke_tik_doet_iets() -> void:
	await _in(3, {"af": HAAL, "plek": "werkplaats", "thuis": VIER, "dieren": WIE_WAAR})
	var r: Regie = h.regie
	if await _tot("ketel", "tik") and await _wacht(func() -> bool: return not r.bezig(), "stil"):
		for q: Array in [["in de bocht", Vector2(165, 135)], ["op het hout", Vector2(187, 142)], ["op Rana", Vector2.INF]]:
			if q[1] == Vector2.INF: _tik_op("dier:rana")
			else: _tik(r.wereld.get_global_transform() * r.wereld.op_scherm(q[1]))
			await _wacht(func() -> bool: return r.wereld.dier("rana").houding == "glijdt", "een tik %s: ze glijdt" % q[0])
			await _wacht(func() -> bool: return r.wereld.dier("rana").hoogte > 0.0 and not r.wereld.dier("rana").loopt() and not r.bezig(), "en zit dan weer boven")
		_tik_op("mand")
		await _wacht(func() -> bool: return r.wereld.ding("mand")["bezig"], "de mand kraakt")
		_tik_op("uitgang:plein")
		await _wacht(func() -> bool: return r.reis.plek == "plein" and not h._wisselt and not r.wereld.dier("speler").loopt(), "op het plein")
		await _s(1.0)
		var stip: Node2D = r.wereld.dier("maatje")
		var bank: Vector2 = r.wereld.staplek("stip_bankje")
		_tik_op("bankje")
		await _wacht(func() -> bool: return stip.voxel.distance_to(bank) < 0.5, "Stip zit op het bankje")
		await _wacht(func() -> bool: return stip.voxel.distance_to(bank) > 8.0 and not stip.loopt(), "en springt er weer af")
		_konijn_bij("nabil_opzij")
		stip.halt()
		stip.zet_neer(Platen.van_plek(r.wereld.plek, Vector2(168, 198)))      # precies voor het luik
		_tik_op("bakkerluik")
		if await _wacht(func() -> bool: return str(r.wereld.ding("bakkerluik")["naam"]).begins_with("bakkerluik#zwaai"), "er zwaait iemand"):
			await _s(1.6)
			for id: String in ["speler", "maatje"]: waar(not r.wereld.dier(id).vlak().grow(-3.0).intersects(Rect2(162, 140, 47, 38)), "%s staat er niet voor: %s" % [id, r.wereld.dier(id).vlak()])
			await _wacht(func() -> bool: return r.wereld.ding("bakkerluik")["naam"] == "bakkerluik#open", "en dan is hij weer weg")
	await _eind()

## Loopt het kind weg terwijl Rana net glijdt, dan zit ze straks gewoon weer boven, en gaat ze nog eens.
func test_weglopen_terwijl_ze_glijdt() -> void:
	await _in(3, {"af": HAAL, "plek": "werkplaats", "thuis": VIER, "dieren": WIE_WAAR})
	var r: Regie = h.regie
	if await _tot("ketel", "tik") and await _wacht(func() -> bool: return not r.bezig(), "stil"):
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(187, 142)))
		await _wacht(func() -> bool: return r.wereld.dier("rana").houding == "glijdt", "ze glijdt")
		_tik_op("uitgang:plein")
		await _wacht(func() -> bool: return r.reis.plek == "plein" and not h._wisselt, "op het plein")
		await _s(2.0)
		_tik_op("uitgang:werkplaats")
		if await _wacht(func() -> bool: return r.reis.plek == "werkplaats" and not h._wisselt and not r.bezig(), "weer binnen"):
			waar(r.wereld.dier("rana").hoogte > 0.0, "ze zit weer boven")
			await _s(1.0)
			_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(187, 142)))
			await _wacht(func() -> bool: return r.wereld.dier("rana").houding == "glijdt", "en gaat nog eens")
	await _eind()
