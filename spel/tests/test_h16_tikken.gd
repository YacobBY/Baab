# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 1 in docs/VERHAAL-4.md, bij de strandpoort.

const TOT_DE_PAN := ["begin"]
const TOT_DE_EMMER := ["begin", "pan", "moenier", "schep"]
const TOT_DE_POT := ["begin", "pan", "moenier", "schep", "druppels", "sjien", "water"]
const TOT_DE_POORT := ["begin", "pan", "moenier", "schep", "druppels", "sjien", "water", "pot", "thee", "schenk", "zee"]
var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(16)
	var beelden_ := {}
	if "moenier" in af: beelden_["strandpoort/moenier"] = ["moenier#0"]
	if "water" in af: beelden_["strandpoort/steelpan"] = ["steelpan#kookt", true]
	Staat.gegevens["gebleven"] = {"hoofdstuk": 16, "tot": af[-1], "af": af, "plek": "strandpoort", "tas": Staat.BEGIN[16]["tas"], "thuis": Staat.BEGIN[17 if "sjien" in af else 16]["thuis"], "dicht": {"strand": []}, "beelden": beelden_,
		"dieren": {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}}
	h.speel(16)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	stemmen.clear()
	Geluid.begint.connect(_klinkt)
	Geluid.stem_klaar.connect(_op_stem)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_terwijl_het_verhaal_op_de_pan_wacht() -> void:
	var h := await _bij(TOT_DE_PAN)
	gelijk(_r._wacht["wat"], "steelpan", "het verhaal wacht op de pan")
	for q: Array in [["ding:strandpoort", ["dicht_eerst_het_bord"], "klop"], ["ding:poortbord", ["die_slapen_nog"], "brom"], ["ding:parasol", [], "doek"], ["ding:emmer", ["ha_lekker_koud"], "plonsje"], ["dier:nabil", [], "slurf"],
			["ding:moenier", [], "muis_mmm"], ["ding:toren", ["dat_raam_is_leeg"], "plop"]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "steelpan", "na %s wacht het verhaal nog steeds op de pan" % q[0])
	gelijk([_r.wereld.ding("moenier")["naam"], _r.wereld.dier("nabil").houding, _r.wereld.ding("strandpoort")["naam"], _r.wereld.ding("parasol")["naam"]], ["moenier#zit", "", "strandpoort#dicht", "parasol"], "en alles staat weer zoals het stond")
	await _eind(h)

## Is de emmer aan de beurt, dan is een tik erop geen grapje meer: dan begint het.
func test_de_emmer_als_hij_aan_de_beurt_is() -> void:
	var h := await _bij(TOT_DE_EMMER)
	gelijk(_r._wacht["wat"], "emmer", "het verhaal wacht op de emmer")
	_r.wereld.tik(_r.wereld.vlakken()["ding:emmer"].get_center())
	for i in 600:
		await beelden()
		if "druppels" in _r.stappen: break
	waar("druppels" in _r.stappen and _r._spreekt != "ha_lekker_koud", "de druppels vallen: %s" % [_r.stappen])
	await _eind(h)

## Na stap 4 is de pan Sjien. Nog een tik, en hij is even Sien, en dan weer Sjien.
func test_de_pan_na_sjien() -> void:
	var h := await _bij(TOT_DE_POT)
	gelijk(_r._wacht["wat"], "theepot", "het verhaal wacht op de theepot")
	waar(_r.wereld._grapje_van("steelpan").is_empty(), "de pan speelt zijn eigen grapje niet meer: daarin is hij leeg, en nu kookt het water")
	await _tik("ding:steelpan")
	gelijk(stemmen, ["ar/naam_sjien", "ar/klank_sjien"], "zijn naam en zijn klank")
	await _tik("ding:steelpan", 160)
	gelijk(stemmen, ["ar/klank_sien", "ar/klank_sjien"], "de druppels wippen eraf: s; en even later vallen er drie nieuwe in: sj")
	gelijk([_r._wacht["wat"], _r.wereld.ding("steelpan")["naam"].begins_with("steelpan#kookt")], ["theepot", true], "het water kookt gewoon door, en het verhaal wacht nog")
	await _eind(h)

## Na stap 5 leest de theepot haar bordje voor, en schenkt Baba nog eens in.
func test_de_theepot_na_de_thee() -> void:
	var h := await _bij(TOT_DE_POORT)
	gelijk(_r._wacht["wat"], "strandpoort", "het verhaal wacht op de poort")
	await _tik("ding:theepot", 260)
	waar(bord == "sjaaj" and _klinkt_er("thee_schenk"), "sjaaj! en er komt weer thee: %s %s" % [bord, klonk])
	gelijk(_r._wacht["wat"], "strandpoort", "en het verhaal wacht nog")
	await _eind(h)

## Is de poort aan de beurt, dan telt een tik op haar bord ook.
func test_het_bord_van_de_poort_telt_ook() -> void:
	for ding: String in ["strandpoort", "poortbord"]:
		var h := await _bij(TOT_DE_POORT)
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
		for i in 1500:
			await beelden()
			if "zon" in _r.stappen: break
		waar("zon" in _r.stappen, "met een tik op %s komt het bord: %s" % [ding, _r.stappen])
		await _eind(h)

## Roept het kind eerst Miem, dan wordt die eerst goud, en vraagt Stip daarna de andere.
func test_eerst_miem() -> void:
	var h := await _bij(TOT_DE_PAN)
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_miem"}]
	_r.wereld.tik(_r.wereld.vlakken()["ding:steelpan"].get_center())
	var goud: Array = []
	var vroeg := 0
	var was := ""
	for i in 2500:
		await beelden()
		var o: Variant = _r._opschriften.get("poort")
		if is_instance_valid(o): for k in 3: if o.is_wakker(k) and not k in goud: goud.append(k)
		if _r._spreekt == "die_ken_je_roep_hem" and was != _r._spreekt: vroeg += 1
		was = _r._spreekt
		if _r.is_af("schep"): break
	gelijk([goud, vroeg, "moenier" in _r.stappen], [[1, 2], 2, false], "eerst Miem goud, dan vraagt ze Sien nog eens, en Moenier hoeft niet meer")
	await _eind(h)
