# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 30, het laatste van verhaal 6. De nacht: welkom. Wat er gebeurt staat in docs/VERHAAL-6.md (hoofdstukje 5); de nummers hieronder zijn die van de stappen daar.
## Het begint in de avond op het plein, bij de fontein die droog staat, gaat naar de kade, en eindigt met de toren op zee. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Het speelse stuk van deze nacht is de straal van de fontein (_speel_met_de_straal): waar het water neerkomt gebeurt iets, en het kind mag er blijven spelen zo lang als het wil. Pas als het door de
## poort loopt, of als het lang niets doet, gaat het verhaal verder op de kade.
## Er staan nooit meer dan twee dieren naast jou en Stip. Het hondje slaapt, en telt niet mee.

const Pleinavond := preload("res://plekken/plein/pleinavond.gd")
const Kadenacht6 := preload("res://plekken/kade/kadenacht6.gd")

const FONTEIN := "maa_hamza"
const LIJST := "djaa_a"
const WELKOM := "marhaban"
const EIGEN := "welkom"                ## zo heet het bord dat het kind hier schildert (EigenBord): verhaal 7 kan ernaar vragen
const LETTERS: Array[String] = ["haa_dik", "qaaf", "ajn", "ghajn"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"haa_dik": "nu_haa_dik", "qaaf": "nu_qaaf", "ajn": "nu_ajn", "ghajn": "en_nu_ghajn"}
const POTTEN: Array[String] = ["rood", "geel", "blauw"]
const WELTERUSTEN := "groet:baba:toesbihoena_alaa_chajr"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_FONTEIN := ["tik:fontein", "tik:fonteinbord"]
const DE_LIJST := ["tik:lijst6", "dier:nabil"]
const PIJP := Vector2(193, 196)        ## kunstpixels van het plein: de mond van de pijp ...
const KURK := Vector2(150, 268)        ## ... en waar Yasmin met de kurk vandaan hupt
const ZEE := Vector2(226, 130)         ## kunstpixels van de kade: daar kijken ze naar ...
const LUCHT := Vector2(170, 60)        ## ... en hier schrijft het kind
const OOG := Vector2(214, 128)         ## op zee, tussen de plank en de bootjes: daar knipoogt de walvis
const ZAKT := [0.0, 8.0, 20.0, 34.0]   ## zo ver hangt de plank lager, bij elk beeldje van zijn ketting
const RINKEL_S := 9.0                  ## s: zo vaak rinkelt het belletje van verhaal 5, heel zacht, bij wie het kreeg
## Waar het water neerkomt (kunstpixels van het plein, van links naar rechts), en wie daar nat wordt.
const NAT := {"maatje": [44.0, 76.0], "speler": [76.0, 116.0], "ketel": [120.0, 146.0], "baba": [146.0, 178.0]}
const NAT_S := 1.1                     ## s: zo lang duurt het tot het nog eens iets doet

var r: Regie
var _nat := {}                         ## wie -> wanneer hij het laatst nat werd
var _hang: Node2D                      ## het bord van het kind, klein op de plank

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.plekken = {"plein": _plein, "kade": _kade, "zee": _zee}
	if r.van_voren(): _hoe_het_begint()
	await r.begin("plein", {"avond": true, "staplek": "speler6"})
	await r.taken([
		r.taak("pijp", "plein", "vanzelf", _de_pijp),
		r.taak("bord", "plein", DE_FONTEIN, _het_oudste_bord, ["hint_het_bord_van_de_fontein"]).na("pijp").zegt("wat_mist_er_nog_tik_maar").gloeit(),
		r.taak("straal", "plein", "vanzelf", _speel_met_de_straal).na("bord"),
		r.taak("bootjes", "kade", "vanzelf", _bootjes).na("straal"),
		r.taak("lijst", "kade", DE_LIJST, _hij_kwam, ["hint_kijk_bij_nabil"]).na("bootjes").zegt("nabil_klopt_dit").gloeit().anders_vanzelf(),
		r.taak("briefje", "kade", "tas:briefje", _briefje, ["hint_op_je_tas"]).na("lijst").gloeit().anders_vanzelf(),
		r.taak("welkom", "kade", "vanzelf", _iets_aardigs).na("briefje"),
		r.taak("verf", "kade", POTTEN.map(func(k: String) -> String: return "tik:" + _pot(k)), _verf, ["hint_kijk_bij_baba", "hint_drie_potten"]).na("welkom").zegt("er_moet_iets_aardigs_hangen").gloeit(),
		r.taak("plank", "kade", "vanzelf", _schilder).na("verf"),
		r.taak("omhoog", "kade", "vanzelf", _omhoog).na("plank"),
		r.taak("aan", "kade", "tik:plank6", _het_gaat_aan).na("omhoog").zegt("tik_op_je_bord_dan_gaat_het_aan").gloeit().anders_vanzelf(),
		r.taak("slapen", "kade", "vanzelf", _slapen).na("aan"),
		r.taak("haven", "kade", "vanzelf", _de_haven).na("slapen"),
		r.taak("nacht", "zee", "vanzelf", _de_zee_zakt).na("haven").brengt(),
	])
	await r.slot()

func _hoe_het_begint() -> void:
	r.zet("baba", "plein/baba6", {"plaat": "baba@rand", "houding": "zit"})
	r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@lijst", "houding": "schrijft"})
	r.zet("hond", "kade/hond6", {"plaat": "hondje", "houding": "slaapt"})      # op Nabils voet
	for q: Array in [["poortbord", "poortbord#licht"], ["stadsbord", "stadsbord#licht"]]: r.beeld("kade/" + q[0], q[1])
	for waar: String in ["werkplaats", "heuvel"]: r.sluit(waar, "nog_niet_klaar")
	r.sluit("kade", "dicht_eerst_het_bord")

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _plein() -> void:
	Geluid.sfeer("plein" if r.is_af("bord") else "nacht")    # in de laag van het plein klatert de fontein, en die staat nu droog
	Pleinavond.zet(r)
	Pleinavond.ketel(r, r.is_af("straal"))
	r.opschrift("fontein", FONTEIN, "alles" if r.is_af("bord") else [0, 1])
	if r.is_af("bord"): r.zet_straal({"bij": _valt})
	r.grapjes = {"fontein": _de_fontein_spuit if r.is_af("bord") else Pleinavond.gorgelt.bind(r), "bakkerluik": Pleinavond.chaira.bind(r)}
	if r.is_af("bord"): r.grapjes["fonteinbord"] = r.lees_bord.bind(FONTEIN)
	_rinkelt()
	_naar_de_kade_als_het_stil_blijft()

func _kade() -> void:
	Geluid.sfeer("nacht")
	Kadenacht6.zet6(r, LETTERS.filter(_is_thuis))
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara", "alles")
	if LETTERS.any(_is_thuis) and not r.is_af("welkom"): r.opschrift("lijst", LIJST, "alles" if r.is_af("lijst") else [])
	if r.is_af("plank"): _hang_eigen_bord(0.0 if r.is_af("omhoog") else ZAKT[-1])
	_zet_ons_neer()
	_leg_grapjes()
	_rinkelt()
	if r.is_af("omhoog") and not r.is_af("aan") or r.is_af("slapen"): r.zoom("haven")      # op een lage tablet valt de plank anders half buiten beeld
	if r.is_af("slapen"): _wij_zijn_weg()

func _zee() -> void: Zee.nacht(r)

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)

## Wat een tik op de kade doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"schelpenmand": r.schelpen_vrij, "toren5": _de_toren, "hond": _het_hondje_droomt, "poortbord": r.lees_bord.bind("baab"), "stadsbord": r.lees_bord.bind("manaara"),
		"plank6": ["daar_hoort_nog_iets_op"]}
	if r.is_af("lijst"): r.grapjes["lijst6"] = _nog_een_streepje
	if r.is_af("aan"): Kadenacht6._gloeit(r)
	elif r.is_af("plank"): r.grapjes.erase("plank6")

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _nu(ding: String) -> String: return str(r.reis.beelden.get(ding, [""])[0])

## Een tik op de rand of op de pijp: hij schiet nog eens hoog op, en zij zegt zelf wat ze is.
func _de_fontein_spuit() -> void:
	r._zei_bij.erase("fontein")
	r.hoor("fontein_spuit")
	if r.op_plek(): r.wereld.deeltjes().strooi("druppel", PIJP, 10, 26.0)
	for w: String in Pleinavond.POTEN: _zwaait(w)
	await r.ding_zegt("fonteinbord", FONTEIN)

func _de_toren() -> void:
	r.hoor("klepper_ver")
	r.tussendoor(["welterusten_qamar"])

func _het_hondje_droomt() -> void: r.hoor("snurk", -14.0)

var _streepjes := 0
## Djaa'a! En Nabil zet er een streepje bij.
func _nog_een_streepje() -> void:
	r._zei_bij.erase("lijst6")
	if r.bezig(): return
	await r.ding_zegt("lijst6", LIJST)
	if not r.op_plek(): return
	_schrijft_op()

## Het belletje van de goudsmid rinkelt af en toe, bij wie het in verhaal 5 kreeg: Rana (thuis, achter het plein), Nabil op zijn kruk, of heel ver weg in de toren.
func _rinkelt() -> void:
	var w := r.wereld
	var db := -INF
	if r.reis.plek == "plein" and Staat.heeft("belletje_rana"): db = -14.0
	elif r.reis.plek == "kade": db = -10.0 if Staat.heeft("belletje_nabil") else -17.0 if Staat.heeft("belletje_toren") else -INF
	if db == -INF: return
	var s := 0.0
	while true:
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or not is_instance_valid(w) or w != r.wereld or r.is_af("haven"): return
		if r._spreekt != "" or r._bord_praat or r._wacht["soort"] == "roep": continue
		s += r.get_process_delta_time()
		if s < RINKEL_S: continue
		s = 0.0
		r.hoor("belletje_klein", db)

# ------------------------------------------------------------------ samen kijken, praten en juichen

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id).get("wie", "stip")).replace("stip", "maatje"))
		await r.zeg(id)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt(): continue
		if id == wie: d.draai(0)
		else: d.kijk_naar(hij.voet())

## Jij en Stip kijken hierheen (kunstpixels).
func _kijk(px: Vector2) -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null and not _dier(id).loopt(): _dier(id).kijk_naar(px, true)

func _juich(ms := 900) -> void: for id: String in ["speler", "maatje"]: _doe(id, "juich", ms)

func _gaan_naar(speler: String, maatje: String) -> void: await r.samen([r.loop.bind("speler", speler), r.loop.bind("maatje", maatje)])

## Komt het kind terug in het spel, dan staan jij en Stip waar jullie toen stonden.
func _zet_ons_neer() -> void:
	var w := r.wereld
	var hier := ["speler6_pot", "maatje6_pot"] if r.is_af("welkom") and not r.is_af("aan") else ["speler6", "maatje6"]
	for k: Array in [["speler", hier[0]], ["maatje", hier[1]]]: if w.dier(k[0]) != null:
		w.dier(k[0]).zet_neer(w.staplek(k[1]))
		w.dier(k[0]).draai(w.staplek_kijkt(k[1]))

func _wij_zijn_weg() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: _dier(id).visible = false

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf

## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken; dan `wijst` ze het aan. Zoals in hoofdstukje 5, 10, 15 en 25.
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

func _wijs_het_speldje() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"]))

## Hier kan het kind op tikken: het kleine bord schommelt aan zijn touwen.
func _bord_wiebelt() -> void:
	var b := r.bord
	if Hoofd.rust or b == null or not is_instance_valid(b): return
	var t := b.create_tween()
	for h: float in [0.07, -0.06, 0.04, -0.02, 0.0]: t.tween_property(b, "rotation", h, 0.14).set_trans(Tween.TRANS_SINE)

static func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

# ------------------------------------------------------------------ 1: ghhh, doet de pijp

func _de_pijp() -> void:
	await r.pauze(0.5)
	await r.zeg("we_zijn_weer_thuis")
	if r.gestopt: return
	_doe("baba", "kijk", 1600)
	r.samen([Pleinavond.gorgelt.bind(r)])
	await r.pauze(1.0)                                       # eerst hoor je haar, dan vraagt hij het
	await _zeg("baba_ze_doet_zo_raar")
	if r.gestopt: return
	await Pleinavond.gorgelt(r)
	_kijk(PIJP)
	if r.gestopt: return
	var u: Dictionary = await r.schrijf("ghajn", "los", "pijlen", ["dat_geluid_ken_je"])
	if u.is_empty() or r.gestopt: return
	r.hoor("letter_ghajn")
	await r.zeg("roep_zijn_naam")
	await r.meeroepen("ghajn")
	if r.gestopt: return
	await _hij_springt_in_de_pijp()
	if r.gestopt: return
	await r.samen([Pleinavond.kurk.bind(r), func() -> void:
		await r.pauze(0.3)
		_juich()])
	if r.gestopt: return
	_yasmin_neemt_hem_mee()
	await r.pauze(0.9)
	await Pleinavond.gorgelt(r)                              # er komt nog steeds geen water: een druppel
	await r.zeg("dit_bord_slaapt_al_sinds")
	if r.gestopt: return
	r.kijk_naar("fonteinbord")
	if r.op_plek() and r._opschriften.has("fontein"): r._opschriften["fontein"].brom()
	r.hoor("brom")
	r.zeg("wat_mist_er_nog_tik_maar")                        # het kind mag al tikken

## De letter die het kind net schreef springt met een boog in de pijp, en gorgelt daar alles los.
func _hij_springt_in_de_pijp() -> void:
	if not r.op_plek() or r.vlak == null or not is_instance_valid(r.vlak): return r.sluit_vlak()
	var a: Vector2 = r.vlak.get_global_rect().get_center()
	r.sluit_vlak()
	var hij := LetterFiguur.maak("ghajn", 60.0)
	hij.lichtjes = true
	hij.goud = true
	r._boven.add_child(hij)
	hij.position = a
	var b: Vector2 = r.wereld.op_scherm(PIJP)
	_kijk(PIJP)
	r.hoor("zwiep")
	if not Hoofd.rust:
		hij.doe("stuiter")
		var top := Vector2((a.x + b.x) * 0.5, minf(a.y, b.y) - 120.0)
		var t := hij.create_tween()
		t.tween_interval(0.25)
		t.tween_method(func(d: float) -> void:
			hij.position = a.lerp(top, d).lerp(top.lerp(b, d), d)
			hij.scale = Vector2.ONE * lerpf(1.0, 0.16, d * d), 0.0, 1.0, 0.75)
		await r.tot(func() -> bool: return not is_instance_valid(t) or not t.is_running(), 2.0)
	if is_instance_valid(hij): hij.queue_free()
	r.hoor("plop")
	for i in 2:
		if r.gestopt: return
		await Pleinavond.gorgelt(r)
	r.hoor("letter_ghajn", -4.0)
	r.toon("fontein", [{"schud": 1}, {"schud": 1}])
	await r.pauze(0.45)

## Yasmin duikt onder de kurk uit, en hupt ermee weg. Ze had er al een.
func _yasmin_neemt_hem_mee() -> void:
	if not r.op_plek() or Hoofd.rust: return
	var q := Platen.ding("grotetrap", "yasmin#zwemt0")
	if q == null: return
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = 3900
	s.material = r.wereld.licht_voor()
	s.position = KURK
	r.wereld.toneel().add_child(s)
	r.hoor("eend_kwak")
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = (KURK + Vector2(0, -absf(sin(d * PI)) * 10.0)).round(), 0.0, 1.0, 0.4)
	t.tween_interval(0.25)
	t.tween_method(func(d: float) -> void: s.position = (KURK + Vector2(150.0 * d, 40.0 * d - absf(sin(d * PI * 5.0)) * 9.0)).round(), 0.0, 1.0, 1.9)
	t.tween_callback(s.queue_free)
	await r.pauze(1.6)
	r.hoor("eend_kwak", -6.0)

# ------------------------------------------------------------------ 2: het oudste bord, en de straal

func _het_oudste_bord() -> void:
	_kijk(PIJP)
	r.toon_bord(FONTEIN, ["goud", "goud", "dof"])
	await r.pauze(0.4)
	await r.fluister(FONTEIN)
	if r.gestopt: return
	var klaar: Variant = await _met_hints(["hint_omhoog", "hint_denk_aan_de_meeuw"], "wat_mist_er_nog_tik_maar", _de_meeuw_roept, r.schrijf_bord.bind(FONTEIN, {"al": 2, "hulp": "hoofd"}))
	if klaar != true or r.gestopt: return
	r.stap("fontein_lezen")
	if await r.lees(FONTEIN, false) == "" or r.gestopt: return
	await r.zeg("maa_dat_is_water")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("fontein")
	r.af("bord")                                             # gelezen: wie nu weggaat ziet haar straks stromen
	Pleinavond.stroomt(r)
	Geluid.sfeer("plein")

func _de_meeuw_roept() -> void:
	r.hoor("meeuw", -8.0)
	_bord_wiebelt()

## De straal schiet op tot boven de daken, en buigt mee met de vinger. Baba zit eronder.
func _speel_met_de_straal() -> void:
	r.stap("straal")
	r.paneel.stil()
	r.kijk_naar_ons()
	_kijk(PIJP - Vector2(0, 120))
	r.zeg([])
	var ramen := func() -> void:
		await r.pauze(1.4)
		if r.gestopt: return
		_baba_wordt_nat()
		await Pleinavond.ramen_open(r)
	ramen.call()
	_juich(1200)
	_hij_wiegt()
	if not await r.straal({"bij": _valt}): return
	await r.tot(func() -> bool: return _nu("plein/poot6_" + Pleinavond.POTEN[-1]).begins_with("poot6"), 4.0)
	if r.gestopt: return
	_baba_wordt_nat()
	_ketel_vol()
	_kijk_naar("baba")
	_doe("baba", "kijk", 1300)
	await r.pauze(1.1)
	await r.groet("baba", "jaa_salaam")
	if r.gestopt: return
	await _zeg("baba_nat_maar_genoeg")
	if r.gestopt: return
	r.kijk_naar_ons()
	r.open("kade")
	r.af("straal")
	r.grapjes["fontein"] = _de_fontein_spuit
	r.grapjes["fonteinbord"] = r.lees_bord.bind(FONTEIN)

## Pakt het kind hem nog niet, dan wiegt de straal zelf een paar keer opzij: zo zie je dat hij kan buigen.
func _hij_wiegt() -> void:
	if Hoofd.rust: return
	await r.pauze(1.9)
	for ver: float in [-46.0, 40.0, -30.0, 0.0]:
		if r.gestopt or not r._zee_("straal").hangt() or r._zee_("straal").leeft(): return
		var b: StraalBeeld = r._zee_("straal").beeld
		b._wil = Vector2(ver, -b.hoogst)
		await r.pauze(0.75)

## Hier komt het water neer (kunstpixels), terwijl het kind stuurt: wie daar zit wordt nat, de ketel loopt vol, en onder een raam zwaait een poot.
func _valt(p: Vector2) -> void:
	if not r.op_plek(): return
	r._stil = 0.0
	var wie := "raam" + str(clampi(int(p.x / 68.0), 0, 3))
	for w: String in NAT: if p.x >= NAT[w][0] and p.x < NAT[w][1]: wie = w
	var nu := Time.get_ticks_msec() / 1000.0
	if nu - float(_nat.get(wie, -INF)) < NAT_S: return
	_nat[wie] = nu
	match wie:
		"baba":
			_baba_wordt_nat()
			r.hoor("water_tik")
			_doe("baba", "blij", 900)
		"ketel": _ketel_vol()
		"speler", "maatje":
			r.hoor("water_tik")
			_doe(wie, "juich", 800)
			if _dier(wie) != null: r.wereld.deeltjes().strooi("druppel", _dier(wie).voet() - Vector2(0, 34), 6, 14.0)
		_: _zwaait({"raam0": "deur", "raam1": "raam", "raam2": "luik", "raam3": "dak"}[wie])

func _baba_wordt_nat() -> void:
	if _dier("baba") == null or r.reis.dieren.get("baba", {}).get("plaat", "") == "baba@druipt": return
	r.hoor("splasj")
	r.zet("baba", "", {"plaat": "baba@druipt", "houding": "zit"})
	r.wereld.deeltjes().strooi("druppel", _dier("baba").voet() - Vector2(0, 40), 12, 18.0)

func _ketel_vol() -> void:
	if _nu("plein/ketel6") == "ketel6#vol":
		r.hoor("water_tik", -6.0)
		r.toon("ketel6", [{"hop": 3}, {"hop": 1}])
	else: Pleinavond.ketel(r, true)

## Een poot die voelt of het regent, wipt op; elk raam heeft zijn eigen toon.
func _zwaait(welk: String) -> void:
	if not _nu("plein/poot6_" + welk).begins_with("poot6"): return
	Geluid.toon("lampion_wip", [0, 4, 7, 12][Pleinavond.POTEN.find(welk)], -6.0)
	r.toon("poot6_" + welk, [{"hop": 6}, {"hop": 2}])

## Na de straal mag het kind blijven spelen zo lang als het wil. Doet het niets, ook niet nu Stip de poort aanwees, dan brengt het verhaal het naar de kade.
func _naar_de_kade_als_het_stil_blijft() -> void:
	var w := r.wereld
	while is_instance_valid(r) and not r.gestopt and is_instance_valid(w) and w == r.wereld:
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or not r.is_af("straal") or not r.wachten.wacht_nu: continue
		if r._zee_("straal").leeft(): r._stil = 0.0
		elif r._hint_nr > r._hints.size() and r._stil > 5.0 and r._vrij():
			r.wachten._breng = true
			return

# ------------------------------------------------------------------ 3: de laatste vier van nu

func _bootjes() -> void:
	if not LETTERS.any(_is_thuis):
		_kijk(ZEE)
		await r.pauze(0.4)
		await _zeg("nabil_nog_acht_buiten")
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()
		_kijk(LUCHT)
		var zinnen: Array = (["op_zee_nog_donker"] if over.size() == LETTERS.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], _wijs_het_speldje, r.schrijf_een_van.bind(over, "hoofd", "lucht", zinnen, [], ["groter_zo_groot_als_de_lucht"]))
		if wie == null or not wie in over: continue          # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	r.wereld.kijk_omhoog(false)
	_kijk(ZEE)
	await r.samen([r.zeg.bind("vierentwintig_bootjes_binnen"), _ze_wippen])
	if r.gestopt: return
	r.kijk_naar_ons()
	r.kijk_naar("lijst6")
	r.zeg("nabil_klopt_dit")                                 # het kind mag al tikken

## De letter is goud: hij valt uiteen, en gaat in de stad overal aan. Het kind roept hem, zijn bootje vaart de haven in, elk op zijn eigen manier, en Nabil schrijft het op.
func _komt_thuis(l: String) -> void:
	r.kijk_naar_ons()
	_juich()
	await r.strooi(r.kade["nacht6"]["stad"][l])
	r.sluit_vlak()
	if r.gestopt: return
	Kadenacht6.gaat_aan(r, l)
	_kijk(ZEE)
	await r.samen([Kadenacht6.draait_bij6.bind(r, l, 2.2), r.meeroepen.bind(l)])
	if r.gestopt: return
	_onderweg(l)
	await Kadenacht6.vaart_binnen6(r, l)
	if r.gestopt: return
	_opgeschreven()
	r.kijk_naar_ons()

## Vier keer hetzelfde verveelt. Wat het bootje zelf doet staat in kadenacht6.gd; dit doet wie er kijkt: bij Qaaf klept er iemand terug, heel ver weg, en van het straaltje van Ghajn schrikt de meeuw.
func _onderweg(l: String) -> void:
	match l:
		"haa_dik": _doe("maatje", "wuif", 1200)
		"qaaf":
			await r.pauze(1.7)
			r.hoor("klepper_ver", -4.0)
		"ajn":
			await r.pauze(1.3)                               # en jij knipoogt terug
			_doe("speler", "blij", 700)
		"ghajn":
			await r.pauze(1.1)
			r.hoor("meeuw", -10.0)

## Bij elk bootje hetzelfde woord. Bij het eerste komt het op de lijst te staan, en daarna zet hij er een streepje bij.
func _opgeschreven() -> void:
	if not is_instance_valid(r._opschriften.get("lijst")): r.opschrift("lijst", LIJST, [])
	_schrijft_op()

func _schrijft_op() -> void:
	r.hoor("pen_krast")
	r.toon("lijst6", [{"hop": 2}, {"hop": 1}])
	if not r.op_plek(): return
	_streepjes += 1
	var s := Streepje.new()
	s.position = _punt(r.kade["borden"]["lijst"]["midden"]) + Vector2(-20.0 + 8.0 * (_streepjes % 6), -24.0)
	s.z_index = 4000
	r.wereld.toneel().add_child(s)

## De vier van nu wippen op, van waar je begint met lezen, elk met zijn eigen toon.
func _ze_wippen() -> void:
	var rij := LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return Kadenacht6.PLAATS6[a] < Kadenacht6.PLAATS6[b])
	await r.pauze(0.4)
	for l: String in rij:
		if r.gestopt: return
		var b := Kadenacht6.boot(r, l)
		if b != null: b.hop()
		r.hoor("letter_" + l, -4.0)
		await r.pauze(0.36)

# ------------------------------------------------------------------ 4: hij kwam

func _hij_kwam() -> void:
	r.houding("nabil", "laat_zien")
	r.toon_bord(LIJST, _goud(LIJST))
	r.stap("lijst_lezen")
	await r.pauze(0.4)
	await r.zeg("die_letters_ken_je_allemaal")
	if await r.lees(LIJST, false) == "" or r.gestopt: return
	await r.zeg("djaa_a_hij_kwam")
	if r.gestopt: return
	r.sluit_bord()
	Kadenacht6.lijst(r, "licht")
	r.wakker("lijst")
	r.hoor("lantaarn")
	r.af("lijst")
	_leg_grapjes()
	r.houding("nabil", "")
	await _zeg("nabil_vierentwintig_keer")
	r.houding("nabil", "schrijft")
	if r.gestopt: return
	r.kijk_naar_ons()
	r.hoor("glinster")                                       # in je tas gaat iets licht geven

## Van de drie doffe vormen was er een goud. Nu gaat ook de laatste aan: het vogeltje, dat het kind net op de fontein zette.
func _briefje() -> void:
	if not r.op_plek(): return
	r.hoor("papier")
	var groot := Briefje.new()
	groot.r = r
	r._boven.add_child(groot)
	groot.beweeg("ver", 1.0, 0.5, Tween.TRANS_BACK)
	await r.pauze(0.9)
	if r.gestopt or not is_instance_valid(groot): return
	r.hoor("letter_hamza")
	groot.beweeg("wakker", 1.0, 0.7, Tween.TRANS_SINE)
	await r.pauze(0.8)
	await r.zeg(["waaw_en_dan_het_vogeltje", "de_eerste_letter_slaapt_nog"])
	if r.gestopt or not is_instance_valid(groot): return
	groot.beweeg("ver", 0.0, 0.4, Tween.TRANS_QUAD)
	await r.pauze(0.4)
	if is_instance_valid(groot): groot.queue_free()
	r.hoor("papier", -6.0)
	r.ruil("briefje", "briefje_hamza")
	await r.pauze(0.3)

# ------------------------------------------------------------------ 5: welkom

func _iets_aardigs() -> void:
	r.sluit("plein", "nog_niet_klaar")                       # tot hier mocht het kind terug naar de straal; nu blijft het op de kade, en hangt er geen pijl meer bij de poort
	_kijk(ZEE)
	await _zeg("nabil_straks_komen_de_laatste")
	if r.gestopt: return
	r.zet("baba", "kade/poort6", {"plaat": "baba@druipt"})
	r.loopt("baba", "baba6_potten")
	_gaan_naar("speler6_pot", "maatje6_pot")
	await _zeg(["er_moet_iets_aardigs_hangen", "wat_zei_nabil_eerste_dag"])
	if r.gestopt: return
	_kijk_naar("nabil")
	r.houding("nabil", "")
	await r.groet("nabil", "marhaban")
	if r.gestopt: return
	await r.tot(func() -> bool: return _dier("baba") == null or not _dier("baba").loopt(), 6.0)
	if r.gestopt: return
	Kadenacht6.lijst(r, "")
	for k in POTTEN: await _zet_pot_neer(k)
	r.kijk_naar_ons()

func _pot(k: String) -> String: return "verfpot6_" + k

## Met een boogje uit Baba's poten.
func _zet_pot_neer(k: String) -> void:
	if r.gestopt: return
	r.beeld("kade/" + _pot(k), _pot(k))
	var b := _dier("baba")
	if b != null and not Hoofd.rust:
		var d: Dictionary = r.wereld.ding(_pot(k))
		var van: Vector2 = b.voet() - Vector2(0, 14) - d["px"]
		var t := r.wereld.create_tween()
		t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, van * (1.0 - q) - Vector2(0, sin(q * PI) * 20.0)), 0.0, 1.0, 0.35)
		await r.pauze(0.35)
	r.hoor("klop")
	await r.pauze(0.08)

func _verf() -> void:
	var koos := r.wachten._op.trim_prefix("verfpot6_")
	if not koos in POTTEN: koos = POTTEN[1]
	r.hoor("plop")
	for k in POTTEN: if k != koos:
		if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(_pot(k))["px"], 6, 10.0)
		r.beeld("kade/" + _pot(k), "niets")
	await r.pauze(0.2)

## De pot die er nog staat is de kleur die het kind koos; is hij al weg, dan staat ze op het bord.
func _kleur() -> String:
	for k in POTTEN: if _nu("kade/" + _pot(k)) == _pot(k): return k
	return str(Staat.gegevens.get("eigen_borden", {}).get(EIGEN, {}).get("kleur", POTTEN[1]))

func _schilder() -> void:
	if not r.is_af("geschilderd"):
		await _vijf_letters()
		if r.gestopt or not r.is_af("geschilderd"): return
	else:                                                    # het kind was klaar met schilderen, en ging toen weg: dan hangt zijn bord er meteen weer
		Kadenacht6._zet(r, "plank6", "plank6#zak3")
		r.toon_eigen_bord(EIGEN)
		r._deed[WELKOM] = true
		await r.pauze(0.5)
	if r.gestopt: return
	r.stap("plank_lezen")
	if await r.lees(WELKOM, false) == "" or r.gestopt: return
	await r.zeg("marhaban_hallo_en_welkom")
	if r.gestopt: return
	r.af("plank")                                            # het is af en gelezen: wie nu weggaat ziet het straks op de plank staan
	await _op_de_plank(_kleur())
	_leg_grapjes()

func _vijf_letters() -> void:
	var kleur := _kleur()
	r.samen([Kadenacht6.zakt.bind(r)])                       # de lege plank komt naar je toe
	if r.op_plek():
		_kijk(r.wereld.ding(_pot(kleur))["px"])
		await _doop_de_kwast(r.wereld.op_scherm(r.wereld.ding(_pot(kleur))["px"] - Vector2(-6, 34)))
	if r.gestopt: return
	r.toon_bord(WELKOM, ["weg", "weg", "weg", "weg", "weg"])
	r.bord.toon_plaatje("opendeur")
	await r.pauze(0.4)
	await r.fluister(WELKOM)
	if r.gestopt: return
	_een_streepje_mag_ook()
	var klaar: Variant = await _met_hints(["hint_de_plank_weet_het", "hint_tik_op_de_plank"], "hint_tik_op_de_plank", _bord_wiebelt, r.schrijf_bord.bind(WELKOM,
		{"hulp": ["hoofd", "hoofd", "hoofd", "pijlen", "hoofd"], "streepje": ["", "", "", "pijlen", ""], "kwast": kleur, "eigen": EIGEN, "plaatje": "opendeur", "zinnen": [[], [], ["raa_geeft_geen_hand_opnieuw"], [], []]}))
	if klaar == true and not r.gestopt: r.af("geschilderd")      # vijf letters is veel: die hoeft het nooit over te doen

const EEN_S := 6.5                     ## s stil met een streepje
## Zet het kind maar een van de twee an-streepjes, dan vraagt Stip om het tweede. Komt dat niet, dan zegt het bord wat er staat ("ba"), en springt het tweede er zelf bij, in dezelfde verf: zo staat er
## op het bord wat het kind straks leest.
func _een_streepje_mag_ook() -> void:
	var gedaan := [null]                                     # in een rij: het vlak kan al weg zijn
	while is_instance_valid(r) and not r.gestopt and not r.is_af("geschilderd"):
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): continue
		var v := r.vlak
		if v.teken != Schrijver.KLINKERS["anstreepjes"] or v._fase != "schrijft" or v._pen or v._mist.is_empty() or v._lijnen.is_empty() or v._stil < EEN_S or r._spreekt != "": continue
		if gedaan[0] == v._nr: continue
		gedaan[0] = v._nr
		await r.bordwerk()._klinkt("stuk_ba", "ba")
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak) or r.vlak._mist.is_empty() or r.vlak._fase != "schrijft" or r.vlak._pen: continue
		r.vlak._lijnen.append(r.vlak._mist[0])
		r.vlak._gloei([])
		r.vlak._inkt.teken(r.vlak._lijnen)
		r.vlak._stap = 0
		r.vlak._stil = 0.0
		r.hoor("kwast_streek")

## Je kwast vliegt uit je tas, en gaat er even in, in de pot op de grond (een punt op het scherm).
func _doop_de_kwast(b: Vector2) -> void:
	var k := r.paneel.vakje("tas/kwast")
	if Hoofd.rust or k == null: return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("spul", "tas/kwast").tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	k.modulate.a = 0.0
	var a := k.get_global_rect().get_center()
	var top := Vector2((a.x + b.x) * 0.5, minf(a.y, b.y) - 60.0)
	r.hoor("zwiep")
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = a.lerp(top, d).lerp(top.lerp(b, d), d), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		t.tween_property(s, "position", b + Vector2(0, 12), 0.16)
		t.tween_property(s, "position", b, 0.16)
	await r.pauze(0.62)
	r.hoor("blub")
	await r.pauze(0.66)
	if is_instance_valid(k): k.modulate.a = 1.0
	if is_instance_valid(s): s.queue_free()

## Het bord van het kind op de plank, in zijn eigen kleur; `laag` = zoveel lager hangt ze nu aan haar kettingen.
func _hang_eigen_bord(laag: float) -> void:
	if not r.op_plek() or not EigenBord.is_er(EIGEN): return
	if is_instance_valid(_hang): _hang.queue_free()
	_hang = EigenBord.maak(EIGEN, r.kade["borden"]["plank"])
	r.wereld.toneel().add_child(_hang)
	_hang.set_meta("hier", _hang.position)
	_hang.position.y += laag

## Het grote bord wordt klein, en gaat naar zijn plank, die laag hangt.
func _op_de_plank(kleur: String) -> void:
	if not r.op_plek(): return
	r.zoom("")
	var hier: Dictionary = r.kade["borden"]["plank"]
	var midden := _punt(hier["midden"]) + Vector2(0, ZAKT[-1])
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	r.beeld("kade/" + _pot(kleur), "niets")
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = (float(hier["breed"]) + 6.0) * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.7)
		t.tween_property(b, "position", r.wereld.op_scherm(midden) - Vector2(b.size.x * 0.5, b.size.y * klein * 0.5), 0.7)
		await r.pauze(0.7)
	if is_instance_valid(b): b.queue_free()
	if not r.op_plek(): return
	_hang_eigen_bord(ZAKT[-1])
	r.hoor("klop")
	r.wereld.deeltjes().strooi("ster", midden, 10, 26.0)
	_kijk(midden)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 6: jouw bord gaat aan

## Nabil trekt aan de ketting, en het bord gaat omhoog, met de letters mee.
func _omhoog() -> void:
	r.houding("nabil", "")
	_gaan_naar("speler6_pot", "maatje6_pot")                 # wie dichterbij staat valt op een tablet buiten beeld
	r.zoom("haven")
	await r.pauze(0.9)
	if r.gestopt: return
	_doe("nabil", "wuif", 1200)
	var mee := func() -> void:
		for i in [3, 2, 1, 0]:
			if is_instance_valid(_hang): _hang.position.y = _hang.get_meta("hier").y + ZAKT[i]
			await r.pauze(0.26)
	mee.call()
	await Kadenacht6.hijst(r)
	if r.gestopt: return
	if is_instance_valid(_hang): _hang.position = _hang.get_meta("hier")
	_kijk(_punt(r.kade["borden"]["plank"]["midden"]))
	r.hoor("klop")
	await r.pauze(0.3)
	r.zeg("tik_op_je_bord_dan_gaat_het_aan")                 # het kind mag al tikken

func _het_gaat_aan() -> void:
	_kijk(ZEE)
	_juich(1400)
	await Kadenacht6.plank_aan(r, _kleur())
	if r.gestopt: return
	await _het_grote_oog()
	r.hoor("klepper_ver")
	await r.pauze(1.3)
	if r.gestopt: return
	r.af("aan")
	_leg_grapjes()
	r.zoom("")
	_gaan_naar("speler6", "maatje6")
	await _zeg("baba_dat_hangt_daar_goed")

## Ver op zee komt de walvis even boven, kijkt naar het licht, en knipoogt.
const WALVIS := [["ver_duik#2", 0.16], ["ver_duik#1", 0.16], ["ver_duik#0", 0.18], ["ver#0", 0.35], ["ver#1", 0.35], ["ver#0", 0.35], ["ver_blij#0", 0.55], ["ver#0", 0.5], ["ver_duik#0", 0.18], ["ver_duik#1", 0.16], ["ver_duik#2", 0.16]]
func _het_grote_oog() -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var hij: Variant = Kijkgat.los(w, "walvis/" + WALVIS[0][0], [OOG.x, OOG.y])
	hij.z_index = 3
	r.hoor("adem_groot", -10.0)
	for q: Array in WALVIS:
		if not is_instance_valid(hij) or w != r.wereld: return
		hij.wissel("walvis/" + q[0])
		if q[0] == "ver_blij#0": r.hoor("bootje_neuriet", -8.0)
		await r.pauze(q[1])
	if is_instance_valid(hij): hij.queue_free()

# ------------------------------------------------------------------ 7 en 8: slapen, en het laatste beeld

func _slapen() -> void:
	_kijk(ZEE)                                               # jij en Stip kijken nog een keer om
	await r.pauze(0.8)
	_kijk_naar("baba")
	await r.zeg([WELTERUSTEN, "slaap_lekker_arnab"])
	if r.gestopt: return
	await r.pauze(0.4)

## Zonder woorden: de haven met vierentwintig lantaarns, en jouw bord erboven.
func _de_haven() -> void:
	r.paneel.stil()
	for id: String in ["baba", "nabil", "hond"]: r.weg(id)
	_wij_zijn_weg()
	Kadenacht6.slot6(r)
	await r.pauze(1.2)
	if r.gestopt: return
	_ze_wippen()
	await r.pauze(2.6)

## De toren in het maanlicht. De zee zakt, tree voor tree; achter het onderste raam gaat het lichtje uit, en de mist komt aan. Kreeg hij het pakje, dan hoor je hem gaan.
func _de_zee_zakt() -> void:
	r.paneel.stil()
	if Staat.heeft("belletje_toren"): _hij_is_op_weg()
	await Zee.zakt(r)
	await r.pauze(0.6)

func _hij_is_op_weg() -> void:
	if not await r.tot(func() -> bool: return _nu("zee/toren") == "toren#uit", 12.0): return
	for i in 3:
		await r.pauze(0.7)
		r.hoor("belletje_klein", -14.0 - i * 2.0)

# ------------------------------------------------------------------ kleine dingen

## Een streepje van Nabils pen: het licht op boven de lijst, en verdwijnt.
class Streepje extends Node2D:
	const LANG := 1.6
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
		if _t > LANG: queue_free()
	func _draw() -> void:
		var a := minf(1.0, (LANG - _t) * 2.0)
		var hoog := roundf(9.0 * minf(1.0, _t / 0.18))
		draw_rect(Rect2(-2, -1, 4, hoog + 2), Color(1.0, 0.85, 0.42, 0.35 * a))
		draw_rect(Rect2(-1, 0, 2, hoog), Color(1.0, 0.95, 0.70, a))

## Het briefje van dichtbij. Eerst zoals het sinds verhaal 2 is, en dan gaat ook het vogeltje aan (`wakker`). Het komt uit de tas, en gaat er weer in.
class Briefje extends Control:
	const MAAT := Vector2(92, 68)      ## kunstpixels van de plaat
	var r: Regie
	var ver := 0.0                     ## 1 = groot in beeld, 0 = in de tas
	var wakker := 0.0                  ## 1 = het vogeltje is goud
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_process(0.0)
	func beweeg(wat: String, naar: float, s: float, hoe: Tween.TransitionType) -> void:
		if Hoofd.rust: set(wat, naar)
		else: create_tween().tween_property(self, wat, naar, s).set_trans(hoe).set_ease(Tween.EASE_OUT)
	func _process(_delta: float) -> void:
		if not is_instance_valid(r) or not r.op_plek(): return      # het kind ging weg, en het doek doet er lang over
		var v: Rect2 = r.wereld.veilig()
		var k := r.paneel.vakje("tas/briefje")
		var tas := k.get_global_rect().get_center() if k != null else Vector2(v.get_center().x, r.paneel.position.y + 40.0)
		var breed := minf(v.size.x - 32.0, (r.paneel.position.y - v.position.y) * 0.5 * MAAT.x / MAAT.y)
		var groot := clampf(floorf(breed / MAAT.x / PixelVak.PX * 2.0) * 0.5, 1.0, 3.0) * PixelVak.PX
		size = MAAT * lerpf(0.36 * PixelVak.PX, groot, ver)
		position = (tas.lerp(Vector2(v.get_center().x, v.position.y + 14.0 + MAAT.y * groot * 0.5), ver) - size * 0.5).round()
		queue_redraw()
	func _draw() -> void:
		var al := Platen.plaat("spul", "briefje_waaw" if wakker < 1.0 else "briefje_hamza")
		if al != null: draw_texture_rect(al.tex, Rect2(Vector2.ZERO, size), false)
		var nu := Platen.plaat("spul", "briefje_hamza")
		if nu != null and wakker > 0.0 and wakker < 1.0: draw_texture_rect(nu.tex, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, wakker))
		if wakker > 0.0 and wakker < 1.0: draw_texture_rect(TekenLicht.gloed(), Rect2(size * Vector2(0.0, 0.18), size.y * Vector2(0.62, 0.62)), false, Color(1.0, 0.93, 0.6, sin(wakker * PI) * 0.8))

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier: Dictionary = Platen.punten("kade")["nacht6"]
	var uit := Reis.vooruit(["plein", "kade", "zee"], ["baba@rand", "baba@druipt", "nabil@lijst", "hondje"], true)
	uit.append_array(load("res://kern/regie/schelpen.gd").klaar())
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([FONTEIN, "kwast:" + WELKOM]))
	for l in LETTERS:
		uit.append(func(bij: Control) -> void:               # zijn bootje, in de haven
			var b := Bootje.maak(l, Platen.punten("kade")["boot"].merged(hier["boot"], true))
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
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("ghajn", 60.0)))
	for q: Array in [[FONTEIN, "goud"], [LIJST, "goud"], [WELKOM, "weg"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "druppel"], ["licht", "bootjekade"], ["licht", "opendeur"], ["spul", "briefje_waaw"], ["spul", "briefje_hamza"], ["figuren", "walvis/ver#0"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for q: Array in [["plein", "fontein6#vol0"], ["kade", "plankglans6#geel"], ["zee", "toren#licht"], ["grotetrap", "yasmin#zwemt0"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.ding(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["fontein_gorgel", "druppel", "kurk", "eend_kwak", "splasj", "fontein_spuit", "water_tik", "ketel_vol"], ["luik_open", "luik_dicht", "plop", "lampion_wip", "zwiep", "brom"], ["lichtjes_sliert", "lantaarn", "bootje_aan", "bootje_klept", "bootje_neuriet",
			"bootje_gorgelt", "haak_zucht", "klepper_ver", "pen_krast"], ["papier", "klop", "blub", "kwast_streek", "ketting", "bord_aan", "adem_groot"], ["belletje_klein", "zee_zakt", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
