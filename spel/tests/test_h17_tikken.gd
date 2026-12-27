# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Waar Stip op wijst" bij hoofdstukje 2 in docs/VERHAAL-4.md, in het hutje van de beer.

const TOT_DE_UILEN := ["begin", "wek", "boem"]
const TOT_HET_IJSJE := ["begin", "wek", "boem", "uilen", "sjien", "lik"]
const TOT_HET_BAKJE := ["begin", "wek", "boem", "uilen", "sjien", "lik", "ijsje", "thaa", "thoem_0", "thoem", "knoflook", "bed", "slaap", "smelt"]
var zei: Array[String] = []
var klonk: Array[String] = []
var zag := {}                          ## hoe de dingen en de beer er intussen bij stonden
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(17)
	var beer := {"plek": "beerhut", "staplek": "beer", "plaat": "beer@kussen"}
	var beelden_ := {"beerhut/bedbord": ["bedbord#licht"]}
	if "uilen" in af:
		beer = {"plek": "beerhut", "staplek": "beer", "plaat": "beer@vloer", "houding": "th"}
		beelden_.merge({"beerhut/deken": ["deken#plat"], "beerhut/uil_0": ["uil_0#kijkt"], "beerhut/uil_1": ["uil_1#kijkt"], "beerhut/uil_2": ["uil_2#kijkt"], "beerhut/ijsje": ["ijsje#gelikt"]})
	if "slaap" in af:
		beer = {"plek": "beerhut", "staplek": "beer_bed", "plaat": "beer@bed", "houding": "snurk"}
		beelden_ = {"beerhut/bedbord": ["bedbord#licht"], "beerhut/deken": ["deken#slaapt", true], "beerhut/kussen": ["kussen#0"], "beerhut/ijsje": ["ijsje#leeg"]}
	Staat.gegevens["gebleven"] = {"hoofdstuk": 17, "tot": af[-1], "af": af, "plek": "beerhut", "tas": Staat.BEGIN[17]["tas"], "thuis": Staat.BEGIN[18 if "thaa" in af else 17]["thuis"], "beelden": beelden_, "dieren": {"beer": beer}}
	h.speel(17)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, wat er klinkt, en wat er verandert.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	zag.clear()
	Geluid.begint.connect(_klinkt)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		for d: String in ["zonlicht", "raampje", "ijsje"]: zag[_r.wereld.ding(d)["naam"]] = true
		zag[_r.reis.dieren["beer"]["plaat"]] = true
		await beelden()
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_terwijl_het_verhaal_op_het_bed_wacht() -> void:
	var h := await _bij(TOT_DE_UILEN)
	gelijk(_r._wacht["wat"], "deken", "het verhaal wacht op de deken")
	for q: Array in [["dier:beer", [], "muis_mmm", "beer@kussen"], ["ding:knoflook", ["dat_ruikt_sterk"], "plop", "beer@kussen"], ["ding:raampje", [], "krak", "zonlicht#kier"], ["ding:ijsje", [], "ijs_lik", "beer@vloer"]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		waar(zag.has(q[3]), "bij %s zie je %s: %s" % [q[0], q[3], zag.keys()])
		gelijk(_r._wacht["wat"], "deken", "na %s wacht het verhaal nog steeds op de deken" % q[0])
	gelijk([_r.wereld.ding("raampje")["naam"], _r.wereld.ding("zonlicht")["naam"], _r.wereld.ding("knoflook")["naam"], _r.reis.dieren["beer"]["plaat"]], ["raampje#dicht", "niets", "knoflook", "beer@kussen"], "en alles staat weer zoals het stond")
	await _eind(h)

## Een tik op alles wat Stip noemt telt.
func test_waar_stip_op_wijst() -> void:
	for q: Array in [[TOT_DE_UILEN, ["ding:deken", "ding:bed", "ding:bedbord"], "uilen"], [TOT_HET_IJSJE, ["ding:ijsje", "ding:tafeltje"], "ijsje"], [TOT_HET_BAKJE, ["ding:ijsje", "ding:tafeltje"], "bakje"]]:
		for ding: String in q[1]:
			var h := await _bij(q[0])
			_r.wachten.getikt("tik", ding.trim_prefix("ding:")) if ding == "ding:bed" else _r.wereld.tik(_r.wereld.vlakken()[ding].get_center())      # het midden van het bed is de deken
			for i in 900:
				await beelden()
				if q[2] in _r.stappen: break
			waar(q[2] in _r.stappen, "met een tik op %s gaat het verder met %s: %s" % [ding, q[2], _r.stappen])
			await _eind(h)

func test_als_de_beer_slaapt() -> void:
	var h := await _bij(TOT_HET_BAKJE)
	gelijk(_r._wacht["wat"], "ijsje", "het verhaal wacht op het lege bakje")
	await _tik("ding:raampje")
	waar(zag.has("raampje#ogen0") or zag.has("raampje#ogen"), "drie paar ogen in de boom: %s" % [zag.keys()])
	waar(_klinkt_er("uil_oehoe"), "oehoe? %s" % [klonk])
	gelijk(_r.wereld.ding("raampje")["naam"], "raampje#dicht", "en dan is het luik weer dicht")
	await _tik("dier:beer")
	waar(_klinkt_er("snurk_th"), "hij snurkt gewoon door: %s" % [klonk])
	gelijk(_r._wacht["wat"], "ijsje", "en het verhaal wacht nog")
	await _eind(h)

## De deur is dicht tot hij slaapt.
func test_de_deur() -> void:
	var h := await _bij(TOT_DE_UILEN)
	await _tik("uitgang:strand")
	gelijk(zei, ["wacht_eerst_de_beer_in_bed"], "Stip wil eerst de beer in bed")
	await _eind(h)
