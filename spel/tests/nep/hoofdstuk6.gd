# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 6. Het is geen verhaal: het roept alles wat er voor verhaal 2 bij kwam een keer aan (docs/BOUW.md), op de echte plekken, met weinig zinnen. Loopt een
## kind hierdoorheen, dan passen de stukken in elkaar. En wie een hoofdstukje schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep6 6   &&   node gereedschap/spel/speel.mjs tmp/uit-nep6 --hoofdstuk 6
## Elke taak is een stuk van de lijst. Het gaat van de kade over de heuvel en de tuin naar het tuinhuis, eerst bij dag en dan bij nacht.

const Tuinplekken := preload("tuinplekken.gd")
const Tuin2 := preload("hoofdstuk6_tuinhuis.gd")
const LIGT := {"alif": 0, "baa": 1, "raa": 2, "noen": 3}      ## zo liggen ze op de kade: van rechts naar links is dat geen woord
const LADING := {"noen": "zusjes", "raa": "bankje"}

var r: Regie
var huis: RefCounted                   ## het tuinhuis: een eigen bestand, anders wordt dit te lang

func speel(regie: Regie) -> void:
	r = regie
	huis = Tuin2.new()
	huis.r = r
	r.avond = r.is_af("nacht")
	r.plekken = {"kade": _kade, "heuvel": _heuvel, "tuin": _tuin}
	if Tuinplekken.is_er("tuinhuis"): r.plekken["tuinhuis"] = huis.plek
	if r.van_voren():
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		r.beeld("kade/poort", "poort#open")
		r.beeld("kade/schildpad", "niets")
		r.beeld("kade/schildpad_lager", "schildpad_lager", true)
		r.sluit("heuvel", "eerst_de_zusjes")
		r.sluit("tuin", "dicht_eerst_het_bord")
		r.sluit("tuinhuis", "nog_niet_klaar")
	await r.begin("kade")
	await r.taken([
		r.taak("bootjes", "kade", "vanzelf", _bootjes),
		r.taak("rana", "heuvel", "vanzelf", _rana).na("bootjes"),
		r.taak("raam", "heuvel", "tik:kasraam", _raam, ["hint_bij_de_tuinmuur", "hint_witte_raam"]).na("rana"),
		r.taak("tak", "heuvel", "tik:tak", _tak, ["hint_bij_de_tuinmuur", "hint_tak_met_bessen"]).na("rana"),
		r.taak("toeter", "heuvel", "tik:toeter", _toeter, ["hint_tik_op_het_ding"]).na(["raam", "tak"]),
		r.taak("deur", "heuvel", "tik:tuindeur", _deur, ["hint_het_ding_weet_het", "hint_groene_deur"]).na("toeter").zegt("nu_de_deur"),
		r.taak("planten", "tuin", "tik:stok_1", _planten, ["hint_bij_de_tuinmuur"]).na("deur"),
		r.taak("ruilen", "tuin", "tik:bloembed", _ruilen, ["hint_bloemen_weten_het", "hint_tik_op_de_bloemen"]).na("planten"),
		r.taak("slaap", "tuin", "tik:kruiwagen", _slaap, ["hint_tik_op_het_ding"]).na("ruilen"),
		r.taak("boom", "tuin", "tik:moerbeiboom", _boom, ["hint_kijk_grote_boom", "hint_grote_boom"]).na("slaap"),
	] + (huis.taken() if Tuinplekken.is_er("tuinhuis") else []))
	await r.slot()

# ------------------------------------------------------------------ de kade

func _kade() -> void:
	r.toon_ding("pet", false)
	r.geen_grapje("poort")
	r.opschrift("poort", "baab", "alles")
	for l: String in LIGT:
		if not LADING.has(l): r.reis.haven.binnen["kade/" + l] = {"nr": LIGT[l], "lading": "leeg"}
		r.zet_bootje(l, LADING.get(l, "leeg"), LIGT[l], false)

func _bootjes() -> void:
	await r.zeg("zie_je_die_bootjes")
	var over: Array = LADING.keys().filter(func(l: String) -> bool: return not r.is_af("boot_" + l))
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.roep_bootjes(over)
		if l == "": return
		over.erase(l)
		var b: Bootje = await r.vaart_binnen(l, LIGT[l])
		r.zoom("")
		if r.gestopt or not is_instance_valid(b): return
		if l == "raa": await r.uitladen(b, "bankje")
		else: await _aan_wal(b)
		r.af("boot_" + l)
	if r.gestopt: return
	await r.groet("zusjes", "hajjaa")
	r.open("heuvel")
	await r.loopt("zusjes", "heuvel")
	r.zet("zusjes", "heuvel/muur")
	r.zet("rana", "heuvel/rana_karretje")

func _aan_wal(b: Bootje) -> void:
	await r.springt("zusjes", b.dek(), "kade")
	if r.gestopt or not is_instance_valid(b): return
	b.lading = "koffer"
	await r.groet("zusjes", "marhaban")
	await r.zeg(["noera_ik_ben_noera", "yara_ik_ben_yara", "yara_onze_koffer"])
	await r.uitladen(b)

# ------------------------------------------------------------------ de heuvel

func _heuvel() -> void:
	r.opschrift("tuindeur", "toet", "alles" if r.is_af("deur") else "zelf")
	if r.is_af("raam"): r.grapjes["kasraam"] = r.veeg_vrij
	if r.is_af("toeter"): r.grapjes["toeter"] = r.toeter_vrij

func _rana() -> void:
	await r.springt("rana", "karretje", "rana_muur")
	await r.groet("rana", "anaa_hoenaa")
	await r.zeg(["rana_een_tuin", "er_is_iemand_thuis"])

func _raam() -> void:
	if not await r.veeg("taa", {"beeld": "ruit/theeblad", "zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]}): return
	await r.zeg("hij_heet_taa")
	await r.nazeggen("taa")
	await r.ruit_poot()
	await r.thuis("taa")
	r.grapjes["kasraam"] = r.veeg_vrij

func _tak() -> void:
	await r.verschijn("waaw", "tak")
	r.beeld("tak", "tak#zonder")                             # nu is hij eruit
	await r.zeg("hij_heet_waaw")
	await r.nazeggen("waaw")
	await r.naar_het_vlak()
	if (await r.schrijf("waaw", "los", "gleuf", ["eerst_zijn_dikke_kop"])).is_empty(): return
	r.glas_thee()
	await r.meeroepen("waaw")
	await r.thuis("waaw")

func _toeter() -> void:
	r.toeter("baa", false, "krul")
	await r.toeter_pfff()
	await r.kleintje("tak", r.toeter_in_beeld(), true)
	if not await r.toeter_streepje("gleuf", ["kleintje_krult_zich_op"]): return
	await r.zeg("boe_kort")
	if not await r.toeter_lang(): return
	await r.zeg("waaw_maakt_lang")
	r.toeter_weg()
	r.grapjes["toeter"] = r.toeter_vrij

func _deur() -> void:
	r.sluit("tuin", [])                                      # nu fluistert ze: dan zegt een tik niet meer dat ze dicht is
	await r.fluister("toet", "tuindeur")
	if not await r.schrijf_bord("toet", {"wie": ["tas", "kind", "kind"], "hulp": "pijlen", "zinnen": [[], ["waaw_geen_hand"], []]}): return
	if await r.lees("toet", false) == "": return
	await r.zeg("toet_moerbeien")
	r.sluit_bord()
	r.wakker("tuindeur")
	r.beeld("tuindeur", "tuindeur#open")
	r.zet("tuinman", "tuinman", {"plaat": "tuinman@thee"})
	await r.groet("tuinman", "ahlan_wasahlan")
	r.open("tuin")
	await r.samen([r.loopt.bind("rana", "tuin"), r.loopt.bind("zusjes", "tuin")])
	r.zet("tuinman", "tuin/tuinman_strook", {"plaat": "tuinman@gieter"})

# ------------------------------------------------------------------ de tuin

func _tuin() -> void:
	r.zet_planten()
	if r.is_af("ruilen"): r.opschrift("bloembed", "nabaat", "alles")
	else: r.opschrift("bloembed", "banaat", [3] if r.is_af("planten") else [])
	r.opschrift("boom", "toet", "alles" if r.is_af("boom") else "zelf")
	if r.is_af("planten"): r.grapjes["stok_los"] = r.groei_vrij.bind("los")
	if r.is_af("ruilen"): r.grapjes["bloembed"] = r.ruil_lichtjes.bind("nabaat", "banaat", {"vrij": true})

func _planten() -> void:
	if await r.groei("1", "noen", "hoofd", {"zinnen": ["schrijf_er_een_letter_op"], "giet": "tuinman", "voor": _lege_gieter}) == "": return
	if await r.groei("3", "taa", "hoofd", {"giet": "tuinman"}) == "": return
	await r.wek_op("bloembed", [3])
	await r.kleintje("plant_3", "hekje")
	r.grapjes["stok_los"] = r.groei_vrij.bind("los")

func _lege_gieter() -> void:
	await r.zeg("tuinman_gieter_is_leeg")
	await r.tik("regenton", ["hint_regenton"])
	r.hoor("plons")

func _ruilen() -> void:
	var zei := func(_keer: int) -> void: await r.zeg("tuinman_meisjes_geen_water")
	if await r.ruil_lichtjes("nabaat", "banaat", {"zinnen": ["een_boven_een_onder"], "zeg": zei, "helpt": "noen"}) < 0: return
	if await r.lees("nabaat", false) == "": return
	await r.zeg("nabaat_dat_zijn_planten")
	r.sluit_bord()
	r.opschrift("bloembed", "nabaat", "alles")
	r.nat_scherm(2.0)
	r.beeld("bloembed", "bloembed#fris")
	r.zet("zusjes", "bed")
	r.druipt("zusjes", 3.0)
	await r.zeg("yara_allemaal_even_nat")
	r.houding("zusjes", "schud")
	await r.toon("bloemblad", r.kade["valt"]["bloemblad"])
	r.houding("zusjes", "")
	await r.groet("zusjes", "sjoekran")

## Zo begint hoofdstukje 8: ook wie hoofdstukje 7 oversloeg vindt alle vier de planten, en ze slapen tot het kind ze roept.
func _slaap() -> void:
	r.weg("zusjes")
	r.zet_planten({"standaard": true, "slaapt": true})
	await r.zeg("roep_je_planten_wakker")
	await r.wek(["noen", "baa"])
	for l: String in ["taa", "waaw"]: await r.maak_wakker(l)
	r.zet("zusjes", "boom")

func _boom() -> void:
	var dit := {"wie": ["kind", "tas", "tas"], "hulp": "hoofd", "streepje": "pijlen", "na": func(i: int) -> void: r.beeld("moerbeiboom", "moerbeiboom#%d" % (i + 1))}
	if not await r.schrijf_bord("toet", dit): return
	if await r.lees("toet", false) == "": return
	r.sluit_bord()
	r.wakker("boom")
	r.beeld("moerbeiboom", "moerbeiboom#vol")
	r.beeld("klimop", "klimop#paadje")
	r.open("tuinhuis")
	r.weg("zusjes")
	r.zet("zusjes", "tuinhuis/huis")

# ------------------------------------------------------------------ klaarzetten

static func vooruit() -> Array[Callable]:
	var hier: Array = ["kade", "heuvel", "tuin", "tuinhuis"].filter(Tuinplekken.is_er)
	var uit := Reis.vooruit(hier, ["nabil", "noera", "yara", "rana", "tuinman"])
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["toet", "banaat", "toeter"]))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:taa", "planten:noen,baa,taa,waaw", "ruil:nabaat:banaat", "gat:noer:naar", "stap:jad"]))
	return uit
