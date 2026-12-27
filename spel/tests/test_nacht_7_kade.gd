# SPDX-License-Identifier: GPL-3.0-or-later
extends Nacht7proef
## De kade in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 5): slingers, achtentwintig bootjes, de trommel, de lege muur, en de schaduwdans van dichtbij. En dat de nachten ervoor er niets van merken.

const DINGEN := ["toren7", "muurlicht7", "vloot7", "slingerkist7", "trommel7", "slingers7", "lampion7_0", "lampion7_5"]
const PLATEN := ["toren7#0", "toren7#2", "muurlicht7#stil", "muurlicht7#0", "muurlicht7#1", "vloot7", "slingerkist7", "slingerkist7#1", "trommel7", "trommel7#tok", "slingers7", "lampion7_3", "dansmuur7", "danslicht7", "dansvloer7", "dansslinger7"]

func test_een_eigen_vel() -> void:
	var vloot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["nacht7"]["vloot"]
	for n: String in PLATEN + vloot.keys().map(func(l: String) -> String: return "vlootje7/" + l):
		waar(Platen._atlas("res://plekken/kade/dingen7").has(n) and Platen.ding("kade", n) != null, n + " zit in dingen7")
		for v: String in ["dingen", "dingen5", "dingen6"]: waar(not Platen._atlas("res://plekken/kade/" + v).has(n), "%s: en niet in %s" % [n, v])
	for avond: bool in [false, true]:
		var h := await hoofd()
		var w := await h.ga("wereld", {"plek": "kade", "avond": avond, "speler": "konijn", "maatje": Reis.SPELERS["maatje"]})
		await beelden(2)
		for d: String in DINGEN: gelijk(Platen.ding("kade", w.ding(d)["naam"]).maat(), Vector2.ONE, "van %s is er in verhaal 1 niets te zien" % d)
		for v: String in w.vlakken(): waar(not v.ends_with("7"), "en er is niets van aan te tikken: " + v)
		ruim_op()
	for g: String in ["slinger_ritselt", "druppel_trommel", "sfeer/feest"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)

## Achtentwintig bootjes, voor elke letter een, in de volgorde van het alfabet: naast elkaar staat er nergens iets wat er niet mag staan.
func test_achtentwintig_bootjes() -> void:
	var r := await _kade()
	var v: Dictionary = r.kade["vloot"]
	gelijk(v.size(), 28, "achtentwintig bootjes")
	for l: String in LampVlak.RIJ: waar(v.has(l), "ook dat van " + l)
	var namen := v.keys()
	for i in 27:
		if v[namen[i]][1] != v[namen[i + 1]][1]: continue
		waar(v[namen[i]][0] > v[namen[i + 1]][0], "van rechts naar links: %s voor %s" % [namen[i], namen[i + 1]])
		waar(v[namen[i]][0] - v[namen[i + 1]][0] >= 15, "en ze hebben plaats: %s en %s" % [namen[i], namen[i + 1]])
		waar(not [namen[i], namen[i + 1]] in [["taa_dik", "haa"], ["taa_dik", "sien"], ["jaa", "sien"]], "en geen naam van een hoofdstuk")
	for l: String in v: waar(_in_beeld(r, Rect2(v[l][0] - 9, v[l][1] - 20, 19, 21)), l + " is in beeld")
	ruim_op()

## Alles waar je op tikt is ruim genoeg, en op elke maat helemaal in beeld; een tik telt op het hele ding.
func test_waar_je_op_tikt() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		for q: Array in [["trommel7", "trommel7"], ["muurlicht7", "muurlicht7#stil"], ["slingerkist7", "slingerkist7"]]:
			_wacht_op(r, q[0])
			var vlak: Rect2 = r.wereld.vlakken()["ding:" + q[0]]
			waar(vlak.size.x >= 48.0 and vlak.size.y >= 48.0, "%s: %s is groot genoeg: %s" % [maat, q[0], vlak.size])
			waar(_in_beeld(r, _vlak("kade", q[0], q[1]).grow(-1.0)), "%s: %s is helemaal in beeld: %s" % [maat, q[0], _vlak("kade", q[0], q[1])])
			var t := _tikt(r, "kade", q[0], q[1], ["ding:" + q[0]])
			waar(t[0] > 60 and t[1] == 0, "%s: %s telt overal: %d van de %d mis, %s" % [maat, q[0], t[1], t[0], t[2]])
		_wacht_op(r, "vloot7")
		waar(r.wereld.vlakken()["ding:vloot7"].size.x >= 48.0, "%s: de bootjes ook" % maat)
		for l: String in ["alif", "saad", "daad", "ajn", "jaa"]:
			var p: Array = r.kade["vloot"][l]
			gelijk(r.wereld._wat(r.wereld.op_scherm(Vector2(p[0], p[1] - 11))), "ding:vloot7", "%s: een tik op het zeil van %s" % [maat, l])
		_zoom(r, "toren")
		waar(_in_beeld(r, Rect2(18, 22, 18, 66)), "%s: van dichtbij is de toren van lamp tot zomerraam in beeld" % maat)
		ruim_op()

## Hoogstens een dier naast jou en Stip, en niemand staat voor de trommel, de muur of een ander.
func test_wie_er_staat() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		gelijk(r.wereld.dieren().size(), 3, "jij, Stip en Baba")
		for d: Node2D in r.wereld.dieren().values():
			waar(_in_beeld(r, d.vlak()), "%s: %s is helemaal in beeld" % [maat, d.wie])
			for id: String in ["trommel7", "muurlicht7"]: waar(d.vlak().intersection(_vlak("kade", id, _nu(r, id))).get_area() < 60.0, "%s: %s staat niet voor %s: %s" % [maat, d.wie, id, d.vlak()])
		ruim_op()

func test_de_trommel_en_de_muur() -> void:
	var r := await _kade()
	for d: String in ["stadsbord", "sloep", "kruk", "pet", "schildpad"]: gelijk(_nu(r, d), "niets", d + " is er deze nacht niet")
	gelijk(_nu(r, "torenlamp"), "torenlamp#aan", "de lamp brandt")
	gelijk(_nu(r, "muurlicht7"), "muurlicht7#stil", "eerst staan de schaduwen stil")
	await Kadenacht7.tok(r)
	waar(r.reis.beelden["kade/muurlicht7"][1], "en na een tok dansen ze")
	await Kadenacht7.vloot_zingt(r)
	waar(not r.wereld.toneel().get_node("vloot").zingt, "het liedje van de bootjes gaat tot het eind")
	await Kadenacht7.zwaait(r, 1)
	gelijk(_nu(r, "toren7"), "toren7#0", "de wachter zwaait, en is weer stil")
	Kadenacht7.slot7(r)
	gelijk([_nu(r, "trommel7"), _nu(r, "slingerkist7"), r.wereld.dier("speler").visible], ["niets", "niets", false], "het laatste beeld: niemand meer op de kade")
	gelijk(_nu(r, "vloot7"), "vloot7", "en de bootjes liggen er nog")
	ruim_op()

## Het laatste beeld: van de lamp boven in de toren tot het laatste bootje, op elke maat.
func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		Kadenacht7.slot7(r)
		await beelden(6)
		waar(_in_beeld(r, Rect2(17, 24, 18, 60)), "%s: de lamp en het zomerraam zijn in beeld: %s" % [maat, r.wereld.op_scherm(Vector2(26, 24))])
		waar(_in_beeld(r, Rect2(190, 90, 72, 106)), "%s: en alle bootjes" % maat)
		ruim_op()

# ------------------------------------------------------------------ de dans van dichtbij

func test_iedereen_danst() -> void:
	var alle := Kadenacht7.Schaduwdans.GROOT + Kadenacht7.Schaduwdans.KLEIN
	gelijk(alle.size(), 14, "veertien vrienden, en jij en Stip")
	for wie: String in alle + ["jij", "stip"]: for i in 4: waar(Platen.heeft("figuren20", "schaduw/%s#%d" % [wie, i]), "%s heeft beeldje %d" % [wie, i])
	waar(not "wachter" in alle, "de wachter niet: die draait aan het wiel")
	var r := await _kade()
	var d: Control = await Kadenacht7.Schaduwdans.open(r)
	waar(not d.danst, "ze staan nog stil")
	Hoofd.rust = false
	d.tok()
	waar(d.danst and Geluid._lus_wil == "feest", "na de eerste tok dansen ze, met muziek")
	var gezien := {}
	for t in 400:                                            # in echte tijd duurt dat ruim anderhalve minuut
		d._t = t * 0.4
		for grote: bool in [true, false]: for q: Array in d.rij(grote): if q[1] > 20.0 and q[1] < 250.0: gezien[q[0]] = true
	gelijk(gezien.size(), alle.size(), "iedereen komt voorbij: " + str(alle.filter(func(w: String) -> bool: return not gezien.has(w))))
	Hoofd.rust = true
	await d.dicht()
	gelijk(Geluid._lus_wil, "", "en dan is het weer stil")
	ruim_op()

func test_een_tik_is_een_tok() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		var d: Control = await Kadenacht7.Schaduwdans.open(r, true)
		var kwam: Array = []
		r.wereld.getikt.connect(func(id: String) -> void: kwam.append(id))
		_tik_op(d, Vector2(d.STIP, d.voet() - 20.0))
		gelijk([d.getikt, d.danst, d._hoogst], [1, true, "stip"], "%s: een tik op de schaduw van Stip: zij springt het hoogst" % maat)
		waar(d._tok < 0.1, "en iedereen springt mee")
		_tik_op(d, Vector2(40, d.voet() + 30.0))
		gelijk(d.getikt, 2, "ook een tik op de vloer telt")
		gelijk(kwam, ["trommel7", "trommel7"], "voor het verhaal is het een tik op de trommel")
		waar(d.voet() - 178.0 > d._top - 1.0, "%s: de hoogste schaduw past onder de slinger: %s" % [maat, [d.voet(), d._top]])
		await d.dicht()
		ruim_op()

## Zomaar dansen houdt nooit een kind vast: het vinkje, of tien tellen niets doen.
func test_vrij_dansen_stopt_vanzelf() -> void:
	var r := await _kade()
	Kadenacht7.Schaduwdans.vrij(r)
	await beelden(4)
	var d: Control = r.wereld.toneel().get_node("schaduwdans")
	var k: Control = d.get_node("vinkje")
	waar(k.get_global_rect().size.x >= 40.0 and Rect2(0, 0, 360, r.paneel.position.y).encloses(k.get_global_rect()), "het vinkje is in beeld: %s" % k.get_global_rect())
	Kadenacht7.Schaduwdans.vrij(r)
	await beelden(60)
	waar(not r.wereld.toneel().has_node("schaduwdans"), "na tien tellen niets ben je weer op de kade")
	r.stop()
	await beelden(2)
	ruim_op()
