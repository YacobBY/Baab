# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 3 in docs/VERHAAL-5.md, in de winkel van de goudsmid.

const TOT_DANA := ["begin", "winkel", "spons", "trapje", "plons"]
const TOT_HET_KAARTJE := TOT_DANA + ["dana", "dhaal", "bord", "streepje", "op"]
const TOT_DE_BRIL := TOT_HET_KAARTJE + ["kaartje", "goud"]
const TOT_HET_POTJE := TOT_DE_BRIL + ["bril", "wat", "thuis"]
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
	Staat.begin_van(23)
	var hij := {}
	if "op" in af: hij = {"goudsmid": {"plek": "goudsmid", "staplek": "goudsmid", "plaat": "goudsmid@kruk" if "thuis" in af else "goudsmid" if "bril" in af else "goudsmid@zand"}}
	var beelden_ := {"goudsmid/trapje": ["trapje"], "goudsmid/dana": ["dana#weg" if "dhaal" in af else "dana#kop"], "goudsmid/bal": ["bal" if "dhaal" in af else "bal#weg"]}
	if "streepje" in af: beelden_.merge({"goudsmid/losstreepje": ["niets"], "goudsmid/goudbord": ["goudbord#licht"]})
	if "op" in af: beelden_.merge({"goudsmid/hoopje": ["niets"], "goudsmid/gat": ["gat#open"]})
	if "kaartje" in af: beelden_["goudsmid/kaart"] = ["kaart"]
	if "wat" in af: beelden_["goudsmid/watbord"] = ["watbord#licht"]
	if "thuis" in af: beelden_["goudsmid/potje"] = ["potje"]
	Staat.gegevens["gebleven"] = {"hoofdstuk": 23, "tot": af[-1], "af": af, "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ([] if "bril" in af else ["spons"]), "thuis": Staat.BEGIN[24 if "dhaal" in af else 23]["thuis"], "beelden": beelden_, "dieren": hij}
	h.speel(23)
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

func test_terwijl_het_verhaal_op_dana_wacht() -> void:
	var h := await _bij(TOT_DANA)
	gelijk(_r._wacht["wat"], "dana", "het verhaal wacht op Dana")
	for q: Array in [["ding:lamp", ["hij_is_net_weg"], "lamp_flakkert"], ["ding:goudbord", ["die_slapen_nog"], "brom"], ["ding:lepels", [], "lepel_tinkt"], ["ding:kroontje", [], "kaartje_om"], ["ding:hoopje", [], "zand_op"], ["ding:belletjes", [], "belletjes"], ["ding:klok", [], "klok_tik"]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "dana", "na %s wacht het verhaal nog steeds op Dana" % q[0])
	await _eind(h)

## Noemt Stip Dana, dan telt haar hele sprong. Noemt de goudsmid de kaartjes, dan telt alles waar er een aan hangt.
func test_wat_er_genoemd_wordt_telt() -> void:
	for q: Array in [[TOT_DANA, ["dana"], "dana"], [TOT_HET_KAARTJE, ["kaart", "bal", "lepels", "knopen", "kroontje", "toeter"], "kaartje"]]:
		for ding: String in q[1]:
			var h := await _bij(q[0])
			_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
			for i in 600:
				await beelden()
				if q[2] in _r.stappen: break
			waar(q[2] in _r.stappen, "met een tik op %s gaat het verder: %s" % [ding, _r.stappen])
			await _eind(h)

## Na stap 5 zegt elk kaartje "haadhaa", en de goudsmid is het er af en toe mee eens. En het grote bord zegt dhahab.
func test_de_kaartjes_na_stap_5() -> void:
	var h := await _bij(TOT_DE_BRIL)
	gelijk(_r._wacht["wat"], "dier:goudsmid", "het verhaal wacht op de bril")
	_r._stil = -INF                                          # dit kind heeft de tijd: het verhaal gaat zolang niet vanzelf verder
	await _tik("ding:lepels")
	gelijk([stemmen.slice(0, 1), zei], [["ar/woord_haadhaa"], ["woord_haadhaa", "goudsmid_dit_dat_klopt"]], "haadhaa. Dit. Dat klopt.")
	_r._stil = -INF
	await _tik("ding:knopen")
	gelijk([stemmen, zei], [["ar/woord_haadhaa"], ["woord_haadhaa"]], "de tweede keer zegt alleen het kaartje het")
	_r._stil = -INF
	await _tik("ding:goudbord", 200)
	gelijk(bord, "dhahab", "het bord leest zichzelf voor")
	waar(_r.wereld.ding("losstreepje")["naam"] == "niets", "en het losse streepje komt niet terug")
	await _eind(h)

## Na stap 6: maadhaa? En hij kijkt blij om zich heen. Ook het bord uit twee helften zegt het.
func test_de_goudsmid_na_stap_6() -> void:
	var h := await _bij(TOT_HET_POTJE)
	gelijk(_r._wacht["wat"], "potje", "het verhaal wacht op het potje")
	_r._stil = -INF
	await _tik("dier:goudsmid")
	gelijk(zei, ["groet:goudsmid:maadhaa"], "maadhaa?")
	_r._stil = -INF
	await _tik("ding:watbord", 200)
	gelijk(bord, "maadhaa", "en het bord ook")
	await _eind(h)

## De drie belletjes: na stap 3 hangt Dhaal erbij. Een kind mag luiden zolang het verhaal op hem wacht.
func test_de_belletjes() -> void:
	var h := await _bij(TOT_HET_KAARTJE)
	waar(_r.bel().hangt(), "de belletjes hangen er")
	gelijk(_r.bel().spel.bellen.map(func(b: Dictionary) -> String: return b["letter"]), ["chaa", "djiem", "dhaal"], "met Chaa, Djiem en Dhaal")
	gelijk(_r.wereld.ding("belletjes")["naam"], "niets", "en er hangen er geen zes")
	for i in 3: _r.bel().spel.luid(i, i == 2, "kind")
	await beelden(60)
	gelijk(_r._wacht["wat"], "kaart", "het verhaal wacht gewoon door")
	await _eind(h)
