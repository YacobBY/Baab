# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 15, het laatste van verhaal 3. De nacht: welke trap? Wat er gebeurt staat in docs/VERHAAL-3.md (hoofdstukje 5); elke taak hieronder is een stap daaruit, en na elke taak kan
## een kind stoppen. Het begint bij de grote trap, gaat over het dak, en eindigt in de werkplaats, in bed. Het verhaal brengt het kind er zelf heen.
## Het kind kiest zijn trap met een letter: Miem = rechts, langs de bootjes en de krab, en Sien = links, langs de maan en de meeuw. Zijn keuze is ook een stuk dat af is
## (r.is_af("rechts") of r.is_af("links")): wie weggaat en terugkomt loopt over dezelfde trap verder, en wat hij daar kreeg ligt straks bij zijn bed.
## Tikken doet het kind op de trap, de krab of de meeuw, het bord in zijn tas, het luik, de oude verfkast, een pot verf, en zijn bed. Dan kan het ook rondkijken.

const Trap := preload("res://plekken/grotetrap/trap.gd")
const Wijzer := preload("res://plekken/grotetrap/wijzer.gd")
const Daknacht := preload("res://plekken/dak/daknacht.gd")
const Torenraam := preload("res://plekken/dak/torenraam.gd")
const Bed := preload("res://plekken/werkplaats/bed.gd")

const KANT := {"miem": "rechts", "sien": "links"}
const WOORD := {"rechts": "jamien", "links": "jasaar"}
const HAAN := {"rechts": "haan_jamien", "links": "haan_jasaar"}      ## en dat roept hij om
const WACHT := {"rechts": "krab", "links": "meeuw"}      ## wie er halverwege zit
const ZEGT := {"miem": ["stuk_mie", "mie"], "sien": ["stuk_saa", "saa"]}      ## wat hij op de wijzer zegt
const LETTERS: Array[String] = ["kaaf", "laam", "miem", "sien"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"kaaf": "eerst_kaaf", "laam": "nu_laam", "miem": "nu_miem", "sien": "en_sien"}
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const WELTERUSTEN := "groet:baba:toesbihoena_alaa_chajr"
const ZEE := Vector2(110, 192)         ## kunstpixels van het dak: daar kijken ze naar ...
const LUCHT := Vector2(135, 90)        ## ... en hier schrijft het kind
const ZWAAI := 112.0                   ## aan het eind zwaaien de letters hier, in de lucht: het dak is leeg, en lager hingen ze over de zeilen in de haven
const NAAR_HAAR_MAND: Array[Vector2] = [Vector2(197, 236), Vector2(222, 250)]      ## kunstpixels van de werkplaats: zo sjokt Rana tussen jou en Baba door, en voor hem langs
## De borden op de wand die nu helemaal wakker zijn, en lezen wat erop staat.
const WAKKER := {"wand_1": "kitaab", "wand_6": "sarier"}

var r: Regie
var wijzer: Node2D
var stad: Stadslichtjes
var bed: Control
var leuning := {}                      ## letter -> OpDeLeuning
var _trap_taak: Wachten.Taak           ## waar het kind op tikt hangt af van de trap die het koos ...
var _wie_taak: Wachten.Taak            ## ... en ook wie er halverwege zit
var _loert := [true]                   ## zolang dit onwaar is doet hij iets kleins, tot het kind op hem tikt
var _hupt := false                     ## Stip staat net op een donkere trap
var _snurkt := false
var _tik_px := Vector2.ZERO            ## hier tikte het kind het laatst, in kunstpixels van de plek

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.plekken = {"grotetrap": _trap, "dak": _dak, "werkplaats": _werkplaats}
	for waar: String in r.plekken: r.reis.waar_zin[waar] = ""      # het verhaal brengt het kind er zelf heen: ergens anders zijn kan niet
	if r.van_voren(): _hoe_het_begint()
	_trap_taak = r.taak("trap", "grotetrap", "tik:trap_rechts", _de_trap_op, ["hint_kijk_bij_de_trap", "hint_waar_de_lantaarns_branden"]).na("wijzer").gloeit()
	_wie_taak = r.taak("halverwege", "grotetrap", "tik:krab", _wie_zit_daar, ["hint_kijk_bij_de_trap"]).na("trap").zegt("kijk_eens_wie_daar_zit").gloeit().anders_vanzelf()
	if _kant() != "": _naar_welke_trap()
	await r.begin("grotetrap")
	await r.taken([
		r.taak("wijzer", "grotetrap", "vanzelf", _de_wijzer),
		_trap_taak,
		_wie_taak,
		r.taak("lucht", "dak", "vanzelf", _lucht).na("halverwege"),
		r.taak("toren", "dak", "vanzelf", _licht_in_de_toren).na("lucht").tenzij(r.is_af.bind("vraag")),
		r.taak("vraag", "dak", "tas:leeuwenbord", _de_vraag, ["hint_op_je_tas", "hint_daar_gloeit_iets"]).na("toren").zegt("licht_in_de_toren").gloeit(),
		r.taak("luik", "dak", ["tik:luik", "dier:baba"], _door_het_luik, ["hint_bij_het_trapgat"]).na("vraag").zegt("baba_hij_gaat_ook_slapen").gloeit().anders_vanzelf(),
		r.taak("rana", "werkplaats", "vanzelf", _rana_rolt_zich_op).na("luik"),
		r.taak("kast", "werkplaats", "tik:verfkast", _een_bed, ["hint_kijk_bij_de_trap", "hint_bij_het_ronde_raampje"]).na("rana").gloeit(),
		r.taak("verf", "werkplaats", "vanzelf", _verf).na("kast"),
		r.taak("bord", "werkplaats", "vanzelf", _bord).na("verf"),
		r.taak("slapen", "werkplaats", "tik:verfkast", _slapen).na("bord").gloeit().anders_vanzelf(),
		r.taak("kamer", "werkplaats", "vanzelf", _de_kamer).na("slapen"),
		r.taak("nacht", "dak", "vanzelf", _nacht).na("kamer"),
	])
	await r.slot()

func _hoe_het_begint() -> void:
	r.beeld("grotetrap/kar", "")
	r.beeld("grotetrap/rondbord", "rondbord#licht")
	r.beeld("grotetrap/boekdeurbord", "boekdeurbord#licht")
	r.zet("baba", "dak/baba", {"houding": "dut"})
	r.sluit("leeszaal")                                      # daar slaapt de leeuw: je hoort hem
	for waar: String in ["markt", "dak", "werkplaats", "plein"]: r.sluit(waar, "nog_niet_klaar")

func _kant() -> String: return "rechts" if r.is_af("rechts") else "links" if r.is_af("links") else ""
func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Wat het kind van de trap meebracht, voor bij zijn bed.
func _kreeg() -> String: return WACHT.get(_kant(), "")

# ------------------------------------------------------------------ de plekken

func _trap() -> void:
	Geluid.sfeer("nacht")
	var w := r.wereld
	wijzer = Wijzer.zet(r, true)
	leuning.clear()
	r.opschrift("boekdeur", "kitaab", "alles")
	r.opschrift("rond", "aw", "alles")
	_zet_wijzerbord()
	for wie: String in ["speler", "maatje"]: if w.dier(wie) != null:
		var hier: String = wie + ("_nacht" if not r.is_af("trap") else "_halte_" + _kant())
		w.dier(wie).zet_neer(w.staplek(hier))
		w.til_op(w.dier(wie), hier)
	r.grapjes = {"trap_links": _een_trap.bind("links"), "trap_rechts": _een_trap.bind("rechts"), "wijzer": _duizelig, "rondbord": _of, "boekdeur": _de_leeuw_snurkt,
		"boekdeurbord": _leest_zich_voor.bind("boekdeurbord", "kitaab")}
	if _kant() != "": r.grapjes["wijzerbord"] = _leest_zich_voor.bind("wijzerbord", WOORD[_kant()])
	r.beeld("yasmin", "yasmin#slaapt")
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].map(func(g: Dictionary) -> Dictionary: return g if g["id"] != "yasmin" else g.merged({"doet": [{"beeld": "yasmin#kijkt", "ms": 900}, {"beeld": "yasmin#slaapt", "ms": 100}]}, true))}, true)      # ze slaapt: een tik, en ze kijkt even op
	r.naamdier("grotetrap/yasmin", "jaasamien", "yasmin_naam")
	w.uitgang.connect(func(u: String) -> void: if u == "leeszaal": _op_de_deur())
	if r.is_af("trap"): _hij_roept()

## Jaa, met zijn streepje, en verder niets. Heeft het kind gekozen, dan staat er zijn woord.
func _zet_wijzerbord() -> void:
	if _kant() != "":
		r.beeld("wijzerbord", "wijzerbord#licht")
		return r.opschrift("wijzer", WOORD[_kant()], "alles")
	r.opschrift("wijzer", "jamien", [0])
	var o: Opschrift = r._opschriften.get("wijzer")
	if o == null: return
	for i in range(1, o.standen.size()): o.standen[i] = "weg"
	o._was = o.standen.duplicate()
	o.queue_redraw()

func _dak() -> void:
	Geluid.sfeer("nacht")
	stad = Daknacht.zet(r, LETTERS.filter(_is_thuis))
	r.opschrift("hut", "ranaa", "alles")
	r.opschrift("roepbord", "baabaa", "alles")
	r.grapjes = {"hut": _snurk, "rand": ["best_hoog"], "hutbord": _leest_zich_voor.bind("hutbord", "ranaa"), "roepbord": _leest_zich_voor.bind("roepbord", "baabaa")}
	r.wereld.uitgang.connect(func(_u: String) -> void: r.wachten.getikt("tik", "luik"))      # wie er vlak voor op de tegels tikt bedoelt het luik
	if r.is_af("slapen"): return _iedereen_slaapt()
	if _kant() == "rechts": r.beeld("krab", "krab#rust")     # hij liep mee
	r.praten.laatste.merge({"baba": "baba_met_mijn_ogen_dicht"})

## Het lege dak: jij en Stip liggen in bed. Ook de krab is naar huis: zijn lantaarntje hangt bij jullie.
func _iedereen_slaapt() -> void:
	_liggen_in_bed()
	r.beeld("krab", "niets")
	r.beeld("luik", "luik#dicht")
	r.kade = r.kade.merged({"zwaai": ZWAAI}, true)           # een kopie: in verhaal 1 staan er dieren op het dak, en zwaaien de letters daarboven
	r.beeld("toren", "toren#0")

func _liggen_in_bed() -> void: for id: String in ["speler", "maatje"]: if _wie(id) != null: _wie(id).visible = false

func _werkplaats() -> void:
	Geluid.sfeer("nacht")
	var w := r.wereld
	Bed.nacht(r, "kier" if r.is_af("slapen") else "dicht")
	var goud: Array = Staat.gegevens["thuis"]
	for k: String in r.kade["borden"]:
		if k in ["fornuis", "bed", "wand_7"]: continue        # voor de rivier hangt nu jouw bord
		var woord := str(r.kade["borden"][k]["woord"])
		r.opschrift(k, woord, "alles" if WAKKER.has(k) else goud)
	r.opschrift("fornuis", "naar", "alles")
	r.beeld("fornuisbord", "fornuisbord#licht")
	r.beeld("bedbord", "bedbord#licht" if r.is_af("bord") else "bedbord")
	if r.is_af("bord"): r.eigen_bord("deur", "bed")
	r.grapjes = {"wand": _op_de_wand, "fornuisbord": _leest_zich_voor.bind("fornuisbord", "naar"), "rana": _snurk}
	r.beeld("moenier", "moenier#slaapt")                     # op de vensterbank, waar het warm is van het fornuis
	r.naamdier("werkplaats/moenier", "moenier", "moenier_naam")
	_onthoud_de_vinger(w)
	r.praten.laatste.merge({"baba": "baba_hij_gaat_ook_slapen"})
	for ding: String in POTTEN + ["verfkast"]: w.sta_bij(ding, w.staplek("bed"))      # je staat er al bij
	if r.is_af("rana"): for q: Array in [["speler", "bed"], ["maatje", "bed_maatje"]]: if w.dier(q[0]) != null:
		w.dier(q[0]).zet_neer(w.staplek(q[1]))
		w.dier(q[0]).draai(w.staplek_kijkt(q[1]))
	if r.is_af("slapen"): _liggen_in_bed()
	elif r.is_af("rana") and not r.is_af("kast") or r.is_af("bord"): _kijk_omhoog()

## Kiest het kind zelf waar het op tikt, dan zijn op een lage tablet ook de bovenste borden van Baba te zien: kitaab en sarier, de twee die nu wakker zijn. Op een telefoon is alles er al.
func _kijk_omhoog() -> void: if r.op_plek(): r.wereld.kijk_omhoog(true, true)

# ------------------------------------------------------------------ waar je op kunt tikken

## Zolang de pijl draait: Stip hupt drie treden op, en het is er te donker. Koos het kind al, dan is er een trap met licht, en hupt ze op de andere maar een tree.
func _een_trap(kant: String) -> void:
	r._zei_bij.erase("trap_" + kant)
	if _hupt or not r.op_plek() or kant == _kant(): return
	_hupt = true
	r.tussendoor(["te_donker_eerst_de_wijzer" if _kant() == "" else "daar_is_het_donker"])
	await Trap.hup(r, kant, 3 if _kant() == "" else 1)
	_hupt = false

func _duizelig() -> void:
	r._zei_bij.erase("wijzer")
	if not is_instance_valid(wijzer) or wijzer.stil != "": return
	r.tussendoor(["haan_ik_word_duizelig"])
	await wijzer.tol()

## Het ronde bordje aan de paal: "aw". Dat is: of.
func _of() -> void:
	await r.ding_zegt("rondbord", "aw")
	r.tussendoor(["au_deed_je_je_pijn", "aw_dat_is_of"])

func _op_de_deur() -> void: if not r.les() and r.wachten.wacht_nu: _de_leeuw_snurkt()

## Achter de deur slaapt de leeuw, zo hard als tien toeters.
func _de_leeuw_snurkt() -> void:
	r._zei_bij.erase("boekdeur")
	if _snurkt or r.gestopt: return
	_snurkt = true
	await Trap.snurk(r)
	r.tussendoor(["nu_is_het_echt_nacht"])
	_snurkt = false

func _snurk() -> void:
	for d: String in ["hut", "rana"]: r._zei_bij.erase(d)
	r.hoor("snurk", -4.0)

## Een bord dat licht geeft leest zichzelf voor, zo vaak als het kind wil.
func _leest_zich_voor(ding: String, woord: String) -> void:
	await r.lees_bord(woord)
	if not r.gestopt: r._zei_bij.erase(ding)

## Jouw eigen bord komt groot naar je toe, in jouw kleur, en leest zich voor.
func _leest_jouw_bord() -> void:
	if not r.wachten.wacht_nu or r.bezig(): return
	r.toon_eigen_bord("deur")
	var hij := [r.bord]
	await r.pauze(0.4)
	if is_instance_valid(hij[0]) and not r.gestopt: await hij[0].lees_voor(["namen", "stukjes", "woord"])
	await r.pauze(1.2)
	if not r.gestopt and is_instance_valid(hij[0]) and r.bord == hij[0]: r.sluit_bord()

## De acht borden van Baba, en dat van jou. Twee zijn er nu helemaal wakker; op dat van de winkel slaapt alleen nog een tekentje; en de andere brommen.
func _op_de_wand() -> void:
	r._zei_bij.erase("wand")
	if not r.wachten.wacht_nu or r.bezig(): return
	var k := _welk_bord()
	if k == "bed":
		await _leest_jouw_bord()
		return
	if WAKKER.has(k):
		await r.lees_bord(WAKKER[k])
		if k == "wand_6": r.tussendoor(["sarier_dat_is_een_bed"])
		return
	r.hoor("brom")
	if r.op_plek() and r._opschriften.has(k): r._opschriften[k].brom()
	r.tussendoor(["daar_slaapt_een_tekentje" if k == "wand_8" else "die_slapen_nog"])

## De borden zijn samen een ding: dit is het bord waar de vinger het dichtst bij was. Jouw eigen bord telt mee zodra er iets op staat.
func _welk_bord() -> String:
	var borden: Array = r.kade["borden"].keys().filter(func(k: String) -> bool: return k.begins_with("wand_") and k != "wand_7" or k == "bed" and r.is_af("bord"))
	var ver := func(k: String) -> float: return _tik_px.distance_to(_punt(r.kade["borden"][k]["midden"]))
	borden.sort_custom(func(a: String, b: String) -> bool: return ver.call(a) < ver.call(b))
	return borden[0]

## De wereld zegt alleen op welk ding het kind tikte. Hier onthouden we ook waar.
func _onthoud_de_vinger(w: Scherm) -> void:
	var was: Callable = w.eerst
	w.eerst = func(px: Vector2, op_een_ding: bool) -> bool:
		_tik_px = px
		return was.is_valid() and was.call(px, op_een_ding)

# ------------------------------------------------------------------ samen kijken en juichen

## Iedereen die er staat kijkt hierheen (kunstpixels). Baba houdt zijn ogen dicht.
func _kijk(px: Vector2) -> void:
	if r.op_plek(): for id: String in ["speler", "maatje"]: if _wie(id) != null and not _wie(id).loopt(): _wie(id).kijk_naar(px, true)

func _juich(ms := 1000) -> void:
	r.kijk_naar_ons()
	for id: String in ["speler", "maatje"]: if _wie(id) != null: _wie(id).doe("juich", ms)

func _kijk_naar_baba() -> void: if _wie("baba") != null: _kijk(_wie("baba").voet() - Vector2(0, 20))

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf
const STIL_GAT_S: Array[float] = [20.0, 30.0]      ## ... en bij de wijzer: daar wijst eerst de pijl om de beurt naar een trap, en fluistert het bord
## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken (VERHAAL-3, "Hints"); dan `wijst` ze het aan. Zoals in hoofdstukje 5 en 10.
func _met_hints(hints: Array, vraag: String, wijst: Callable, schrijf: Callable, na := STIL_S) -> Variant:
	if r.gestopt: return null
	var nr := [0, ""]
	var zeg := func() -> void:
		if nr[0] >= hints.size() or r._spreekt != "" or r._wacht["soort"] != "schrijf": return
		r.tussendoor([hints[nr[0]]])
		nr[0] += 1
		if nr[0] == hints.size(): wijst.call()
	var tik := func(wat: String) -> void: if wat == "ballon": zeg.call()
	var kijkt := [null]                                      # deze functie zelf: ging het kind weg terwijl er nog iets vloog, dan komt `schrijf` nooit terug, en ruimt ze zichzelf op
	var stil := func() -> void:
		if not is_instance_valid(r):
			(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijkt[0])
			return
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
		if r._spreekt == "" and r._laatste in hints: r._laatste = vraag
		if nr[1] != r.vlak.teken:                            # een nieuwe letter: dan mag ze het weer zeggen
			nr[0] = 0
			nr[1] = r.vlak.teken
		if nr[0] < hints.size() and r.vlak.stilte() > na[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	kijkt[0] = stil
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	if boom.process_frame.is_connected(stil): boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ 1: welke trap?

func _de_wijzer() -> void:
	if _kant() == "":
		await _er_mist_een_letter()
		if r.gestopt: return
		await _kies()
		if _kant() == "" or r.gestopt: return
	else: r.toon_bord(WOORD[_kant()], ["goud", "goud", "goud", "goud"])      # het kind koos al, en ging toen weg
	r.stap("wijzer_lezen")
	r.paneel.stil()                                          # «Kies een trap» is al gebeurd: nu vraagt Stip om te lezen
	await r.lees(WOORD[_kant()], false)
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	await _de_pijl_staat()

func _er_mist_een_letter() -> void:
	r.stap("welke_trap")
	await r.zeg("het_is_nacht_naar_baba")
	if r.gestopt: return
	_kijk(_punt(r.kade["wijzer"]["haan"]))
	await r.zeg(["haan_dus_ik_draai", "haan_geen_jawm_meer"])
	if r.gestopt: return
	await r.samen([_op_de_leuning.bind("miem"), func() -> void:
		await r.pauze(0.5)
		await _op_de_leuning("sien"), func() -> void:
			await r.pauze(1.0)
			r.kijk_naar_ons()
			await r.zeg("bootjes_of_maan")])
	if not r.gestopt: await _kijk_rond()

## Hier mag het kind rondkijken, en het hoeft niet: de pijl wijst om de beurt naar een trap, en de letter daar wipt op. Tikt het op een trap, dan is het er te donker, en kiest het met de
## letter. Doet het niets, dan gaat het na een paar tellen vanzelf verder.
func _kijk_rond() -> void:
	var t: Wachten.Taak = r.taak("", "grotetrap", ["tik:trap_rechts", "tik:trap_links"], Callable(), []).anders_vanzelf()
	var klaar := [false]
	var nr := [0]
	r.wachten._lokt(func() -> void:
		var l: String = ["miem", "sien"][nr[0] % 2]
		nr[0] += 1
		if is_instance_valid(wijzer): wijzer.kijk(KANT[l], 1.0)
		if is_instance_valid(leuning.get(l)): leuning[l].figuur.doe("stuiter"), 1.6, 4.0, klaar)
	var raak: Wachten.Taak = await r.wachten._kies([t])
	klaar[0] = true
	if raak == null or r.gestopt: return
	if r._stil < 1.0: await _een_trap(r.wachten._op.trim_prefix("trap_"))      # een tik; anders was het kind stil, en ging het vanzelf
	await r.tot(func() -> bool: return not _hupt and r._vrij(), 6.0)

## Zo smal zit hij op de leuning, met twee armen uit: net zoals het kind hem straks schrijft. Hij komt van je tas gesprongen.
func _op_de_leuning(l: String) -> void:
	if not r.op_plek(): return
	if is_instance_valid(leuning.get(l)): return
	var q: Dictionary = r.kade["leuning"][KANT[l]]
	var hij := OpDeLeuning.new(r, l, float(q["hoog"]), str(q["vorm"]))
	hij.getikt.connect(_letter_getikt.bind(l))
	leuning[l] = hij
	r.wereld.toneel().add_child(hij)
	var tas: Control = r.paneel.vakje("speld/" + l)
	r.paneel.hup("speld/" + l)
	r.hoor("zwiep")
	hij.zet(r.wereld.van_scherm(tas.get_global_rect().get_center()) if tas != null else _punt(q["letter"]) + Vector2(0, 80))
	await hij.spring(_punt(q["letter"]), 0.6)
	r.hoor("letter_" + l)
	if is_instance_valid(hij): hij.figuur.doe("stuiter")
	await r.pauze(0.3)

## Een tik op een van de twee: hij zegt wat hij hier zegt, en de pijl draait even naar hem toe.
func _letter_getikt(l: String) -> void:
	if r.gestopt or not is_instance_valid(leuning.get(l)): return
	leuning[l].figuur.doe("stuiter")
	Geluid.speel("tik")
	if r.vlak != null and is_instance_valid(r.vlak): r.vlak._stil = 0.0      # het kind denkt na, en doet iets
	if _kant() != "" or r._spreekt != "" or r._bord_praat: return
	if is_instance_valid(wijzer): wijzer.kijk(KANT[l])
	leuning[l].figuur.praat = true
	await r.bordwerk()._klinkt(ZEGT[l][0], ZEGT[l][1])
	if is_instance_valid(leuning.get(l)): leuning[l].figuur.praat = false

## Het bord vult het tekenvlak: Jaa, en een gat. Erboven blijven de twee trappen te zien, elk met zijn letter.
func _kies() -> void:
	r.stap("kies")
	r.zoom("kiezen")
	for l: String in leuning: leuning[l].spring(_punt(r.kade["leuning"][KANT[l]]["boven"]), 0.7)
	await r.pauze(0.5)
	var denkt := func(l: String) -> void:
		if is_instance_valid(wijzer): wijzer.kijk(KANT[l], 1.2)
		if is_instance_valid(leuning.get(l)): leuning[l].figuur.doe("stuiter")
	var wijst := func() -> void: for l: String in leuning: if is_instance_valid(leuning[l]): leuning[l].figuur.doe("rek")
	var wie: Variant = await _met_hints(["hint_bij_de_haan", "hint_letters_op_de_leuning"], "kies_een_trap", wijst, r.kies_letter.bind("jamien", 1,
		{"ook": {"sien": "jasaar"}, "zinnen": ["kies_een_trap"], "anders": "bord_wacht_op_miem_of_sien", "denkt": denkt}), STIL_GAT_S)
	if not wie is String or not KANT.has(wie) or r.gestopt: return
	if is_instance_valid(leuning.get(wie)): leuning[wie].figuur.doe("stuiter")
	r.af(KANT[wie])
	_naar_welke_trap()

## Nu weten we op welke trap het kind straks tikt; de krab of de meeuw daar mag ook.
func _naar_welke_trap() -> void:
	_trap_taak.hoe = ["tik:trap_" + _kant(), "tik:" + WACHT[_kant()]]
	_wie_taak.hoe = ["tik:" + WACHT[_kant()], "tik:trap_" + _kant()]

## Met een ruk staat hij stil, en de haan wijst. Weg is zijn kop, onder zijn vleugel; en op die trap gaan de lantaarns aan.
func _de_pijl_staat() -> void:
	var kant := _kant()
	_zet_wijzerbord()
	r.grapjes["wijzerbord"] = _leest_zich_voor.bind("wijzerbord", WOORD[kant])
	for l: String in leuning: _van_de_leuning(l)
	if is_instance_valid(wijzer): await wijzer.sta_stil(kant)
	if r.gestopt: return
	_kijk(_punt(r.kade["wijzer"]["haan"]))
	await r.zeg(HAAN[kant])
	if r.gestopt: return
	if is_instance_valid(wijzer): wijzer.slaap()
	var voet: Array = r.kade["treden"][kant][3]
	_kijk(Vector2(voet[0], voet[1] - voet[2]))
	r.samen([Trap.lantaarns.bind(r, kant), func() -> void:
		await r.pauze(Trap.TUSSEN * 5.0)                     # het licht komt bij hem langs
		_wie_wacht_er(kant)])
	await r.pauze(Trap.TUSSEN * Trap.AANTAL + 0.2)
	r.kijk_naar_ons()

func _wie_wacht_er(kant: String) -> void:
	if r.op_plek(): r.beeld(WACHT[kant], "krab#rust" if kant == "rechts" else "meeuw", kant == "links")

## Hij springt weer op je tas.
func _van_de_leuning(l: String) -> void:
	var hij: Variant = leuning.get(l)
	if not is_instance_valid(hij): return
	var tas: Control = r.paneel.vakje("speld/" + l)
	if tas != null: await hij.spring(r.wereld.van_scherm(tas.get_global_rect().get_center()), 0.5)
	if is_instance_valid(hij): hij.queue_free()
	if not r.gestopt: r.paneel.hup("speld/" + l)

# ------------------------------------------------------------------ 2: halverwege

func _de_trap_op() -> void:
	var kant := _kant()
	var wie: String = WACHT[kant]
	await r.tot(func() -> bool: return not _hupt, 4.0)
	if r.gestopt: return
	_wie_wacht_er(kant)
	await Trap.halverwege(r, kant)
	if r.gestopt: return
	r.kijk_naar(wie)
	await r.zeg("kijk_eens_wie_daar_zit")
	_hij_roept()

## Tot het kind op hem tikt doet hij af en toe iets kleins. Doet het kind een paar tellen niets, dan gaat het vanzelf verder.
func _hij_roept() -> void:
	_loert[0] = true
	_loert = [false]
	r.wachten._lokt(_roept.bind(_kreeg()), 1.4, 4.0, _loert)

func _wie_zit_daar() -> void:
	_loert[0] = true
	if _kant() == "rechts": await _de_krab_gaat_mee()
	else: await _een_veer()
	if r.gestopt: return
	await Trap.verder(r, _kant())
	if r.gestopt: return
	await r.reis.ga("dak")

## Hij doet iets kleins, tot het kind op hem tikt.
func _roept(wie: String) -> void:
	if not r.op_plek(): return
	if wie == "krab": r.toon("krab", [{"geluid": "klik"}, {"beeld": "krab#knipA", "ms": 180}, {"beeld": "krab#rust", "ms": 60}])
	for i in 3: r.wereld.deeltjes().glans(r.wereld.vlak_van(wie).get_center() + Vector2(randf_range(-14, 14), randf_range(-12, 12)).round(), i * 0.12)

## Twee keer knippen: ik ga mee. Hij kruipt de treden op, voor jullie uit, met zijn lantaarntje.
func _de_krab_gaat_mee() -> void:
	r.hoor("klik")
	await r.toon("krab", [{"beeld": "krab#knipA", "ms": 160}, {"beeld": "krab#rust", "ms": 100}, {"geluid": "klik"}, {"beeld": "krab#knipA", "ms": 160}, {"beeld": "krab#rust", "ms": 120}])
	if not r.op_plek(): return
	_kruipt_naar_boven()

func _kruipt_naar_boven() -> void:
	var d: Dictionary = r.wereld.ding("krab")
	if d.is_empty() or Hoofd.rust: return
	r.hoor("krabbelt", -6.0)
	var w := r.wereld
	var t := w.create_tween()
	t.tween_method(func(q: float) -> void:
		w.zet_beeld("krab", "krab#loop" + ("A" if int(q * 12.0) % 2 == 0 else "B"))
		w.schuif_op(d, Vector2(58.0 * q, -44.0 * q).round()), 0.0, 1.0, 1.7)

## Ze slaapt gewoon door. Maar er dwarrelt een veer naar je toe.
func _een_veer() -> void:
	r.hoor("vleugels", -8.0)
	r.beeld("veer", "veer#0")
	await r.toon("veer", r.kade["valt"]["veer"])
	r.beeld("veer", "")
	if _wie("speler") != null: _wie("speler").doe("juich", 700)
	await r.pauze(0.4)

# ------------------------------------------------------------------ 3: schrijf groot

func _lucht() -> void:
	if not LETTERS.any(_is_thuis):
		r.stap("ogen_dicht")
		_kijk_naar_baba()
		await r.pauze(0.3)
		r.hoor("snurk", -6.0)
		await r.zeg("baba_met_mijn_ogen_dicht")
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()
		_kijk(LUCHT)
		var zinnen: Array = (["op_zee_nog_donker"] if over.size() == LETTERS.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], func() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"])),
			func() -> String: return await r.schrijf_een_van(over, "hoofd", "lucht", zinnen, [], ["op_zee_nog_donker"]))
		if wie == null or not wie in over: continue                         # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	r.wereld.kijk_omhoog(false)
	_kijk(ZEE)
	await r.samen([r.zeg.bind("twaalf_bootjes_binnen"), _ze_wippen])
	r.kijk_naar_ons()

## De letter is goud: hij valt uiteen, en landt op de daken van de stad. Op zee draait een lantaarn bij, het kind roept hem, en zijn bootje vaart de haven in, elk op zijn eigen manier.
func _komt_thuis(l: String) -> void:
	_juich()
	var huizen: Array = r.kade["stad"][l]
	stad._aan[l] = huizen.map(func(_p: Array) -> float: return 0.0)
	await r.strooi(huizen, false, func(nr: int) -> void: if is_instance_valid(stad): stad._aan[l][nr] = 0.01)
	r.sluit_vlak()
	if r.gestopt: return
	_kijk(ZEE)
	await r.samen([Daknacht.draait_bij.bind(r, l, 2.2), r.meeroepen.bind(l)])
	if r.gestopt: return
	await Daknacht.vaart_binnen(r, l)
	r.kijk_naar_ons()

## De vier van nu wippen op, van waar je begint met lezen, elk met zijn eigen toon.
func _ze_wippen() -> void:
	var rij := LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return r.kade["boot"]["lig"][Daknacht.PLAATS[a]][0] > r.kade["boot"]["lig"][Daknacht.PLAATS[b]][0])
	await r.pauze(0.4)
	for l: String in rij:
		if r.gestopt: return
		var b := Daknacht.boot(r, l)
		if b != null: b.hop()
		r.hoor("letter_" + l, -4.0)
		await r.pauze(0.36)

# ------------------------------------------------------------------ 4: de vraag

func _licht_in_de_toren() -> void:
	_kijk(_punt(r.kade["toren"]["raam"]))
	r.wereld.deeltjes().strooi("ster", _punt(r.kade["toren"]["raam"]), 6, 8.0)
	await r.zeg("licht_in_de_toren")

func _de_vraag() -> void:
	r.stap("vraag_lezen")
	_lege_hokjes()
	if not await r.bord_uit_de_tas("leeuwenbord", "man_anta"): return
	await r.lees_twee("man_anta")
	if r.gestopt: return
	await r.bord_in_de_tas()
	_kijk(_punt(r.kade["toren"]["raam"]))
	await r.pauze(0.7)                                       # het blijft stil boven de daken
	if r.gestopt: return
	var t: Control = await Torenraam.open(r)
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(t): return
	await t.schim()
	if r.gestopt: return
	await r.zeg("hij_hoorde_je")
	r.houding("baba", "dut_oog")
	await r.groet("baba", "man_hoewa")
	await r.zeg("wie_is_hij")
	if r.gestopt or not is_instance_valid(t): return
	await t.uit()
	if r.gestopt or not is_instance_valid(t): return
	await t.dicht()
	if r.gestopt: return
	r.sluit("werkplaats")                                    # nu mag het: wie op het luik tikt hoort niet meer dat we nog niet klaar zijn
	_kijk_naar_baba()
	r.zeg("baba_hij_gaat_ook_slapen")                        # het kind mag meteen op het luik tikken

## Klein en leeg, meteen als het bord er is (en niet die van een ander bord dat nog openstond): het kind las dit al, en nu leest het alleen.
func _lege_hokjes() -> void:
	if await r.tot(func() -> bool: return r.bord != null and is_instance_valid(r.bord) and r.bord.woord == "man_anta", 4.0): for k: int in Woorden.woord("man_anta")["hokjes"].size(): r.bord.zet_hokje(k, 0.0)

func _door_het_luik() -> void:
	await r.tot(r._vrij, 4.0)
	if r.gestopt: return
	r.hoor("luik_open")
	r.beeld("luik", "luik#open")
	r.houding("baba", "")
	await r.pauze(0.3)
	await r.loopt("baba", "werkplaats")
	if r.gestopt: return
	r.zet("baba", "werkplaats/baba_bed")
	await r.naar("werkplaats")

# ------------------------------------------------------------------ 5: je eigen deur

## Rana sjokt er slaperig achteraan, en rolt zich op in haar mand.
func _rana_rolt_zich_op() -> void:
	r.loop("speler", "bed")
	r.loop("maatje", "bed_maatje")
	await r.pauze(0.5)
	if r.gestopt: return
	r.zet("rana", "werkplaats/dak", {"houding": "sip"})
	r.hoor("gaap", -3.0)
	for px: Vector2 in NAAR_HAAR_MAND:
		if r.gestopt or _wie("rana") == null: return
		await r.wereld.loop("rana", Platen.van_plek(r.wereld.plek, px))
	if r.gestopt: return
	await r.springt("rana", "rana", "rana_mand")
	r.houding("rana", "slaapt")
	r.hoor("plof", -8.0)
	await r.pauze(0.5)
	r.hoor("snurk", -8.0)
	_kijk_omhoog()
	r.kijk_naar("verfkast")
	await r.pauze(0.4)

func _een_bed() -> void:
	bed = await Bed.open(r, _kreeg())
	if r.gestopt: return
	await r.pauze(0.5)
	await r.zeg("een_heel_klein_kussen")
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(bed): return
	await bed.dicht(false)

func _verf() -> void:
	r.wereld.kijk_omhoog(false)                              # straks staan de potten op het kleed
	r.zoom("bed")
	_kijk(_punt(r.kade["borden"]["bed"]["midden"]))
	r.zeg("baba_er_staat_nog_niets_op")
	await r.pauze(1.4)
	r.zoom("")
	for i in 3: await _zet_pot_neer(POTTEN[i])
	if r.gestopt: return
	_potten_gloeien()
	var pot: String = await r.tik(POTTEN, ["hint_bij_het_fornuis", "hint_drie_potten"], "baba_er_staat_nog_niets_op")
	if pot == "" or r.gestopt: return
	r.hoor("plop")
	for q in POTTEN: if q != pot: _pot_weg(q)

func _pot_weg(pot: String) -> void:
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(pot)["px"], 6, 10.0)
	r.toon_ding(pot, false)

## Met een boogje uit Baba's poten.
func _zet_pot_neer(pot: String) -> void:
	if r.gestopt: return
	r.beeld(pot, pot)
	var b := _wie("baba")
	var d: Dictionary = r.wereld.ding(pot)
	if b != null and not Hoofd.rust:
		b.doe("wijs", 500)
		var van: Vector2 = b.voet() - Vector2(0, 14) - d["px"]
		var t := r.wereld.create_tween()
		t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, van * (1.0 - q) - Vector2(0, sin(q * PI) * 20.0)), 0.0, 1.0, 0.4)
		await r.pauze(0.4)
	r.hoor("klop")
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", d["px"], 4, 9.0)
	await r.pauze(0.1)

## Alle drie, want ze zijn alle drie goed.
func _potten_gloeien() -> void:
	await r.tot(func() -> bool: return r._wacht["soort"] == "tik", 5.0)
	if r.op_plek(): r.wereld.gloei(POTTEN)

## De pot die er nog staat is de kleur die het kind koos.
func _pot() -> String:
	for pot in POTTEN: if r.reis.beelden.get("werkplaats/" + pot, [""])[0] != "": return pot
	return POTTEN[2]

func _bord() -> void:
	var pot := _pot()
	await _doop_de_kwast(pot)
	if r.gestopt: return
	r.toon_bord("arnab", ["weg", "weg", "weg", "weg"])
	r.bord.toon_plaatje("konijn")
	await r.pauze(0.4)
	await r.fluister("arnab")
	var staat: Variant = await _met_hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"], "hint_tik_op_het_bord", _bord_wiebelt, func() -> bool: return await r.schrijf_bord("arnab",
		{"hulp": ["hoofd", "hoofd", "hoofd", "pijlen"], "streepje": ["hoofd", "hoofd", "", ""], "kwast": EigenBord.pot(POTTEN.find(pot) + 1), "eigen": "deur", "plaatje": "konijn",
			"na": func(i: int) -> void: if i in [1, 2]: _eindelijk_een_lichtje(i == 1)}))
	if staat != true: return
	r.stap("bord_lezen")
	await r.lees("arnab", false)
	if r.gestopt: return
	r.beeld("bedbord", "bedbord#licht")
	r.af("bord")                                             # het is af en gelezen: wie nu weggaat ziet het straks boven zijn deur hangen
	await _hang_het_op()
	if _wie("baba") != null: _wie("baba").draai(3)
	await r.zeg("baba_dus_woon_jij_hier")
	_kijk_omhoog()

## Al vier letters lang had er niemand een lichtje. Bij dat van Noen zegt Stip het dus anders dan bij de andere; `ja` = nu komt Noen, en anders is het weer gewoon.
func _eindelijk_een_lichtje(ja: bool) -> void:
	if r.vlak == null or not is_instance_valid(r.vlak): return
	var v := r.vlak
	for q: Dictionary in v.lichtje_geland.get_connections(): v.lichtje_geland.disconnect(q["callable"])
	var gezegd := [false]
	v.lichtje_geland.connect(func(_nr: int) -> void:
		if gezegd[0] or not is_instance_valid(v) or not v.klopt(): return
		gezegd[0] = true
		r.zeg_nu("eindelijk_weer_een_lichtje" if ja else "stip"))

## Je kwast vliegt uit je tas naar de pot, en gaat er even in.
func _doop_de_kwast(pot: String) -> void:
	if r.gestopt: return
	_kijk(r.wereld.ding(pot)["px"])
	var k := r.paneel.vakje("tas/kwast")
	if Hoofd.rust or k == null: return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("spul", "tas/kwast").tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	k.modulate.a = 0.0
	var a := k.get_global_rect().get_center()
	var b: Vector2 = r.wereld.op_scherm(r.wereld.ding(pot)["px"] - Vector2(-6, 30))
	r.hoor("zwiep")
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = a.lerp(Vector2((a.x + b.x) * 0.5, b.y - 70.0), d).lerp(Vector2((a.x + b.x) * 0.5, b.y - 70.0).lerp(b, d), d), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		t.tween_property(s, "position", b + Vector2(0, 12), 0.16)
		t.tween_property(s, "position", b, 0.16)
	await r.pauze(0.62)
	r.hoor("blub")
	await r.pauze(0.66)
	if is_instance_valid(k): k.modulate.a = 1.0
	if is_instance_valid(s): s.queue_free()

## Hier kan het kind op tikken: het kleine bord schommelt aan zijn touwen.
func _bord_wiebelt() -> void:
	var b := r.bord
	if Hoofd.rust or b == null or not is_instance_valid(b): return
	var t := b.create_tween()
	for h: float in [0.07, -0.06, 0.04, -0.02, 0.0]: t.tween_property(b, "rotation", h, 0.14).set_trans(Tween.TRANS_SINE)

## Het grote bord wordt klein, en gaat naar zijn plek boven het deurtje.
func _hang_het_op() -> void:
	if not r.op_plek(): return
	var hier: Dictionary = r.kade["borden"]["bed"]
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	_pot_weg(_pot())
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = (float(hier["breed"]) + 6.0) * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.8)
		t.tween_property(b, "position", r.wereld.op_scherm(_punt(hier["midden"])) - Vector2(b.size.x * 0.5, b.size.y * klein * 0.5), 0.8)
		await r.pauze(0.8)
	if is_instance_valid(b): b.queue_free()
	if not r.op_plek(): return
	r.eigen_bord("deur", "bed")
	r.hoor("klop")
	r.wereld.deeltjes().strooi("ster", _punt(hier["midden"]), 10, 20.0)
	_kijk(_punt(hier["midden"]))
	await r.pauze(0.4)

# ------------------------------------------------------------------ 6 en 7: slapen

func _slapen() -> void:
	bed = await Bed.open(r, _kreeg())
	await r.pauze(0.3)
	if r.gestopt or not is_instance_valid(bed): return
	await bed.erin()
	if r.gestopt: return
	await r.zeg([WELTERUSTEN, "slaap_lekker_arnab"])
	if r.gestopt: return
	r.hoor("snurk", -12.0)
	await r.pauze(0.8)
	if not r.gestopt and is_instance_valid(bed): await bed.dicht()

## Zonder woorden: de kamer in het donker, met boven het deurtje het bord in jouw kleur. En dan omhoog, naar het lege dak.
func _de_kamer() -> void:
	r.paneel.stil()
	r.weg("baba")
	r.wereld.kijk_omhoog(false)
	r.zoom("bed")
	await r.pauze(3.0)
	if r.gestopt: return
	r.zoom("")
	await r.pauze(0.6)
	if not r.gestopt: await r.reis.ga("dak", {"van": ""})     # niemand komt het luik uit: jullie slapen

## Twaalf lantaarns in de haven. Dan van dichtbij: in de toren gaat het lichtje weer aan, een raam lager, en bij het strand glimt een vierde deur.
func _nacht() -> void:
	r.paneel.stil()
	await r.pauze(0.5)
	r.hoor("snurk_reus_ver", -4.0)                           # beneden in de stad slaapt de leeuw
	r.hoor("dolfijn_kek", -10.0)                             # tussen de lantaarns springt Dana, een keer. Daar wacht het beeld niet op
	r.toon("dana", range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana#%d" % i, "ms": 140}) + [{"geluid": "plonsje"}, {"beeld": "niets", "ms": 1}])
	await r.pauze(1.4)
	if r.gestopt: return
	r.zoom("toren")
	await r.pauze(1.6)
	if r.gestopt: return
	r.hoor("lucifer", -10.0)
	Daknacht.slot(r)
	r.beeld("stranddeur", "")
	await r.pauze(1.5)
	if r.gestopt: return
	r.hoor("lantaarn", -5.0)
	Daknacht.slot(r)
	await r.pauze(2.4)
	if r.gestopt: return
	r.zoom("")
	await r.pauze(1.4)

# ------------------------------------------------------------------ een letter op de leuning

## Miem of Sien op zijn leuning, in de plek: hij zit in het toneel, en gaat dus mee als het beeld schuift. Je kunt op hem tikken, ook terwijl het tekenvlak open is.
class OpDeLeuning extends Control:
	signal getikt
	const TIK := 52.0                  ## eenheden: minstens zo groot is hij om op te tikken
	var r: Regie
	var figuur: LetterFiguur
	var _hier := Vector2.ZERO          ## kunstpixels van de plek

	func _init(regie: Regie, letter: String, hoog: float, vorm: String) -> void:
		r = regie
		figuur = LetterFiguur.maak(letter, hoog, vorm)
		add_child(figuur)
		name = "leuning_" + letter
		z_index = 4050
		mouse_filter = Control.MOUSE_FILTER_STOP

	func zet(px: Vector2) -> void:
		_hier = px
		_process(0.0)

	func spring(naar: Vector2, s: float) -> void:
		if Hoofd.rust: return zet(naar)
		var van := _hier
		var hoog := minf(60.0, van.distance_to(naar) * 0.3)
		var t := create_tween()
		t.tween_method(func(q: float) -> void: _hier = van.lerp(naar, smoothstep(0.0, 1.0, q)) - Vector2(0.0, sin(q * PI) * hoog), 0.0, 1.0, s)
		await r.tot(func() -> bool: return not t.is_running(), s + 1.0)

	## Op elk scherm even groot, ook als het beeld dichtbij is.
	func _process(_delta: float) -> void:
		if not is_instance_valid(r) or not r.op_plek(): return
		var een: float = 1.0 / r.wereld.maat()               # kunstpixels per eenheid
		var v := figuur.ruimte().merge(Rect2(-TIK * 0.5, -TIK * 0.5, TIK, TIK))
		scale = Vector2(een, een)
		size = v.size
		position = (_hier + v.position * een).round()
		figuur.position = -v.position

	func _gui_input(e: InputEvent) -> void: if Scherm.is_tik(e): getikt.emit()

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var trap: Dictionary = Platen.punten("grotetrap")
	var dak: Dictionary = Platen.punten("dak")
	var uit := Reis.vooruit(["grotetrap", "dak", "werkplaats"], ["baba", "rana"], true)
	for q: Array in [[trap, [["boekdeur", "kitaab"], ["rond", "aw"], ["wijzer", "jamien"], ["wijzer", "jasaar"]]], [dak, [["hut", "ranaa"], ["roepbord", "baabaa"]]]]: uit.append_array(Roepen.vooruit([], q[0], q[1]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["kwast:arnab"]))
	for l in LETTERS:
		uit.append(func(bij: Control) -> void:               # zijn bootje, in de haven
			var b := Bootje.maak(l, dak["boot"])
			b.lading = "nacht"
			b.doek = false
			b.wakker = true
			bij.add_child(b))
		uit.append(func(bij: Control) -> void:               # en de lucht, zo groot als het beeld
			var bordwerk: GDScript = load("res://kern/regie/bordwerk.gd")
			var v := TekenVlak.new()
			v.stijl = "lucht"
			v.vlak = false
			v.regel = bordwerk.REGEL
			v.size = Vector2(bij.size.x, bij.size.y * 0.66)
			v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, bordwerk.LUCHT))
			bij.add_child(v)
			v.vraag(l, "los", "hoofd"))
	for l: String in KANT: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, 28.0, "midden")))
	for q: Array in [["jamien", "goud"], ["jasaar", "goud"], ["man_anta", "goud"], ["arnab", "weg"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "konijn"], ["licht", "pijl_jamien"], ["licht", "pijl_jasaar"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["wijzer_piept", "wijzer_stil", "lantaarn_tree", "snurk_reus", "krabbelt", "klik", "vleugels"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["lichtjes_sliert", "lantaarn", "bootje_vaart", "bootje_aan", "bootje_neuriet", "bootje_sist", "snurk", "vuur_uit", "luik_open", "gaap"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["beddeurtje_open", "beddeurtje_dicht", "plof", "klop", "blub", "kwast_streek", "lucifer", "snurk_reus_ver", "einde"]))
	return uit
