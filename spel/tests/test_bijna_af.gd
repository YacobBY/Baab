# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De hulp bij een letter die bijna af is (docs/VERHAAL-4.md, "Zo gaat een letter die bijna af is"), in elk verhaal; en wat het tekenvlak meldt als alleen de lichtjes nog missen.

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"])
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _tik(v: TekenVlak, p: Vector2) -> void:
	_pen_neer(v, p)
	_pen_op(v)
func _hoort(v: TekenVlak) -> Array:
	var zei := []
	v.nog.connect(func(wat: String, n: int) -> void: zei.append("nog %s %d" % [wat, n]))
	v.niets.connect(func() -> void: zei.append("niets"))
	v.romp_af.connect(func() -> void: zei.append("romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar " + u["letter"]))
	return zei
## Waar het vuurvliegje is. (In de rust-stand, waarin de proeven draaien, vliegt er niets.)
func _vlieg(v: TekenVlak) -> Vector2:
	Hoofd.rust = false
	var p := v._vliegje()
	Hoofd.rust = true
	return p
func _deel(v: TekenVlak, d: float) -> PackedVector2Array: return v._punt.slice(0, int(v._punt.size() * d))

# ------------------------------------------------------------------ het lege stukje

## In de gleuf: na vier tellen gloeit wat er nog leeg is, en vliegt het vuurvliegje van de vinger daarheen. Het meldt het een keer. Schrijft het kind verder, dan is de letter gewoon af.
func test_het_lege_stukje_gloeit() -> void:
	await hoofd()
	for t: String in ["baa_los", "noen_los", "raa_los", "alif_los", "waaw_los", "jaa_los", "laam_los", "sien_los", "sjien_los", "sjien_begin", "miem_eind"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), "gleuf")
		var zei := _hoort(v)
		_haal(v, _deel(v, 0.72))
		waar(v._bijna_af(), t + ": bijna af")
		var leeg := v.beurt()
		_na(v, TekenVlak.BIJNA_NA - 0.3)
		gelijk([zei, v._mist, _vlieg(v)], [[], [], Vector2.INF], t + ": nog even niets")
		_na(v, 0.4)
		gelijk(zei, ["nog stukje 1"], t + ": na vier tellen")
		var k := Schrijver.kader(v._mist)
		waar(v._mist.size() == 1 and k.grow(1.0).has_point(v._punt[leeg.x]) and k.grow(1.0).has_point(v._punt[leeg.y]), t + ": het lege stukje gloeit")
		waar(_vlieg(v).distance_to(v._plek) < 60.0, t + ": het vuurvliegje vertrekt bij de vinger")
		_na(v, TekenVlak.VLIEG_S)
		waar(TekenLicht.dichtst(_vlieg(v), v._punt.slice(leeg.x, leeg.y + 1)).distance_to(_vlieg(v)) < 6.0, t + ": en is dan bij het lege stukje")
		_na(v, 8.0)
		gelijk(zei, ["nog stukje 1"], t + ": het meldt het een keer")
		_haal(v, v._punt.slice(maxi(0, leeg.x - 1)))
		gelijk([v._mist, v._romp or v._fase != "schrijft"], [[], true], t + ": en dan is hij vol")
		v.free()
	ruim_op()

## Een kind dat gewoon doorschrijft merkt er niets van, ook als het tussendoor drie tellen kijkt. En wie nog maar net begon krijgt de hulp die er altijd was.
func test_wie_doorschrijft_merkt_niets() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("baa", "los", "gleuf")
	var zei := _hoort(v)
	_haal(v, _deel(v, 0.75))
	_na(v, 3.0)
	_haal(v, v._punt.slice(int(v._punt.size() * 0.72)))
	_na(v, 0.3)
	gelijk([zei, v._mist], [["romp"], []], "zijn romp is af, en niemand zei iets")
	_tik(v, v._gaten[0])
	_na(v, 3.0)
	gelijk(zei, ["romp", "klaar baa"], "en hij is thuis")
	v.vraag("baa", "los", "gleuf")
	zei.clear()
	_haal(v, _deel(v, 0.4))
	_na(v, 2.2)
	waar(_vlieg(v) != Vector2.INF, "halverwege doet het vuurvliegje het na twee tellen voor, zoals altijd")
	_na(v, 10.0)
	gelijk([zei, v._mist], [[], []], "en gloeit er niets")
	v.free()
	ruim_op()

## De plek van het lichtje gloeit nog niet: er is steeds maar een ding aan de beurt. Is het kind daar al bezig, dan krijgt het meteen dezelfde hulp.
func test_het_lichtje_komt_daarna() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("baa", "los", "gleuf")
	var zei := _hoort(v)
	_haal(v, _deel(v, 0.8))
	_na(v, 0.5)
	_tik(v, v._gaten[0])
	_na(v, 0.1)
	gelijk([zei, v._mist.size(), v._lichtjes.size()], [["nog stukje 1"], 1, 0], "het stukje gloeit meteen, en er vliegt nog geen lichtje")
	_tik(v, v._gaten[0])
	_na(v, 0.1)
	gelijk(zei, ["nog stukje 1", "nog stukje 1"], "en weer, als het nog eens tikt")
	v.free()
	ruim_op()

## Met de pijlen en uit het hoofd gloeide het stuk dat mist al. Nu vliegt het vuurvliegje er na vier tellen ook heen, en mag Stip het zeggen.
func test_met_de_pijlen_en_uit_het_hoofd() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag("baa", "los", hulp)
		var zei := _hoort(v)
		_haal(v, _deel(v, 0.66))
		_na(v, 3.5)
		gelijk([v._mist.size(), zei], [1, []], hulp + ": er gloeit een stuk")
		_na(v, 1.4)
		gelijk(zei, ["nog stukje 1"], hulp + ": na vier tellen")
		waar(TekenLicht.dichtst(_vlieg(v), v._mist[0]).distance_to(_vlieg(v)) < 8.0, hulp + ": het vuurvliegje is erbij")
		v.free()
	ruim_op()

## Aan de krul van Kaaf is nog niet begonnen: dat is geen stukje. Daar vraagt Stip al om. En speelt het kind zomaar, dan komt er geen hulp.
func test_wat_geen_stukje_is() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("kaaf", "los", "gleuf")
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("kaaf_los")[0])
	_na(v, 8.0)
	gelijk(zei, ["romp"], "En zijn krul?")
	v.vraag("baa", "los", "gleuf")
	v.rustig = true
	zei.clear()
	_haal(v, _deel(v, 0.8))
	_na(v, 8.0)
	gelijk([zei, v._mist, _vlieg(v) == Vector2.INF or v._stil < TekenVlak.BIJNA_NA], [[], [], false], "zomaar spelen: alleen het vuurvliegje dat er altijd was")
	v.free()
	ruim_op()

## In het echt: Stip zegt het, een keer, als haar zin er is.
func test_stip_zegt_het() -> void:
	var r := await _toneel()
	var zinnen := Zinnen.alle()
	var was: bool = zinnen.has("nog_een_stukje_kijk_daar")
	if not was: zinnen["nog_een_stukje_kijk_daar"] = {"wie": "stip", "tekst": "Nog een stukje. Kijk, daar!"}
	var bezig := [false]
	await _kind(r, r.schrijf.bind("baa", "los", "gleuf"), func(_r: Regie, v: TekenVlak) -> bool:
		if v._fase != "schrijft" or v._pen or v._romp: return false
		if "nog_een_stukje_kijk_daar" in _gezegd: _haal(v, v._punt.slice(int(v._punt.size() * 0.75)))
		elif not bezig[0]:
			bezig[0] = true
			_haal(v, _deel(v, 0.8))
		v._process(0.05)
		return true)
	gelijk(_gezegd.count("nog_een_stukje_kijk_daar"), 1, "%s" % [_gezegd])
	if not was: zinnen.erase("nog_een_stukje_kijk_daar")
	await _weg()

# ------------------------------------------------------------------ een oude letter met nieuwe lichtjes

## Schrijft het kind alleen de oude letter, dan blijft die staan, hoe lang het ook duurt. Na vijf tellen groet Stip hem en zegt ze hoeveel lichtjes er nog missen.
func test_de_oude_letter_blijft_staan() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen", "hoofd"]: for q: Array in [["sjien", "los", 0, "nog sien 3"], ["sjien", "begin", 0, "nog sien 3"], ["sjien", "los", 1, "nog lichtje 2"], ["sjien", "los", 2, "nog lichtje 1"], ["thaa", "los", 2, "nog taa 1"], ["thaa", "begin", 1, "nog lichtje 2"], ["zaaj", "los", 0, "nog raa 1"]]:
		var wat := "%s %s, %s, %d lichtjes" % [q[0], q[1], hulp, q[2]]
		var v := _vlak()
		v.vraag(q[0], q[1], hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp("%s_%s" % [q[0], q[1]])[0])
		_na(v, 0.6)
		for i in int(q[2]): _tik(v, v._gaten[i])
		_na(v, 4.0)
		gelijk(zei, ["romp"], wat + ": nog niets")
		_na(v, 2.5)
		gelijk(zei, ["romp", q[3]], wat)
		_na(v, 25.0)
		gelijk([zei, v._romp, v._lichtjes.size(), v._keer], [["romp", q[3]], true, q[2], 1], wat + ": hij blijft staan")
		gelijk(v._nog_leeg().size(), v._gaten.size() - int(q[2]), wat + ": en alleen de lege plekken gloeien")
		for i in range(int(q[2]), v._gaten.size()): _tik(v, v._gaten[i])
		_na(v, 4.0)
		gelijk(zei.back(), "klaar " + q[0], wat + ": en dan is hij er")
		v.free()
	ruim_op()

## Baa zonder lichtje wacht stil. Ligt er bij Taa een lichtje goed, dan blijft het liggen, en zegt Stip dat er nog een komt. (Eerst vloog het na vijf tellen weer weg, net als een speler het tweede zette.)
func test_een_goed_lichtje_blijft_liggen() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("taa", "los", "pijlen")
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("taa_los")[0])
	_tik(v, v._gaten[0])
	_na(v, 27.0)
	gelijk([zei, v._lichtjes.size()], [["nog lichtje 1"], 1], "een lichtje op Taa wacht op het tweede")
	gelijk(v._nog_leeg(), [v._gaten[1]], "en alleen de tweede plek gloeit")
	_tik(v, v._gaten[1])
	_na(v, 3.0)
	gelijk(zei, ["nog lichtje 1", "klaar taa"], "en dan is hij er")
	v.vraag("taa", "los", "pijlen")
	_haal(v, v._op_vlak() * Schrijver.romp("taa_los")[0])
	_tik(v, (v._gaten[0] + v._gaten[1]) / 2.0 - Vector2(4, 40))
	_na(v, 2.0)
	gelijk([v._lichtjes.size(), v._nog_leeg().size()], [1, 1], "ligt het eerste er tussenin en te hoog, dan gloeit er ook maar een")
	v.vraag("taa", "los", "pijlen")
	zei.clear()
	_haal(v, v._op_vlak() * Schrijver.romp("taa_los")[0])
	_tik(v, v._gaten[0] + Vector2(0, 150))
	_na(v, 7.0)
	gelijk(zei, ["bekend baa"], "zet het kind het eronder, dan komt Baa kijken, zoals altijd")
	v.vraag("baa", "los", "pijlen")
	zei.clear()
	_haal(v, v._op_vlak() * Schrijver.romp("baa_los")[0])
	_na(v, 20.0)
	gelijk(zei, ["romp"], "Baa wacht op zijn lichtje")
	v.free()
	ruim_op()

## Drie puntjes als een dakje: dan komen er drie lichtjes. In elke hulp, en op een bord.
func test_een_dakje_telt_voor_drie() -> void:
	await hoofd()
	for t: String in ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin"]: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp(t)[0])
		_na(v, 0.6)
		_haal(v, Schrijver.verdeel(PackedVector2Array([v._gaten[0], v._gaten[2], v._gaten[1]]), 14))
		_na(v, 0.1)
		gelijk(v._lichtjes.size(), 3, "%s, %s: drie lichtjes vliegen aan" % [t, hulp])
		_na(v, 4.0)
		gelijk(zei, ["romp", "klaar " + Schrijver.letter(t)], "%s, %s" % [t, hulp])
		v.free()
	ruim_op()
