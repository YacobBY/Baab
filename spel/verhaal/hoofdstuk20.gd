# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 20, het laatste van verhaal 4. De nacht: hier zijn wij. Wat er gebeurt staat in docs/VERHAAL-4.md (hoofdstukje 5); elke taak hieronder is een stap daaruit, en na elke taak kan
## een kind stoppen. Het begint in de werkplaats en gaat dan naar het dak. Het verhaal brengt het kind er zelf heen.
## Tikken doet het kind op het bord van het winkeltje, de trap, een pot verf, zijn eigen bord, op zichzelf om terug te zwaaien, en op de kussens. Dan kan het ook rondkijken.
## Waar het om gaat is _hij_zwaait(): daar is het eerst een hele tijd stil. Zet er niets bij wat praat of klinkt.

const Werknacht4 := preload("res://plekken/werkplaats/werknacht4.gd")
const Daknacht4 := preload("res://plekken/dak/daknacht4.gd")
const Torenzwaai := preload("res://plekken/dak/torenzwaai.gd")
const Dakrand := preload("res://plekken/dak/dakrand.gd")
const Zayn := preload("res://ui/zayn.gd")

const HAA := "haa"
const WINKEL := "doekkaan"
const HIER := "hoenaa"
const EIGEN := "hier"                  ## zo heet het bord dat het kind schildert (Staat, "eigen_borden"), en ook het hout waar het op komt (dak.json, borden.hier)
const LETTERS: Array[String] = ["sjien", "thaa", "zaaj", "haa"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"sjien": "nu_sjien", "thaa": "nu_thaa", "zaaj": "nu_zaaj", "haa": "en_nu_haa"}
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const WELTERUSTEN := "groet:baba:toesbihoena_alaa_chajr"
const DE_TRAP := ["tik:trap", "tik:leuning"]      ## "Waar Stip op wijst": alle treden, de leuning en het luik
const BIJ_DE_WAND := {"speler": "bed", "maatje": "bed_maatje"}      ## daar zijn jullie ook te zien als het beeld op een lage tablet omhoog kijkt
const WAKKER := {"wand_1": "kitaab", "wand_6": "sarier"}      ## de borden op de wand die al wakker zijn, en lezen wat erop staat

## Alles hieronder in kunstpixels van het dak.
const ZEE := Vector2(110, 192)         ## daar kijken ze naar ...
const LUCHT := Vector2(135, 90)        ## ... en hier schrijft het kind
const ZWAAI := 112.0                   ## aan het eind zwaaien de letters hier, in de lucht: lager hingen ze over de zeilen in de haven
const LUIKRAND := 286.0                ## alles wat lager is zit nog in het trapgat
const KOP := {"": -10.0, "dut": -6.0, "dut_oog": -6.0}      ## voxels: zo diep staat Baba op de trap, en dan is alleen zijn kop te zien
const WEG_ONDER := -30.0               ## en zo diep zie je hem niet meer
const IN_DE_MAST := Vector2(-17, -55)  ## Zayn op de ra van het bootje van Zaaj, vanaf zijn voetpunt. Niet boven het zeil: daar leek hij een tweede lichtje
const BOEG := Vector2(-19, -15)
const TONG := Color("f08ba0")
const BOVEN_ZIJN_KOP := Vector2(0, -62)      ## zo draagt Baba het grote bord
const VOORAAN := 4020                  ## jij en Stip, als de toren van dichtbij te zien is

var r: Regie
var stad: Stadslichtjes
var bij: Node2D                        ## Zayn, in de mast
var _gat: Control                      ## het trapgat: daar steekt Baba uit
var _tik_px := Vector2.ZERO            ## hier tikte het kind het laatst, in kunstpixels van de plek

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.plekken = {"werkplaats": _werkplaats, "dak": _dak}
	for waar: String in r.plekken: r.reis.waar_zin[waar] = ""      # het verhaal brengt het kind er zelf heen: ergens anders zijn kan niet
	if r.van_voren(): _hoe_het_begint()
	await r.begin("werkplaats")
	await r.taken([
		r.taak("wand", "werkplaats", "vanzelf", _wand),
		r.taak("winkel", "werkplaats", "tik:winkelbord", _winkel, ["hint_kijk_naar_de_wand", "daar_slaapt_een_tekentje"]).na("wand").zegt("tik_maar_op_dat_bord").gloeit(),
		r.taak("trap", "werkplaats", DE_TRAP, _de_trap_op, ["hint_kijk_bij_de_trap", "hint_baba_is_al_boven"]).na("winkel").zegt("baba_naar_het_dak").gloeit(),
		r.taak("boven", "dak", "vanzelf", _boven).na("trap"),
		r.taak("lucht", "dak", "vanzelf", _lucht).na("boven"),
		r.taak("zoekt", "dak", "vanzelf", _hij_zoekt).na("lucht"),
		r.taak("verf", "dak", "vanzelf", _verf).na("zoekt"),
		r.taak("bord", "dak", "vanzelf", _bord).na("verf"),
		r.taak("hangt", "dak", "vanzelf", _hang_het_op).na("bord"),
		r.taak("aan", "dak", "tik:hierbord", _het_gaat_aan, ["hint_tik_op_het_bord"]).na("hangt").zegt("tik_op_je_bord_dan_gaat_het_aan").gloeit(),
		r.taak("zwaait", "dak", "vanzelf", _hij_zwaait).na("aan"),
		r.taak("slapen", "dak", "vanzelf", _slapen).na("zwaait"),
		r.taak("nacht", "dak", "vanzelf", _nacht).na("slapen"),
	])
	await r.slot()

func _hoe_het_begint() -> void:
	r.zet("baba", "werkplaats/baba_wand", {"plaat": "baba@kussens"})
	r.zet("rana", "dak/rana_hut", {"houding": "slaapt"})
	r.beeld("dak/toeter", "ranabriefje")                     # de toeter staat nog in het winkeltje
	r.beeld("dak/leitje", "")
	for waar: String in ["dak", "plein"]: r.sluit(waar, "nog_niet_klaar")

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null
func _doe(id: String, wat: String, ms := 900) -> void: if _wie(id) != null: _wie(id).doe(wat, ms)

# ------------------------------------------------------------------ de plekken

func _werkplaats() -> void:
	Geluid.sfeer("nacht")
	var w := r.wereld
	Werknacht4.zet(r)
	var goud: Array = Staat.gegevens["thuis"]
	for k: String in r.kade["borden"]:
		if not k.begins_with("wand_") or k in ["wand_7", "wand_8"]: continue      # die twee hangen er nu als `rivier` en `winkel`
		r.opschrift(k, str(r.kade["borden"][k]["woord"]), "alles" if WAKKER.has(k) else goud)
	r.opschrift("fornuis", "naar", "alles")
	r.beeld("fornuisbord", "fornuisbord#licht")
	r.opschrift("rivier", "nahr", "alles" if r.is_af("wand") else [0, 2])
	r.opschrift("winkel", WINKEL, "alles" if r.is_af("winkel") else [0, 1, 2, 3], [] if r.is_af("winkel") else [1])      # zijn dubbel-teken slaapt nog
	if EigenBord.is_er("deur"): r.eigen_bord("deur", "bed")
	else: r.opschrift("bed", "arnab", "alles")               # wie verhaal 3 oversloeg heeft het niet geschilderd
	r.grapjes = {"wand": _op_de_wand, "verfkast": _te_warm, "fornuisbord": _leest_zich_voor.bind("fornuisbord", "naar"), "winkelbord": _op_de_winkel, "rivierbord": _de_rivier}
	w.uitgang.connect(func(u: String) -> void: if u == "dak": _op_de_trap())      # wie op een tree tikt bedoelt de trap
	_onthoud_de_vinger(w)
	r.praten.laatste.merge({"baba": "baba_bijna_wakker"})
	for ding: String in ["winkelbord", "rivierbord"]: w.sta_bij(ding, w.staplek("bed"))      # je ziet ze van hier goed: liep je erheen, dan stond je ervoor
	if r.is_af("wand"): for id: String in BIJ_DE_WAND: if w.dier(id) != null: w.dier(id).zet_neer(w.staplek(BIJ_DE_WAND[id]))
	if r.is_af("wand") and not r.is_af("winkel"): _kijk_omhoog()

## Op een lage tablet valt de bovenste rij borden buiten beeld. Zolang het kind naar de wand moet kijken staat het beeld daarom hoger. Op een telefoon is alles er al.
func _kijk_omhoog() -> void: if r.op_plek(): r.wereld.kijk_omhoog(true, true)

func _dak() -> void:
	Geluid.sfeer("nacht")
	stad = Daknacht4.zet4(r, LETTERS.filter(_is_thuis))
	r.opschrift("hut", "ranaa", "alles")
	r.opschrift("roepbord", "baabaa", "alles")
	r.beeld("luik", "luik#open")
	r.geen_grapje("toeter")
	if _is_thuis("zaaj"): _zayn_in_de_mast()
	if r.is_af("hangt"):
		r.eigen_bord(EIGEN, "hier")
		if r.is_af("aan"): Daknacht4.gaat_aan(r, _kleur())
	r.grapjes = {"hut": _snurk, "rana": _snurk, "rand": ["best_hoog"], "hutbord": _leest_zich_voor.bind("hutbord", "ranaa"), "roepbord": _leest_zich_voor.bind("roepbord", "baabaa"),
		"toeter": _haar_briefje, "baba": _een_oog}
	for ding: String in POTTEN + ["hierbord", "bedden"]: r.wereld.sta_bij(ding, r.wereld.staplek("speler"))      # je staat er al bij
	if r.is_af("boven") and not r.is_af("hangt"): _in_het_luik("dut")
	if r.is_af("slapen"):
		_in_het_luik("dut")
		_liggen()
		r.kade = r.kade.merged({"zwaai": ZWAAI}, true)

# ------------------------------------------------------------------ waar je op kunt tikken

func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Je eigen bed. Stip waaiert met haar oor.
func _te_warm() -> void:
	r._zei_bij.erase("verfkast")
	if not _kan_nu(): return
	_doe("maatje", "wuif", 1300)
	r.tussendoor(["poe_veel_te_warm"])

## Mag het kind de trap op? Dan telt elke tree, de leuning en het luik.
func _op_de_trap() -> void: r.wachten.getikt("tik", "trap")

func _snurk() -> void:
	for d: String in ["hut", "rana"]: r._zei_bij.erase(d)
	r.hoor("snurk", -4.0)

## Een oog open, en weer dicht.
func _een_oog() -> void:
	r._zei_bij.erase("baba")
	var hij := _wie("baba")
	if hij == null or hij.houding != "dut": return
	hij.houding = "dut_oog"
	await r.pauze(1.1)
	if is_instance_valid(hij) and hij.houding == "dut_oog": hij.houding = "dut"

## Op de plek van de toeter ligt een briefje van Rana, met een getekende kers.
func _haar_briefje() -> void:
	r._zei_bij.erase("toeter")
	r.hoor("papier", -4.0)
	r.toon("toeter", [{"schud": 1}])

## Een bord dat licht geeft leest zichzelf voor, zo vaak als het kind wil.
func _leest_zich_voor(ding: String, woord: String) -> void:
	await r.lees_bord(woord)
	if not r.gestopt: r._zei_bij.erase(ding)

## Eerst leest ze zichzelf voor, dan kabbelt er water, en Stip wijst haar twee rondjes aan. Slaapt haar middelste letter nog, dan bromt ze.
func _de_rivier() -> void:
	r._zei_bij.erase("rivierbord")
	if not r.is_af("wand"): return _slaapt_nog("rivier", "die_slapen_nog")
	if not _kan_nu(): return
	await _leest_zich_voor("rivierbord", "nahr")
	if not _kan_nu(): return
	r.hoor("splasj", -10.0)
	r.tussendoor(["een_rondje_boven_en_een_onder"])

func _op_de_winkel() -> void:
	r._zei_bij.erase("winkelbord")
	if r.is_af("winkel"): await _leest_zich_voor("winkelbord", WINKEL)
	else: _slaapt_nog("winkel", "daar_slaapt_een_tekentje")

func _slaapt_nog(bord: String, zin: String) -> void:
	r.hoor("brom")
	if r.op_plek() and is_instance_valid(r._opschriften.get(bord)): r._opschriften[bord].brom()
	r.tussendoor([zin])

## De andere borden van Baba, en dat van jou. Ze zijn samen een ding: het telt voor het bord waar de vinger het dichtst bij was.
func _op_de_wand() -> void:
	r._zei_bij.erase("wand")
	if not _kan_nu(): return
	var k := _welk_bord()
	if k == "bed": await _leest_jouw_bord()
	elif WAKKER.has(k): await r.lees_bord(WAKKER[k])
	else: _slaapt_nog(k, "die_slapen_nog")

func _welk_bord() -> String:
	var borden: Array = r.kade["borden"].keys().filter(func(k: String) -> bool: return k.begins_with("wand_") and not k in ["wand_7", "wand_8"] or k == "bed")
	var ver := func(k: String) -> float: return _tik_px.distance_to(_punt(r.kade["borden"][k]["midden"]))
	borden.sort_custom(func(a: String, b: String) -> bool: return ver.call(a) < ver.call(b))
	return borden[0]

## Jouw eigen bord komt groot naar je toe, in jouw kleur, en leest zich voor.
func _leest_jouw_bord() -> void:
	if not EigenBord.is_er("deur"):
		await r.lees_bord("arnab")
		return
	r.toon_eigen_bord("deur")
	var hij := [r.bord]
	await r.pauze(0.4)
	if is_instance_valid(hij[0]) and not r.gestopt: await hij[0].lees_voor(["namen", "stukjes", "woord"])
	await r.pauze(1.2)
	if not r.gestopt and is_instance_valid(hij[0]) and r.bord == hij[0]: r.sluit_bord()

## De wereld zegt alleen op welk ding het kind tikte. Hier onthouden we ook waar.
func _onthoud_de_vinger(w: Scherm) -> void:
	var was: Callable = w.eerst
	w.eerst = func(px: Vector2, op_een_ding: bool) -> bool:
		_tik_px = px
		return was.is_valid() and was.call(px, op_een_ding)

# ------------------------------------------------------------------ samen kijken en juichen

## Jij en Stip kijken hierheen (kunstpixels).
func _kijk(px: Vector2) -> void:
	for id: String in ["speler", "maatje"]: if _wie(id) != null and not _wie(id).loopt() and _wie(id).houding == "": _wie(id).kijk_naar(px, true)

func _juich(ms := 1000) -> void:
	r.kijk_naar_ons()
	for id: String in ["speler", "maatje"]: _doe(id, "juich", ms)

func _naar_je_plek() -> void: for id: String in ["speler", "maatje"]: if _wie(id) != null: r.loop(id, id)

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf
## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken (VERHAAL-4, "Hints"); dan `wijst` ze het aan. Zoals in hoofdstukje 5, 10 en 15.
func _met_hints(hints: Array, vraag: String, wijst: Callable, schrijf: Callable) -> Variant:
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
		if nr[0] < hints.size() and r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	kijkt[0] = stil
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	if boom.process_frame.is_connected(stil): boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ 1: de wand

func _wand() -> void:
	await r.pauze(0.4)
	await r.zeg("nacht_en_nog_steeds_warm")
	if r.gestopt: return
	await r.samen(BIJ_DE_WAND.keys().map(func(id: String) -> Callable: return r.loop.bind(id, BIJ_DE_WAND[id])))
	if r.gestopt: return
	_kijk_omhoog()
	if _wie("baba") != null: _kijk(_wie("baba").voet() - Vector2(0, 20))
	await r.zeg("baba_bijna_wakker")
	if r.gestopt: return
	r.wereld.kijk_omhoog(false)
	r.kijk_naar("rivierbord")
	r.hoor("brom")
	r._opschriften["rivier"].brom()
	if (await r.schrijf(HAA, "los", "pijlen", ["een_bord_mist_nog_haa"])).is_empty(): return
	r.hoor("letter_" + HAA)
	await r.meeroepen(HAA)
	if r.gestopt: return
	await _haa_in_de_rivier()
	if r.gestopt: return
	r.af("wand")
	_kijk_omhoog()
	r.kijk_naar("winkelbord")
	r.hoor("brom")
	r._opschriften["winkel"].brom()
	await r.zeg("daar_slaapt_een_tekentje")
	r.zeg("tik_maar_op_dat_bord")                            # het kind mag al tikken

## Hij springt van het tekenvlak naar het bord op de ezel. Daarboven verkleedt hij zich: een rondje boven de lijn, en een eronder. Dan zakt hij op zijn plek, en wordt het bord wakker.
func _haa_in_de_rivier() -> void:
	var o: Opschrift = r._opschriften.get("rivier")
	var van := Rect2(r.wereld.size * 0.5, Vector2.ZERO)
	if r.vlak != null and is_instance_valid(r.vlak):
		van = r.vlak.letter_vak()
		r.vlak.verberg_letter()
	r.sluit_vlak()
	r.zoom("rivier")
	if not Hoofd.rust:
		const GROOT := 0.72                                  # eenheden per letterhonderdste
		var hij := LetterWissel.van(HAA, "los", GROOT)
		r._boven.add_child(hij)
		var midden := func() -> Vector2: return LetterWissel.kader(HAA, hij.vorm, GROOT).get_center() * hij.scale.x
		var bord := func() -> Vector2: return r.wereld.op_scherm(o.midden(1))
		var zweef := func() -> Vector2: return bord.call() - Vector2(0.0, 92.0)      # boven het hout: het bord zelf blijft te zien
		r.hoor("zwiep")
		var t := hij.create_tween()
		t.tween_method(func(q: float) -> void:
			if not r.op_plek(): return
			hij.position = (van.get_center().lerp(zweef.call(), q) - Vector2(0.0, sin(q * PI) * 50.0) - midden.call()).round(), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
		if r.gestopt or not is_instance_valid(hij): return
		r.hoor("elastiek")
		hij.verander("midden", 0.6)
		await r.pauze(1.1)
		if r.gestopt or not is_instance_valid(hij): return
		var zakt := hij.create_tween()
		zakt.tween_method(func(q: float) -> void:
			if not r.op_plek(): return
			hij.scale = Vector2.ONE * lerpf(1.0, 0.62, q)
			hij.position = ((zweef.call() as Vector2).lerp(bord.call(), q) - midden.call()).round(), 0.0, 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await r.tot(func() -> bool: return not zakt.is_running(), 1.0)
		if is_instance_valid(hij): hij.queue_free()
	if r.gestopt: return
	r.hoor("plop")
	await r.wek_op("rivier", [1])
	if r.gestopt: return
	r.wakker("rivier")
	Werknacht4.wakker(r, "rivier")
	r.hoor("lantaarn")
	r.wereld.deeltjes().strooi("ster", o.midden(1), 8, 16.0)
	_juich(700)
	await r.pauze(1.3)
	r.zoom("")
	await r.pauze(0.4)

## Alles is al goud. Het kind zet alleen het dubbel-teken op Kaaf; zijn streepje springt er bovenop.
func _winkel() -> void:
	r.wereld.kijk_omhoog(false)
	if not await r.schrijf_bord(WINKEL, {"wie": ["er", "teken", "er", "er"], "streepje": "hoofd", "zinnen": [[], ["dit_teken_twee_kuiltjes"]]}): return
	if await r.lees(WINKEL, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("kraampje")      # dat blijft hangen tot Stip zegt wat het is
	await r.zeg("doekkaan_een_winkeltje")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("winkel", WINKEL, "alles")
	Werknacht4.wakker(r, "winkel")
	r.hoor("lantaarn")
	r.wereld.deeltjes().strooi("ster", _punt(r.kade["borden"]["winkel"]["midden"]), 10, 20.0)
	if _wie("baba") != null: _kijk(_wie("baba").voet() - Vector2(0, 20))
	await r.groet("baba", "jaa_salaam")
	if r.gestopt: return
	r.af("winkel")
	r.zeg("baba_naar_het_dak")                               # het kind mag meteen op de trap tikken
	_naar_je_plek()                                          # opzij: Baba gaat voor, en loopt achter jullie langs
	_baba_gaat_vast()

func _baba_gaat_vast() -> void:
	await r.tot(r._vrij, 6.0)
	if r.op_plek() and r.reis.plek == "werkplaats": await r.loopt("baba", "dak")

func _de_trap_op() -> void:
	await r.tot(r._vrij, 5.0)
	await r.tot(func() -> bool: return _wie("baba") == null, 9.0)      # Baba gaat voor. Hij moet echt weg zijn: haal je hem weg terwijl hij loopt, dan valt zijn loopje om
	if r.gestopt: return
	r.zet("baba", "dak/baba_luik", {"plaat": "baba"})
	r.beeld("dak/luik", "luik#open")
	r.sluit("werkplaats", "nog_niet_klaar")                  # vannacht slapen jullie boven
	await r.naar("dak")

# ------------------------------------------------------------------ 2: het dak

## Baba staat op de trap, en alleen zijn kop komt boven het luik uit. `diep`: hoeveel voxels onder het dak zijn voeten zijn.
func _in_het_luik(houding: String, diep := INF) -> void:
	var hij := _wie("baba")
	if hij == null: return
	if hij.get_parent() != _gat or not is_instance_valid(_gat):
		if not is_instance_valid(_gat) or not _gat.is_inside_tree():
			_gat = Control.new()
			_gat.name = "trapgat"
			_gat.clip_contents = true
			_gat.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_gat.size = Vector2(540.0, LUIKRAND)
			r.wereld.toneel().add_child(_gat)
		hij.get_parent().remove_child(hij)
		_gat.add_child(hij)
	r.houding("baba", houding)
	hij.draai(3)
	hij.hoogte = KOP[houding] if diep == INF else diep
	hij.zet_neer(r.wereld.staplek("baba_luik"))

## Een paar treden op of af. Met zijn mond of zijn ogen heeft dit niets te maken: hij mag intussen praten.
func _op_de_treden(naar_: float, s: float, stappen := 0) -> void:
	var hij := _wie("baba")
	if hij == null: return
	var van: float = hij.hoogte
	var waar: Vector2 = r.wereld.staplek("baba_luik")
	if not Hoofd.rust:
		var t := hij.create_tween()
		t.tween_method(func(q: float) -> void:
			hij.hoogte = lerpf(van, naar_, q)
			hij.zet_neer(waar), 0.0, 1.0, s)
		for i in stappen:
			r.hoor("stap_hout")
			await r.pauze(s / stappen)
		await r.tot(func() -> bool: return not t.is_running(), s + 1.0)
	if is_instance_valid(hij):
		hij.hoogte = naar_
		hij.zet_neer(waar)

## Hij is de trap op: nu staat hij gewoon op het dak.
func _uit_het_luik() -> void:
	var hij := _wie("baba")
	if hij == null or not is_instance_valid(_gat): return
	if hij.get_parent() == _gat:
		_gat.remove_child(hij)
		r.wereld.toneel().add_child(hij)
	hij.hoogte = 0.0
	hij.zet_neer(r.wereld.staplek("baba_luik"))
	_gat.queue_free()
	_gat = null

func _boven() -> void:
	_in_het_luik("", WEG_ONDER)
	_naar_je_plek()
	_snurk()
	await r.pauze(0.7)
	await _op_de_treden(KOP[""], 1.5, 3)
	if r.gestopt: return
	_kijk(Vector2(236, 270))
	await r.zeg("baba_ik_slaap_hier")
	if r.gestopt: return
	_in_het_luik("dut")

func _lucht() -> void:
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()
		_kijk(LUCHT)
		var zinnen: Array = (["op_zee_nog_donker"] if over.size() == LETTERS.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], func() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"])),
			func() -> String: return await r.schrijf_een_van(over, "hoofd", "lucht", zinnen, [], ["groter_zo_groot_als_de_lucht"]))
		if wie == null or not wie in over: continue                         # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	r.wereld.kijk_omhoog(false)
	_kijk(ZEE)
	await r.samen([r.zeg.bind("zestien_bootjes_binnen"), _ze_wippen])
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
	await r.samen([Daknacht4.draait_bij4.bind(r, l, 2.2), r.meeroepen.bind(l)])
	if r.gestopt: return
	match l:
		"sjien": _sist()
		"thaa": await _steekt_zijn_tong_uit()
		"zaaj": await _krijgt_bezoek()
		"haa": _puft()
	if r.gestopt: return
	await Daknacht4.vaart_binnen4(r, l)
	r.kijk_naar_ons()

## Sissend, met wat damp om zijn zeil: hij was de pan.
func _sist() -> void:
	for i in 4:
		var b := Daknacht4.boot(r, "sjien")
		if b == null or r.gestopt: return
		r.wereld.deeltjes().strooi("stof", b.zeil() - Vector2(0, 14), 2, 5.0)
		await r.pauze(0.4)

## Zijn boeg steekt een stukje uit, als een tong. En weer terug.
func _steekt_zijn_tong_uit() -> void:
	var b := Daknacht4.boot(r, "thaa")
	if b == null or Hoofd.rust: return
	var tong := ColorRect.new()
	tong.color = TONG
	tong.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tong)
	var t := tong.create_tween()
	for lang: float in [11.0, 0.0, 11.0]:
		t.tween_callback(r.hoor.bind("plop", -8.0) if lang > 0.0 else func() -> void: pass)
		t.tween_method(func(q: float) -> void:
			tong.size = Vector2(q, 3.0)
			tong.position = BOEG * b.maat - Vector2(q, 0.0), 11.0 - lang, lang, 0.22).set_trans(Tween.TRANS_SINE)
		t.tween_interval(0.25)
	await r.pauze(1.4)

## Zayn komt aanvliegen, en gaat in de mast zitten. Zijn bootje zoemt met hem mee.
func _krijgt_bezoek() -> void:
	var b := Daknacht4.boot(r, "zaaj")
	if b == null: return
	bij = Zayn.maak(r.wereld, Vector2(255, 150))
	bij.z_index = VOORAAN
	r.hoor("bij_zoemt", -3.0)
	await bij.vliegt(b.position + IN_DE_MAST * b.maat, 1.3)
	if r.gestopt or not is_instance_valid(bij) or not is_instance_valid(b): return
	bij.rijdt_mee(b, IN_DE_MAST)
	bij.blij()
	await r.pauze(0.3)

func _zayn_in_de_mast() -> void:
	var b := Daknacht4.boot(r, "zaaj")
	if b == null: return
	bij = Zayn.maak(r.wereld, b.position)
	bij.rijdt_mee(b, IN_DE_MAST)

## Kleine wolkjes, net als uit de hut.
func _puft() -> void:
	for i in 3:
		var b := Daknacht4.boot(r, "haa")
		if b == null or r.gestopt: return
		r.hoor("hut_puft", -8.0)
		r.wereld.deeltjes().strooi("stof", b.position + Vector2(12, -20) * b.maat, 4, 5.0)
		await r.pauze(0.75)

## De vier van nu wippen op, van waar je begint met lezen, elk met zijn eigen toon.
func _ze_wippen() -> void:
	var rij := LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return r.kade["boot"]["lig"][Daknacht4.PLAATS4[a]][0] > r.kade["boot"]["lig"][Daknacht4.PLAATS4[b]][0])
	await r.pauze(0.4)
	for l: String in rij:
		if r.gestopt: return
		var b := Daknacht4.boot(r, l)
		if b != null: b.hop()
		r.hoor("letter_" + l, -4.0)
		await r.pauze(0.36)

# ------------------------------------------------------------------ 3: hij ziet ons niet

func _hij_zoekt() -> void:
	Daknacht4.zoekt(r)
	var raam := _punt(r.kade["toren"]["raam"])
	_kijk(raam)
	r.zoom("toren_4")
	r.hoor("krabbelt", -14.0)
	await r.pauze(1.6)
	await r.zeg("misschien_zoekt_hij_ons")
	if r.gestopt: return
	r.zoom("")
	_in_het_luik("")
	_kijk(Vector2(236, 270))
	await r.zeg("baba_er_moet_een_bord_komen")
	_kijk(Vector2(30, 282))                                  # naar de hut. Wijzen doet ze hier niet: dan zit het kussen voor haar ogen
	await r.zeg("wat_roept_rana_altijd")
	await r.groet("rana", "anaa_hoenaa")                     # half in slaap
	if not r.gestopt: r.kijk_naar_ons()

func _verf() -> void:
	_in_het_luik("")
	for i in 3: await _zet_pot_neer(POTTEN[i])
	if r.gestopt: return
	r.zeg("baba_kies_een_kleur")                             # het kind mag al tikken
	_potten_gloeien()
	_dut_weer_in()
	var pot: String = await r.tik(POTTEN, ["hint_kijk_bij_het_luik", "hint_drie_potten"], "baba_kies_een_kleur")
	if pot == "" or r.gestopt: return
	r.hoor("plop")
	for q in POTTEN: if q != pot: _pot_weg(q)

## Terwijl het kind kiest gaan zijn ogen weer dicht. Tik je op hem, dan gaat er een open.
func _dut_weer_in() -> void:
	await r.tot(func() -> bool: return r._wacht["soort"] == "tik" and r._vrij(), 6.0)
	await r.pauze(0.8)
	if r.op_plek() and is_instance_valid(_gat): _in_het_luik("dut")

func _pot_weg(pot: String) -> void:
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(pot)["px"], 6, 10.0)
	r.toon_ding(pot, false)

## Met een boogje uit Baba's poten.
func _zet_pot_neer(pot: String) -> void:
	if r.gestopt: return
	r.beeld(pot, pot)
	var d: Dictionary = r.wereld.ding(pot)
	if not Hoofd.rust:
		var van: Vector2 = Vector2(236, 276) - d["px"]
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
	for pot in POTTEN: if r.reis.beelden.get("dak/" + pot, [""])[0] != "": return pot
	return POTTEN[2]

func _bord() -> void:
	var pot := _pot()
	await _doop_de_kwast(pot)
	if r.gestopt: return
	r.toon_bord(HIER, ["weg", "weg", "weg"])
	await r.pauze(0.4)
	await r.fluister(HIER)                                   # het lege bord, zacht: "hoe ... naa"
	var staat: Variant = await _met_hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"], "hint_tik_op_het_bord", _bord_wiebelt, func() -> bool: return await r.schrijf_bord(HIER,
		{"hulp": ["hoofd", "pijlen", "hoofd"], "streepje": ["hoofd", "", ""], "kwast": EigenBord.pot(POTTEN.find(pot) + 1), "eigen": EIGEN}))
	if staat != true: return
	r.stap("bord_lezen")
	await r.lees(HIER, false)
	if r.gestopt: return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("hand")
	await r.zeg("hoenaa_dat_is_hier")
	if r.gestopt: return
	r.af("bord")                                             # het is af en gelezen: wie nu weggaat ziet Baba het straks ophangen
	await _baba_pakt_het_aan(pot)

func _kleur() -> String: return str(Staat.gegevens.get("eigen_borden", {}).get(EIGEN, {}).get("kleur", "geel"))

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

# ------------------------------------------------------------------ 4: hij zwaait

## Het grote bord wordt klein, en gaat naar Baba.
func _baba_pakt_het_aan(pot: String) -> void:
	if not r.op_plek(): return
	_in_het_luik("")
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	_pot_weg(pot)
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = 48.0 * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.7)
		t.tween_property(b, "position", r.wereld.op_scherm(Vector2(236, 262)) - Vector2(b.size.x * 0.5, b.size.y * klein * 0.5), 0.7)
		t.tween_property(b, "modulate:a", 0.0, 0.15).set_delay(0.6)
		await r.pauze(0.75)
	if is_instance_valid(b): b.queue_free()

## Hij komt het luik uit, echt helemaal, met het bord boven zijn kop, en loopt met zijn ogen open over het dak.
func _hang_het_op() -> void:
	r.paneel.stil()                                          # Stip zei net wat er staat; nu is er alleen iets te zien
	_in_het_luik("")
	var last := Dakrand.Last.maak(r, _wie("baba"), EIGEN, r.kade["borden"]["hier"], BOVEN_ZIJN_KOP)
	for id: String in ["speler", "maatje"]: if _wie(id) != null: _wie(id).kijk_naar(Vector2(236, 270))
	await _op_de_treden(0.0, 1.4, 3)
	if r.gestopt: return
	_uit_het_luik()
	await r.loopt("baba", "baba_bord")
	if r.gestopt: return
	if is_instance_valid(last): await last.naar(_punt(r.kade["borden"]["hier"]["midden"]), 0.5)
	await Daknacht4.hang_op(r)
	if is_instance_valid(last): last.queue_free()
	if r.gestopt: return
	r.eigen_bord(EIGEN, "hier")
	r.wereld.deeltjes().strooi("ster", _punt(r.kade["borden"]["hier"]["midden"]), 10, 20.0)
	await r.pauze(0.5)
	_doe("maatje", "schrik", 500)
	await r.zeg("baba_jij_loopt_op_het_dak")
	if _wie("baba") != null: _wie("baba").draai(0)
	await r.zeg("baba_niet_verder_vertellen")
	if r.gestopt: return
	r.kijk_naar("hierbord")
	r.zeg("tik_op_je_bord_dan_gaat_het_aan")                 # het kind mag al tikken

func _het_gaat_aan() -> void:
	Daknacht4.gaat_aan(r, _kleur())
	r.wereld.deeltjes().strooi("ster", _punt(r.kade["borden"]["hier"]["midden"]), 14, 30.0)
	_juich(700)
	await r.pauze(1.2)

## Het moment van dit verhaal. Jouw bord geeft licht, en dan is het stil: niemand praat, en er klinkt alleen de nacht. Pas als zijn poot omhoog is zegt Stip iets.
func _hij_zwaait() -> void:
	r.paneel.stil()
	await r.samen([r.loop.bind("speler", "speler"), r.loop.bind("maatje", "maatje")])
	if r.gestopt: return
	_kijk(_punt(r.kade["toren"]["raam"]))
	await r.pauze(1.2)
	if r.gestopt: return
	var t: Control = await Torenzwaai.ga(r)
	await r.pauze(1.0)
	if r.gestopt or not is_instance_valid(t): return
	await t.raam_open()
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(t): return
	await t.leest()
	await r.pauze(0.7)
	if r.gestopt or not is_instance_valid(t): return
	await t.zwaait()
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(t): return
	await r.zeg("hij_zwaait_naar_ons")
	if r.gestopt or not is_instance_valid(t): return
	await _zwaai_terug(t)
	if r.gestopt or not is_instance_valid(t): return
	await r.groet("baba", "man_hoewa")
	await r.zeg("maar_hij_is_lief")
	if r.gestopt or not is_instance_valid(t): return
	await t.raam_dicht()
	if r.gestopt or not is_instance_valid(t): return
	await t.dicht()
	r.kijk_naar_ons()

## Onderaan komt de rand van jullie eigen dak in beeld, met jou en Stip op de rug gezien: jullie en hij, tegenover elkaar. Stip zwaait al. Een tik, waar ook, en jij zwaait terug. Doet het
## kind niets, dan zwaait jouw konijn na een paar tellen vanzelf.
func _zwaai_terug(t: Control) -> void:
	var rand: Control = await Dakrand.op(r, t, ["speler", "maatje"], VOORAAN)
	if r.gestopt or not is_instance_valid(rand): return
	t.gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): r.wachten.getikt("dier", "speler"))
	var stip := func() -> void:
		_doe("maatje", "wuif", 1200)
		_doe("speler", "blij", 500)
	if not await r.lok("dier:speler", stip): return
	r.hoor("ster")
	_doe("speler", "wuif", 2600)
	_doe("maatje", "juich", 2600)
	await r.pauze(2.6)
	if is_instance_valid(rand): await rand.weg()

# ------------------------------------------------------------------ 5 en 6: slapen

func _slapen() -> void:
	if not await r.lok("tik:bedden", func() -> void: r.grapje("bedden")): return
	r.hoor("plof", -4.0)
	r.paneel.stil()
	await r.samen([r.loop.bind("speler", "speler_bed"), r.loop.bind("maatje", "maatje_bed")])
	if r.gestopt: return
	_liggen()
	r.hoor("plof", -8.0)
	await _baba_bedenkt_zich()
	if r.gestopt: return
	await r.zeg([WELTERUSTEN, "slaap_lekker_arnab"])
	if r.gestopt: return
	r.hoor("snurk", -12.0)
	await r.pauze(0.6)

func _liggen() -> void:
	for id: String in ["speler", "maatje"]:
		var d := _wie(id)
		if d == null: continue
		d.zet_neer(r.wereld.staplek(id + "_bed"))
		d.draai(r.wereld.staplek_kijkt(id + "_bed"))
		d.houding = "slaapt"

## Hij loopt terug naar het luik. Halverwege bedenkt hij waar hij is, en de laatste stukjes doet hij op zijn buik.
func _baba_bedenkt_zich() -> void:
	if _wie("baba") == null: return
	await r.loopt("baba", "baba_half")
	var hij := _wie("baba")
	if r.gestopt or hij == null: return
	if not Hoofd.rust:
		hij.draai(0)
		await r.pauze(0.5)
		hij.doe("schrik", 700)
		r.hoor("boing", -10.0)
		await r.pauze(0.8)
		if r.gestopt or not is_instance_valid(hij): return
		hij.houding = "lig"
		r.hoor("plof", -6.0)
		await r.pauze(0.3)
		var van: Vector2 = r.wereld.staplek("baba_half")
		var naar_: Vector2 = r.wereld.staplek("baba_luik") + Vector2(-1.0, 3.0)
		for i in 4:                                          # schuif, en even rust
			var t := hij.create_tween()
			t.tween_method(func(q: float) -> void: hij.zet_neer(van.lerp(naar_, (i + q) / 4.0)), 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			r.hoor("wapper", -14.0)
			await r.pauze(0.5)
			if r.gestopt or not is_instance_valid(hij): return
	r.zet("baba", "dak/baba_luik")
	_in_het_luik("", 0.0)
	await _op_de_treden(KOP["dut"], 0.6, 1)
	if not r.gestopt: _in_het_luik("dut")

## Zonder woorden: het dak in het donker, met jouw bord dat licht geeft. In de toren gaat het lichtje een raam lager. En op het plein glimt een vijfde deur, bij de bakker.
func _nacht() -> void:
	r.paneel.stil()
	r.kade = r.kade.merged({"zwaai": ZWAAI}, true)
	await r.pauze(1.6)
	if r.gestopt: return
	r.zoom("toren_slaap")                                    # met jou en Stip er nog op
	await r.pauze(1.5)
	if r.gestopt: return
	r.hoor("lucifer", -10.0)
	Daknacht4.slot4(r)
	r.beeld("bakkerdeur", "")
	await r.pauze(1.5)
	if r.gestopt: return
	r.zoom("bakker")
	await r.pauze(1.0)
	if r.gestopt: return
	r.hoor("lantaarn", -5.0)
	Daknacht4.slot4(r)
	await r.pauze(2.8)
	if r.gestopt: return
	r.zoom("")
	await r.pauze(1.4)

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var dak: Dictionary = Platen.punten("dak")
	var werk: Dictionary = Platen.punten("werkplaats")
	var uit := Reis.vooruit(["werkplaats", "dak"], ["baba", "baba@kussens", "rana"], true)
	for q: Array in [[dak, [["hut", "ranaa"], ["roepbord", "baabaa"]]], [{"borden": werk["borden_4"]}, [["rivier", "nahr"], ["winkel", WINKEL]]]]: uit.append_array(Roepen.vooruit([], q[0], q[1]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([WINKEL, "kwast:" + HIER]))
	uit.append(func(bij_: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij_.size)["vlak"].size.round()
		bij_.add_child(v)
		v.vraag(HAA, "los", "pijlen"))
	for l in LETTERS:
		uit.append(func(bij_: Control) -> void:              # zijn bootje, in de haven
			var b := Bootje.maak(l, dak["boot"])
			b.lading = "nacht"
			b.doek = false
			b.wakker = true
			bij_.add_child(b))
		uit.append(func(bij_: Control) -> void:              # en de lucht, zo groot als het beeld
			var bordwerk: GDScript = load("res://kern/regie/bordwerk.gd")
			var v := TekenVlak.new()
			v.stijl = "lucht"
			v.vlak = false
			v.regel = bordwerk.REGEL
			v.size = Vector2(bij_.size.x, bij_.size.y * 0.66)
			v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, bordwerk.LUCHT))
			bij_.add_child(v)
			v.vraag(l, "los", "hoofd"))
	for q: Array in [[WINKEL, "goud"], [HIER, "weg"]]: uit.append(func(bij_: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij_.size)["bord"]
		bij_.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for plaatje: String in ["kraampje", "hand"]: uit.append(func(bij_: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij_.add_child(t))
	uit.append(func(_b: Control) -> void: for n: String in ["binnen", "gloed"]: Platen.ding("dak", "torenraam#" + n))
	uit.append(func(_b: Control) -> void: for n: String in ["0", "1", "2", "kijkt", "dicht", "leest", "poot1", "poot2", "poot3", "zwaait0", "zwaait1"]: Platen.ding("dak", "torenraam4#" + n))
	for namen: Array in [["brom", "elastiek", "plop", "lantaarn", "splasj", "stap_hout"], ["lichtjes_sliert", "bootje_vaart", "bootje_aan", "bootje_neuriet", "bootje_sist", "bij_zoemt", "hut_puft"],
			["snurk", "krabbelt", "klop", "blub", "kwast_streek"], ["beddeurtje_open", "beddeurtje_dicht", "ster", "plof", "boing", "wapper", "lucifer", "einde"]]: uit.append(func(_b: Control) -> void: Geluid.haal_vast(namen))
	return uit
