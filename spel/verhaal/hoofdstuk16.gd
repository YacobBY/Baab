# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 16, het eerste van verhaal 4. De strandpoort: Sjien. Wat er gebeurt staat in docs/VERHAAL-4.md (hoofdstukje 1); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal bij de poort, op een hete ochtend. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Let op: Sien en Sjien klinken bijna hetzelfde. Het oor krijgt ze nooit vlak na elkaar: na "sien" komt eerst Moenier.

const Druppels := preload("res://plekken/strandpoort/druppels.gd")
const PLEK := "strandpoort"
const SIEN := "sien"
const MIEM := "miem"
const SJIEN := "sjien"
const THEE := "sjaaj"
const ZON := "sjams"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_PAN := ["tik:steelpan", "tik:vuurtje"]
const DE_POORT := ["tik:strandpoort", "tik:poortbord"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"pan": [3.0, 6.5], "druppels": [2.4, 6.5], "pot": [3.2, INF], "poort": [3.6, INF]}
const LANDT_S := 0.62                  ## s tussen twee druppels die landen: zo kun je meetellen
const DRUPPELS_WEG_S := 1.6            ## s: zo lang is de pan weer Sien, na de tweede tik
const TOON := [0, 4, 7]                ## halve tonen: zo klinken de drie lichtjes na elkaar
const OP_JE_HOOFD := Vector2(9, -27)   ## Stip boven op jouw kop, tussen je oren, vanaf jouw voet
const RAND := 1.0                      ## kunstpixels: zo ver blijft een letter die stuitert onder de rand van het beeld
const STRAAL := Color(1.0, 0.95, 0.62, 0.75)

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _strandpoort}
	if r.van_voren():
		r.zet("baba", PLEK + "/baba", {"houding": "zit"})
		r.zet("nabil", PLEK + "/nabil")
	r.sluit("strand")                                        # wat de poort doet staat bij de grapjes
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("pan", PLEK, DE_PAN, _pan, ["hint_kijk_bij_baba", "hint_de_pan_op_het_vuur"]).na("begin").zegt("hoor_je_die_pan").anders_vanzelf(),
		r.taak("moenier", PLEK, "vanzelf", _moenier).na("pan"),
		r.taak("schep", PLEK, "vanzelf", _schep).na("moenier"),
		r.taak("druppels", PLEK, "tik:emmer", _druppels, ["hint_kijk_bij_baba", "hint_de_emmer_met_water"]).na("schep").zegt("baba_schep_jij_water").anders_vanzelf(),
		r.taak("sjien", PLEK, "vanzelf", _sjien).na("druppels"),
		r.taak("water", PLEK, "vanzelf", _water).na("sjien"),
		r.taak("pot", PLEK, "tik:theepot", _pot, ["hint_de_pot_weet_het", "hint_tik_op_de_theepot"]).na("water").zegt("tik_op_de_pot"),
		r.taak("thee", PLEK, "vanzelf", _thee).na("pot"),
		r.taak("schenk", PLEK, "vanzelf", _schenk).na("thee"),
		r.taak("zee", PLEK, "vanzelf", _zee).na("schenk"),
		r.taak("poort", PLEK, DE_POORT, _poort, ["hint_kijk_bij_nabil", "hint_de_grote_gele_deur"]).na("zee").zegt("dan_zetten_wij_het_erop"),
		r.taak("zon", PLEK, "vanzelf", _zon).na("poort"),
		r.taak("open", PLEK, "vanzelf", _open).na("zon"),
		r.taak("hoed", PLEK, "vanzelf", _hoed).na("open"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _strandpoort() -> void:
	var goud: Variant = "alles"
	if not r.is_af("zon"): goud = ([1] if r.is_af("moenier") else []) + ([2] if r.is_af("pan") else [])
	r.opschrift("poort", ZON, goud)
	r.opschrift("theepot", THEE, "alles" if r.is_af("thee") else [])
	if r.is_af("pot") and not r.is_af("thee"): r.praten.fluisteraars["theepot"] = THEE
	if r.is_af("poort") and not r.is_af("zon"): r.praten.fluisteraars["strandpoort"] = ZON
	if r.is_af("zee"): _bij_de_poort()
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"toren": ["dat_raam_is_leeg"], "nabil": _slurf}
	r.grapjes["poortbord"] = r.lees_bord.bind(ZON) if r.is_af("zon") else _slapen_nog
	if not r.is_af("zon"): r.grapjes["strandpoort"] = _rammelt
	else: r.geen_grapje("strandpoort")
	if not r.is_af("druppels"): r.grapjes["emmer"] = _teen_erin
	if r.is_af("sjien"):
		r.geen_grapje("steelpan")                            # anders is de pan bij een tik even leeg, terwijl het water kookt
		r.grapjes["steelpan"] = _pan_zegt
	if r.is_af("thee"):
		r.geen_grapje("theepot")
		r.grapjes["theepot"] = _schenkt_nog_eens
	r.grapjes["parasol"] = _baba_schuift
	if r.is_af("hoed"): r.geen_grapje("parasol")

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Ze rammelt (dat doet de plek zelf), en er valt een straal zon door een kier, op je neus.
func _rammelt() -> void:
	r.tussendoor(["dicht_eerst_het_bord"])
	var jij := _dier("speler")
	if jij == null or Hoofd.rust: return
	await r.pauze(0.15)
	if not is_instance_valid(jij) or not r.op_plek(): return
	jij.draai(0)                                             # hij stond met zijn neus tegen de poort
	var van := Vector2(119, 190)
	var neus: Vector2 = jij.gezicht().get_center() if jij.gezicht().has_area() else jij.vlak().get_center()
	var straal := ColorRect.new()                            # (een lijn zit niet in de kleine Godot)
	straal.color = STRAAL
	straal.size = Vector2(van.distance_to(neus), 5.0)
	straal.pivot_offset = Vector2(0.0, 2.5)
	straal.position = van - straal.pivot_offset
	straal.rotation = van.angle_to_point(neus)
	straal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	straal.z_index = jij.z_index + 1
	r.wereld.toneel().add_child(straal)
	_doe("speler", "knipper", 500)
	r.wereld.deeltjes().strooi("ster", neus, 4, 5.0)
	var t := straal.create_tween()
	t.tween_property(straal, "modulate:a", 0.0, 0.7).set_delay(0.45)
	t.tween_callback(straal.queue_free)

## Hij haalt zijn slurf in, uit de zon, en even later zakt hij er weer uit.
var _in := false
func _slurf() -> void:
	var hij := _dier("nabil")
	if _in or hij == null or hij.loopt() or hij.houding != "": return
	_in = true
	r.hoor("slurf", -4.0)
	if not hij.heeft("sip"): hij.doe("kijk", 900)             # met de parasol op zijn pet
	else:
		hij.houding = "sip"
		await r.pauze(1.8)
		if is_instance_valid(hij) and hij.houding == "sip": hij.houding = ""
	_in = false

## De parasol draait een rondje, en Baba schuift mee met de schaduw.
var _schuift := false
func _baba_schuift() -> void:
	r._zei_bij.erase("parasol")
	var hij := _dier("baba")
	if _schuift or hij == null or Hoofd.rust: return
	_schuift = true
	var thuis := hij.position
	var t := hij.create_tween()
	for x: float in [3.0, -3.0, 0.0]: t.tween_method(func(q: float) -> void: hij.position.x = roundf(thuis.x + q), 0.0 if x == 3.0 else -signf(x) * 3.0 if x != 0.0 else -3.0, x, 0.3)
	await r.tot(func() -> bool: return not t.is_running(), 2.0)
	if is_instance_valid(hij): hij.position = thuis
	_schuift = false

## Stip steekt een teen in de emmer.
var _teen := false
func _teen_erin() -> void:
	if _teen or not _kan_nu(): return
	_teen = true
	await r.loop("maatje", "stip_emmer")
	if _dier("maatje") != null:
		r.hoor("plonsje", -4.0)
		_doe("maatje", "schrik", 450)
		r.tussendoor(["ha_lekker_koud"])
	_teen = false

## Hij zegt zijn naam en zijn klank, nu als Sjien. Nog een tik, en de druppels wippen eraf: "ssss". Even later vallen er drie nieuwe in.
var _op_de_pan: DruppelLicht
var _pan_bezig := false
func _pan_zegt() -> void:
	r._zei_bij.erase("steelpan")
	if _pan_bezig or not _kan_nu(): return
	_pan_bezig = true
	if not is_instance_valid(_op_de_pan) or _op_de_pan.is_queued_for_deletion():
		await _drie_erin()
		if _kan_nu(): await r.naam_en_klank(SJIEN, true)
	else:
		_op_de_pan.wip_weg()
		_op_de_pan = null
		r.hoor("pan_sist")
		if _kan_nu(): await r.klank("klank_sien", true)
		await r.pauze(DRUPPELS_WEG_S)
		if r.op_plek():
			await _drie_erin()
			if _kan_nu(): await r.klank("klank_sjien", true)
	_pan_bezig = false

func _drie_erin() -> void:
	if not r.op_plek(): return
	var d := Druppels.hang(r.wereld.toneel())
	_op_de_pan = d
	for p: Array in r.kade["steelpan"]["lichtjes"]:
		var hier := Vector2(p[0], p[1])
		d.val(hier, func() -> void:
			d.blijf(hier)
			r.hoor("druppel"))
		await r.pauze(0.2)
	await r.pauze(Druppels.VAL_S)
	r.hoor("pan_sj", -3.0)

## "sjaaj!" En Baba schenkt nog eens in.
var _schenkt := false
func _schenkt_nog_eens() -> void:
	r._zei_bij.erase("theepot")
	if _schenkt or not _kan_nu(): return
	_schenkt = true
	await r.lees_bord(THEE)
	if _kan_nu(): await Strandpoort.schenk(r)
	_schenkt = false

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		r.grapje({"pan": "steelpan", "druppels": "emmer", "pot": "theepot", "poort": "strandpoort"}[_wacht_op()])

# ------------------------------------------------------------------ hulpjes

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

func _groet(wie: String, welke: String) -> void:
	await r.tot(r._vrij)
	_kijk_naar(wie)
	await r.groet(wie, welke)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in r.wereld.dieren():
		var d := _dier(id)
		if d.loopt() or d.houding != "": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

# ------------------------------------------------------------------ 1: goedemorgen

func _begin() -> void:
	r.hoor("pan_sist", -6.0)
	await r.pauze(0.5)
	await _zeg("pff_heel_erg_warm")
	await _groet("baba", "sabaahoe_l_chajr")
	await _groet("nabil", "sabaahoe_n_noer")
	await _zeg(["hoorde_je_dat_noer", "baba_zo_n_dorst"])
	if r.gestopt: return
	r.grapje("steelpan")                                     # "sssss"
	r.kijk_naar("steelpan")
	await r.pauze(0.9)                                       # praat Stip er meteen overheen, dan hoor je hem niet
	r.zeg("hoor_je_die_pan")                                 # het kind mag al tikken

# ------------------------------------------------------------------ 2: wat er al is

## Sien heeft geen lichtje, en het kind kent hem: hij is meteen goud. Ziet het kind intussen dat de middelste Miem is, en roept het die, dan mag dat ook: dan is Moenier eerst.
func _pan() -> void:
	_op_je_plek()
	r.zoom("steelpan")
	r.hoor("pan_sist")
	await r.verschijn(SIEN, "steelpan", true)
	_ruimte_boven()
	await r.zeg("die_ken_je_roep_hem")
	if await r.roepen(SIEN, null, [] if r.is_af("moenier") else [MIEM]) == "": return
	if r.roep.werd == MIEM:
		await _miem_wakker()
		if r.gestopt: return
		r.af("moenier")
		await r.zeg("die_ken_je_roep_hem")
		if await r.roepen(SIEN) == "": return
	r.weg_met_figuur()
	r.zoom("")
	await r.wek_op("poort", [2])

func _moenier() -> void:
	r.zoom("moenier")
	r.hoor("muis_mmm", -3.0)
	r.beeld("moenier", "moenier#0")                          # daar hangt zijn staart: nu is hij Miem
	await r.pauze(0.35)
	await r.verschijn(MIEM, "moenier", true)
	_ruimte_boven()
	await r.zeg("wie_hoort_bij_moenier")
	if await r.roepen(MIEM) == "": return
	r.weg_met_figuur()
	r.zoom("")
	await _miem_wakker()

func _miem_wakker() -> void:
	r.beeld("moenier", "moenier#0")
	await r.wek_op("poort", [1])

func _schep() -> void:
	r.kijk_naar("poortbord")
	await r.zeg("die_lijkt_op_sien")
	if r.gestopt: return
	r.kijk_naar_ons()
	r.grapje("emmer")
	r.zeg("baba_schep_jij_water")                            # het kind mag al tikken

## De letter met ogen staat van dichtbij vlak onder de rand van het beeld: dan stuitert hij minder hoog. Het beeld staat hier al stil (verschijn duurt langer dan het inzoomen).
func _ruimte_boven() -> void:
	if not r.op_plek() or r.figuur == null or not is_instance_valid(r.figuur): return
	var rand: float = r.wereld.van_scherm(Vector2(0.0, Hoofd.randen[1])).y
	r.figuur.vrij_boven = maxf(0.0, (r.figuur.position.y + r.figuur.ruimte().position.y * r.figuur.scale.y - rand - RAND) / r.figuur.scale.y)

# ------------------------------------------------------------------ 3 en 4: zo wordt een oude letter een nieuwe

func _druppels() -> void:
	r.grapjes.erase("emmer")
	_op_je_plek()
	await Strandpoort.druppels(r)
	await r.pauze(1.3)
	if r.gestopt: return
	r.zoom("steelpan")                                       # nu wordt het stil
	await r.pauze(0.7)
	r.beeld("steelpan", "steelpan#leeg")                     # de druppels zijn even weg: anders telt een kind er straks zes
	await r.verschijn(SIEN, "steelpan", true)
	await r.pauze(0.3)
	await r.zeg("dit_is_sien")
	await r.klank("klank_sien")
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _lichtjes_erbij()
	await r.pauze(0.4)
	await r.zeg("met_drie_lichtjes_sjien")
	await r.klank("klank_sjien")
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(SJIEN)
	if r.gestopt: return
	r.af("druppels")
	await _schrijf_sjien()

## Er staat nu een Sjien die zijn lichtjes nog niet heeft, precies waar Sien stond: aan de letter zelf verandert niets. Dan landen de druppels, een voor een, elk met een toon, en gaan licht geven.
func _lichtjes_erbij() -> void:
	var was := r.figuur
	var hij := LetterFiguur.maak(SJIEN, was.hoog)
	hij.toont = 0
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	hij._t = was._t
	hij._kop = was._kop
	hij._mond = was._mond
	hij._blik = was._blik
	hij._straks = 30.0                                       # hij houdt zich stil: alleen de lichtjes zijn nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	_ruimte_boven()
	var lucht := Druppels.hang(r.wereld.toneel())
	for i in 3:
		if r.gestopt or not is_instance_valid(hij): break
		lucht.val(hij.lichtje_plek(i), func() -> void:
			if not is_instance_valid(hij): return
			hij.toont = i + 1
			r.hoor("druppel", -2.0)
			Geluid.toon("lichtje_land", TOON[i])
			if r.op_plek(): r.wereld.deeltjes().strooi("ster", hij.lichtje_plek(i), 5, 6.0))
		await r.pauze(LANDT_S)
	await r.pauze(Druppels.VAL_S)
	if is_instance_valid(lucht): lucht.queue_free()
	if is_instance_valid(hij): hij.toont = -1

## Het kind ging na de druppels weg: Sjien komt nog eens uit de pan.
func _sjien() -> void:
	if _net("druppels") and r.is_af("sjien"): return
	r.zoom("steelpan")
	await r.verschijn(SIEN, "steelpan", true)
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _lichtjes_erbij()
	await r.zeg("met_drie_lichtjes_sjien")
	await _schrijf_sjien()

func _schrijf_sjien() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(SJIEN, "los", "gleuf", ["eerst_de_pan"], ["en_nu_drie_lichtjes"])).is_empty(): return
	r.hoor("letter_" + SJIEN)
	await r.zeg(["oude_letter_nieuwe_lichtjes", "sjien_is_thuis"])
	await r.meeroepen(SJIEN)
	await r.thuis(SJIEN)
	if r.gestopt: return
	r.af("sjien")
	_leg_grapjes()

# ------------------------------------------------------------------ 5: thee

func _water() -> void:
	r.kijk_naar_ons()
	Strandpoort.kookt(r)
	await r.pauze(0.7)
	Strandpoort.til_op(r)
	await _zeg("baba_niets_op_mijn_pot")
	Strandpoort.zet_neer(r)
	await _zeg("baba_eerst_lezen")
	if r.gestopt: return
	r.kijk_naar("theepot")
	r.zeg("tik_op_de_pot")                                   # het kind mag al tikken

func _pot() -> void:
	r.zoom("theepot")
	await r.fluister(THEE, "theepot")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _thee() -> void:
	if not _net("pot"): await r.fluister(THEE, "theepot")
	if not await r.schrijf_bord(THEE, {"wie": ["kind", "tas", "kind"], "hulp": "pijlen", "al": _al("thee", 3), "na": func(i: int) -> void: r.af("thee_%d" % i),
		"zinnen": [["de_pan_blijft_hier"], [], ["alif_geen_hand_jaa_alleen"]]}): return
	r._deed[THEE] = true
	if await r.lees(THEE, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("thee")      # dat blijft hangen tot Stip zegt wat het is
	await r.zeg("sjaaj_dat_is_thee")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("theepot")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("theepot")

## Zoveel letters staan er al op dit bord.
func _al(bord: String, hoeveel: int) -> int: return range(hoeveel).filter(func(i: int) -> bool: return r.is_af("%s_%d" % [bord, i])).size()

func _schenk() -> void:
	r.zoom("")
	r.kijk_naar("theepot")
	await Strandpoort.schenk(r)
	await _groet("baba", "jaa_salaam")
	if not await r.lok("tik:glas", _glas_dampt): return
	r.hoor("slok")
	r.beeld("glas", "glas#leeg")                             # jij drinkt mee
	_doe("speler", "blij", 900)
	await r.pauze(0.7)
	await _zeg(["nabil_hete_thee", "baba_juist_koel"])
	if r.gestopt: return
	r.af("schenk")                                           # hier kan een kind ook stoppen
	_leg_grapjes()

func _glas_dampt() -> void:
	if not r.op_plek(): return
	r.grapje("glas")
	for i in 3: r.wereld.deeltjes().glans((r.wereld.vlak_van("glas").get_center() + Vector2(randf_range(-8.0, 8.0), randf_range(-12.0, 4.0))).round(), i * 0.15)

# ------------------------------------------------------------------ 6: de poort

## Nabil staat voor de poort. Tikt het kind erop, dan loopt je dier er niet heen: daar is geen plaats meer, en dan ging het voor Stip staan.
func _bij_de_poort() -> void: if r.op_plek(): for d: String in ["strandpoort", "poortbord"]: r.wereld.sta_bij(d, Vector2(22.25, 28.75))

func _zee() -> void:
	_op_je_plek()
	_bij_de_poort()
	await r.loopt("nabil", "nabil_poort")
	await _zeg("nabil_ik_wil_naar_zee")
	r.grapje("strandpoort")
	await _zeg("nabil_dus_wacht_ik")
	if r.gestopt: return
	r.kijk_naar("poortbord")
	r.zeg("dan_zetten_wij_het_erop")                         # het kind mag al tikken

func _poort() -> void:
	_op_je_plek()
	r.hoor("klop")                                           # zo doet een tik meteen iets, ook als Stip nog praat
	await r.fluister(ZON, "strandpoort")

func _zon() -> void:
	if not _net("poort"): await r.fluister(ZON, "strandpoort")
	if not await r.schrijf_bord(ZON, {"wie": ["kind", "er", "er"], "hulp": "hoofd", "al": 3 if r.is_af("zon_0") else 0, "na": func(i: int) -> void: r.af("zon_%d" % i), "zinnen": [["de_eerste_heeft_lichtjes"]]}): return
	r._deed[ZON] = true
	if await r.lees(ZON, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("grotezon")
	await r.zeg("sjams_dat_is_de_zon")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("poort")
	r.beeld("poortbord", "poortbord#licht")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("strandpoort")
	r.af("zon")
	_leg_grapjes()

# ------------------------------------------------------------------ 7: overal zon

func _open() -> void:
	r.zoom("")
	_op_je_plek()
	await r.loopt("nabil", "nabil_open")                     # uit de weg: de deuren zwaaien open
	await r.pauze(0.2)
	await Strandpoort.open(r, func() -> void: for id: String in ["speler", "maatje", "nabil", "baba"]: _doe(id, "knipper", 1100))
	await r.pauze(0.3)

func _hoed() -> void:
	r.kijk_naar_ons()
	if _dier("nabil") != null: _dier("nabil").draai(0)
	await _zeg("nabil_dan_wil_ik_een_hoed")
	if not await r.lok("tik:parasol", func() -> void: r.grapje("parasol")): return
	await _parasol_op()
	await _groet("nabil", "sjoekran")
	if r.gestopt: return
	r.loop("maatje", "stip_zand")
	await r.pauze(0.25)
	await _stapt_trots()

## De parasol wipt van zijn paal, en landt op zijn pet.
func _parasol_op() -> void:
	r.geen_grapje("parasol")
	await r.tot(func() -> bool: return not r.op_plek() or not r.wereld.ding("parasol")["bezig"], 2.0)      # hij draait nog van de tik: anders staat er straks ook nog een op de paal
	if r.gestopt: return
	r.hoor("plop_los")
	r.beeld("parasol", "parasol#weg")
	var hij := _dier("nabil")
	if hij != null and not Hoofd.rust:
		var heel := Platen.ding(PLEK, "parasol")
		var kap := AtlasTexture.new()
		kap.atlas = heel.tex.atlas
		kap.region = Rect2(heel.tex.region.position, Vector2(heel.tex.region.size.x, 34))
		var s := Sprite2D.new()
		s.texture = kap
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.z_index = 4030
		var van: Vector2 = r.wereld.vlak_van("parasol").position + Vector2(26, 17)
		var naar: Vector2 = hij.voet() + Vector2(6, -50)
		s.position = van
		r.wereld.toneel().add_child(s)
		var t := s.create_tween()
		t.tween_method(func(q: float) -> void: s.position = (van.lerp(naar, q) - Vector2(0.0, sin(q * PI) * 34.0)).round(), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
		if is_instance_valid(s): s.queue_free()
	r.hoor("plof", -6.0)
	r.zet("nabil", "", {"plaat": "nabil@parasol"})
	_doe("nabil", "blij", 700)

## Nabil gaat door de poort, en Stip springt achter hem aan het zand op. Dat is heet! Ze springt op jouw hoofd, en daar blijft ze.
func _stapt_trots() -> void:
	r.hoor("hoeven", -8.0)
	await r.loopt("nabil", "strand")
	if r.gestopt: return
	await r.loop("maatje", "stip_zand")
	r.zeg("au_heet_zand")
	for i in 3:
		_doe("maatje", "schrik", 300)
		r.hoor("boing", -10.0)
		await r.pauze(0.32)
	await _op_je_hoofd()
	await r.tot(r._vrij)
	await r.pauze(0.4)
	r.hoor("zucht_diep")
	await r.pauze(0.5)
	await Strandpoort.zucht(r)
	await r.pauze(0.3)
	if r.gestopt: return
	await r.zeg("wie_zucht_daar")

func _op_je_hoofd() -> void:
	await r.loop("speler", "speler")
	var m := _dier("maatje")
	var jij := _dier("speler")
	if r.gestopt or m == null or jij == null: return
	jij.draai(0)
	r.hoor("zwiep", -6.0)
	await _springt_op(r, m, jij)
	if not r.gestopt: _doe("speler", "schrik", 350)

## Met een boog, en dan blijft ze zitten, ook als het verhaal al uit is. Daarom static: dit loopt nog als het script van het hoofdstukje er niet meer is.
static func _springt_op(r_: Regie, m: Node2D, jij: Node2D) -> void:
	var van: Vector2 = m.voet()
	if not Hoofd.rust:
		var t := m.create_tween()
		t.tween_method(func(q: float) -> void: if is_instance_valid(jij): _zet_op(m, jij, van, q), 0.0, 1.0, 0.55)
		await r_.tot(func() -> bool: return not t.is_running(), 1.5)
	if r_.gestopt or not is_instance_valid(m) or not is_instance_valid(jij): return
	_zet_op(m, jij, van, 1.0)
	_blijft_zitten(m, jij)

static func _zet_op(m: Node2D, jij: Node2D, van: Vector2, q: float) -> void:
	m.zit_op((van.lerp(jij.voet() + OP_JE_HOOFD, q) - Vector2(0.0, sin(q * PI) * 40.0)).round(), "zit" if q >= 1.0 else "juich", 0, jij.z_index + 1)

static func _blijft_zitten(m: Node2D, jij: Node2D) -> void:
	while is_instance_valid(m) and is_instance_valid(jij) and m.is_inside_tree() and jij.is_inside_tree():
		if m._zat.is_empty() or m.loopt() or m.position != (jij.voet() + OP_JE_HOOFD).round(): _zet_op(m, jij, m.position, 1.0)
		await m.get_tree().process_frame

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["baba", "nabil", "nabil@parasol"])
	uit.append_array(Roepen.vooruit([], hier, [["poort", ZON], ["theepot", THEE]]))
	for q: Array in [[SIEN, "steelpan"], [SJIEN, "steelpan"], [MIEM, "moenier"]]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], float(hier[q[1]]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(SJIEN, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(SJIEN + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([THEE, ZON]))
	for woord: String in [THEE, ZON]: for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	for plaatje: String in ["thee", "grotezon"]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij.add_child(t))
	for namen: Array in [["pan_sist", "druppel", "plonsje", "pan_sj"], ["muis_mmm", "lichtje_land", "letter_sjien", "splasj"], ["thee_schenk", "glazen", "slok", "lantaarn"], ["poort_open", "parasol_open", "zucht_diep", "plop_los", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
