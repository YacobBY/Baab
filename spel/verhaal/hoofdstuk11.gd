# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 11, het eerste van verhaal 3. De deur: Kaaf. Wat er gebeurt staat in docs/VERHAAL-3.md (hoofdstukje 1); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal bij de grote trap, 's ochtends. Alles gaat na elkaar; na elke taak kan een kind stoppen.

const Trap := preload("res://plekken/grotetrap/trap.gd")
const Leeuwkomt := preload("res://plekken/grotetrap/leeuwkomt.gd")
const KAAF := "kaaf"
const WOORD := "kitaab"
const OP_DE_DEUR := ["tik:boekdeur", "tik:luikje"]      ## kloppen mag overal op de deur
## Van dichtbij: [keer, x in het midden, en hoeveel er boven uit beeld schuift], eerst op een telefoon en dan op een tablet. Zo zie je zijn ogen in het luikje, en ook wie eronder staat.
const BIJ_HET_LUIKJE := [[1.45, 138.0, 128.0], [1.3, 138.0, 128.0]]
const LUIKJE := Vector2(129, 211)      ## daar kijken ze naar: het luikje ...
const BORD := Vector2(135, 166)        ## ... en het bord erboven
const KAAF_OPZIJ := Vector2(178, 239)  ## daar gaat Kaaf hangen als Rana uit de kar springt: anders hangt hij voor haar neus
const IN_ZIJN_HAND := Vector2(-3, -7)   ## het boekje dat Baba je voorhoudt, vanaf zijn voet: laag, dan blijft zijn gezicht vrij
const OP_JE_RUG := Vector2(4, -28)     ## Stip achter jouw oren, vanaf jouw voet: haar ogen kijken er net tussendoor
const KIJKT_EVEN_S := 1.5              ## s: zo lang kijkt het stemmetje als je zomaar klopt of aan het lint trekt

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"grotetrap": _trap}
	if r.van_voren():
		r.zet("baba", "grotetrap/baba", {"plaat": "baba@plank"})
		r.beeld("grotetrap/kar", "kar#doek")
		r.sluit("leeszaal")                                  # wat de deur doet staat bij de grapjes
		r.sluit("markt", "straks_eerst_het_boek")
	await r.begin("grotetrap")
	await r.taken([
		r.taak("boekje", "grotetrap", "vanzelf", _boekje),
		r.taak("baba_klopt", "grotetrap", "vanzelf", _baba_klopt).na("boekje"),
		r.taak("klop", "grotetrap", OP_DE_DEUR, _wie_ben_jij, ["hint_bij_de_deur", "hint_bij_het_luikje"]).na("baba_klopt").zegt("klop_nog_eens").gloeit(),
		r.taak("wakker", "grotetrap", "vanzelf", _wakker).na("klop"),
		r.taak("timmeren", "grotetrap", "vanzelf", _timmeren).na("wakker"),
		r.taak("kar", "grotetrap", "tik:kar", _kar, ["hint_kijk_bij_de_trap", "hint_iets_dat_krult"]).na("timmeren").zegt("die_kar_krult").gloeit(),
		r.taak("in_je_boekje", "grotetrap", "vanzelf", _in_je_boekje).na("kar"),
		r.taak("deur", "grotetrap", OP_DE_DEUR + ["tik:boekdeurbord"], _deur, ["hint_kijk_bij_de_trap", "hint_bij_de_grote_deur"]).na("in_je_boekje").zegt("nu_de_deur").gloeit(),
		r.taak("bord", "grotetrap", "vanzelf", _bord).na("deur"),
		r.taak("open", "grotetrap", "vanzelf", _open).na("bord")])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _trap() -> void:
	r.opschrift("boekdeur", WOORD, "alles" if r.is_af("bord") else [])
	r.opschrift("wijzer", "jaa", "alles")
	r.grapjes = {"toren": ["dat_raam_is_leeg"], "wijzer": ["die_weet_het_zelf_niet"], "wijzerbord": _wijzerbord, "leeslint": _lint, "boekdeur": _geklopt, "luikje": _geklopt, "leeuw": _knippert,
		"boekdeurbord": _slapen_nog if not r.is_af("bord") else r.lees_bord.bind(WOORD)}
	for kant: String in ["links", "rechts"]: r.grapjes["trap_" + kant] = _treden.bind(kant)
	r.naamdier("grotetrap/yasmin", "jaasamien", "yasmin_naam")      # ze zwemt op het water rechts van de deur; haar bordje komt pas als Sien thuis is
	r.geen_grapje("luikje")                                  # het gaat alleen open als er iemand achter zit
	if r.is_af("kar"): r.geen_grapje("kar")
	_krult()

# ------------------------------------------------------------------ waar je op kunt tikken

## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Een tik op het bord is ook een tik op de wijzer: de pijl erboven tolt rond.
func _wijzerbord() -> void:
	r.grapje("wijzer")
	r.tussendoor(["die_weet_het_zelf_niet"])

## Stip hupt drie treden op, en weer af.
var _hupt := false
func _treden(kant: String) -> void:
	r.tussendoor(["straks_eerst_het_boek"])
	if _hupt or not r.op_plek() or not r.wachten.wacht_nu: return
	_hupt = true
	await Trap.hup(r, kant)
	_hupt = false

func _knippert() -> void: if _dier("leeuw") != null: _dier("leeuw").doe("knipper", 130)

## Klopt het kind op de deur terwijl het verhaal erop wacht, dan komt het luikje vanzelf. Anders kijkt het stemmetje even wie er is.
func _geklopt() -> void:
	r._zei_bij.erase("boekdeur")
	r._zei_bij.erase("luikje")
	if r.wachten.wacht_nu and "ding:boekdeur" in r.wachten.mogelijk() and r.wachten.getikt("tik", "boekdeur"): return      # een tik op het luikje telt ook
	if _dier("leeuw") != null: _knippert()
	else: _ogen_even(0.5)

## Je trekt aan het lint: er vallen boeken om, en dan: sst! De plek doet dat zelf.
func _lint() -> void:
	r._zei_bij.erase("leeslint")
	_ogen_even(2.4)

## De ogen kijken even door het luikje, en het gaat weer dicht. Er klinkt niets dat het verhaal nog moet zeggen, en het verhaal onthoudt het niet.
var _gluurt := false
func _ogen_even(na: float) -> void:
	var w := r.wereld
	if _gluurt or not _kan_nu() or r.is_af("bord") or Hoofd.rust: return
	_gluurt = true
	await r.pauze(na)
	if _hier(w) and r.wachten.wacht_nu and not r.les() and _dier("leeuw") == null:
		var m: Array = r.kade["luikje"]["midden"]
		Geluid.speel("luikje_open", -3.0)
		w.zet_beeld("luikje", "luikje#half")
		await r.pauze(0.16)
		if _hier(w):
			w.zet_beeld("luikje", "luikje#open")
			var ogen := Kijkgat.los(w, "leeuw@ogen/dicht#0", [m[0], m[1], r.kade["luikje"]["laag"]], "dieren")
			await r.pauze(0.2)
			if is_instance_valid(ogen): ogen.wissel("leeuw@ogen/omlaag#0")
			await r.pauze(KIJKT_EVEN_S)
			if is_instance_valid(ogen): ogen.queue_free()
		if _hier(w):
			Geluid.speel("luikje_dicht", -4.0)
			w.zet_beeld("luikje", "luikje#half")
			await r.pauze(0.25)
		if _hier(w): w.zet_beeld("luikje", "luikje#dicht")
	_gluurt = false

## Keek het stemmetje net al door het luikje, dan gaat dat eerst weer dicht.
func _luikje_open() -> void:
	await r.tot(func() -> bool: return not _gluurt, 4.0)
	await Trap.luikje(r, true)

# ------------------------------------------------------------------ hulpjes

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)

## Is het kind nog op deze plek? Het kan intussen weg zijn. (Zonder soort erbij: wat weg is heeft er geen meer.)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w

## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in r.wereld.dieren():
		var d := _dier(id)
		if d.loopt() or d.houding != "" or id == "leeuw": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Zij kijken hierheen (kunstpixels), ook als dat achter hen is. Rana niet: van achteren is ze alleen een strik.
func _kijk(px: Vector2, wie: Array[String] = ["speler", "maatje", "baba"]) -> void:
	for id in wie: if _dier(id) != null and not _dier(id).loopt() and _dier(id).houding == "": _dier(id).kijk_naar(px, true)

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Naar een stuk van de plek waar geen `zoom` voor is in zijn .json.
func _van_dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var q: Array = waar[1 if r.wereld.ruim() else 0]
	r.wereld.van_dichtbij(q[0], q[1], q[2])

# ------------------------------------------------------------------ 1: het boekje

func _boekje() -> void:
	await r.pauze(0.4)
	await _zeg(["vandaag_zoeken_we_het_boek", "staat_ons_briefje_erin", "baba_het_ligt_hier_binnen", "baba_hier_een_boekje"])
	var baba := _dier("baba")
	if baba == null: return
	var waar: Vector2 = (baba.voet() + IN_ZIJN_HAND).round()         # hij houdt het je voor
	var boekje := Boekje.Los.new()
	boekje.scale = Vector2.ONE / PixelVak.PX
	boekje.position = waar
	boekje.z_index = baba.z_index + 1
	r.wereld.toneel().add_child(boekje)
	r.hoor("plop", -6.0)
	var uit := await r.lok("dier:baba", func() -> void:
		if not r.op_plek() or not is_instance_valid(boekje): return
		_wip(boekje, waar)
		for i in 3: r.wereld.deeltjes().glans((waar + Vector2(randf_range(-10.0, 10.0), randf_range(-8.0, 6.0))).round(), i * 0.15))
	if is_instance_valid(boekje): boekje.queue_free()
	if not uit: return
	await r.krijg_boekje(waar)
	_doe("speler", "blij", 700)
	await _zeg("een_heel_klein_boek")

func _wip(s: Node2D, waar: Vector2) -> void:
	if Hoofd.rust: return
	var t := s.create_tween()
	t.tween_method(func(q: float) -> void: s.position = (waar - Vector2(0.0, absf(sin(q * TAU)) * 5.0)).round(), 0.0, 1.0, 0.6)

# ------------------------------------------------------------------ 2 en 3: het luikje

func _baba_klopt() -> void:
	_op_je_plek()
	await _zeg("baba_klop_jij_maar")
	if not await r.lok("tik:boekdeur", _wijst_naar_de_deur): return
	await _klop()
	await Leeuwkomt.kijkt(r, "baba")
	_kijk(LUIKJE)
	await r.groet("leeuw", "man_anta")
	await _zeg("baba_van_de_borden")
	_kijk(LUIKJE)
	await r.zeg("leeuw_eerst_lezen")
	await _luikje_dicht()
	r.zoom("")
	r.kijk_naar_ons()
	await _zeg("wat_een_klein_stemmetje")
	r.zeg("klop_nog_eens")                                   # het kind mag al tikken

func _wijst_naar_de_deur() -> void:
	var baba := _dier("baba")
	if baba == null: return
	baba.draai(3)
	baba.doe("wijs", 1000)
	for i in 4: r.wereld.deeltjes().glans((LUIKJE + Vector2(randf_range(-14.0, 14.0), randf_range(-6.0, 20.0))).round(), i * 0.15)

## Klop, klop. Het luikje schuift open, en jullie staan eronder.
func _klop() -> void:
	r.grapje("boekdeur")
	_op_je_plek()
	_van_dichtbij(BIJ_HET_LUIKJE)
	await r.pauze(0.7)
	_kijk(LUIKJE)
	await _luikje_open()

func _luikje_dicht() -> void:
	await Leeuwkomt.dicht(r)
	await Trap.luikje(r, false)

func _wie_ben_jij() -> void:
	await _klop()
	await Leeuwkomt.kijkt(r, "speler")                       # hij zoekt Baba, en ziet dan alleen de puntjes van jouw oren
	await r.groet("leeuw", "man_anta")
	await _zeg("wie_ben_jij_vraagt_hij")
	_kijk(LUIKJE)
	var zei := await r.antwoorden()
	if r.gestopt: return
	await Leeuwkomt.knikt(r)
	await r.zeg("leeuw_dat_wil_ik_opschrijven" if zei else "leeuw_zo_stil")
	r.hoor("bladzijde")
	await r.pauze(0.9)
	await r.zeg("leeuw_in_mijn_boek_slaapt_alles")
	await _luikje_dicht()
	r.zoom("")

# ------------------------------------------------------------------ 4: wat er al is

func _wakker() -> void:
	r.kijk_naar_ons()
	_doe("maatje", "juich", 700)
	await _zeg("dan_maken_wij_het_wakker")
	await r.wek(["baa", "alif"])

func _timmeren() -> void:
	_kijk(BORD)
	await r.zeg("twee_slapen_er_nog")
	await _zeg("baba_nog_iets_timmeren")
	if r.gestopt: return
	r.loopt("baba", "markt")                                 # hij sjokt weg; intussen beweegt er iets bij de trap
	await r.pauze(1.6)
	r.hoor("giechel", -6.0)
	r.beeld("kar", "kar#krult0")
	r.kijk_naar("kar")
	r.zeg("die_kar_krult")                                   # het kind mag al tikken

# ------------------------------------------------------------------ 5 en 6: de kar

## Zolang het verhaal op de kar wacht krult er iets onder het doek uit, en af en toe giechelt het.
func _krult() -> void:
	var w := r.wereld
	var keer := 0
	while _hier(w) and not r.is_af("kar"):
		await r.pauze(0.45)
		if not _hier(w) or not r.is_af("timmeren") or not r.wachten.wacht_nu or r._wacht["wat"] != "kar": continue
		keer += 1
		w.zet_beeld("kar", ["kar#krult0", "kar#krult1", "kar#krult0", "kar#krult1", "kar#beweeg0", "kar#beweeg1"][keer % 6])
		if keer % 14 == 0 and not r.bezig(): r.hoor("giechel", -9.0)

func _kar() -> void:
	r.zoom("kar")
	_op_je_plek()                                            # na de tik sta je voor de kar, en daar springt straks iemand uit
	r.hoor("doek")
	for b: String in ["glijdt0", "glijdt1", "open"]:
		r.beeld("kar", "kar#" + b)
		await r.pauze(0.18)
	r.geen_grapje("kar")
	await r.pauze(0.3)
	await r.verschijn(KAAF, "kar")
	await _zeg(["hij_heet_kaaf", "hij_zegt_k", "roep_zijn_naam"])
	await r.nazeggen(KAAF)
	if r.gestopt: return
	if is_instance_valid(r.figuur): await r.figuur.vlieg(KAAF_OPZIJ, 0.35)
	r.beeld("kar", "kar#leeg")
	r.hoor("boing", -4.0)
	await r.springt("rana", "kar", "rana")                   # naast de kar, en niet erachter: daar zie je haar gezicht niet
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 450)
	await r.groet("rana", "anaa_hoenaa")
	await _zeg("rana_die_krul_is_van_mij")
	r.zoom("")
	r.kijk_naar_ons()
	await r.naar_het_vlak()
	if (await r.schrijf(KAAF, "los", "gleuf", ["omlaag_langs_de_vloer"])).is_empty(): return
	r.hoor("letter_kaaf")
	await r.zeg(["kaaf_geen_lichtje", "kaaf_is_thuis"])
	await r.meeroepen(KAAF)
	await r.thuis(KAAF)

## Een lege bladzijde, en die is van jou.
func _in_je_boekje() -> void:
	if not await r.schrijf_in_boekje(KAAF, "pijlen", ["nu_in_je_boekje"]): return
	await r.pauze(0.6)
	r.boekje_dicht()
	r.kijk_naar("boekdeurbord")
	r.zeg("nu_de_deur")                                      # het kind mag al tikken

# ------------------------------------------------------------------ 7: het bord van de deur

func _deur() -> void:
	r.hoor("klop")                                           # zo doet een tik meteen iets, ook als Stip nog praat
	_op_je_plek()
	await r.fluister(WOORD, "boekdeur")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _bord() -> void:
	if not _net("deur"): await r.fluister(WOORD, "boekdeur")
	var al := range(2).filter(func(i: int) -> bool: return r.is_af("letter_%d" % i)).size()
	if al == 0 and not await r.stap_in_het_bord(WOORD, 0, {"al": [2, 3], "zinnen": ["kaaf_laat_zijn_krul_thuis"]}): return
	if not await r.schrijf_bord(WOORD, {"wie": ["kind", "kind", "er", "er"], "hulp": ["gleuf", "pijlen"], "streepje": ["hoofd", ""], "al": al, "na": func(i: int) -> void: r.af("letter_%d" % i)}): return
	if await r.lees(WOORD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("boek")      # dat blijft hangen tot Stip zegt wat het is
	await r.zeg(["kitaab_dat_is_een_boek", "rana_die_deur_een_boek"])
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("boekdeur")
	r.beeld("boekdeurbord", "boekdeurbord#licht")
	r.hoor("lantaarn")
	r.grapjes["boekdeurbord"] = r.lees_bord.bind(WOORD)

# ------------------------------------------------------------------ 8: daar is die muis weer

func _open() -> void:
	r.praten.fluisteraars.erase("boekdeur")
	r.zoom("")
	await _opzij()
	_kijk(LUIKJE)
	await Trap.deur(r, true)
	await _niest()
	await Leeuwkomt.ogen(r)
	_kijk(LUIKJE, ["speler"])
	await r.zeg("daar_is_die_muis_weer")
	if not await r.lok("dier:leeuw", _knippert): return
	await r.samen([Leeuwkomt.leeuw.bind(r), func() -> void:
		await _opzij()                                       # na de tik staan jullie vlak voor hem
		await r.pauze(0.9)
		_doe("rana", "schrik", 700)
		await _achter_je_oren()])
	await r.zeg("dat_is_geen_muis")
	r.houding("leeuw", "sst")
	r.hoor("sst")
	await r.pauze(0.7)
	await r.zeg("leeuw_kom_maar_binnen")

## Jullie gaan naast de deur staan: dan is de hele opening te zien.
func _opzij() -> void: await r.samen([r.loop.bind("maatje", "maatje_opzij"), r.loop.bind("speler", "speler_opzij")])

## Ha... tsjie! Al dat stof.
func _niest() -> void:
	r.hoor("nies")
	_doe("maatje", "kijk", 360)
	await r.pauze(0.34)                                      # daar komt de tsjie
	_doe("maatje", "schrik", 500)
	await r.pauze(0.7)

## Stip springt op je rug, en kijkt tussen je oren door. Ze houdt haar staart achter haar rug: haar gouden stip hangt anders onder het bord. Daar blijft ze: tikt het kind nog ergens op, dan
## loopt je dier erheen met haar op zijn rug.
func _achter_je_oren() -> void:
	var w := r.wereld
	var m := _dier("maatje")
	var jij := _dier("speler")
	if m == null or jij == null: return
	var van: Vector2 = m.voet()
	r.hoor("zwiep", -6.0)
	jij.draai(0)
	_doe("speler", "schrik", 600)
	var daar := func() -> Vector2: return (jij.voet() + OP_JE_RUG).round()
	var zit := func(q: float) -> void: if is_instance_valid(m) and is_instance_valid(jij): m.zit_op((van.lerp(daar.call(), q) - Vector2(0.0, sin(q * PI) * 18.0)).round(), "", 0, jij.z_index - 1)
	var er := [Hoofd.rust]
	zit.call(1.0 if er[0] else 0.0)
	var blijft := func() -> void:
		while _hier(w) and is_instance_valid(m) and is_instance_valid(jij):
			if er[0] and (m._zat.is_empty() or m.loopt() or m.position != daar.call()): zit.call(1.0)
			m.staart_weg = true
			await r.get_tree().process_frame
	blijft.call()
	if er[0]: return
	var t := m.create_tween()
	t.tween_method(zit, 0.0, 1.0, 0.45)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)
	er[0] = true

# ------------------------------------------------------------------ klaarzetten

static func vooruit() -> Array[Callable]:
	var hier := Platen.punten("grotetrap")
	var uit := Reis.vooruit(["grotetrap"], ["baba@plank", "baba", "rana", "leeuw@ogen", "leeuw@deur", "leeuw"])
	uit.append_array(Roepen.vooruit(["baa", "alif"], hier, [["boekdeur", WOORD], ["wijzer", "jaa"]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(KAAF, float(hier["kar"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(KAAF, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(KAAF + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([WOORD]))
	for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(WOORD, Woorden.woord(WOORD)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", "boek").tex
		bij.add_child(t))
	for namen: Array in [["boekje_open", "boekje_dicht", "luikje_open", "luikje_dicht"], ["klop", "bladzijde", "doek", "boing", "letter_kaaf"], ["boekdeur_open", "nies", "sst", "lantaarn", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
