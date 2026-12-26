# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Als het anders loopt" bij hoofdstukje 1 in docs/VERHAAL-3.md, bij de grote trap.

const TOT_DE_KAR := ["boekje", "baba_klopt", "klop", "wakker", "timmeren"]
const VAN_HET_VERHAAL := ["man_anta", "leeuw_"]      ## dit mag er bij een tik zomaar nooit klinken
var zei: Array[String] = []
var klonk: Array[String] = []
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array, dieren := {}) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(11)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 11, "tot": af[-1], "af": af, "plek": "grotetrap", "tas": ["kwast", "briefje", "boekje"], "thuis": Staat.BEGIN[12 if "kar" in af else 11]["thuis"], "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}, "dieren": dieren,
		"beelden": {"grotetrap/kar": ["kar#leeg" if "kar" in af else "kar#krult0"]}}
	h.speel(11)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(ding: String, beelden_ := 120) -> void:
	zei.clear()
	klonk.clear()
	Geluid.begint.connect(_klinkt)
	var was := ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has("ding:" + ding), "op %s kan het kind tikken" % ding)
	if _r.wereld.vlakken().has("ding:" + ding): _r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
	for i in beelden_:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
	Geluid.begint.disconnect(_klinkt)

func test_terwijl_het_verhaal_op_de_kar_wacht() -> void:
	var h := await _bij(TOT_DE_KAR)
	gelijk(_r._wacht["wat"], "kar", "het verhaal wacht op de kar")
	for q: Array in [["wijzer", ["die_weet_het_zelf_niet"], "wijzer_piept"], ["wijzerbord", ["die_weet_het_zelf_niet"], "klop"], ["trap_links", ["straks_eerst_het_boek"], "stap_steen"], ["trap_rechts", ["straks_eerst_het_boek"], "stap_steen"],
			["boekdeurbord", ["die_slapen_nog"], "brom"], ["toren", ["dat_raam_is_leeg"], "plop"], ["leeslint", [], "sst"], ["boekdeur", [], "klop"], ["luikje", [], ""]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(q[2] == "" or klonk.any(func(k: String) -> bool: return k.begins_with(q[2])), "%s klinkt: %s" % [q[0], klonk])
		waar(_r.wereld.dier("maatje") != null, "Stip is er nog")
		gelijk(_r._wacht["wat"], "kar", "na %s wacht het verhaal nog steeds op de kar" % q[0])
	await _eind(h)

func test_na_het_bord() -> void:
	var h := await _bij(TOT_DE_KAR + ["kar", "in_je_boekje"], {"rana": {"plek": "grotetrap", "staplek": "rana"}})
	gelijk(_r._wacht["wat"], "boekdeur", "het verhaal wacht op de deur")
	await _tik("toren")
	gelijk(zei, ["dat_raam_is_leeg"], "de toren")
	waar(not _r.wereld.gegevens.get("zinnen", {}).get("kar", {}).is_empty(), "in de lege kar giechelt niemand meer")
	_r._op_paneel("tas:boekje")
	await beelden(4)
	waar(_r.paneel.boekje_is_open(), "je boekje gaat open bij een tik")
	await _eind(h)

## Kloppen mag overal op de deur: op het luikje ook. En is het bord aan de beurt, dan ook op het bord.
func test_overal_op_de_deur() -> void:
	for q: Array in [[TOT_DE_KAR.slice(0, 1), "luikje", "klop"], [TOT_DE_KAR.slice(0, 2), "luikje", "wakker"], [TOT_DE_KAR + ["kar", "in_je_boekje"], "luikje", "bord"], [TOT_DE_KAR + ["kar", "in_je_boekje"], "boekdeurbord", "bord"]]:
		var h := await _bij(q[0], {"baba": {"plek": "grotetrap", "staplek": "baba", "plaat": "baba@plank"}} if q[0].size() < 3 else {})
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + q[1]].get_center())
		for i in 1500:
			await beelden()
			if q[2] in _r.stappen: break
		waar(q[2] in _r.stappen, "na %s, met een tik op %s, komt %s: %s" % [q[0][-1], q[1], q[2], _r.stappen])
		await _eind(h)
