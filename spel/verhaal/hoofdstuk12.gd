# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 12. Sst: Laam en het rondje. Wat er gebeurt staat in docs/VERHAAL-3.md, bij hoofdstukje 2; elke taak hieronder is (een stuk van) een stap daaruit, en na elke taak kan een kind
## stoppen. Het speelt helemaal in de leeszaal. Het grapje waar het om draait: de leeuw fluistert, en alles om hem heen maakt lawaai. Tot hij slaapt: dan is hij het zelf.
## Op vijf plekken wacht het verhaal op een tik die nergens voor hoeft (LOKT, en r.lok bij de trommel): doet het kind niets, dan gaat het daar na een paar tellen vanzelf.

const LAAM := "laam"
const NOER: Array[String] = ["noen", "waaw", "raa"]
const TROMMEL := "koektrommel"
const VOOR_WIE_WEG_WIL := "nog_niet_klaar"
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder.
const LOKT := {"nacht": [1.6, 6.0], "briefje": [3.4, 6.5], "deksel": [1.8, 9.0]}
const SNURKT_S := 4.4                  ## s: van snurk tot snurk
const TEVEEL := 2                      ## zoveel andere letters mag het kind eerst op het leitje zetten. Daarna komen ze alleen nog dag zeggen, en wacht het leitje op Laam

## Kunstpixels van de leeszaal.
const BOEK := Vector2(164, 226)
const LAMPEN := Vector2(128, 104)
const NACHTBORD := Vector2(164, 118)
const LAARZEN: Array[Vector2i] = [Vector2i(15, 16), Vector2i(95, 16), Vector2i(141, 16), Vector2i(243, 16), Vector2i(53, 46), Vector2i(169, 46), Vector2i(233, 46), Vector2i(11, 76), Vector2i(53, 76), Vector2i(97, 76), Vector2i(97, 106)]
const LAARS := Vector2i(19, 27)        ## links boven en zo groot: de boekensteunen in de kast (de dingen heten nog laarzen), behalve die ene die Laam is, en een achter de ladder
const JIJ_OPZIJ := Vector2(166, 318)    ## hier sta je als Rana bij de trommel komt: op je gewone plek sta je voor haar neus
const LAAM_Y := 142.0                  ## hier zweeft Laam, naast de kop van de leeuw ...
const BOVEN_LAAM := 62.0               ## ... en minstens zo ver onder de bovenrand van het beeld: op een tablet ligt de plek hoger, en dan stak hij er met zijn ogen uit
const TROMMEL_PX := Vector2(100, 200)
const DEUR := Vector2(246, 200)
const HOORN := Vector2(214, 240)
## Van dichtbij: [keer, x in het midden, en hoeveel er boven uit beeld schuift], op een telefoon en op een tablet. De leeuw, de trommel, en wie er een koekje wil. Op een tablet is het zo al groot.
const BIJ_DE_TROMMEL := [[1.5, 100.0, 132.0], [1.0, 135.0, 0.0]]

var r: Regie
var _snurk_s := 0.0                    ## over zoveel tellen snurkt hij weer
var _sok_eruit := false                ## het kind trok de sok uit de toeter: de volgende keer stoot hij weer hard

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"leeszaal": _zaal}
	if r.van_voren():
		r.sluit("grotetrap", VOOR_WIE_WEG_WIL)
		r.zet("leeuw", "leeszaal/leeuw_balie")
	await r.begin("leeszaal")
	var kar := ["tik:toeter", "tik:leitje", "tik:karretje", "dier:rana"]
	await r.taken([
		r.taak("boek", "leeszaal", "vanzelf", _boek),
		r.taak("licht", "leeszaal", "vanzelf", _licht).na("boek"),
		r.taak("kasten", "leeszaal", "vanzelf", _kasten).na("licht"),
		r.taak("laars", "leeszaal", "tik:laars", _laars, ["hint_bij_de_boeken", "hint_een_lange_steun"]).na("kasten").zegt("overal_houten_steunen").gloeit(),
		r.taak("rana", "leeszaal", "vanzelf", _rana_komt).na("laars"),
		r.taak("toeter", "leeszaal", kar, _toeter, ["hint_bij_de_deur", "hint_koperen_hoorn"]).na("rana").zegt("rana_ik_heb_de_toeter_mee"),
		r.taak("rondje", "leeszaal", "vanzelf", _rondje).na("toeter"),
		r.taak("leeg", "leeszaal", "vanzelf", _leeg).na("rondje"),
		r.taak("trommel", "leeszaal", "tik:" + TROMMEL, _trommel, ["hint_het_ding_weet_het", "hint_tik_op_de_trommel"]).na("leeg").zegt("dan_zetten_we_er_iets_op"),
		r.taak("koekjes", "leeszaal", "vanzelf", _koekjes).na("trommel"),
		r.taak("bord", "leeszaal", "vanzelf", _bord).na("koekjes"),
		r.taak("nacht", "leeszaal", ["tik:gordijn", "tik:nachtbord"], _nacht).na("bord").zegt("lajl_dat_is_nacht").gloeit().anders_vanzelf(),
		r.taak("briefje", "leeszaal", "dier:leeuw", _briefje).na("nacht").zegt("en_ons_briefje_dan").anders_vanzelf(),
		r.taak("deksel", "leeszaal", "tik:" + TROMMEL, _deksel).na("briefje").zegt("rana_de_haan_op_de_markt").gloeit().anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek

func _zaal() -> void:
	Zaallicht.zet(r.wereld, "aan" if r.is_af("licht") and not r.is_af("nacht") else "donker")
	_balie()
	if not r.is_af("boek"): r.opschrift("boek", "kitaab", "alles")      # daarna ligt het open, en zie je zijn etiket niet
	if not r.is_af("deksel"): r.opschrift("trommel", "laa", "alles" if r.is_af("trommel") else "zelf")
	r.opschrift("gordijn", "lajl", "alles" if r.is_af("bord") else [0, 2] if r.is_af("laars") else [])
	_sok_eruit = false
	if r.is_af("rondje"): r.beeld("sok", "sok#in")
	_meer_om_op_te_tikken()
	_grapjes()
	_blijf_staan(JIJ_OPZIJ if r.is_af("rondje") else Platen.op_plek(r.wereld.plek, r.wereld.staplek("speler").x, r.wereld.staplek("speler").y))
	_dier("speler").zet_neer(Platen.van_plek(r.wereld.plek, JIJ_OPZIJ) if r.is_af("rondje") else r.wereld.staplek("speler"))
	_lokt()

## Het bord van de leeuw. Noen wordt hier al wakker voor het kind het rondje kent: tot dan staat hij er zonder. Schreef het er zelf een, dan hebben ook deze twee hun rondje.
func _balie() -> void: r.opschrift("balie", "man_anta", [], [] if r.is_af("rondje") else [1, 3])

## Waar het kind op kan tikken als het verhaal op hem wacht.
func _grapjes() -> void:
	r.grapjes = {"ladder": _ladder, "baliebord": _slapen_nog, TROMMEL: ["koekjes_een_kruimel"]}
	for i in LAARZEN.size(): r.grapjes["laars_%d" % i] = _laarzen
	if r.is_af("licht"): r.grapjes["boek"] = r.boek_vrij.bind("boek", r.is_af("nacht"))
	if r.is_af("trommel"): r.grapjes[TROMMEL] = _trommel_zegt
	if r.is_af("bord"): r.grapjes["nachtbord"] = r.lees_bord.bind("lajl")
	else: r.grapjes["nachtbord"] = _slapen_nog
	if r.is_af("rondje"):
		for ding: String in ["toeter", "leitje"]: r.grapjes[ding] = _toeter_vrij
		r.grapjes["sok"] = _sok_schiet_eruit
	if r.is_af("nacht"):
		r.grapjes["leeuw"] = _een_oog
		r.grapjes["gordijn"] = _streep_zon

## In plek.json is alleen de boekensteun aan te tikken die Laam wordt, en daar wacht het verhaal zelf op. Alle andere mogen ook; en het leitje, als de toeter van het kind is.
func _meer_om_op_te_tikken() -> void:
	var erbij: Array = [{"id": "leitje", "ding": "leitje", "vlak": [196, 278, 26, 26], "geluid": "tik", "doet": []}]
	for i in LAARZEN.size(): erbij.append({"id": "laars_%d" % i, "ding": "laarzen", "vlak": [LAARZEN[i].x, LAARZEN[i].y, LAARS.x, LAARS.y], "geluid": "klop", "doet": []})
	r.wereld.plek = r.wereld.plek.merged({"grapjes": r.wereld.plek["grapjes"] + erbij}, true)

## De zaal is klein, en je staat overal al bij. Liep je naar elk ding toe waar het kind op tikt, dan stond Stip steeds half achter jou, of voor de neus van Rana.
func _blijf_staan(px: Vector2) -> void:
	if not r.op_plek(): return                               # het kind liep net weg
	var w := r.wereld
	var hier := Platen.van_plek(w.plek, px)
	for ding: String in w.dingen(): w.sta_bij(ding, hier)
	var bij: Dictionary = w.plek.get("bij", {}).duplicate()
	for waar: String in ["leeuw_balie", "leeuw_boek", "rana_kar", "rana_trommel"]: bij[waar] = [hier.x, hier.y]
	w.plek = w.plek.merged({"bij": bij}, true)

## Jij gaat hier staan (kunstpixels), en Stip weer links. Stond ze ergens anders om iets aan te wijzen, dan komt ze terug.
func _op_je_plek(px: Vector2) -> void:
	_blijf_staan(px)
	_ga("speler", px)
	if _dier("maatje") != null: _ga("maatje", Platen.op_plek(r.wereld.plek, r.wereld.staplek("maatje").x, r.wereld.staplek("maatje").y))

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null and not _dier(wie).loopt(): _dier(wie).doe(wat, ms)

## Is het kind nog op deze plek? Het kan intussen weggelopen zijn. (Zonder soort erbij: wat weg is heeft er geen meer.)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w

## Zij kijken hierheen (kunstpixels), ook als dat achter hen is; zonder namen erbij kijkt iedereen.
func _kijk(px: Vector2, wie: Array = []) -> void:
	if r.op_plek(): for id: String in r.wereld.dieren(): if (wie.is_empty() or id in wie) and not _dier(id).loopt(): _dier(id).kijk_naar(px, true)

## Naar een stuk van de zaal waar geen `zoom` voor is in leeszaal.json.
func _van_dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var q: Array = waar[1 if r.wereld.ruim() else 0]
	r.wereld.van_dichtbij(q[0], q[1], q[2])

## Naar dit punt (kunstpixels), en daar kijkt hij weer naar het kind.
func _ga(id: String, waar: Vector2) -> void:
	var w := r.wereld
	if _dier(id) != null and await w.loop(id, Platen.van_plek(w.plek, waar)) and _hier(w): r.naar_ons(id)

## Hij doet iets, en zegt dit intussen: de leeuw wijst, of houdt een teen voor zijn lippen. Daarna staat hij weer gewoon.
func _zegt_zo(wie: String, zo: String, zin: Variant, kant := -1) -> void:
	var d := _dier(wie)
	if d != null:
		if kant >= 0: d.draai(kant)
		d.houding = zo
	await r.zeg(zin)
	if is_instance_valid(d) and d.houding == zo: d.houding = ""

# ------------------------------------------------------------------ waar je op kunt tikken

func _kan_nu() -> bool: return r.op_plek() and r.wachten.wacht_nu and not r.les()

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

func _ladder() -> void:
	r._zei_bij.erase("ladder")
	if _kan_nu(): await Zaaldingen.ladder(r)

## Een boekensteun: ze wippen allemaal op. En dan de leeuw: tegen de steunen, niet tegen het kind. (Slaapt hij, dan zegt hij niets.)
func _laarzen() -> void:
	for i in LAARZEN.size(): r._zei_bij.erase("laars_%d" % i)
	if not _kan_nu(): return
	await Zaaldingen.laarzen_wippen(r)
	if _kan_nu() and not r.is_af("nacht"): r.tussendoor(["leeuw_sst"])

## Hij slaapt, met een oog. En hij snurkt gewoon door.
func _een_oog() -> void:
	r._zei_bij.erase("leeuw")
	var d := _dier("leeuw")
	if d == null or not _kan_nu(): return
	_snurk()
	d.houding = "slaapt_oog"
	await r.pauze(1.1)
	if is_instance_valid(d) and d.houding == "slaapt_oog": d.houding = "slaapt"

func _streep_zon() -> void:
	r._zei_bij.erase("gordijn")
	if not _kan_nu(): return
	await Zaaldingen.kier(r)
	if _kan_nu(): r.tussendoor(["rana_dus_het_blijft_dicht"])

# ------------------------------------------------------------------ waar je op wilt tikken

## Wacht het verhaal op een tik die nergens voor hoeft, dan gebeurt er af en toe iets waar je op wilt tikken; en doet het kind niets, dan gaat het verhaal er vanzelf overheen. En slaapt de
## leeuw, dan snurkt hij.
func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if r._uit or not _hier(w): return
		var dt := r.get_process_delta_time()
		_snurk_s -= dt
		if r.is_af("nacht") and r.boek().is_open() and r.boek().ui.wappert: _de_bladzijde_wappert(r.boek().ui)
		if not r.wachten.wacht_nu or r.bezig() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r.is_af("nacht") and _snurk_s <= 0.0: _snurk()
		var q: Array = LOKT.get(r._stap, [])
		if q.is_empty(): continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += dt
		if tel < q[0]: continue
		tel = 0.0
		match r._stap:
			"nacht": r.grapje("gordijn")
			"briefje": _doe("maatje", "wijs", 900)
			"deksel": Zaaldingen.rammel(r)

## Zo hard als tien toeters: alles springt even op.
func _snurk() -> void:
	_snurk_s = SNURKT_S
	if not r.op_plek(): return
	r.hoor("snurk_reus")
	r.wereld.beef(Vector2(0.0, 1.0), 0.9)
	r.toon("laarzen", [{"beeld": "laarzen#wip", "ms": 120}, {"beeld": "laarzen#0", "ms": 110}, {"beeld": "laarzen#wip", "ms": 100}, {"beeld": "laarzen#0"}])

## Bladert het kind in het boek terwijl hij erop ligt, dan zie je hem niet, want het boek ligt voor je neus. Je hoort hem wel, en precies dan waait de bladzijde op.
func _de_bladzijde_wappert(boek: GrootBoek) -> void:
	if boek._t > GrootBoek.SNURK_S: boek._t = 0.0            # tussen twee snurken in ligt hij stil
	if _snurk_s > 0.0: return
	_snurk_s = SNURKT_S
	r.hoor("snurk_reus", -7.0 if r._bord_praat or r._spreekt != "" else -2.0)
	boek._t = GrootBoek.SNURK_S - 1.5

# ------------------------------------------------------------------ 1: het boek

func _boek() -> void:
	await r.pauze(0.4)
	await r.zeg("een_leeuw_fluistert")
	await r.groet("leeuw", "salaam")
	await r.zeg("hallo_zegt_hij")
	_kijk(BOEK, ["speler", "maatje"])
	await _zegt_zo("leeuw", "wijs", "leeuw_elk_bord_van_de_stad", 0)
	if r.gestopt: return
	r.toon_bord("kitaab", ["goud", "goud", "goud", "goud"])
	r.paneel.stil()                                          # wat de leeuw zei is geen vraag: dan vraagt Stip het zelf
	if await r.lees("kitaab", false) == "": return
	r.sluit_bord()
	for o: Opschrift in r.borden(): if o.woord == "kitaab": o.queue_free()      # het etiket gaat met de kaft mee
	_kijk(BOEK, ["speler", "maatje"])
	await r.pauze(0.3)
	await Zaaldingen.boek_open(r)
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 420)

# ------------------------------------------------------------------ 2: licht

## Het boek komt groot naar je toe, en het kind roept drie letters wakker. Dan staat er licht, en dan is er ook licht: daarvoor gaat het boek even opzij, want het ligt voor alle lampen.
func _licht() -> void:
	if not await r.boek_open("noer", {"slaapt": true, "van": "boek"}): return
	await r.zeg(["leeuw_elke_bladzijde_slaapt", "roep_je_letters_wakker"])
	var vraag: Array = r.gevraagd                            # dat blijft de vraag, ook als de leeuw er nog iets van zegt: die staat straks weer in de ballon
	await r.zeg("leeuw_letters_mogen_hard")
	r.gevraagd = vraag
	if not await r.boek_wek(NOER): return
	await r.pauze(0.5)
	r.boek_weg()
	r.beeld("boek", "boek#goud")
	_kijk(LAMPEN)
	await Zaaldingen.licht_aan(r)
	for id: String in ["speler", "maatje"]: _doe(id, "juich", 1000)
	await r.pauze(0.5)
	if not await r.boek_open("noer", {"van": "boek"}): return
	await r.boek_ritselt()
	await r.pauze(0.3)
	r.boek_weg()
	r.grapjes["boek"] = r.boek_vrij.bind("boek", false)
	_doe("leeuw", "juich", 1300)
	await r.zeg("leeuw_hoera")

# ------------------------------------------------------------------ 3: Laam

func _kasten() -> void:
	r.kijk_naar("laars")
	await r.zeg("overal_houten_steunen")
	r.kijk_naar_ons()
	r.af("kasten")
	r.zeg("leeuw_zonder_steun")                            # het kind mag al tikken

func _laars() -> void:
	r.kijk_naar("laars")
	r.kade["laars"]["letter"][1] = maxf(LAAM_Y, r.wereld.van_scherm(Vector2.ZERO).y + BOVEN_LAAM)
	await r.samen([r.verschijn.bind(LAAM, "laars"), func() -> void:
		await r.pauze(0.75)                                  # nu komt hij los van de boeken, en die vallen om
		await Zaaldingen.laars_weg(r)])
	await _zegt_zo("leeuw", "sst", "leeuw_sst", 0)
	await r.zeg(["hij_heet_laam", "hij_zegt_l", "roep_zijn_naam"])
	await r.nazeggen(LAAM)
	await r.naar_het_vlak()
	if (await r.schrijf(LAAM, "los", "gleuf", ["lang_omlaag_dan_zijn_voet"])).is_empty(): return
	r.hoor("letter_laam")
	await r.zeg(["kaaf_krul_laam_voet", "laam_is_thuis", "roep_zijn_naam"])
	await r.meeroepen(LAAM)
	await r.thuis(LAAM)
	if r.gestopt: return
	_kijk(NACHTBORD)
	await r.wek_op("gordijn", [0, 2])
	await Zaaldingen.laarzen_wippen(r)

# ------------------------------------------------------------------ 4: de toeter

## Piep, piep: Rana duwt de kar de deur door, met de toeter erop.
func _rana_komt() -> void:
	r.kijk_naar_ons()
	r.hoor("wijzer_piept", -4.0)
	_kijk(DEUR)
	r.zet("rana", "leeszaal/rana_deur")
	for q: Array in [["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"]]: r.beeld(q[0], q[1])
	_kar_rolt_mee()
	var loopt := r.loopt.bind("rana", "rana_kar")
	var rustig := func() -> void: if _dier("rana") != null: _dier("rana").tempo(0.45)      # hij is zwaar, en hij piept
	await r.samen([loopt, rustig])
	if r.gestopt: return
	if _dier("rana") != null: _dier("rana").draai(3)
	r.af("rana")
	r.zeg("rana_ik_heb_de_toeter_mee")                       # het kind mag al tikken

## De kar rolt voor haar uit: wat zij nog te gaan heeft, heeft hij ook nog te gaan.
func _kar_rolt_mee() -> void:
	var w := r.wereld
	var d := _dier("rana")
	if d == null or Hoofd.rust: return
	var eind := Platen.op_plek(w.plek, w.staplek("rana_kar").x, w.staplek("rana_kar").y)
	while _hier(w) and is_instance_valid(d):
		var nog: Vector2 = d.voet() - eind
		for ding: String in ["karretje", "toeter", "leitje"]: w.schuif_op(w.ding(ding), nog.round())
		if nog.length() < 1.0: return
		await r.get_tree().process_frame

## La! De toeter staat voor alles: hij gaat meteen weer opzij, en dan zie je wat hij deed. De manen van de leeuw liggen plat.
func _toeter() -> void:
	if not await _laam_op_het_leitje(r.bordwerk()): return
	r.toeter_weg()
	_kijk(HOORN, ["leeuw"])
	_doe("leeuw", "waait", 1500)
	r.hoor("wapper", -4.0)
	for id: String in ["speler", "maatje", "rana"]: _doe(id, "schrik", 500)
	await r.pauze(1.5)

## Hij houdt een teen voor zijn lippen, zijn mond is klein en rond, en die zweeft als een belletje naar het leitje. Daar duwt het het streepje eraf.
func _rondje() -> void:
	var b: Bordwerk = r.bordwerk()
	var d := _dier("leeuw")
	if d != null:
		d.draai(0)
		d.houding = "sst"
	await r.samen([r.zeg.bind("leeuw_sst_rondje"), _belletje_door_de_zaal])
	if is_instance_valid(d): d.houding = ""
	if r.gestopt: return
	r.toeter(LAAM)
	b._toeter.vlak.bord.zet_letter(0, "goud")
	await _belletje_op_het_leitje(b)
	if r.gestopt: return
	r.toeter(LAAM, false, "rondje")
	if not await r.toeter_streepje("gleuf", ["een_rondje_ga_eroverheen"]): return
	await r.zeg("met_een_rondje")
	r.toeter_weg()
	await _zegt_zo("leeuw", "blij", "leeuw_wat_klinkt_dat_mooi", 0)
	await _gooit_de_sok()
	r.af("rondje")
	_balie()
	_grapjes()                                               # nu is de toeter van het kind, en de sok ook

## Een leeg leitje, en het kind schrijft Laam. Een andere letter die het kent mag ook: de toeter zegt die ("ba!"), de leeuw duikt weg, en Laam hupt op je tas. false = gestopt.
func _laam_op_het_leitje(b: Bordwerk) -> bool:
	var andere: Array = Staat.gegevens["thuis"].filter(func(l: String) -> bool: return not l in [LAAM, "alif"]).map(func(l: String) -> String: return l + "_los")
	for keer in 20:
		if r.gestopt: return false
		b._toeter_komt()
		b._toeter.maak_leeg()
		b._gevraagd = ["rana_zet_laam_erop"]
		var v: TekenVlak = b._toeter.vlak
		r.vlak = v
		v.vraag(LAAM, "los", "pijlen")
		if keer < TEVEEL: v.ook = andere
		if keer > 0: r.paneel.hup("speld/" + LAAM)
		r.zeg("rana_zet_laam_erop")
		var u: Dictionary = await b._tot_klaar(v, LAAM, r.klank.bind("naam_" + LAAM))
		if u.is_empty() or r.gestopt or not is_instance_valid(v): return false
		var letter := str(u["letter"])
		Staat.schreef(letter, str(u["hulp"]))
		b._toeter.zet(letter, false, ["kaal"])
		r.hoor("letter_" + letter)
		await r.pauze(0.3)
		if not _leitje_is_er(b): return false
		await v.streepje_erbij(0)
		r.vlak = null
		await b._stoot()
		if r.gestopt: return false
		if letter == LAAM: return true
		r.toeter_weg()
		_doe("leeuw", "duikt", 1200)
		await r.pauze(1.3)
	return false

func _leitje_is_er(b: Bordwerk) -> bool: return not r.gestopt and is_instance_valid(b._toeter) and b._toeter.vlak.bord != null

func _belletje(waar: Vector2, onder: Node) -> Sprite2D:
	var p := Platen.plaat("spul", "belletje")
	var s := Sprite2D.new()
	s.texture = p.tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = waar
	s.z_index = 4050
	onder.add_child(s)
	return s

## Van zijn mond naar het leitje op de kar.
func _belletje_door_de_zaal() -> void:
	var d := _dier("leeuw")
	if d == null or Hoofd.rust: return
	var van: Vector2 = d.voet() + Platen.anker("dieren", "leeuw/sst", "bek", d.kijkt)
	var m: Array = r.kade["borden"]["leitje"]["midden"]
	var daar := Vector2(m[0], m[1])
	await r.pauze(0.35)
	if not r.op_plek(): return
	var s := _belletje(van, r.wereld.toneel())
	r.hoor("plop_los", -8.0)
	var t := s.create_tween()
	t.tween_method(func(q: float) -> void:
		s.position = (van.lerp(daar, q) + Vector2(0.0, -26.0 * sin(q * PI) + 3.0 * sin(q * TAU * 2.0))).round()
		s.scale = Vector2.ONE * lerpf(0.5, 1.7, q), 0.0, 1.0, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 2.5)
	if is_instance_valid(s): s.queue_free()

## Groot, op het leitje: het zweeft naar het streepje toe, en duwt het eraf. Waar het blijft hangen hoort het rondje.
func _belletje_op_het_leitje(b: Bordwerk) -> void:
	if Hoofd.rust or not _leitje_is_er(b): return
	var v: TekenVlak = b._toeter.vlak
	var hier: Vector2 = v.global_position + v.bord.past(0, true) * Schrijver.kader(Schrijver.romp(Schrijver.KLINKERS["streepje"])).get_center()
	var s := _belletje(hier + Vector2(-190.0, -60.0), r._boven)
	s.scale = Vector2.ONE * PixelVak.PX * 2.0
	var van := s.position
	var t := s.create_tween()
	t.tween_method(func(q: float) -> void: s.position = van.lerp(hier, q) + Vector2(0.0, 12.0 * sin(q * TAU)), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)
	if not _leitje_is_er(b) or not is_instance_valid(s): return
	r.hoor("plop")
	b._teken_springt_eraf(v, "streepje")
	v.bord.zet_letter(0, "kaal")
	await r.pauze(0.55)
	if is_instance_valid(s):
		r.hoor("plop_los", -6.0)
		s.queue_free()

func _gooit_de_sok() -> void:
	_kijk(HOORN, ["leeuw"])
	_doe("leeuw", "gooit", 640)
	await r.pauze(0.3)
	await Zaaldingen.sok(r, true)
	_sok_eruit = false
	if r.op_plek() and is_instance_valid(r.wereld.dier("rana")): _doe("rana", "schrik", 500)
	await r.pauze(0.4)

## Met een sok erin toetert hij zacht. Zonder stoot hij weer hard: de manen waaien plat, en de leeuw gooit de sok er weer in.
func _toeter_vrij() -> void:
	if not _kan_nu(): return
	var w := r.wereld
	var hard := _sok_eruit
	var b: Bordwerk = r.bordwerk()
	var klaar := [false]
	var speelt := func() -> void:
		await r.toeter_vrij()
		klaar[0] = true
	speelt.call()
	if is_instance_valid(b._toeter): b._toeter.zacht = not hard or r.is_af("nacht")
	var klonk := [false]
	if is_instance_valid(b._toeter): b._toeter.vlak.klaar.connect(func(_u: Dictionary) -> void: klonk[0] = true)
	await r.tot(func() -> bool: return klaar[0])
	if not _hier(w) or not klonk[0] or r.is_af("nacht"): return
	if not hard:
		if r.wachten.wacht_nu: r.tussendoor(["leeuw_wat_klinkt_dat_mooi"])
		return
	_doe("leeuw", "waait", 1100)
	await r.pauze(1.2)
	if _hier(w): await _gooit_de_sok()

func _sok_schiet_eruit() -> void:
	r._zei_bij.erase("sok")
	if not _kan_nu() or _sok_eruit: return
	_sok_eruit = true
	await Zaaldingen.sok(r, false)

# ------------------------------------------------------------------ 5: de koektrommel

## Leeg. En wie staat daar, met kruimels op haar neus? Ze komt er zelf voor staan: achter de kar zag je het niet.
func _leeg() -> void:
	_op_je_plek(JIJ_OPZIJ)
	_van_dichtbij(BIJ_DE_TROMMEL)
	var d := _dier("leeuw")
	if d != null:
		d.draai(0)
		d.houding = "in_trommel"
	await Zaaldingen.deksel(r, "zonder")
	await r.pauze(0.3)
	await r.samen([r.zeg.bind("leeuw_een_koekje_leeg"), func() -> void:
		await r.pauze(2.4)
		await r.loopt("rana", "rana_trommel")])
	if is_instance_valid(d): d.houding = ""
	r.houding("rana", "kruimels")
	var ra := _dier("rana")
	if ra != null:
		ra.draai(0)
	r.hoor("hap", -6.0)
	for i in 3:                                              # er vallen er nog een paar uit haar mond
		if r.op_plek() and is_instance_valid(ra): r.wereld.deeltjes().strooi("kruimel", ra.voet() + Vector2(13.0, -13.0), 4, 3.0)
		await r.pauze(0.3)
	await r.zeg("rana_dan_mag_het")
	r.houding("rana", "")
	r.zoom("")
	await r.samen([Zaaldingen.deksel.bind(r, "dicht"), r.loopt.bind("rana", "rana_kar")])
	r.af("leeg")
	r.kijk_naar(TROMMEL)
	r.zeg("dan_zetten_we_er_iets_op")                        # het kind mag al tikken

func _trommel() -> void:
	r.kijk_naar(TROMMEL)
	await r.fluister("laa", TROMMEL)
	var al := range(2).filter(func(i: int) -> bool: return r.is_af("letter_%d" % i)).size()      # wie halverwege wegging gaat bij de tweede verder
	if not await r.schrijf_bord("laa", {"hulp": ["pijlen", "gleuf"], "al": al, "na": func(i: int) -> void: r.af("letter_%d" % i)}): return
	await r.zeg("laam_en_alif_knuffelen")
	if r.gestopt: return
	r.paneel.stil()                                          # dit was geen vraag: nu mag het kind
	if await r.lees("laa", false) == "": return
	await r.zeg(["laa_dat_is_nee", "rana_dat_is_mijn_woord"])
	if r.gestopt: return
	r.sluit_bord()
	r.praten.fluisteraars.erase(TROMMEL)
	r.wakker("trommel")
	r.beeld(TROMMEL, TROMMEL + "#licht")
	r.hoor("lantaarn")
	r.grapjes[TROMMEL] = _trommel_zegt

## Verse koekjes. Jij wilt er een, en Rana, en de leeuw zelf. Maar er staat nee op. Om de beurt lopen ze erheen: zo zie je wie er een wil, ook als je niet leest.
func _koekjes() -> void:
	_op_je_plek(JIJ_OPZIJ)
	_van_dichtbij(BIJ_DE_TROMMEL)
	r.paneel.stil()                                          # Rana is uitgepraat: anders staat haar kop nog naast de ballon terwijl de leeuw bezig is
	r.houding("leeuw", "reikt_koek")
	await Zaaldingen.deksel(r, "koekjes")
	await r.pauze(0.9)
	r.houding("leeuw", "")
	await _dicht()
	_kijk(TROMMEL_PX, ["speler", "maatje"])
	if not await r.lok("tik:" + TROMMEL, func() -> void: Zaaldingen.rammel(r)): return
	await r.loop("speler", "rana_trommel")
	await _zegt_nee("speler")
	await r.samen([_op_je_plek.bind(JIJ_OPZIJ), _ga.bind("speler", JIJ_OPZIJ), func() -> void:
		await r.pauze(0.4)                                   # jij druipt af, en zij is al onderweg
		await r.loopt("rana", "rana_trommel")])
	await _zegt_nee("rana")
	r.houding("leeuw", "reikt")
	await r.pauze(0.4)
	await _zegt_nee("leeuw")
	r.houding("leeuw", "")
	await r.zeg("leeuw_ik_dus_ook_niet")
	r.zoom("")
	await r.loopt("rana", "rana_kar")

## Laa! De trommel zegt het zelf, dus hij staat ook naast de ballon.
func _trommel_zegt() -> void:
	var klaar := [false]
	var zegt := func() -> void:
		await r.ding_zegt(TROMMEL, "laa")
		klaar[0] = true
	zegt.call()
	await r.tot(func() -> bool: return klaar[0] or r._spreekt == "woord_laa")
	if r.op_plek() and not klaar[0]: r.praten._wie_fluistert(TROMMEL)
	await r.tot(func() -> bool: return klaar[0])

func _dicht() -> void:
	await Zaaldingen.deksel(r, "dicht")
	r.beeld(TROMMEL, TROMMEL + "#licht")

func _zegt_nee(wie: String) -> void:
	await _trommel_zegt()
	_doe(wie, "schrik", 500)
	await r.pauze(0.35)

# ------------------------------------------------------------------ 6: het gordijn

func _bord() -> void:
	r.houding("leeuw", "gaapt")
	await r.pauze(1.6)
	r.houding("leeuw", "")
	await r.zeg("leeuw_drie_nachten")
	_kijk(NACHTBORD, ["speler", "maatje", "rana"])
	r.houding("leeuw", "wijs_op")
	await r.pauze(0.7)
	r.houding("leeuw", "")
	if r.gestopt: return
	r.toon_bord("lajl", ["goud", "dof", "goud"])
	await r.pauze(0.4)
	await _jaa_springt_ertussen()
	if r.gestopt: return
	await r.geeft_hand(1)                                     # Jaa pakt de laatste Laam: die houdt vast, en heeft toch zijn hele staart
	await r.zeg("achteraan_mag_zijn_staart")
	if r.gestopt: return
	if not await r.schrijf_bord("lajl", {"wie": ["er", "teken", "er"], "streepje": "pijlen", "zinnen": [[], ["er_mist_alleen_een_rondje"], []]}): return
	if await r.lees("lajl", false) == "": return
	await r.zeg("lajl_dat_is_nacht")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("gordijn")
	r.beeld("nachtbord", "nachtbord#nachtlicht")
	r.hoor("lantaarn")
	r.grapjes["nachtbord"] = r.lees_bord.bind("lajl")

## Uit je boekje, en nog zonder zijn rondje.
func _jaa_springt_ertussen() -> void:
	if r.bord == null: return
	r.paneel.hup("speld/jaa")
	var vak: Control = r.paneel.vakje("speld/jaa")
	r.hoor("zwiep")
	if vak != null and not Hoofd.rust:
		var s := Sprite2D.new()
		s.texture = TekenVlak.plaat("jaa_los", 34.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.scale = Vector2.ONE * PixelVak.PX
		r._boven.add_child(s)
		await r.boek()._vliegt(s, vak.get_global_rect().get_center(), r.bord.vak(1).get_center(), 0.6)
		if is_instance_valid(s): s.queue_free()
	if r.gestopt or r.bord == null: return
	r.bord.zet_letter(1, "kaal")
	r.hoor("letter_jaa")
	await r.pauze(0.5)

## Zoef, dicht, en alle lampen uit. Boem. En dan zie je hem liggen.
func _nacht() -> void:
	r.kijk_naar_ons()
	await r.samen([Zaaldingen.gordijn.bind(r, true), func() -> void:
		await r.pauze(0.5)
		_kijk(NACHTBORD, ["leeuw"])
		await r.zeg("leeuw_nacht_eindelijk")])
	if r.gestopt: return
	await _valt_om()
	if r.gestopt: return
	r.grapjes["leeuw"] = _een_oog
	r.grapjes["gordijn"] = _streep_zon
	r.grapjes["boek"] = r.boek_vrij.bind("boek", true)
	await r.pauze(0.5)
	_snurk()
	for id: String in ["speler", "maatje", "rana"]: _doe(id, "schrik", 700)
	await r.pauze(1.6)
	await r.zeg("rana_dus_wel_hard")
	if r.gestopt: return
	_kijk(BOEK, ["speler", "maatje"])
	r.af("nacht")
	r.zeg("en_ons_briefje_dan")                              # het kind mag al tikken

func _valt_om() -> void:
	var zwart := ColorRect.new()
	zwart.color = Color(0.05, 0.05, 0.13, 0.0)
	zwart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r._boven.add_child(zwart)
	r._boven.move_child(zwart, 0)
	zwart.size = Vector2(r.wereld.size.x, r.paneel.position.y + 8.0)
	if not Hoofd.rust:
		var t := zwart.create_tween()
		t.tween_property(zwart, "color:a", 1.0, 0.2)
		await r.pauze(0.35)
	r.zet("leeuw", "leeszaal/leeuw_boek", {"houding": "slaapt"})
	r.hoor("plof")
	r.hoor("boeken_vallen", -6.0)
	if r.op_plek(): r.wereld.beef(Vector2(0.0, 2.0), 0.6)
	if not Hoofd.rust:
		await r.pauze(0.5)
		if is_instance_valid(zwart): zwart.create_tween().tween_property(zwart, "color:a", 0.0, 0.5)
		await r.pauze(0.5)
	if is_instance_valid(zwart): zwart.queue_free()

# ------------------------------------------------------------------ 7: het deksel

func _briefje() -> void:
	_snurk()
	_op_je_plek(JIJ_OPZIJ)
	await r.pauze(1.2)
	await r.zeg(["rana_dus_slaapt_hij", "slaap_maar_lekker_leeuw", "wie_maakt_er_weer_dag"])
	r.af("briefje")
	r.zeg("rana_de_haan_op_de_markt")

func _deksel() -> void:
	for o: Opschrift in r.borden(): if o.woord == "laa": o.queue_free()      # dat gaat met het deksel mee
	r.hoor("deksel_op")
	r.beeld(TROMMEL, TROMMEL + "#koekjes")
	r.geen_grapje(TROMMEL)
	await r.krijg("deksel", TROMMEL)
	await r.zeg("nee_is_handig")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var punten: Dictionary = Platen.punten("leeszaal")
	var uit := Reis.vooruit(["leeszaal"], ["leeuw", "rana"])
	uit.append_array(Roepen.vooruit(NOER, punten, [["boek", "kitaab"], ["balie", "man_anta"], ["trommel", "laa"], ["gordijn", "lajl"]]))
	uit.append_array(load("res://kern/regie/boek.gd").vooruit(["noer"]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["laa", "lajl", "toeter:laam:streepje", "toeter:laam:rondje"]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(LAAM, float(punten["laars"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(LAAM, "los", "gleuf"))
	for hoog: float in [110.0, 34.0, 17.0]: uit.append(func(_bij: Control) -> void: TekenVlak.plaat(LAAM + "_los", hoog))
	uit.append(func(_bij: Control) -> void: TekenVlak.plaat("jaa_los", 34.0))
	for q: Array in [["kitaab", "goud"], ["laa", "dof"], ["laa", "goud"], ["lajl", "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "boek"], ["licht", "lantaarn"], ["licht", "nee"], ["licht", "maan"], ["spul", "belletje"], ["spul", "tas/deksel"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(bij: Control) -> void:                    # de donkere laag over de zaal
		var laag := ColorRect.new()
		laag.size = Vector2(8, 8)
		laag.material = ShaderMaterial.new()
		laag.material.shader = load("res://plekken/leeszaal/zaallicht.gdshader")
		bij.add_child(laag))
	for namen: Array in [["elastiek", "boek_open", "bladzijde", "luik_open", "boeken_om"], ["lamp_aan_1", "lamp_aan_2", "lamp_aan_3", "lamp_aan_4"], ["wijzer_piept", "toeter_kort", "toeter_pfff", "wapper", "sok_erin", "sok_eruit"],
			["deksel_op", "deksel_dicht", "trommel_rammel", "hap", "gordijn_dicht", "plof"], ["boeken_vallen", "snurk_reus", "lantaarn", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
