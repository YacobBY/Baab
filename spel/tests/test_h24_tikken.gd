# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 4 in docs/VERHAAL-5.md, in de bakkerij.

const TOT_DE_KIST := ["begin", "dhaal", "lekker", "strooien", "fff"]
const TOT_DE_SLURF := TOT_DE_KIST + ["kist", "pet"]
const TOT_HET_BORD := TOT_DE_SLURF + ["slurf", "faa"]
const TOT_DE_VLAG := TOT_HET_BORD + ["bord", "fie", "fiel", "moe", "slaapt", "vraag"]
var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var groot := ""                        ## en of er een tekenvlak of een bakplaat kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(24)
	var dieren := {"bakker": {"plek": "bakkerij", "staplek": "bakker"}}
	var beelden_ := {"bakkerij/bakplaat": ["bakplaat#0", false], "bakkerij/raambord": ["raambord#licht", false]}
	if "fiel" in af:
		dieren["nabil"] = {"plek": "bakkerij", "staplek": "nabil", "plaat": "nabil"}
		beelden_.merge({"bakkerij/bakplaat": ["niets", false], "bakkerij/rolbrood": ["rolbrood#rond", false], "bakkerij/kist": ["kist#toe", false], "bakkerij/kistbord": ["kistbord#heellicht", false]}, true)
	elif "kist" in af:
		dieren["nabil"] = {"plek": "bakkerij", "staplek": "nabil_kist", "plaat": "nabil@broodkist"}
		beelden_.merge({"bakkerij/kist": ["kist#open", false], "bakkerij/pet": ["pet", true]})
	Staat.gegevens["gebleven"] = {"hoofdstuk": 24, "tot": af[-1], "af": af, "plek": "bakkerij", "tas": Staat.BEGIN[24]["tas"], "thuis": Staat.BEGIN[25 if "faa" in af else 24]["thuis"], "dicht": {"bakker": []}, "beelden": beelden_, "dieren": dieren}
	h.speel(24)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	bord = ""
	groot = ""
	Geluid.begint.connect(_klinkt)
	var was := ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		if is_instance_valid(_r.groot): groot = "bakplaat"
		elif is_instance_valid(_r.vlak) and groot == "": groot = "vlak"
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

## Speelde het kind ergens mee, dan is het nu klaar.
func _vinkje() -> void:
	for v: Variant in [_r.groot, _r.vlak]: if is_instance_valid(v) and v.has_node("toeter_klaar"): v.get_node("toeter_klaar").pressed.emit()
	for i in 200:
		await beelden()
		if not _r.les() and _r._spreekt == "": break

func test_terwijl_de_kist_wipt() -> void:
	var h := await _bij(TOT_DE_KIST)
	gelijk(_r._wacht["wat"], "kist", "het verhaal wacht op de kist")
	await _tik("ding:raambord", 260)
	waar(bord == "ladhiedh", "het bordje leest zichzelf voor: %s" % bord)
	await _tik("ding:meelzak")
	waar(_klinkt_er("meel_pof"), "pof: %s" % [klonk])
	await _tik("ding:bakplaat")
	gelijk(groot, "bakplaat", "het kind mag weer strooien")
	await _vinkje()
	await _tik("ding:deeglap")
	gelijk(groot, "vlak", "en een letter in het deeg schrijven")
	await _vinkje()
	await _tik("ding:vlagbrood")
	gelijk([bord, groot], ["chajr", "vlak"], "het lichtje van het vlaggetje springt los")
	await _vinkje()
	gelijk([_r._wacht["wat"], _r.is_af("kist")], ["kist", false], "en het verhaal wacht nog steeds op de kist")
	await _eind(h)

## Een tik op alles wat ze noemde telt: de kist en het bord erop, en bij de slurf ook zijn kop en zijn pet.
func test_wat_ze_noemt_telt() -> void:
	for q: Array in [[TOT_DE_KIST, "ding:kist", "kist"], [TOT_DE_KIST, "ding:kistbord", "kist"], [TOT_DE_SLURF, "dier:nabil", "slurf"], [TOT_DE_SLURF, "ding:pet", "slurf"], [TOT_HET_BORD, "ding:kistbord", "bord"], [TOT_DE_VLAG, "ding:vlagbrood", "vlag"]]:
		var h := await _bij(q[0])
		_r.wereld.tik(_r.wereld.vlakken()[q[1]].get_center())
		for i in 600:
			await beelden()
			if q[2] in _r.stappen: break
		waar(q[2] in _r.stappen, "met een tik op %s begint %s: %s" % [q[1], q[2], _r.stappen])
		await _eind(h)

## Het halve bord mag voor zijn beurt ook: het bromt, en fluistert.
func test_het_halve_bord_te_vroeg() -> void:
	var h := await _bij(TOT_DE_SLURF)
	await _tik("ding:kistbord")
	gelijk(zei, ["fluister:fie:kistbord"], "het fluistert")
	waar(_klinkt_er("brom"), "en de eerste letter bromt: %s" % [klonk])
	gelijk(_r._wacht["wat"], "dier:nabil", "het verhaal wacht nog op de slurf")
	await _eind(h)

func test_taa_slaapt() -> void:
	var h := await _bij(TOT_DE_VLAG)
	await _tik("ding:rolbrood")
	gelijk(zei, ["ssst_hij_slaapt"], "hij slaapt")
	waar(_klinkt_er("marboeta_snurkt"), "en snurkt: %s" % [klonk])
	await _tik("ding:kistbord", 260)
	gelijk(bord, "fiel", "het bord van Nabil leest zichzelf voor")
	await _eind(h)

## Na de les van Faa mag de slurf op de bakplaat liggen, en na die van de opgerolde Taa het rondje.
func test_wat_er_op_de_bakplaat_mag() -> void:
	var h := await _bij(TOT_DE_KIST)
	waar(not "slurf" in Strooien.vormen() and not "rondje" in Strooien.vormen(), "eerst nog niet: %s" % [Strooien.vormen()])
	Staat.thuis("faa")
	Staat.schreef("marboeta", "gleuf")
	waar("slurf" in Strooien.vormen() and "rondje" in Strooien.vormen(), "en daarna wel: %s" % [Strooien.vormen()])
	await _eind(h)

## Bakt het kind eerst een andere letter, dan mag dat. Die komt ook voor het raam, en de bakker vraagt de hare nog eens.
func test_eerst_een_andere_letter() -> void:
	oor = "goed"
	var h := await _begin(2)
	h.speel(24)
	var vroeg := 0
	var was := ""
	var schreef := 0
	for i in 4000:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null: continue
		if r._spreekt == "bakker_er_mist_nog_een_brood" and was != r._spreekt: vroeg += 1
		was = r._spreekt
		if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r._stap == "dhaal":
			if schreef == 0:
				schreef = 1
				r.vlak.klaar.emit({"letter": "baa", "vorm": "los", "hulp": "pijlen", "keer": 1, "lijnen": Array(Schrijver.lees(Schrijver.bron()["baa_los"]))})
			else: _schrijf(r.vlak)
		if r.is_af("dhaal"): break
	gelijk([vroeg, Staat.gegevens["broden"].map(func(q: Dictionary) -> String: return q["wie"])], [2, ["baa", "dhaal"]], "de bakker vraagt het twee keer, en ze staan er allebei")
	await _eind(h)

## «Kijk eens op de tafel.» Daar ligt ook het deeg. Wie daarop tikt terwijl het verhaal op het brood met het vlaggetje wacht krijgt geen lege lap, maar het verhaal.
func test_het_deeg_als_het_verhaal_op_het_brood_wacht() -> void:
	var h := await _bij(TOT_DE_VLAG)
	gelijk(_r._wacht["wat"], "vlagbrood", "het verhaal wacht op het brood")
	await _tik("ding:deeglap", 260)
	waar(groot == "" and "stuk_ra" in zei + klonk, "het bord groeit: %s, %s" % [groot, zei])
	await _eind(h)
