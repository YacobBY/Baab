# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 18, het derde van verhaal 4. Het winkeltje: Zaaj en het dubbel-teken. Wat er gebeurt staat in docs/VERHAAL-4.md (hoofdstukje 3); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal voor de toonbank. Alles gaat na elkaar; na elke taak kan een kind stoppen. Tussen twee stukken door wacht het verhaal vier keer op een tik: dan is er tijd om te spelen, met
## de knikkerbaan (na stap 3), de ijskar (na stap 4) en de toeter (na stap 5).

const PLEK := "winkeltje"
const RAA := "raa"
const ZAAJ := "zaaj"
const BAA := "baa"
const VEEL := "kathier"
const GROOT := "kabier"
const BEER := "doebb"
## Waar het kind uit kiest: de letter -> [woord, plaatje van licht, pot, hoe jouw ijs eruitziet, wat Stip zegt, wat de wasbeer zegt].
const SMAKEN := {"miem": ["mawz", "bananen", "voor_banaan", "jouwijs#banaan", "mawz_dat_zijn_bananen", "wasbeer_een_bananenijs"], "laam": ["lawz", "amandelen", "voor_amandel", "jouwijs#amandel", "lawz_dat_zijn_amandelen", "wasbeer_een_amandelijs"]}
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_BAAN := ["tik:knikkerbaan"]
const DE_KAR := ["tik:ijskar"]
const DE_KRUK := ["tik:kruk", "dier:beer"]
const DE_POTTEN := ["tik:voor_banaan", "tik:voor_amandel"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"raa": [3.2, INF], "kathier": [3.4, 9.0], "kruk": [3.6, INF], "lik": [3.0, 8.0], "smaak": [3.2, INF]}
const POETST_S := 5.0                  ## s: zo vaak haalt de wasbeer haar doek over de toonbank als er niemand praat
const ZAYN_TWEEDE_S := 8.0             ## s: nog een tik binnen deze tijd, en zijn naambordje komt
const WEER_GROOT_S := 3.0              ## s: zo lang staan de twintig ijsjes er als het kind zomaar "veel" koos
const HINT_NA := [7.5, 16.0]           ## s stil bij de ijskar: dan komen de hints, en niet net als het bord zelf iets zegt (HELP in bordwerk.gd): dan viel de hint weg
const RAND := 1.0                      ## kunstpixels: zo ver blijft een letter die stuitert onder de rand van het beeld
const OP_LICHTJE := 4.0                ## kunstpixels: zo ver boven het midden van het lichtje zit Zayn

var r: Regie
var _bij: Sprite2D                     ## Zayn
var _op_potten := {}                   ## pot -> de letter die erop zit

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _winkeltje}
	if r.van_voren(): r.zet("wasbeer", PLEK + "/wasbeer")
	r.sluit("strand")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("thaa", PLEK, "vanzelf", _thaa).na("begin"),
		r.taak("raa", PLEK, DE_BAAN, _raa, ["hint_op_de_toonbank", "hint_de_plank_met_de_knikker"]).na("thaa").zegt("wasbeer_knikkerbaan_is_stuk"),
		r.taak("bij", PLEK, "vanzelf", _zayn_komt).na("raa"),
		r.taak("zaaj", PLEK, "vanzelf", _zaaj).na("bij"),
		r.taak("kathier", PLEK, DE_KAR, _kathier).na("zaaj").zegt("die_letters_ken_je_allemaal").anders_vanzelf(),
		r.taak("kabier", PLEK, "vanzelf", _kabier).na("kathier"),
		r.taak("beer", PLEK, "vanzelf", _beer).na("kabier"),
		r.taak("kruk", PLEK, DE_KRUK, _kruk, ["hint_kijk_bij_de_beer", "hint_het_bordje_op_zijn_kruk"]).na("beer").zegt("wasbeer_op_elke_kruk"),
		r.taak("doebb", PLEK, "vanzelf", _doebb).na("kruk"),
		r.taak("lik", PLEK, "tik:grootijs", _lik).na("doebb").anders_vanzelf(),
		r.taak("jij", PLEK, "vanzelf", _jij).na("lik"),
		r.taak("smaak", PLEK, DE_POTTEN, _smaak, ["hint_kijk_naar_de_potten", "hint_letters_op_de_potten"]).na("jij").zegt("banaan_of_amandel"),
		r.taak("kaartje", PLEK, "vanzelf", _kaartje).na("smaak"),
		r.taak("rana", PLEK, "vanzelf", _rana).na("kaartje"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _winkeltje() -> void:
	r.opschrift("winkel", "doekkaan", "alles" if r.is_af("doebb") else [0, 1, 2, 3], [] if r.is_af("doebb") else [1])      # goud, op een klein tekentje na
	r.opschrift("suiker", "soekkar", "alles" if r.is_af("doebb") else [0, 1, 2], [] if r.is_af("doebb") else [1])
	r.opschrift("kersen", "karaz", "alles")
	r.opschrift("olijven", "zajtoen", "alles")
	r.opschrift("ijskar", GROOT if r.is_af("kabier") else VEEL, "alles")
	r.opschrift("kruk", BEER, "alles" if r.is_af("kruk") else [])
	_op_potten.clear()
	if r.is_af("jij") and not r.is_af("kaartje"): _letters_op_de_potten()
	_bij = null
	if r.is_af("bij"): _zet_zayn(true)
	r.wereld.eerst = _eerst
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"emmer": func() -> void: Winkeltje.zeepbel(r), "pot_kersen": _pot.bind("karaz", "kers"), "pot_olijven": _pot.bind("zajtoen", "olijf"), "pot_suiker": _suiker, "winkelbord": _winkelbord}
	if r.is_af("zaaj"): r.grapjes["knikkerbaan"] = _baan_vrij
	if r.is_af("kabier"): r.grapjes["ijskar"] = _kar_nog_eens
	if r.is_af("doebb"): r.grapjes["toeter"] = r.toeter_vrij
	r.grapjes["kruk"] = r.lees_bord.bind(BEER) if r.is_af("doebb") else _stip_op_de_kruk if not r.is_af("beer") else r.brom
	if r.is_af("lik"): r.grapjes["grootijs"] = func() -> void: r.hoor("ijs_lik")
	for ding: String in STEEDS: if r.grapjes.has(ding): r.grapjes[ding] = _steeds.bind(ding, r.grapjes[ding])

# ------------------------------------------------------------------ waar je op kunt tikken

## Waar niemand iets bij zegt mag het zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer, ook als het kind te vroeg was.)
const STEEDS := ["emmer", "pot_kersen", "pot_olijven", "knikkerbaan", "ijskar", "toeter", "kruk", "grootijs"]
func _steeds(ding: String, doe: Callable) -> void:
	r._zei_bij.erase(ding)
	doe.call()

## De knikkerbaan is van het kind. Daarna staat er weer in de ballon wat het verhaal vroeg, en niet de laatste klank.
func _baan_vrij() -> void:
	var w := r.wereld
	await r.knikker_vrij()
	if _hier(w) and _kan_nu(): r.paneel.zeg_weer()

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Zayn en de letters op de potten zijn geen dingen van de plek: een tik op hen komt eerst hier.
func _eerst(px: Vector2, op_een_ding: bool) -> bool:
	if is_instance_valid(_bij) and _bij.visible and not r.les() and _zayn_vlak().has_point(px):
		if not r.wachten.getikt("tik", "knikkerbaan"): _op_zayn()
		return true
	for pot: String in _op_potten:
		var l: Variant = _op_potten[pot]
		if is_instance_valid(l) and not r.les() and Rect2(l.position + l.vlak().position * l.scale, l.vlak().size * l.scale).grow(5.0).has_point(px):
			l.doe("stuiter")
			if r.wachten.getikt("tik", pot): return true
	return r._tik_eerst(px, op_een_ding)

## Zo groot als je vinger, en niet over de knikker heen: die is van de baan.
func _zayn_vlak() -> Rect2:
	var p: Vector2 = _bij.plek()
	return Rect2(p.x - 18.0, p.y - 28.0, 36.0, 34.0)

## "zzz!" Zayn! Nog een tik, en zijn naam staat naast hem.
var _tikte_zayn := -INF
func _op_zayn() -> void:
	r._stil = 0.0
	_bij.blij()
	r.hoor("bij_zoemt")
	if not _kan_nu() or r.naambord.hangt(): return
	var nu := Time.get_ticks_msec() / 1000.0
	if r.is_af("zaaj") and nu - _tikte_zayn < ZAYN_TWEEDE_S:
		_tikte_zayn = -INF
		r.naambord.toon("zajn", PLEK + "/knikkerbaan")
	else:
		_tikte_zayn = nu
		r.tussendoor(["zayn"])

## De pot leest zichzelf voor. Er rolt een kers uit, of een olijf, en de wasbeer poetst hem na.
var _rolt := false
func _pot(woord: String, wat: String) -> void:
	if _rolt or not _kan_nu(): return
	_rolt = true
	await r.lees_bord(woord)
	if _kan_nu():
		var klaar := [false]
		var rol := func() -> void:
			await Winkeltje.vrucht(r, wat)
			klaar[0] = true
		rol.call()
		await r.pauze(1.3)
		_doe("wasbeer", "poetst", 1400)
		await r.tot(func() -> bool: return klaar[0], 4.0)
	_rolt = false

func _suiker() -> void:
	if not r.is_af("doebb"): return r.brom()
	if not _kan_nu(): return
	await r.lees_bord("soekkar")
	if _kan_nu(): r.tussendoor(["soekkar_suiker", "wasbeer_toen_was_hij_weg"])

func _winkelbord() -> void:
	if r.is_af("doebb"):
		await r.lees_bord("doekkaan")
		return
	r.brom()
	r.tussendoor(["daar_slaapt_een_tekentje"])

## Voor de beer er is: het bordje bromt, en Stip gaat er even op zitten.
var _zit := false
func _stip_op_de_kruk() -> void:
	r.brom()
	if _zit or not _kan_nu(): return
	_zit = true
	var w := r.wereld
	await r.loop("maatje", "stip_kruk")
	await r.pauze(1.8)
	if _hier(w) and r.wachten.wacht_nu: await r.loop("maatje", "maatje")
	_zit = false

## De lichtjes zweven weer op, en het kind kiest nog eens. Bij *veel* komen er weer twintig kleine ijsjes, en even later hupt het goede lichtje er vanzelf weer op.
var _kiest := false
func _kar_nog_eens() -> void:
	if _kiest or not _kan_nu(): return
	_kiest = true
	var w := r.wereld
	await r.kies_puntjes(GROOT, 1, {"anders": {"thaa": VEEL}, "zweven": 3, "vrij": true, "zeg": func(wie: String, _keer: int) -> void:
		r.sluit_bord()
		if wie != "thaa": return r.grapje("grootijs")
		r.opschrift("ijskar", VEEL, "alles")
		_doe("wasbeer", "deelt", 1500)
		await Winkeltje.twintig(r)
		await r.pauze(WEER_GROOT_S)})
	if _hier(w):
		Winkeltje.ruim_ijsjes_op(r)
		r.opschrift("ijskar", GROOT, "alles")
	_kiest = false

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	var poets := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var naam := _wacht_op()
		var q: Array = LOKT.get(naam, [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or _rolt or _kiest or _zit or r.naambord.hangt():
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		poets += r.get_process_delta_time()
		if poets > POETST_S:
			poets = 0.0
			_doe("wasbeer", "poetst", 1300)
		if tel < q[0]: continue
		tel = 0.0
		_lok(naam)

func _lok(naam: String) -> void:
	match naam:
		"raa":
			r.grapje("knikkerbaan")
			_glans("knikkerbaan")
		"kathier":
			r.grapje("ijskar")
			_glans("knikkerbaan")                            # die mag ook: hij is nu van het kind
		"kruk": r.grapje("kruk")
		"lik": _glans("grootijs")
		"smaak": for pot: String in _op_potten:
			r.grapje(pot)
			if is_instance_valid(_op_potten[pot]): _op_potten[pot].doe("zwaai")

func _glans(ding: String) -> void:
	var v: Rect2 = r.wereld.vlak_van(ding)
	for i in 4: r.wereld.deeltjes().glans((v.position + v.size * Vector2(randf_range(0.2, 0.8), randf_range(0.15, 0.75))).round(), i * 0.13)

# ------------------------------------------------------------------ hulpjes

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

## Praten in deze houding.
func _zegt_zo(wie: String, hoe: String, id: String) -> void:
	await r.tot(r._vrij)
	var hij := _dier(wie)
	if hij != null and hij.heeft(hoe): hij.houding = hoe
	await _zeg(id)
	if is_instance_valid(hij) and hij.houding == hoe: hij.houding = ""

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

func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

func _ruimte_boven() -> void:
	if not r.op_plek() or r.figuur == null or not is_instance_valid(r.figuur): return
	var rand: float = r.wereld.van_scherm(Vector2(0.0, Hoofd.randen[1])).y
	r.figuur.vrij_boven = maxf(0.0, (r.figuur.position.y + r.figuur.ruimte().position.y * r.figuur.scale.y - rand - RAND) / r.figuur.scale.y)

func _zet_zayn(zit := false) -> void:
	if is_instance_valid(_bij): _bij.queue_free()
	_bij = Winkeltje.zayn(r, zit)

# ------------------------------------------------------------------ 1: een ijsje, voor de beer

func _begin() -> void:
	_doe("wasbeer", "poetst", 1200)
	r.hoor("tinkel")
	await r.pauze(0.7)
	await _groet("wasbeer", "marhaban")
	await _zeg("wasbeer_niet_aankomen")
	if r.gestopt: return
	_bakje_omhoog()
	await _zeg("we_willen_een_ijsje")
	await _zegt_zo("wasbeer", "schuim", "wasbeer_ik_was_mijn_oren")

func _thaa() -> void:
	r.beeld("leitje", "leitje#nat")
	r.hoor("plof", -8.0)
	r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("leitje").get_center(), 6, 14.0)
	await _zegt_zo("wasbeer", "schuift", "wasbeer_schrijf_maar_op")
	if r.gestopt: return
	_bakje_omhoog()
	if (await r.schrijf("thaa", "los", "pijlen", ["drie_bollen_dat_is_thaa"])).is_empty(): return
	r.hoor("letter_thaa")
	await r.zeg("roep_zijn_naam")
	await r.meeroepen("thaa")
	if r.gestopt: return
	await r.vlak.spring(_op_het_scherm("leitje"))
	r.sluit_vlak()
	r.beeld("leitje", "leitje")
	r.opschrift("leitje", "thaa", "alles")
	if is_instance_valid(_bakje): _bakje.queue_free()
	_kijk_naar("wasbeer")
	var zij := _dier("wasbeer")
	if zij != null: zij.houding = "telt"
	for i in 3:                                              # ze telt de lichtjes na
		if r.gestopt: return
		Geluid.toon("tik", i * 4)
		var plekken: Array[Vector2] = r._opschriften["leitje"].lichtjes() if r.op_plek() and is_instance_valid(r._opschriften.get("leitje")) else []
		if i < plekken.size(): r.wereld.deeltjes().strooi("ster", plekken[i], 4, 5.0)
		await r.pauze(0.42)
	if is_instance_valid(zij): zij.houding = ""
	await _zeg("wasbeer_aha_drie_bollen")
	if r.gestopt: return
	await r.geef("ijsbakje", "wasbeer")
	r.hoor("glazen", -6.0)
	if r.gestopt: return
	r._opschriften["leitje"].queue_free()
	r._opschriften.erase("leitje")
	r.beeld("leitje", "niets")
	r.kijk_naar("knikkerbaan")
	r.zeg("wasbeer_knikkerbaan_is_stuk")                     # het kind mag al tikken

func _op_het_scherm(ding: String) -> Rect2:
	var v: Rect2 = r.wereld.vlak_van(ding)
	return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

## Stip houdt het lege bakje van de beer omhoog, tot de wasbeer de letter gelezen heeft.
var _bakje: Sprite2D
func _bakje_omhoog() -> void:
	if is_instance_valid(_bakje) or not r.op_plek(): return
	var zij := _dier("maatje")
	var p := Platen.plaat("spul", "tas/ijsbakje")
	if zij == null or p == null: return
	zij.draai(0)
	var s := Sprite2D.new()
	s.texture = p.tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * 0.75
	s.z_index = zij.z_index + 1
	s.position = (zij.voet() + Vector2(0.0, -52.0)).round()
	r.wereld.toneel().add_child(s)
	_bakje = s

# ------------------------------------------------------------------ 2: Raa, en een bij

func _raa() -> void:
	_op_je_plek()
	r.zoom("knikkerbaan")
	await r.verschijn(RAA, "knikkerbaan", true)
	_ruimte_boven()
	await r.zeg("die_ken_je_roep_hem")
	if await r.roepen(RAA) == "": return
	r.weg_met_figuur()
	var rolt := [false]
	var klinkt := func() -> void:
		await Winkeltje.rolt_eraf(r)
		rolt[0] = true
	klinkt.call()
	await r.klank("klank_raa")
	await r.tot(func() -> bool: return rolt[0], 4.0)
	r.zoom("")
	await _zegt_zo("wasbeer", "wijs", "wasbeer_hij_valt_er_af")

## Er zoemt iets langs je oor. Hij blijft precies boven de goot hangen, waar het lichtje van Zaaj hoort.
func _zayn_komt() -> void:
	r.zoom("")
	_op_je_plek()
	if not _net("raa"): r.kijk_naar("knikkerbaan")
	r.hoor("bij_zoemt")
	Winkeltje.knikker_terug(r)
	_zet_zayn()
	var hier: Vector2 = _bij.plek()
	var bij := _bij
	bij._laag = 4040                                         # hij vliegt voor alles langs
	bij.hangt(Vector2(-12.0, 246.0))
	await bij.vliegt(Vector2(172.0, 262.0), 1.0)
	if r.gestopt or not is_instance_valid(bij): return
	_doe("maatje", "schrik", 700)
	_doe("speler", "schrik", 500)
	r.zeg("een_bij_dat_is_zayn")
	await bij.vliegt(hier, 1.3)
	await r.tot(r._vrij)
	if r.gestopt or not is_instance_valid(bij): return
	if not await r.lok("tik:knikkerbaan", func() -> void:
		if is_instance_valid(bij): bij.blij(0.9)
		r.hoor("bij_zoemt", -4.0), 1.8): return
	r.hoor("bij_zoemt")
	if is_instance_valid(bij): bij.blij()
	_van_dichtbij()
	await r.pauze(0.5)
	await _raa_wordt_zaaj()
	if r.gestopt: return
	await r.zeg("net_als_een_bij")
	await r.nazeggen(ZAAJ)
	if r.gestopt: return
	r.af("bij")
	await _schrijf_zaaj()

## Op een tablet past er onder elkaar minder in beeld: daar iets minder dichtbij, anders vallen het lichtje en Zayn boven de rand.
func _van_dichtbij() -> void: r.zoom("zaaj" if r.op_plek() and r.wereld.ruim() else "knikkerbaan")

## Zo wordt een oude letter een nieuwe: Raa staat er, Zayn hangt erboven, en daar landt het lichtje. Aan de letter zelf verandert niets.
func _raa_wordt_zaaj() -> void:
	await r.verschijn(RAA, "knikkerbaan", true)
	if r.gestopt or not is_instance_valid(r.figuur): return
	var was := r.figuur
	var hij := LetterFiguur.maak(ZAAJ, was.hoog)
	hij.toont = 0
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	for naam: String in ["_t", "_kop", "_mond", "_blik"]: hij.set(naam, was.get(naam))
	hij._straks = 30.0                                       # hij houdt zich stil: alleen het lichtje is nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	_ruimte_boven()
	var daar := hij.lichtje_plek(0)
	if is_instance_valid(_bij):
		_bij._laag = hij.z_index + 2
		_bij.z_index = _bij._laag
		_bij.vliegt(daar, 0.7)
	await r.zeg("dit_is_raa")
	await r.klank("klank_raa")
	await r.pauze(0.4)
	if r.gestopt or not is_instance_valid(hij): return
	r.hoor("lichtje_vlieg")
	var geland := func() -> void:
		if not is_instance_valid(hij): return
		hij.toont = -1
		Geluid.toon("lichtje_land", 0)
		if is_instance_valid(_bij): _bij.zit(daar - Vector2(0.0, OP_LICHTJE))
		if r.op_plek(): r.wereld.deeltjes().strooi("ster", daar, 6, 7.0)
	if Hoofd.rust: geland.call()
	else:
		var lucht := Roepen.Lichtjes.new()
		lucht.z_index = hij.z_index + 1
		r.wereld.toneel().add_child(lucht)
		var raam: Array = r.kade["raam"]                     # van de toren, door het raam
		lucht.stuur(Vector2(raam[0], raam[1]), daar, 0.0, geland)
		await r.tot(func() -> bool: return not is_instance_valid(hij) or hij.toont == -1, 3.0)
	await r.pauze(0.4)
	await r.zeg("met_een_lichtje_zaaj")
	await r.klank("klank_zaaj")

# ------------------------------------------------------------------ 3: de knikkerbaan

## Het kind ging na de bij weg: Zaaj staat er nog even, en dan begint de baan.
func _zaaj() -> void:
	if _net("bij") and r.is_af("zaaj"): return
	_van_dichtbij()
	await r.verschijn(ZAAJ, "knikkerbaan", true)
	await r.zeg("met_een_lichtje_zaaj")
	await _schrijf_zaaj()

func _schrijf_zaaj() -> void:
	if r.gestopt: return
	r.zoom("")
	_zet_zayn(true)
	await r.naar_het_vlak()
	if not await r.knikkerbaan(ZAAJ, {"hulp": "gleuf", "zinnen": ["maak_een_baan"], "lichtje": ["lichtje_een_boven"]}): return
	_doe("wasbeer", "klapt", 1800)
	await r.zeg(["wasbeer_hij_blijft_liggen", "zaaj_is_thuis"])
	await r.meeroepen(ZAAJ)
	if r.gestopt: return
	_knikker_glimt()
	await r.knikker_nog_eens()
	if r.gestopt: return
	await r.thuis(ZAAJ)
	if r.gestopt: return
	Winkeltje.gaatje(r)
	r.beeld("knikker", "knikker#erin")
	r.beeld("knikkerpan", "knikkerpan")
	r.af("zaaj")                                             # hier kan een kind ook stoppen
	_leg_grapjes()
	r.kijk_naar("ijskar")
	r.grapje("ijskar")
	_doe("wasbeer", "wijs", 1500)
	r.zeg("die_letters_ken_je_allemaal")                     # het kind mag al tikken: op de kar, of nog eens op de knikkerbaan

## Zolang het kind de knikker nog eens mag laten rollen glimt hij.
func _knikker_glimt() -> void:
	var v := r.vlak as KnikkerVlak
	var tel := 1.0
	while is_instance_valid(v) and r.vlak == v and not r.gestopt:
		await r.get_tree().process_frame
		if not is_instance_valid(v) or r._wacht["wat"] != "knikker":
			tel = 0.6
			continue
		tel -= r.get_process_delta_time()
		if tel > 0.0 or v._ballen.is_empty(): continue
		tel = 1.4
		var p: Vector2 = v._ballen[0]["p"]
		for k in 6: v._sterren.spat(p + Vector2.from_angle(k / 6.0 * TAU) * 9.0, p)

# ------------------------------------------------------------------ 4: veel, en groot

func _kathier() -> void:
	_op_je_plek()
	r.toon_bord(VEEL, _goud(VEEL))
	if await r.lees(VEEL, false) == "": return
	await r.zeg("kathier_dat_is_veel")
	if r.gestopt: return
	r.sluit_bord()
	await _zegt_zo("wasbeer", "schept", "wasbeer_veel_ijs")
	_doe("wasbeer", "deelt", 1800)
	await Winkeltje.twintig(r)
	_doe("speler", "schrik", 600)
	await r.zeg("dat_is_te_veel")

func _kabier() -> void:
	_kijk_naar("wasbeer")
	r.hoor("doek")
	_doe("wasbeer", "veegt", 1300)
	await r.pauze(0.7)
	r.toon_bord(VEEL, _goud(VEEL))
	await r.pauze(0.4)
	var bezig := [true]
	_hints_bij_de_kar(bezig)
	var wie: String = await r.kies_puntjes(GROOT, 1, {"anders": {"thaa": VEEL}, "zweven": 3, "zinnen": ["wie_hoor_je_nu"], "zeg": _nog_meer})
	bezig[0] = false
	if wie == "": return
	r._deed[GROOT] = true                                    # het kind zette zelf de lichtjes
	if await r.lees(GROOT, false) == "": return
	await r.zeg("kabier_dat_is_groot")
	if r.gestopt: return
	Winkeltje.ruim_ijsjes_op(r)
	r.opschrift("ijskar", GROOT, "alles")
	r.sluit_bord()
	_doe("wasbeer", "schept", 1200)
	await Winkeltje.groot_ijs(r)
	for id: String in ["speler", "maatje", "wasbeer"]: _doe(id, "blij", 900)
	await r.pauze(0.7)
	if r.gestopt: return
	r.af("kabier")
	_leg_grapjes()

## Het werd weer veel. Het grote bord gaat even weg, want het hangt voor de toonbank.
func _nog_meer(_wie: String, _keer: int) -> void:
	var bord := [r.bord, r.plank, r.stip, r.bordwerk()._erbij]
	_vaag(bord, 0.0)
	await _zegt_zo("wasbeer", "schept", "wasbeer_nog_meer")
	_doe("wasbeer", "deelt", 1800)
	await Winkeltje.twintig(r)
	await r.pauze(0.5)
	_vaag(bord, 1.0)
	await r.pauze(0.2)

func _vaag(wat: Array, hoe: float) -> void:
	for n: Variant in wat: if is_instance_valid(n) and r.op_plek(): r.create_tween().tween_property(n, "modulate:a", hoe, 0.0 if Hoofd.rust else 0.2)

## Weet het kind het niet, dan zegt Stip waar het te vinden is, en niet wie het is. Ook met een tik op de ballon.
func _hints_bij_de_kar(bezig: Array) -> void:
	if r.gestopt: return
	var zinnen := ["hint_in_je_boekje", "hint_letters_met_lichtjes_onder"]
	var nr := [0]
	var zeg := func() -> void:
		r._tussendoor.clear()
		r.tussendoor([zinnen[mini(nr[0], 1)]])
		if nr[0] == 0: r.paneel.hup("tas/boekje")
		elif not r.paneel.boekje_is_open(): r.boekje_open("")
		nr[0] += 1
	var getikt := func(wat: String) -> void: if bezig[0] and wat.begins_with("ballon") and r._wacht["soort"] == "schrijf": zeg.call()
	r.paneel.getikt.connect(getikt)
	while bezig[0] and not r.gestopt:
		await r.get_tree().process_frame
		if not bezig[0] or r.gestopt or r.vlak == null or not is_instance_valid(r.vlak) or r._wacht["soort"] != "schrijf" or r._spreekt != "" or Hoofd.nu.blad() != null: continue
		if nr[0] < HINT_NA.size() and r.vlak.stilte() > HINT_NA[nr[0]]: zeg.call()
	if is_instance_valid(r.paneel) and r.paneel.getikt.is_connected(getikt): r.paneel.getikt.disconnect(getikt)

# ------------------------------------------------------------------ 5: de beer telt dubbel

func _beer() -> void:
	r.kijk_naar_ons()
	for i in 2:                                              # Plof. Plof. De planken veren mee
		r.hoor("plof", -4.0 + i * 4.0)
		_planken_veren(i + 1)
		await r.pauze(0.65)
	if r.gestopt: return
	r.reis.dieren["beer"] = {"plaat": "beer@kruk"}
	await r.springt("beer", Vector2(-44.0, 300.0), "beer")
	if r.gestopt: return
	r.hoor("plof")
	r.hoor("krak", -4.0)
	_planken_veren(3)
	await r.pauze(0.4)
	await _zeg("beer_ik_rook_ijs")
	if r.gestopt: return
	r.grapje("kruk")
	r.brom()
	_leg_grapjes()
	_doe("wasbeer", "wijs", 1500)
	_kijk_naar("wasbeer")
	r.zeg("wasbeer_op_elke_kruk")                            # het kind mag al tikken

func _planken_veren(hoe: int) -> void:
	if not r.op_plek(): return
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 300)
	for ding: String in ["pot_kersen", "pot_olijven", "pot_suiker", "pot_banaan", "pot_amandel"].slice(0, hoe * 2): r.wereld.toon(ding, [{"hop": hoe}])

func _kruk() -> void:
	_op_je_plek()
	var b: Bordwerk = r.bordwerk()
	r.zoom("kruk")
	await r.wek_op("kruk", [0, 1]) if r._opschriften["kruk"].wacht == [1] else await _kruk_wakker()
	if not await b._klinkt("stuk_doe", "doe", Praten.ZACHT): return
	if not await b._klinkt("klank_baa", "b", Praten.ZACHT): return
	r.zoom("")
	# met een rondje erop: een pufje, "b"
	r.toeter(BAA, false, "rondje")
	b._toeter.vlak.bord.zet_letter(0, "goud")
	await r.pauze(0.4)
	if not _toeter_is_er(b): return
	await b._stoot()
	await r.pauze(0.3)
	if not _toeter_is_er(b): return
	b._teken_springt_eraf(b._toeter.vlak, "rondje")          # het waait weg, en het nieuwe teken daalt neer
	r.toeter(BAA, false, "dubbel")
	await _tekentje_daalt(b)
	if not _toeter_is_er(b): return
	if not await r.toeter_streepje("gleuf", ["dit_teken_twee_kuiltjes", "zeg_de_letter_twee_keer"]): return
	await r.pauze(0.3)
	if r.gestopt: return
	r.toeter_weg()
	r.wakker("kruk")
	r.hoor("plop")
	r.wereld.deeltjes().strooi("ster", r._opschriften["kruk"].midden(1), 8, 8.0)
	await r.pauze(0.5)

## Daal en Baa worden goud, maar boven Baa slaapt nog iets.
func _kruk_wakker() -> void:
	r.opschrift("kruk", BEER, [], [1])
	await r.wek_op("kruk", [0, 1])

func _toeter_is_er(b: Bordwerk) -> bool: return not r.gestopt and is_instance_valid(b._toeter) and b._toeter.vlak.bord != null

## Het dubbel-teken zweeft van boven naar zijn plek op het leitje, en daar ligt dan de gleuf.
func _tekentje_daalt(b: Bordwerk) -> void:
	if Hoofd.rust: return
	await r.get_tree().process_frame
	if not _toeter_is_er(b): return
	var v: TekenVlak = b._toeter.vlak
	var teken: String = Schrijver.KLINKERS["dubbel"]
	var s := Sprite2D.new()
	s.texture = TekenVlak.plaat(teken, v.bord.schaal() * 100.0)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	var daar: Vector2 = v.global_position + v.bord.past(0, true) * Schrijver.kader(Schrijver.romp(teken)).get_center()
	r.hoor("lichtje_op", -4.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.global_position = daar + Vector2(sin(d * TAU) * 16.0 * (1.0 - d), -150.0 * (1.0 - d)), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 2.0)
	if not is_instance_valid(s): return
	r.hoor("lichtje_land", -4.0)
	t = s.create_tween()
	t.tween_property(s, "modulate:a", 0.0, 0.35)
	t.tween_callback(s.queue_free)

func _doebb() -> void:
	r.zoom("")
	r.toon_bord(BEER, _goud(BEER))
	r._deed[BEER] = true                                     # het kind schreef er net zelf het teken van
	if await r.lees(BEER, false) == "": return
	await r.zeg("doebb_dat_is_een_beer")
	if r.gestopt: return
	r.sluit_bord()
	await _zeg("wasbeer_dubbel")
	await Winkeltje.tweede_kruk(r)
	if r.gestopt: return
	r.zet("beer", PLEK + "/beer_twee", {"plaat": "beer@krukken"})
	r.hoor("plof", -4.0)
	_doe("beer", "blij", 900)
	await r.pauze(0.4)
	await _zeg("beer_ik_tel_dubbel")
	await _groet("beer", "sjoekran")
	if r.gestopt: return
	for waar: String in ["winkel", "suiker"]: r.wakker(waar)      # daar sliep hetzelfde tekentje
	r.beeld("winkelbord", "winkelbord#licht")
	r.hoor("lantaarn")
	r.af("doebb")
	_leg_grapjes()

# ------------------------------------------------------------------ 6: en jij?

func _lik() -> void:
	await r.loop("maatje", "stip_grootijs")
	if r.gestopt: return
	_kijk_naar("maatje")
	for i in 2:
		r.hoor("ijs_lik")
		_doe("maatje", "blij", 500)
		Winkeltje.lik(r)
		await r.pauze(0.7)
	if r.gestopt: return
	_op_je_plek()
	r.af("lik")
	_leg_grapjes()

func _jij() -> void:
	var zij := _dier("wasbeer")
	if zij != null: zij.houding = "geeft"
	await _groet("wasbeer", r.jij("wa_anta", "wa_anti"))
	await r.zeg("en_jij_vraagt_ze")
	if is_instance_valid(zij): zij.houding = ""
	await Winkeltje.potten_naar_voren(r)
	if r.gestopt: return
	_letters_op_de_potten()
	r.hoor("boing", -8.0)
	await r.pauze(0.4)
	r.zeg("banaan_of_amandel")                               # het kind mag al tikken

## Miem springt op de ene pot, Laam op de andere: allebei smal, en met een arm uit, want er komt nog iemand achter.
func _letters_op_de_potten() -> void:
	if not r.op_plek(): return
	if is_instance_valid(r._opschriften.get("ijskar")): r._opschriften["ijskar"].visible = false      # de potten staan voor de kar
	for l: String in SMAKEN:
		var pot: String = SMAKEN[l][2]
		if not pot.trim_prefix("voor_") in Winkeltje.SMAKEN: continue
		var q: Dictionary = r.kade[pot]
		var f := LetterFiguur.maak(l, float(q["hoog"]), "begin")
		f.scale = Vector2.ONE * 270.0 / r.wereld.size.x
		f.position = Vector2(q["letter"][0], q["letter"][1])
		f.z_index = 4040
		r.wereld.toneel().add_child(f)
		f.doe("stuiter")
		_op_potten[pot] = f

func _potten_weer_terug() -> void:
	for pot: String in _op_potten: if is_instance_valid(_op_potten[pot]): _op_potten[pot].queue_free()
	_op_potten.clear()
	Winkeltje.potten_terug(r)

## Een kaartje met een gat vooraan, en het fluistert wat er bij deze pot komt te staan. Welke letter het wordt kiest het kind pas als het schrijft.
func _smaak() -> void:
	var pot: String = r.wachten._op if r.wachten._op == SMAKEN["laam"][2] else SMAKEN["miem"][2]
	var plaatjes := {}
	for l: String in SMAKEN: if SMAKEN[l][2].trim_prefix("voor_") in Winkeltje.SMAKEN: plaatjes[l] = SMAKEN[l][1]
	var wie: String = await r.vul_het_gat("mawz", 0, {"ook": {"laam": "lawz"} if plaatjes.has("laam") else {}, "hulp": "pijlen", "straks": [2], "kaal": [1], "plaatjes": plaatjes, "anders": "bord_wacht_op_miem_of_laam",
		"zinnen": ["fluister:%s:%s" % [SMAKEN["laam" if pot == SMAKEN["laam"][2] else "miem"][0], pot]]})
	if wie == "": return
	r.af("smaak_" + wie)
	r.af("smaak")
	await _kaartje()

## De eerste letter staat er, en die is bewaard: wie nu weggaat gaat hier verder.
func _kaartje() -> void:
	if r.is_af("kaartje"): return
	var wie := "laam" if r.is_af("smaak_laam") else "miem"
	var q: Array = SMAKEN[wie]
	if not await r.schrijf_bord(q[0], {"wie": ["er", "er", "kind"], "hulp": "pijlen", "zinnen": [[], [], ["daar_is_de_bij_weer"]]}): return
	if await r.lees(q[0], false) == "": return
	await r.zeg(q[4])
	if r.gestopt: return
	_potten_weer_terug()
	r.sluit_bord()
	await _zegt_zo("wasbeer", "geeft_ijs", q[5])
	if r.gestopt: return
	r.beeld("jouwijs", q[3])
	r.hoor("glazen", -6.0)
	_doe("speler", "blij", 900)
	await r.pauze(0.6)
	r.af("kaartje")
	await _iedereen_likt()

## Allemaal met hun tong tussen hun tanden: "th", doet de beer. "Th", doet Stip.
func _iedereen_likt() -> void:
	r.hoor("ijs_lik")
	_doe("beer", "lik", 900)
	await r.pauze(0.8)
	_doe("beer", "th", 1500)
	await r.klank("klank_thaa")
	r.hoor("ijs_lik")
	_doe("maatje", "blij", 1200)
	await r.klank("klank_thaa")

# ------------------------------------------------------------------ 7: waar is hier?

func _rana() -> void:
	r.kijk_naar_ons()
	await r.groet("rana@weg", "anaa_hoenaa")
	if r.gestopt: return
	r.kijk_naar("winkelbord")
	r.zoom("raam")
	await r.pauze(1.4)
	await r.zeg("maar_waar_is_hier")
	r.zoom("")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["wasbeer", "beer@kruk", "beer@krukken", "zayn"])
	uit.append_array(Roepen.vooruit([], hier, [["winkel", "doekkaan"], ["ijskar", VEEL], ["ijskar", GROOT], ["kruk", BEER], ["kersen", "karaz"], ["olijven", "zajtoen"], ["suiker", "soekkar"]]))
	for l: String in [RAA, ZAAJ]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, float(hier["knikkerbaan"]["hoog"]))))
	for l: String in SMAKEN: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, float(hier[SMAKEN[l][2]]["hoog"]), "begin")))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag("thaa", "los", "pijlen"))
	uit.append_array(load("res://kern/regie/knikkerbaan.gd").klaar([ZAAJ]))
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar([GROOT, "1", VEEL]))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["gat:mawz:lawz"]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["mawz", "lawz", "toeter:baa:rondje", "toeter:baa:dubbel"]))
	uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(BEER, ["goud", "goud"]))
	for plaatje: String in ["bolletjes", "grootijs", "beer", "bananen", "amandelen"]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij.add_child(t))
	for namen: Array in [["tinkel", "bij_zoemt", "knikker_rolt", "knikker_tok"], ["knikker_ting", "knikker_gaatje", "lichtje_land", "letter_zaaj"], ["deksel_op", "deksel_dicht", "plop", "vondst"], ["plof", "krak", "ijs_lik", "glazen"], ["toeter_kort", "toeter_pfff", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
