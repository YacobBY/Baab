# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 21, het eerste van verhaal 5. De bakker: Chaa. Wat er gebeurt staat in docs/VERHAAL-5.md (hoofdstukje 1); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal voor de bakker, van de nacht tot de zon op is. Alles gaat na elkaar; na elke taak kan een kind stoppen. Wat er op de plek beweegt staat in plekken/bakker/bakker.gd.
## Let op: op het bord van de bakker wordt Chaa voor Zaaj goud. Baa en Zaaj samen, terwijl Chaa nog slaapt, is een grof woord. Zaaj wordt dus nooit gewekt: zijn lichtje blijft zweven tot het kind hem schrijft.

const Zayn := preload("res://ui/zayn.gd")
const PLEK := "bakker"
const BAA := "baa"
const ZAAJ := "zaaj"
const CHAA := "chaa"
const INKT := "hibr"
const BROOD := "choebz"
const GOED := "chajr"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt. Op de rand van de bakker (haar staart, haar poten) raakt een vinger het luik of de toonbank.
const HET_LUIK := ["tik:luik", "tik:toonbank", "tik:streep"]
const DE_BAKKER := ["dier:bakker", "tik:luik", "tik:toonbank"]
const HET_ZWARTE_BROOD := ["tik:zwartbrood", "tik:toonbank"]
const HET_BORD := ["tik:bakkerbord", "tik:toonbank"]
const HET_BROOD := ["tik:brood", "tik:toonbank"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"luik": [3.0, 6.5], "vinger": [1.8, 4.5], "inkt": [2.0, 4.5], "gans": [3.4, INF], "bord": [3.6, INF], "prik": [2.6, 6.5], "stuk": [2.0, 4.5], "mand": [2.6, 6.5]}
const HINT_S := 12.0                   ## s stil bij het lichtje van het vlaggetje: dan de eerste hint. De tweede zegt Stip daarna vanzelf (Bordwerk.HELP)
const ZAYN_VAN := Vector2(-14, 120)    ## kunstpixels: daar komt Zayn het beeld in ...
const ZAYN_OP := Vector2(92, 172)      ## ... en hier zit hij: op de rand van het bord, boven de laatste letter
const ZAYN_OPZIJ := Vector2(120, 172)  ## en daar schuift hij heen als het lichtje komt
const DEEG := Vector2(8, 4)            ## kunstpixels, vanaf de bovenkant van haar muts: daar plakt het platte bolletje

var r: Regie
var _bij: Sprite2D                     ## Zayn

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _pleintje}
	if r.van_voren(): r.zet("nabil", PLEK + "/nabil")
	r.sluit("brug", "nog_niet_klaar")
	r.sluit("bakkerij", "nog_niet_klaar" if r.is_af("deur") else "dicht_eerst_het_bord")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("luik", PLEK, HET_LUIK, _luik, ["hint_kijk_bij_het_luik"]).na("begin").anders_vanzelf(),
		r.taak("vinger", PLEK, HET_ZWARTE_BROOD, _vinger).na("luik").zegt("nabil_dit_schrijft").anders_vanzelf(),
		r.taak("opbord", PLEK, "vanzelf", _zet_bord).na("vinger"),
		r.taak("inkt", PLEK, HET_BORD, _inkt).na("opbord").zegt("bakker_ik_bak_wat_er_staat").anders_vanzelf(),
		r.taak("baa", PLEK, "vanzelf", _baa).na("inkt"),
		r.taak("zaaj", PLEK, "vanzelf", _zaaj).na("baa"),
		r.taak("slaap", PLEK, "vanzelf", _slaap).na("zaaj"),
		r.taak("gans", PLEK, DE_BAKKER, _gans, ["hint_kijk_bij_het_luik", "hint_de_bakker_die_slaapt"]).na("slaap").zegt("er_ligt_iets_op_haar_kop"),
		r.taak("chaa", PLEK, "vanzelf", _chaa).na("gans"),
		r.taak("bord", PLEK, HET_BORD, _bord, ["hint_het_bord_weet_het", "hint_tik_op_het_bord"]).na("chaa").zegt("nu_het_bord_het_fluistert"),
		r.taak("brood", PLEK, "vanzelf", _brood).na("bord"),
		r.taak("deur", PLEK, "vanzelf", _deur).na("brood"),
		r.taak("prik", PLEK, HET_BROOD, _prik).na("deur").zegt("bakker_er_hoort_een_vlaggetje_in").anders_vanzelf(),
		r.taak("vlaggetje", PLEK, "vanzelf", _vlaggetje).na("prik"),
		r.taak("goed", PLEK, "vanzelf", _goed).na("vlaggetje"),
		r.taak("stuk", PLEK, HET_BROOD, _stuk).na("goed").zegt("lekker_zegt_hij").anders_vanzelf(),
		r.taak("dag", PLEK, "vanzelf", _dag).na("stuk"),
		r.taak("mand", PLEK, "tik:mand", _mand).na("dag").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _pleintje() -> void:
	Bakkersluik.licht(r)                                     # hoe laat het is ziet hij aan wat er al gebeurd is
	if r.is_af("brood"): r.opschrift("haak", BROOD, "alles")
	elif r.is_af("chaa"): r.opschrift("bakker", BROOD, [1])
	elif r.is_af("opbord"): r.opschrift("bakker", INKT, [1] if r.is_af("baa") else [])
	if r.is_af("vlaggetje"): r.opschrift("vlaggetje", GOED, "alles")
	if r.is_af("zaaj") and not r.is_af("brood"):
		Zweeflicht.hang(r.wereld.toneel(), _punt("zweeft"))
		_bij = Zayn.maak(r.wereld, ZAYN_OPZIJ, 262.0)
		_bij.kijkt = -1.0
		_bij.zit()
	if r.is_af("bord") and not r.is_af("brood"): r.praten.fluisteraars["bakkerbord"] = BROOD
	if r.is_af("chaa"): _plakt_aan_haar_muts()
	_leg_grapjes()
	_lokt()

func _punt(naam: String) -> Vector2: return Vector2(r.kade[naam][0], r.kade[naam][1])

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"schoorsteen": Bakkersluik.ring.bind(r), "toren": ["dat_raam_is_leeg"], "meelzak": _meel}
	r.geen_grapje("schoorsteen")                             # die van de plek is altijd zwart
	r.grapjes["haak"] = r.lees_bord.bind(BROOD) if r.is_af("brood") else ["hier_hoort_een_bord"]
	if r.is_af("luik"): r.grapjes["nabil"] = _tong
	if not r.is_af("slaap"): r.grapjes["bakker"] = _gooit
	if r.is_af("inkt") and not r.is_af("bord"): r.grapjes["bakkerbord"] = _bord_zegt_inkt
	if r.is_af("deur"): r.geen_grapje("deur")                # anders valt ze bij een tik weer dicht
	if r.is_af("vlaggetje"): r.grapjes["brood"] = r.lees_bord.bind(GOED)

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Hij steekt zijn tong nog eens uit, en kijkt er scheel naar.
func _tong() -> void:
	r.hoor("slurf", -6.0)
	_doe("nabil", "tong", 1500)

## Ze gooit een bolletje deeg omhoog, en vangt het met haar muts.
var _vangt := false
func _gooit() -> void:
	var zij := _dier("bakker")
	if _vangt or zij == null or zij.houding != "": return
	_vangt = true
	r.hoor("zwiep", -8.0)
	zij.doe("gooit", 640)
	await r.pauze(0.7)
	if is_instance_valid(zij) and zij.houding == "":
		r.hoor("plop", -4.0)
		zij.doe("vangt", 800)
	await r.pauze(0.8)
	_vangt = false

## Pof! Stip loopt erheen, wordt wit, niest, en schudt het van zich af.
var _wit := false
func _meel() -> void:
	r._zei_bij.erase("meelzak")
	if _wit or not _kan_nu(): return
	_wit = true
	await r.loop("maatje", "stip_meelzak")
	if _kan_nu():
		r.grapje("meelzak")
		await r.pauze(0.15)
		_verf_stip("stip@meel")
		_doe("maatje", "schrik", 300)
		await r.pauze(0.7)
		r.hoor("nies")
		_doe("maatje", "niest", 1040)
		await r.pauze(1.1)
		_doe("maatje", "schud", 660)
		if r.op_plek() and _dier("maatje") != null: r.wereld.deeltjes().strooi("ster", _dier("maatje").vlak().get_center(), 6, 14.0)
		await r.pauze(0.7)
		_verf_stip(str(Reis.SPELERS["maatje"]))
	_wit = false

func _verf_stip(plaat: String) -> void:
	var m := _dier("maatje")
	if m == null: return
	r.wereld.zet_dier({"id": "maatje", "plaat": plaat, "x": m.voxel.x, "z": m.voxel.y, "kijkt": m.kijkt})

## Voor Chaa er is zegt het bord nog steeds inkt.
func _bord_zegt_inkt() -> void: if _kan_nu(): await r.klank("woord_" + INKT, true)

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
		if _wacht_op() == "gans": r.hoor("snurk_ch", -4.0)
		else: r.grapje({"luik": "luik", "vinger": "zwartbrood", "inkt": "bakkerbord", "bord": "bakkerbord", "prik": "brood", "stuk": "brood", "mand": "mand"}[_wacht_op()])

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
		elif id != wie and id != "bakker": d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

func _figuurtje(atlas: String, naam: String, z := 4060) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Platen.plaat(atlas, naam).tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = z
	r.wereld.toneel().add_child(s)
	return s

# ------------------------------------------------------------------ 1: het ruikt naar verf

func _begin() -> void:
	await r.pauze(0.4)
	await _zeg("ruik_jij_dat_ook")
	_doe("maatje", "kijk", 700)
	await _zeg(["het_ruikt_naar_verf", "nabil_ik_ben_de_eerste"])
	if r.gestopt: return
	r.grapje("luik")
	r.kijk_naar("luik")

func _luik() -> void:
	_op_je_plek()
	await Bakkersluik.open(r)
	r.zet("bakker", PLEK + "/bakker")
	await _groet("bakker", "sabaahoe_l_chajr")
	if r.gestopt: return
	r.houding("bakker", "zwartbrood")                        # ze houdt het trots omhoog
	await _zeg("bakker_vers_brood")
	r.houding("bakker", "")
	_doe("bakker", "legt", 500)
	await Bakkersluik.zwart(r)
	await r.loopt("nabil", "nabil_brood")
	await Bakkersluik.hap(r)
	if r.gestopt: return
	r.zet("nabil", "", {"plaat": "nabil@zwart"})
	if _dier("nabil") != null: _dier("nabil").draai(3)
	await _zeg("nabil_dit_schrijft")
	r.houding("nabil", "tong")
	r.hoor("slurf", -4.0)

## Er zit een zwarte vingerafdruk op het brood, van jou.
func _vinger() -> void:
	r.houding("nabil", "")
	Bakkersluik.vinger(r)
	_doe("speler", "schrik", 500)
	await r.pauze(0.6)
	await r.loopt("nabil", "nabil")

# ------------------------------------------------------------------ 2: wat er al is

func _zet_bord() -> void:
	_op_je_plek()
	_doe("bakker", "zet", 700)
	await Bakkersluik.zet_bord(r)
	r.opschrift("bakker", INKT)
	_kijk_naar("bakker")
	r.zeg("bakker_ik_bak_wat_er_staat")                      # het kind mag al tikken

func _inkt() -> void:
	_op_je_plek()
	r.toon_bord(INKT, ["dof", "dof", "dof"])
	await r.pauze(0.5)
	await r.klank("woord_" + INKT)                           # het bord zegt het zelf: het kind leest dit nog niet
	if r.gestopt: return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("inktpot")
	await r.zeg("hibr_dat_is_inkt")
	r.sluit_bord()
	await _zeg(["bakker_legde_het_binnen", "lichtjes_konden_het_niet_vinden"])

## Ziet het kind intussen dat de laatste Zaaj is, en roept het die, dan mag dat ook: dan komt Zayn eerst.
func _baa() -> void:
	r.zoom("bakkerbord")
	await r.zeg("een_ken_je_roep_hem")
	if await r.roepen(BAA, null, [ZAAJ]) == "": return
	if r.roep.werd == ZAAJ:
		await _zayn_landt()
		await _lichtje_komt()
		if r.gestopt: return
		r.af("zaaj")
		await r.zeg("een_ken_je_roep_hem")
		if await r.roepen(BAA) == "": return
	await r.wek_op("bakker", [1])

func _zaaj() -> void:
	r.zoom("bakkerbord")
	await _zayn_landt()
	await r.zeg("wie_hoort_bij_zayn")
	if await r.roepen(ZAAJ) == "": return
	await _lichtje_komt()

func _zayn_landt() -> void:
	if not r.op_plek(): return
	_bij = Zayn.maak(r.wereld, ZAYN_VAN, 262.0)
	r.hoor("bij_zoemt")
	await _bij.vliegt(ZAYN_OP, 1.1)
	if is_instance_valid(_bij): _bij.zit()

## Van de toren komt een lichtje. Het blijft boven het bord zweven, en Zayn maakt plaats.
func _lichtje_komt() -> void:
	if is_instance_valid(_bij): _bij.vliegt(ZAYN_OPZIJ, 0.5)
	await Bakkersluik.lichtje_zweeft(r)
	if not is_instance_valid(_bij) or r.gestopt: return
	_bij.kijkt = -1.0
	_bij.zit()
	_bij.blij()
	await r.pauze(0.5)

# ------------------------------------------------------------------ 3: Chaa

func _slaap() -> void:
	r.zoom("gans")
	r.hoor("gaap", -4.0)
	_doe("bakker", "gaapt", 1100)
	await r.pauze(1.2)
	if r.gestopt: return
	r.zet("bakker", PLEK + "/bakker_slaapt", {"plaat": "bakker@slaap", "houding": "slaapt"})
	r.hoor("snurk_ch")
	await r.pauze(1.3)
	await Bakkersluik.plop(r, func() -> void: r.houding("bakker", "bol"))
	if r.gestopt: return
	r.houding("bakker", "ach")
	await r.zeg("bakker_ach")
	r.houding("bakker", "bol")
	r.zoom("")
	_leg_grapjes()
	r.kijk_naar("luik")
	r.zeg("er_ligt_iets_op_haar_kop")                        # het kind mag al tikken

func _gans() -> void:
	_op_je_plek()
	r.zoom("gans")
	await _chaa_verschijnt()
	await r.zeg(["hij_heet_chaa", "hij_zegt_ch"])
	await r.klank("klank_" + CHAA)
	if r.gestopt: return
	await r.snuit("ch", {"tong": ["achter_in_je_keel"], "klank": "klank_chaa"})
	if r.gestopt: return
	r.snuit_weg()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(CHAA)
	if r.gestopt: return
	r.af("gans")
	await _schrijf_chaa()

## Langs haar snavel, haar kop en haar buik licht een letter op, nog zonder lichtje. Dan springt het bolletje van haar kop, en dat is zijn lichtje.
func _chaa_verschijnt() -> void:
	var er := [false]
	var komt := func() -> void:
		await r.verschijn(CHAA, "gans", true)
		er[0] = true
	komt.call()
	var hij := r.figuur
	if not is_instance_valid(hij): return
	hij.toont = 0
	hij._straks = 30.0
	await r.tot(func() -> bool: return er[0], 3.0)
	await r.pauze(0.35)
	if r.gestopt or not is_instance_valid(hij): return
	r.houding("bakker", "slaapt")
	r.hoor("plop_los")
	if not Hoofd.rust:
		var s := _figuurtje("dieren", "bakker@slaap/bolletje/0")
		var van := _punt_van_de_gans()
		var t := s.create_tween()
		t.tween_method(func(q: float) -> void: if is_instance_valid(hij): s.position = (van.lerp(hij.lichtje_plek(0), q) - Vector2(0.0, sin(q * PI) * 16.0)).round(), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 1.5)
		if is_instance_valid(s): s.queue_free()
	if r.gestopt or not is_instance_valid(hij): return
	hij.toont = -1
	Geluid.toon("lichtje_land", 0)
	r.wereld.deeltjes().strooi("ster", hij.lichtje_plek(0), 6, 7.0)
	hij.doe("stuiter")
	await r.pauze(0.5)

func _punt_van_de_gans() -> Vector2: return Vector2(r.kade["gans"]["lichtje"][0], r.kade["gans"]["lichtje"][1])

## Het kind ging na de snuit weg: Chaa komt nog eens uit de bakker.
func _chaa() -> void:
	if _net("gans") and r.is_af("chaa"): return
	r.zoom("gans")
	await _chaa_verschijnt()
	await r.zeg("hij_heet_chaa")
	await _schrijf_chaa()

func _schrijf_chaa() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(CHAA, "los", "gleuf", ["eerst_zijn_kop_dan_zijn_buik"], ["en_zijn_lichtje", "lichtje_een_boven"])).is_empty(): return
	r.hoor("letter_" + CHAA)
	await r.zeg("chaa_is_thuis")
	await r.meeroepen(CHAA)
	await r.thuis(CHAA)
	if r.gestopt: return
	r.zet("bakker", PLEK + "/bakker", {"plaat": "bakker", "houding": ""})      # ze schrikt wakker
	r.hoor("plop", -4.0)
	_plakt_aan_haar_muts()
	_doe("bakker", "schrik", 700)
	r.opschrift("bakker", BROOD, [1])
	r.af("chaa")
	_leg_grapjes()
	await r.pauze(0.7)
	if r.gestopt: return
	r.kijk_naar("bakkerbord")
	r.zeg("nu_het_bord_het_fluistert")                       # het kind mag al tikken

## Er zit een plat bolletje deeg aan haar muts, en het gaat mee met wat ze doet.
var _deeg: Sprite2D
func _plakt_aan_haar_muts() -> void:
	var zij := _dier("bakker")
	if zij == null or is_instance_valid(_deeg): return
	_deeg = Sprite2D.new()
	_deeg.texture = Platen.ding(PLEK, "bolletje#plat").tex
	_deeg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_deeg.z_index = zij.z_index + 1
	_deeg.material = r.wereld.licht_voor()
	r.wereld.toneel().add_child(_deeg)
	_blijft_plakken(_deeg, r.wereld)

static func _blijft_plakken(deeg: Sprite2D, w: Scherm) -> void:
	while is_instance_valid(deeg) and is_instance_valid(w) and deeg.is_inside_tree():
		var zij: Node2D = w.dier("bakker")
		deeg.visible = zij != null and zij.plaat == "bakker"
		if deeg.visible: deeg.position = (zij.vlak().position + Vector2(zij.vlak().size.x * 0.5, 0.0) + DEEG).round()
		await w.get_tree().process_frame

# ------------------------------------------------------------------ 4: het bord

func _bord() -> void:
	_op_je_plek()
	r.zoom("bakkerbord")
	await r.fluister(BROOD, "bakkerbord")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _brood() -> void:
	if not _net("bord"): await r.fluister(BROOD, "bakkerbord")
	if not await r.schrijf_bord(BROOD, {"wie": ["kind", "er", "kind"], "hulp": ["gleuf", "pijlen", "pijlen"], "al": 3 if r.is_af("brood_2") else 2 if r.is_af("brood_0") else 0, "na": _letter_staat,
		"zinnen": [["zijn_buik_blijft_lichtje_gaat_mee"]]}): return
	r._deed[BROOD] = true
	_zayn_op_zaaj()
	if await r.lees(BROOD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("rondbrood")      # dat blijft hangen tot Stip zegt wat het is
	await r.zeg("choebz_dat_is_brood")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.praten.fluisteraars.erase("bakkerbord")
	_doe("bakker", "zet", 700)
	await Bakkersluik.hang_op(r)
	if r.gestopt: return
	r.af("brood")                                            # hier kan een kind ook stoppen
	_leg_grapjes()

func _letter_staat(i: int) -> void:
	r.af("brood_%d" % i)
	if i == 0: _van_het_bord()

## Het lichtje van Zaaj is dat wat al die tijd boven het bord zweefde.
func _van_het_bord() -> void:
	var z: Zweeflicht = Zweeflicht.hier(r.wereld.toneel()) if r.op_plek() else null
	if z == null or not is_instance_valid(r.vlak): return
	r.vlak.vandaan = r.wereld.op_scherm(z.punt())
	r.vlak.romp_af.connect(func() -> void: Bakkersluik.lichtje_weg(r), CONNECT_ONE_SHOT)

## Zayn gaat op het lichtje van Zaaj zitten, ook op het grote bord.
func _zayn_op_zaaj() -> void:
	Bakkersluik.lichtje_weg(r)
	if is_instance_valid(_bij): _bij.queue_free()
	if r.gestopt or not is_instance_valid(r.bord): return
	var b := r.bord
	var q := Platen.plaat("dieren", "zayn/zit/0")
	var s := Sprite2D.new()
	s.centered = false
	s.texture = q.tex
	s.offset = q.schuif
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2(PixelVak.PX, PixelVak.PX)
	b.add_child(s)
	var naar: Vector2 = b.get_global_transform().affine_inverse() * b.lichtje_plek(2)[0] - Vector2(0.0, 5.0)
	s.position = naar
	if Hoofd.rust: return
	r.hoor("bij_zoemt", -4.0)
	var van := naar + Vector2(-150.0, -90.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = van.lerp(naar, d) + Vector2(sin(d * TAU) * 12.0, (cos(d * TAU) - 1.0) * 10.0), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ 5: het vlaggetje

func _deur() -> void:
	r.kijk_naar("deur")
	await Bakkersluik.deur_open(r)
	r.sluit("bakkerij", "nog_niet_klaar")
	r.geen_grapje("deur")
	_doe("bakker", "legt", 500)
	await Bakkersluik.nieuw_brood(r)
	r.kijk_naar_ons()
	r.houding("nabil", "dicht")                              # zijn poot voor zijn mond
	await _zeg("nabil_eerst_lezen_dan_happen")
	if r.gestopt: return
	r.af("deur")
	_leg_grapjes()
	r.zeg("bakker_er_hoort_een_vlaggetje_in")                # het kind mag al tikken

func _prik() -> void:
	_op_je_plek()
	r.zoom("brood")
	Bakkersluik.prik(r)
	await r.pauze(0.5)

## Het tandje heeft al een lichtje dat vastzit, en er zweeft er nog een: onder het tandje wordt het Jaa (goed), boven de laatste letter Zaaj (brood).
func _vlaggetje() -> void:
	r.zoom("brood")
	var bezig := [true]
	_hints_bij_het_lichtje(bezig)
	var wie := await r.kies_puntjes(GOED, 1, {"vast": 1, "elders": {2: {"zaaj": BROOD}}, "helpt": "jaa", "zinnen": ["waar_hoort_dit_lichtje"], "zeg": _brood_op_een_brood})
	bezig[0] = false
	if wie == "": return
	r._deed[GOED] = true
	if await r.lees(GOED, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("lachgezicht")
	await r.zeg("chajr_dat_is_goed")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("vlaggetje", GOED, "alles")
	r.hoor("lantaarn")
	r.zoom("")
	r.af("vlaggetje")
	_leg_grapjes()

func _brood_op_een_brood(_wie: String, keer: int) -> void:
	if keer == 1: await r.zeg("bakker_brood_op_een_brood")
	elif keer == 2: await r.zeg("kijk_eens_naar_jaa")        # die staat er dan net naast (`helpt`)
	else: await r.pauze(0.6)

## De tabel "Hints": eerst het boekje, en bij de volgende keer dat het vlak om hulp komt waar het in staat.
func _hints_bij_het_lichtje(bezig: Array) -> void:
	var zei := false
	while bezig[0] and not r.gestopt and not zei:
		await r.get_tree().process_frame
		if not bezig[0] or r.gestopt or r._wacht["soort"] != "schrijf" or r.vlak == null or not is_instance_valid(r.vlak): continue
		if r._spreekt != "" or r.vlak.stilte() < HINT_S or Hoofd.nu.blad() != null: continue
		zei = true
		await r.zeg("hint_in_je_boekje")
		if bezig[0]: r._laatste = "hint_letters_met_lichtjes_onder"

# ------------------------------------------------------------------ 6: goed

func _goed() -> void:
	_op_je_plek()
	await _zeg("dat_zit_ook_in_goedemorgen")
	if not await r.lok("dier:bakker", _doe.bind("bakker", "wuif", 760), 1.6, 2.4): return
	_vlaggetje_gloeit()
	await _groet("bakker", "sabaahoe_l_chajr")
	r.houding("nabil", "")
	r.loopt("nabil", "nabil_brood")
	await _zeg("nabil_dan_is_het_goed")
	if r.gestopt: return
	Bakkersluik.hap_goed(r)
	await r.pauze(0.7)
	_doe("nabil", "praat", 900)
	await _groet("nabil", "ladhiedh")
	_doe("bakker", "klapt", 900)
	_kijk_naar("nabil")
	r.zeg("lekker_zegt_hij")                                 # het kind mag al tikken

## Jij en Stip krijgen ook een stuk.
func _stuk() -> void:
	r.hoor("hap_korst")
	_doe("maatje", "hap", 1000)
	_doe("speler", "blij", 1000)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("brood").get_center(), 6, 14.0)
	await r.pauze(1.0)

## Bij het laatste stukje van haar groet (chajr) gloeit het vlaggetje.
func _vlaggetje_gloeit() -> void:
	await r.pauze(0.25)
	await r.pauze(maxf(0.6, Geluid.stem_duur() * 0.6))
	if not r.op_plek(): return
	r.hoor("glinster", -6.0)
	r.wereld.gloei(["brood"])
	r.wereld.deeltjes().strooi("ster", Vector2(r.kade["borden"]["vlaggetje"]["midden"][0], r.kade["borden"]["vlaggetje"]["midden"][1]), 9, 18.0)
	await r.pauze(1.3)
	if r.op_plek() and not r.wachten.wacht_nu: r.wereld.gloei([])

# ------------------------------------------------------------------ 7: niemand is wakker

func _dag() -> void:
	_op_je_plek()
	r.loopt("nabil", "nabil")
	await Bakkersluik.dag(r)
	await _zeg(["bakker_zoveel_brood", "bakker_vroeger_luidde_de_bel"])
	r.kijk_naar("toren")
	await r.zeg("bakker_ik_hoor_hem_niet_meer")

func _mand() -> void:
	r.beeld("mand", "niets")
	await r.krijg("broodmand", "mand")
	await _zeg("wij_gaan_de_bel_luiden")
	if r.gestopt: return
	_doe("bakker", "blij", 500)                              # ze knikt, en slaapt alweer
	await r.pauze(0.6)
	r.houding("bakker", "slaapt")
	for i in 2:
		r.hoor("snurk_ch")
		await r.pauze(1.2)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["nabil", "bakker", "nabil@zwart", "bakker@slaap", "stip@meel"])
	uit.append_array(Roepen.vooruit([], hier, [["bakker", INKT], ["bakker", BROOD], ["haak", BROOD], ["vlaggetje", GOED]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(CHAA, float(hier["gans"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(CHAA, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(CHAA + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([BROOD]))
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar([GOED, "1", BROOD]))
	for q: Array in [[INKT, "dof"], [BROOD, "dof"], [BROOD, "goud"], [GOED, "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for plaatje: Array in [["licht", "inktpot"], ["licht", "rondbrood"], ["licht", "lachgezicht"], ["spul", "snuit/ch_rust"], ["spul", "tas/broodmand"], ["dieren", "zayn/zit/0"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	for namen: Array in [["klop", "marktluik_open", "blub", "hap_korst"], ["slok", "slurf", "bij_zoemt", "lichtje_vlieg"], ["gaap", "snurk_ch", "pit_rolt", "plop"], ["plop_los", "lichtje_land", "letter_chaa", "bord_hangt"], ["korst_open", "poef", "glinster", "lantaarn"], ["plof", "einde", "meel_pof", "nies"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
