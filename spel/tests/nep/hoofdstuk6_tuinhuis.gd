# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het tuinhuis in het nagemaakte hoofdstukje 6 (hoofdstuk6.gd): eerst overdag, dan in de nacht. Alles wat er in verhaal 2 op die plek voor het eerst komt.

const NIEUW: Array[String] = ["taa", "waaw", "daal", "jaa"]
const OP_ZEE := {"jaa": 0, "taa": 1, "daal": 2, "waaw": 3}
const OUD := {"noen": 4, "raa": 5, "alif": 6, "baa": 7}      ## die liggen al in de haven
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const Avondzon_ := "res://plekken/tuinhuis/avondzon.gd"
const Verre_ := "res://plekken/tuinhuis/verre_lantaarn.gd"

var r: Regie
var stad: Stadslichtjes
var lantaarns := {}

func taken() -> Array: return [
	r.taak("punt", "tuinhuis", "tik:punt", _punt, ["hint_groene_muur", "hint_schuine_punt"]).na("boom"),
	r.taak("huis", "tuinhuis", "tik:huisbord", _huis, ["hint_tik_op_het_ding"]).na("punt"),
	r.taak("noera", "tuinhuis", ["dier:noera", "tik:noerabord"], _noera, ["hint_noera_weet_het", "hint_tik_op_de_gele_strik"]).na("huis"),
	r.taak("hand", "tuinhuis", "dier:yara", _hand, ["hint_bij_de_zusjes", "hint_bij_yaras_hand"]).na("noera"),
	r.taak("wijzer", "tuinhuis", "tik:wegwijzer", _wijzer, ["hint_tik_op_het_ding"]).na("hand"),
	r.taak("yara", "tuinhuis", "dier:yara", _yara, ["hint_yara_weet_het", "hint_tik_op_de_blauwe_strik"]).na("wijzer"),
	r.taak("post", "tuinhuis", "tik:brievenbus", _post, ["hint_brievenbus"]).na("yara"),
	r.taak("zon", "tuinhuis", "vanzelf", _zon).na("post"),
	r.taak("nacht", "tuinhuis", "vanzelf", _nacht).na("zon"),
	r.taak("lantaarn", "tuinhuis", "tik:lantaarn", _lantaarn, ["hint_bij_de_lantaarn"]).na("nacht"),
	r.taak("lucht", "tuinhuis", "vanzelf", _lucht).na("lantaarn"),
	r.taak("bankje", "tuinhuis", POTTEN.map(func(p: String) -> String: return "tik:" + p), _bankje, ["hint_bij_het_bankje", "hint_drie_potten"]).na("lucht"),
	r.taak("briefje", "tuinhuis", "tas:briefje", _briefje, ["hint_op_je_tas", "hint_daar_gloeit_iets"]).na("bankje").gloeit(),
]

# ------------------------------------------------------------------ hoe het erbij staat

func plek() -> void:
	if r.is_af("punt"): _zet_borden()
	if r.is_af("hand"): _zet_paal()
	if r.is_af("bankje"): r.eigen_bord("bankje", "bankje")
	if r.avond: _in_het_donker()

## Letters liggen boven alles op de plek. Hangt de klimop er nog, dan staan ze dus nog niet op de borden: anders staan ze op de blaadjes.
func _zet_borden() -> void:
	r.opschrift("huis", "daar", "alles" if r.is_af("huis") else "zelf")
	r.opschrift("noera", "noeraa", "alles" if r.is_af("noera") else "zelf")
	if r.is_af("noera"): r.opschrift("yara", "jaaraa", "alles" if r.is_af("yara") else [2, 3])

func _zet_paal() -> void:
	for d: String in ["wegwijzer", "brievenbus"]:
		r.beeld(d, d + ("#0" if d == "wegwijzer" else "#dicht"))
		r.beeld(d + "bord", d + "bord")
	r.opschrift("wegwijzer", "jad", "alles" if r.is_af("wijzer") else [1])
	r.opschrift("brievenbus", "baried", "alles" if r.is_af("post") else [], [] if r.is_af("post") else [1])

func _in_het_donker() -> void:
	Geluid.sfeer("nacht")
	r.beeld("lantaarnbord", "lantaarnbord")
	r.beeld("lantaarn", "lantaarn#aan" if r.is_af("lantaarn") else "lantaarn#uit", r.is_af("lantaarn"))
	r.opschrift("lantaarn", "noer", "alles" if r.is_af("lantaarn") else [0, 2])
	if not r.is_af("lucht"): Geluid.lus("vuurtje")
	r.beeld("kring", "kring#as" if r.is_af("lucht") else "kring#vuur", not r.is_af("lucht"))
	stad = Stadslichtjes.maak(r.wereld, r.kade)
	var thuis: Array = OUD.keys() + NIEUW.filter(func(l: String) -> bool: return r.is_af("lucht_" + l))
	stad.zijn_aan(thuis)
	lantaarns.clear()
	for l: String in thuis:
		r.reis.haven.binnen["tuinhuis/" + l] = {"nr": OUD.get(l, OP_ZEE.get(l)), "lading": "nacht"}
		r.zet_bootje(l, "nacht", OUD.get(l, OP_ZEE.get(l)), false)
	for l in NIEUW: if not l in thuis and ResourceLoader.exists(Verre_): lantaarns[l] = load(Verre_).maak(r.wereld, r.kade["boot"]["ver"][OP_ZEE[l]])

# ------------------------------------------------------------------ overdag

func _punt() -> void:
	await r.verschijn("daal", "punt")
	await r.zeg("hij_heet_daal")
	await r.nazeggen("daal")
	await r.naar_het_vlak()
	if (await r.schrijf("daal", "los", "gleuf", ["daal_daalt"])).is_empty(): return
	r.glas_thee()
	await r.meeroepen("daal")
	await r.thuis("daal")
	r.toon_ding("punt", false)
	for i in 3:
		r.beeld("klimop", "klimop#valt%d" % i)
		await r.pauze(0.14)
	r.toon_ding("klimop", false)
	_zet_borden()

func _huis() -> void:
	await r.fluister("daar", "huisbord")
	if not await r.schrijf_bord("daar", {"hulp": ["pijlen", "hoofd", "hoofd"], "streepje": "hoofd", "zinnen": [["raa_zakt_daal_niet"], [], []]}): return
	if await r.lees("daar", false) == "": return
	await r.zeg("niet_daar_een_huis")
	r.sluit_bord()
	r.wakker("huis")
	await _uit_het_raam()

## De zusjes hangen uit het raam: drie losse koppen, en toch gaan hun monden.
func _uit_het_raam() -> void:
	if r.gestopt: return                                     # het kind is weg: dan is er ook geen r.wereld meer
	r.weg("zusjes")
	r.beeld("luiken", "luiken#open")
	var koppen := Kijkgat.los(r.wereld, "zusjes/raam#0", r.kade["ramen"]["zusjes"])
	r.laat_praten("zusjes", func(ja: bool) -> void: if is_instance_valid(koppen): koppen.wissel("zusjes/raam_praat" if ja else "zusjes/raam#0"))
	await r.groet("zusjes", "marhaban")
	r.laat_praten("zusjes")
	if is_instance_valid(koppen): koppen.queue_free()
	r.beeld("luiken", "luiken#dicht")
	r.zet("zusjes", "tuinhuis/huis")

func _noera() -> void:
	await r.fluister("noeraa", "noera")
	if not await r.schrijf_bord("noeraa", {"wie": ["kind", "kind", "tas", "tas"], "hulp": "hoofd"}): return
	if await r.lees("noeraa", false) == "": return
	r.sluit_bord()
	r.wakker("noera")
	r.opschrift("yara", "jaaraa", [2, 3])
	await r.groet("noera", "anaa_noeraa")
	r.houding("zusjes", "zit")

func _hand() -> void:
	r.houding("zusjes", "")
	await r.groet("yara", "anaa_jaaraa")
	if r.gestopt: return
	var hand := Kijkgat.los(r.wereld, "yara/hand#0", r.kade["hand"]["wie"])
	hand.z_index = 4040
	await r.verschijn("jaa", "hand", true)
	await r.zeg("hij_heet_jaa")
	await r.nazeggen("jaa")
	await r.naar_het_vlak()
	if is_instance_valid(hand): hand.queue_free()
	if (await r.schrijf("jaa", "los", "gleuf", ["een_bocht_en_een_kom"], ["en_zijn_jojos"])).is_empty(): return
	await r.thuis("jaa")
	_zet_paal()

func _wijzer() -> void:
	if not await r.stap_in_het_woord("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"], ["jaa_geeft_daal_een_hand"]]}): return
	if await r.lees("jad", false) == "": return
	await r.zeg("jad_een_hand")
	r.sluit_bord()
	r.wakker("wegwijzer")

func _yara() -> void:
	await r.fluister("jaaraa", "yara")
	if not await r.schrijf_bord("jaaraa", {"wie": ["kind", "kind", "er", "er"], "erbij": "taa", "hulp": "pijlen", "zinnen": [["taa_en_jaa_even_smal"], [], [], []]}): return
	if await r.lees("jaaraa", false) == "": return
	r.sluit_bord()
	r.wakker("yara")

func _post() -> void:
	await r.wek(["baa", "raa", "daal"])
	await r.wek_op("brievenbus", [2])
	r.toeter("raa", false, "istreepje")
	if not await r.toeter_streepje("pijlen", ["er_mist_nog_een_streepje"]): return
	await r.zeg("boven_ra_onder_ri")
	if not await r.toeter_lang("pijlen", ["nu_lang_jaa_erachter"]): return
	r.toeter_weg()
	if not await r.schrijf_bord("baried", {"wie": ["er", "teken", "er", "er"], "streepje": "pijlen"}): return
	if await r.lees("baried", false) == "": return
	await r.zeg("baried_dat_is_post")
	r.sluit_bord()
	r.wakker("brievenbus")

func _zon() -> void:
	if not ResourceLoader.exists(Avondzon_): return
	load(Avondzon_).zet(r.wereld, 0.4)
	await load(Avondzon_).zakt(r.wereld, 1.5)

# ------------------------------------------------------------------ in de nacht

## Het wordt donker: dezelfde plek, opnieuw in beeld. (In het verhaal is dat een nieuw hoofdstukje.)
func _nacht() -> void:
	r.avond = true
	await r.reis.ga("tuinhuis")

func _lantaarn() -> void:
	var dit := {"ook": {"alif": "naar"}, "hulp": "hoofd", "zinnen": ["vuur_of_licht"], "plaatjes": {"waaw": "lantaarn", "alif": "vlam"}, "anders": "bord_wacht_op_vuur_of_licht"}
	var wie := await r.vul_het_gat("noer", 1, dit)
	if wie == "alif": wie = await r.vul_het_gat("noer", 1, dit.merged({"rand": "alif", "zinnen": ["en_nu_nog_licht"]}, true))
	elif wie != "":
		await r.wissel_letter("naar", 1)
		await r.wissel_letter("noer", 1)
	if wie == "": return
	if await r.lees("noer", false) == "": return
	await r.zeg("noer_dat_is_licht")
	r.sluit_bord()
	r.wakker("lantaarn")
	r.beeld("lantaarn", "lantaarn#aan", true)

func _lucht() -> void:
	var over: Array = NIEUW.filter(func(l: String) -> bool: return not r.is_af("lucht_" + l))
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.schrijf_een_van(over, "hoofd", "lucht", ["op_zee_nog_donker"] if over.size() == NIEUW.size() else [])
		if l == "": return
		over.erase(l)
		await r.samen([stad.gaat_aan.bind(l), func() -> void:
			await r.pauze(0.7)
			r.sluit_vlak()])
		await r.meeroepen(l)
		if r.gestopt: return
		if is_instance_valid(lantaarns.get(l)): lantaarns[l].queue_free()
		r.zet_bootje(l, "nacht", OP_ZEE[l], false)
		await r.vaart_binnen(l, OP_ZEE[l])
		r.af("lucht_" + l)
	if r.gestopt: return
	await r.zeg("acht_bootjes_binnen")
	Geluid.lus("")
	r.hoor("vuur_uit")
	r.beeld("kring", "kring#as")
	for p in POTTEN: r.beeld(p, p)
	r.beeld("bankje", "bankje")
	r.beeld("bankjebord", "bankjebord")

func _bankje() -> void:
	var pot := r.wachten._op.get_slice(":", 1) if r.wachten._op != "" else POTTEN[0]
	var kleur := EigenBord.pot(maxi(1, int(pot.get_slice("_", 1))))
	if not await r.schrijf_bord("banaat", {"kwast": kleur, "eigen": "bankje", "plaatje": "meisjes", "hulp": ["pijlen", "pijlen", "hoofd", "hoofd"], "streepje": "hoofd"}): return
	if await r.lees("banaat", false) == "": return
	r.sluit_bord()
	r.eigen_bord("bankje", "bankje")
	for p in POTTEN: r.toon_ding(p, false)

func _briefje() -> void:
	r.ruil("briefje", "briefje_waaw")
	await r.zeg("er_is_er_een_wakker")
