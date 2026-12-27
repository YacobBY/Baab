# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 32, het tweede van verhaal 7. Het lek: de dikke Taa. Wat er gebeurt staat in docs/VERHAAL-7.md (hoofdstukje 2); de nummers hieronder zijn die van de stappen daar.
## Het speelt in het trapgat, een draai hoger dan de zomerkamer; daar mag het kind ook weer heen (de trap af). Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Druppels vangen is het hart. Na de les trommelt de wachter het wijsje van het kind terug, en daarna wacht het verhaal: het kind mag vangen zo vaak als het wil, en tikt het op het raam (of doet het niets),
## dan gaat het verder.
## Let op:
## - Tik is dun en tok is dik, en dun en dik klinken voor het oor bijna gelijk: eerst roept het kind Taa, en pas na de snuiten zegt het de dikke na.
## - Sabir en de trommel zijn hier dingen: "tik:slak", "tik:trommel".
## - Is het kind beneden bij de zomer, dan wacht het verhaal op de trap naar boven (_wacht_op_de_trap): wat boven staat is daar niet te zien.

const GAT := "trapgat"
const SAAD := "saad"
const TAA := "taa"
const DIK := "taa_dik"
const MIEM := "miem"
const RAA := "raa"
const REGEN := "matar"
const KAT := "qitt"
const TROMMEL := "tabl"
const HET_FLUISTERT := "matar:raamlijst"      ## naast de ballon staat het raam met zijn lijst; het ding `raam` is alleen wat je buiten ziet
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const HET_GLAS := ["tik:raam", "tik:slak"]
const DE_TROMMEL := ["tik:trommel", "tik:trommelbord"]
const HET_RAAM := ["tik:raam", "tik:raambord"]
const HET_LUIKJE := ["tik:luikje", "tik:luikbord"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"spoor": [2.4, 6.0], "trommel": [2.0, INF], "roep": [2.2, 9.0], "matar": [3.2, INF], "luikje": [3.0, INF]}
const TEL_S := 0.36                    ## s: zo vlug trommelt de wachter het wijsje terug
const MAAT := [1.0, 0.5, 0.5, 2.0]     ## zoals DruppelVang het speelt

var r: Regie
var _taken: Array = []

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {GAT: _gat}
	r.later = "jij_hebt_haast"                               # zet het kind een lichtje bij de dikke Taa, dan is dat Zaa, van het volgende hoofdstukje
	if r.van_voren():
		r.zet("baba", GAT + "/baba")
		r.beeld(GAT + "/zomerdeur", "zomerdeur#open")         # die las het kind in hoofdstukje 31 open
	_taken = [                                               # voor r.begin: komt het kind terug terwijl het beneden was, dan moet _gat ze al kennen
		r.taak("regen", GAT, "vanzelf", _regen),
		r.taak("spoor", GAT, HET_GLAS.duplicate(), _spoor, ["hint_waar_de_regen_is"]).na("regen").zegt("sabir_hoe_kom_jij_hier").anders_vanzelf(),
		r.taak("tik", GAT, "vanzelf", _tik).na("spoor"),
		r.taak("trommel", GAT, DE_TROMMEL.duplicate(), _trommel, ["hint_wie_doet_tok", "hint_bij_het_krukje"]).na("tik").zegt("wie_doet_daar_tok"),
		r.taak("duet", GAT, "vanzelf", _duet).na("trommel"),
		r.taak("dik", GAT, "vanzelf", _dik).na("duet"),
		r.taak("druppels", GAT, "vanzelf", _druppels).na("dik"),
		r.taak("roep", GAT, HET_RAAM.duplicate(), _roep, ["hint_waar_de_regen_is", "hint_het_bord_van_het_raam"]).na("druppels").anders_vanzelf(),
		r.taak("matar", GAT, HET_RAAM.duplicate(), _matar, ["hint_waar_de_regen_is", "hint_het_bord_van_het_raam"]).na("roep"),
		r.taak("nat", GAT, "vanzelf", _nat).na("matar"),
		r.taak("luikje", GAT, HET_LUIKJE.duplicate(), _luikje, ["hint_kijk_bij_baba", "hint_het_ronde_deurtje"]).na("nat").zegt("baba_daar_wil_ik_in"),
		r.taak("qitt", GAT, "vanzelf", _qitt).na("luikje"),
		r.taak("droog", GAT, "vanzelf", _droog).na("qitt"),
		r.taak("zon", GAT, "vanzelf", _zon).na("droog"),
	]
	await r.begin(GAT)
	await r.taken(_taken)
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _boven() -> bool: return Torentrap.waar(r) != "onder"

func _gat() -> void:
	Torentrap.zet(r, "half")
	if _boven():
		r.opschrift("raam", REGEN, "alles" if r.is_af("matar") else [0, 2] if r.is_af("roep") else [])
		if r.is_af("trommel"): r.opschrift("trommel", TROMMEL, "alles")
		if r.is_af("qitt") and not r.is_af("droog"): r.opschrift("luik", KAT, "alles")      # tot het kind het schrijft is dat bord leeg, en daarna heeft Baba het bij zich
	else: r.opschrift("zomer", "sajf", "alles")
	if r.is_af("roep") and not r.is_af("matar"): r.praten.fluisteraars["raam"] = HET_FLUISTERT
	if r.is_af("luikje") and not r.is_af("qitt"): r.praten.fluisteraars["luikje"] = KAT
	_wacht_op_de_trap(not _boven())
	_leg_grapjes()
	_lokt()

## Beneden is er van wat boven staat niets te zien. Dan is de trap naar boven wat het verhaal vraagt, en daar wijst Stip ook heen; elk stuk loopt eerst de trap op (_naar_half).
## De hints en de vraag van boven horen daar ook bij: «Daar wil ik in. Maar er staat niets op.» naast de zomerdeur ging over die deur, dacht een speler, en die bleef daar vijftien keer proberen. Beneden
## glimt de trap, zegt Stip dat jullie weer naar boven moeten en dan waar, wijst ze ernaar, en helpt dat allemaal niet, dan loopt ze met je mee omhoog.
var _was := {}
func _wacht_op_de_trap(ja: bool) -> void:
	for t: Wachten.Taak in _taken:
		if "vanzelf" in t.hoe: continue
		if not _was.has(t.naam): _was[t.naam] = [t.hoe, t.hints, t.vraag, t.licht, t.anders]
		var nu: Array = [["tik:trapop"], ["we_moeten_weer_naar_boven", "hint_kijk_op_de_trap"], "", true, true] if ja else _was[t.naam]
		t.hoe = nu[0]
		t.hints = nu[1]
		t.vraag = nu[2]
		t.licht = nu[3]
		t.anders = nu[4]
	if ja: r.wereld.hang_pijl("trapop", Rect2(0, 254, 52, 64))
	r.wachten.opnieuw()                                      # hetzelfde stuk, op dezelfde plek, maar iets anders om op te tikken, en andere hints

func _naar_half() -> void: if not _boven(): await Torentrap.loop(r, "half")

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"baba": _baba_schudt, "plas": _in_de_plas}
	if r.is_af("tik"): r.grapjes["trapgat"] = _steeds.bind("trapgat", r.trapgat_vrij)
	if not _boven():
		r.grapjes["zomerbord"] = r.lees_bord.bind("sajf")
		return
	r.grapjes["trapaf"] = _steeds.bind("trapaf", Torentrap.loop.bind(r, "onder"))
	if r.is_af("dik"): for d: String in ["trommel", "glas", "plank"]: r.grapjes[d] = _steeds.bind(d, _vangen)
	if r.is_af("trommel"): r.grapjes["trommelbord"] = _steeds.bind("trommelbord", _trommel_zegt)
	if r.is_af("matar"): r.grapjes["raambord"] = _steeds.bind("raambord", r.lees_bord.bind(REGEN))
	else: for d: String in ["raam", "raambord"]: r.grapjes[d] = _steeds.bind(d, _wil_niet_dicht)
	if not r.is_af("qitt"): for d: String in ["luikje", "luikbord"]: r.grapjes[d] = _steeds.bind(d, _poten_erbij)

# ------------------------------------------------------------------ waar je op kunt tikken

## Zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer.) Alleen tussen twee stukken: wacht het verhaal midden in een stuk op een tik (r.lok), dan loopt het kind niet net
## de trap af, en gaat er geen ander spelletje open.
var _doet := {}
func _steeds(ding: String, doe: Callable) -> void:
	r._zei_bij.erase(ding)
	if _doet.get(ding, false) or not _kan_nu() or _wacht_op() == "": return
	_doet[ding] = true
	await doe.call()
	_doet[ding] = false

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Acht nieuwe druppels. De walvis blaast mee: op elke vierde, buiten in de mist.
func _vangen() -> void:
	r._zei_bij["trommel"] = Time.get_ticks_msec() / 1000.0
	await r.druppels_vrij()
	r._stil = 0.0                                            # het kind speelde net: nu mag het even rondkijken

func _trommel_zegt() -> void:
	await r.lees_bord(TROMMEL)
	if _kan_nu(): r.tussendoor(["tabl_dat_is_een_trommel"])

func _wil_niet_dicht() -> void:
	r.tussendoor(["het_wil_niet_dicht"])
	await Torentrap.klappert(r)

## Er waait warme lucht onder het luikje uit, en Stip houdt haar poten erbij.
func _poten_erbij() -> void:
	await r.loop("maatje", "stip_luikje")
	if not _kan_nu(): return
	r.hoor("warm_puf", -4.0)
	_doe("maatje", "blij", 1100)
	await r.pauze(1.1)

## Plets. Stip springt erin, en Baba ook, per ongeluk.
var _plas_bezig := false
func _in_de_plas() -> void:
	r._zei_bij.erase("plas")
	if _plas_bezig or not _kan_nu() or not _boven(): return
	_plas_bezig = true
	await r.loop("maatje", "stip_plas")
	if _kan_nu():
		r.hoor("plets")
		_doe("maatje", "blij", 700)
		await _spetter()
		await r.pauze(0.35)
	if _kan_nu() and _dier("baba") != null:
		r.hoor("plets", -4.0)
		_doe("baba", "schrik" if _dier("baba").heeft("schrik") else "schudt", 700)
		await _spetter()
	_plas_bezig = false

func _spetter() -> void:
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("druppel", Vector2(195, 246), 12, 22.0)
	for k: String in ["plas#1", "plas#2", "plas"]:
		if not r.op_plek(): return
		r.wereld.zet_beeld("plas", k)
		await r.pauze(0.12)

## Hij schudt zich uit, en alles om hem heen wordt nat.
func _baba_schudt() -> void:
	r._zei_bij.erase("baba")
	var hij := _dier("baba")
	if hij == null: return
	if not hij.heeft("schudt"): return hij.doe("blij", 700)
	hij.doe("schudt", 900)
	r.hoor("plets", -8.0)
	r.wereld.deeltjes().strooi("druppel", hij.vlak().get_center(), 14, 20.0)

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	var keer := 0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or not _boven():
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		keer += 1
		match _wacht_op():
			"spoor": r.grapje("slak")
			"trommel": Torentrap.tok(r)
			"roep":                                          # om de beurt: de trommel (nog een keer vangen?) en het raam (verder)
				if keer % 2: Torentrap.tok(r)
				else: Torentrap.klappert(r)
			"matar": Torentrap.klappert(r)
			"luikje": r.grapje("luikje")

# ------------------------------------------------------------------ hulpjes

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
		if d.loopt() or d.houding != "": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Waar een bord van de plek op het scherm hangt: dat blijft vrij als er een tekenvlak komt.
func _bord_vak(waar: String) -> Rect2:
	if not r.op_plek(): return Rect2()
	var b: Dictionary = r.kade["borden"][waar]
	var maat := Vector2(b["breed"], b["hoog"])
	return Rect2(r.wereld.op_scherm(Vector2(b["midden"][0], b["midden"][1]) - maat * 0.5), maat * r.wereld.maat())

## Zoveel letters staan er al op dit bord.
func _al(bord: String, hoeveel: int) -> int: return range(hoeveel).filter(func(i: int) -> bool: return r.is_af("%s_%d" % [bord, i])).size()

## Een bord dat het kind leest, met zijn plaatje van licht. Dat blijft hangen tot Stip gezegd heeft wat het is. false = gestopt.
func _lees(woord: String, zin: String) -> bool:
	r._deed[woord] = true
	if await r.lees(woord, false) == "" or r.gestopt: return false
	if is_instance_valid(r.bord): r.bord.toon_plaatje(str(Woorden.woord(woord)["plaatje"]))
	await r.zeg(zin)
	return not r.gestopt

# ------------------------------------------------------------------ 1: het regent binnen

func _regen() -> void:
	await _zeg("het_regent_het_raam_staat_open")
	if r.gestopt: return
	await Torentrap.golf(r)
	if r.gestopt: return
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 500)
	r.zet("baba", GAT + "/baba", {"plaat": "baba@dun"})
	r.druipt("baba", 10.0)
	_baba_schudt()
	await _zeg("baba_nu_ben_ik_wakker")
	await r.mand_voorbij("raam", {"zinnen": ["wachter_daar_ben_ik_weer"]})
	if r.gestopt: return
	r.kijk_naar("slak")
	r.grapje("slak")
	r.zeg("sabir_hoe_kom_jij_hier")                          # het kind mag al tikken

## De regen veegt zijn spoor van het glas, en het kind schrijft het terug, met zijn vinger op het natte raam.
func _spoor() -> void:
	await _naar_half()
	_op_je_plek()
	await Torentrap.spoor_weg(r)
	if r.gestopt: return
	if not await r.veeg(SAAD, {"beeld": "ruit/toren", "zinnen": ["zijn_spoor_gaat_weg"]}): return
	await r.zeg("roep_zijn_naam")
	await r.meeroepen(SAAD)
	if r.gestopt: return
	Torentrap.spoor(r)
	r.weg_met_figuur()
	r.hoor("slak_kijkt")
	r.toon("slak", [{"beeld": "slak#krult", "ms": 1100}, {"beeld": "slak", "ms": 60}])      # hij krult tevreden zijn voelsprieten
	r.kijk_naar("slak")
	await r.pauze(1.0)

# ------------------------------------------------------------------ 2: tik en tok

func _tik() -> void:
	await _naar_half()
	r.kijk_naar("glas")
	await Torentrap.tik(r)
	await r.pauze(0.3)
	await r.zeg(["tik_dat_is_taa", "roep_hem_naar_boven"])
	if await r.roepen(TAA, null, [DIK]) == "": return
	if not await r.trapgat(TAA): return
	r.kijk_naar_ons()
	r.af("tik")
	_leg_grapjes()
	await Torentrap.tok(r)
	await r.pauze(0.2)
	Torentrap.tok(r)
	r.zeg("wie_doet_daar_tok")                               # het kind mag al tikken

# ------------------------------------------------------------------ 3: de dikke Taa

func _trommel() -> void:
	await _naar_half()
	_op_je_plek()
	await Torentrap.tok(r)
	await r.verschijn(DIK, "trommel")                        # zonder zoom: van dichtbij zweeft hij half boven uit beeld
	await r.zeg("hij_heet_ook_taa")
	await r.klank("klank_" + DIK)
	if not await r.snuiten(DIK, {"zinnen": ["weer_met_een_ei"]}): return
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(DIK)
	if r.gestopt: return
	r.weg_met_figuur()
	r.af("trommel")
	r.opschrift("trommel", TROMMEL, "alles")
	_leg_grapjes()

## Tik, tok: het kind speelt het zelf op het glas en op de trommel, en bij elke tik zegt de letter wat hij zegt.
func _duet() -> void:
	await _naar_half()
	for i in 4:
		if r.is_af("duet_%d" % i): continue                   # ging het kind ertussenuit, dan gaat het verder waar het was
		var q: Array = [["glas", TAA], ["trommel", DIK]][i % 2]
		if not await r.lok("tik:" + q[0], r.grapje.bind(q[0]), 1.5, 3.0): return
		if q[0] == "glas": await Torentrap.tik(r)
		else: await Torentrap.tok(r)
		await r.klank("klank_" + q[1])
		if r.gestopt: return
		r.af("duet_%d" % i)

func _dik() -> void:
	await _naar_half()
	await r.naar_het_vlak()
	if (await r.schrijf(DIK, "los", "gleuf", ["eerst_de_trommel_dan_de_stok"])).is_empty(): return
	r.hoor("letter_" + DIK)
	await r.zeg(["geen_lichtjes_wel_een_stok", "taa_dik_is_thuis"])
	await r.meeroepen(DIK)
	await r.thuis(DIK)
	if r.gestopt: return
	await r.ruitje_aan(DIK)
	if r.gestopt: return
	r.af("dik")
	_leg_grapjes()

# ------------------------------------------------------------------ 3, vervolg: druppels vangen

## Eerst drupt het harder. Een tik op de plank, en hij rolt eronder. Dan acht druppels; het wijsje; en van heel hoog trommelt de wachter het terug, met de walvis erbij.
func _druppels() -> void:
	await _naar_half()
	for i in 2: await r.samen([Torentrap.tik.bind(r), Torentrap.tok.bind(r)])
	if r.gestopt or not await r.lok("tik:plank", _plank_wiebelt, 1.6, 4.0): return
	r.hoor("plank_rijdt")
	r.loopt("baba", "baba_achter")                           # Baba duwt hem erheen
	await r.pauze(0.7)
	if not await r.druppels({"zinnen": ["op_het_glas_wordt_alles_dun", "op_de_trommel_wordt_alles_dik"], "hints": ["hint_rijd_met_de_plank"], "blijft": true, "bij": _walvis_mee}): return
	await _wachter_trommelt()
	r.druppels_weg()
	if r.gestopt: return
	r.grapje("trapgat")
	await _zeg("wachter_dan_trommel_ik")
	r.loopt("baba", "baba")
	if r.gestopt: return
	r.af("druppels")
	Torentrap.tok(r)

func _plank_wiebelt() -> void:
	r.hoor("plank_rijdt", -6.0)
	r.grapje("plank")

## In de mist blaast de walvis mee: bij elke vierde druppel.
func _walvis_mee(_dik_: bool, nr: int) -> void: if nr % 4 == 3: r.hoor("walvis_pfff", -10.0)

## Wat het kind maakte komt terug van heel hoog: laag en zacht, en de stippen van het wijsje wippen mee.
func _wachter_trommelt() -> void:
	var v: DruppelVang = r._zee_("druppels").vlak
	if Hoofd.rust or not is_instance_valid(v): return
	r.hoor("gat_galm", -6.0)
	await r.pauze(0.5)
	for i in v.gevallen.size():
		if r.gestopt or not is_instance_valid(v): return
		var q: Dictionary = v.gevallen[i]
		Geluid.toon("druppel_trommel", int(DruppelVang.TOON[DruppelVang.dun(q["letter"])]) - (12 if q["dik"] else 0), -7.0)
		v._noot_wip[i] = 1.0
		if i == v.gevallen.size() - 1: r.hoor("walvis_pfff", -8.0)
		await r.pauze(TEL_S * MAAT[i % 4])
	await r.pauze(0.5)

# ------------------------------------------------------------------ 4: regen

func _roep() -> void:
	await _naar_half()
	_op_je_plek()
	await Torentrap.klappert(r)
	await _zeg("baba_het_weet_niet_dat_het_regent")
	if r.gestopt: return
	r.zoom("raambord")
	await r.roep._zoom_klaar()
	await r.zeg("er_slapen_letters_op_zijn_bord")
	if await r.roepen(MIEM, _bord_vak("raam"), [RAA]) == "": return
	await r.wek_op("raam", [0, 2])                           # Raa wordt meteen mee goud
	r.zoom("")
	if r.gestopt: return
	r.af("roep")
	_leg_grapjes()
	r.praten.fluisteraars["raam"] = HET_FLUISTERT
	Torentrap.klappert(r)

func _matar() -> void:
	await _naar_half()
	_op_je_plek()
	await r.fluister(REGEN, "raamlijst")
	if not r.is_af("matar_1"):
		if not await r.schrijf_bord(REGEN, {"wie": ["er", "kind", "er"], "hulp": "pijlen", "na": func(i: int) -> void: if i == 1: r.af("matar_1"), "zinnen": [[], ["hij_houdt_er_twee_vast"], []]}): return
	else: r.toon_bord(REGEN, ["goud", "goud", "goud"])
	if not await _lees(REGEN, "matar_dat_is_regen"): return
	r.sluit_bord()
	r.wakker("raam")
	r.beeld("raambord", "raambord#licht")
	r.hoor("lantaarn")
	for d: String in ["raam", "raamlijst"]: r.praten.fluisteraars.erase(d)
	await r.pauze(0.3)
	await Torentrap.raam_dicht(r)
	if r.gestopt: return
	for id: String in ["speler", "maatje", "baba"]: _doe(id, "schrik", 400)
	r.af("matar")                                            # hier kan een kind ook stoppen
	_leg_grapjes()
	await r.pauze(0.8)                                       # het is stil. Alleen Baba drupt nog

# ------------------------------------------------------------------ 5: het luikje

func _nat() -> void:
	await _naar_half()
	r.druipt("baba", 14.0)
	r.hoor("druppel_tik")
	await r.pauze(0.5)
	r.hoor("druppel_tik")
	r.kijk_naar("baba")
	_baba_schudt()
	await r.loopt("baba", "baba_luik")
	r.grapje("luikje")
	r.zeg("baba_daar_wil_ik_in")                             # het kind mag al tikken

func _luikje() -> void:
	await _naar_half()
	_op_je_plek()
	r.hoor("klop")
	await r.fluister(KAT, "luikje")
	await r.zeg("tt_dat_klinkt_dik")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _qitt() -> void:
	await _naar_half()
	if not _net("luikje"): await r.fluister(KAT, "luikje")
	if not await r.schrijf_bord(KAT, {"hulp": "pijlen", "streepje": ["", "hoofd"], "al": _al("qitt", 2), "na": func(i: int) -> void: r.af("qitt_%d" % i)}): return
	if not await _lees(KAT, "qitt_dat_is_een_kat"): return
	r.sluit_bord()
	r.opschrift("luik", KAT, "alles")
	r.beeld("luikbord", "luikbord#licht")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("luikje")
	await _zeg("baba_een_kat_dat_ben_ik")
	if r.gestopt: return
	r.af("qitt")
	_leg_grapjes()

## Hij kruipt erin, het zoemt en bonkt, en met een tik is hij er weer: droog, en zo rond als een bal.
func _droog() -> void:
	await _naar_half()
	await Torentrap.luik_open(r)
	if r.gestopt: return
	r.hoor("zwiep", -6.0)
	await _erin()
	r.weg("baba")
	if not await r.lok("tik:luikje", _bonkt, 1.3, 3.6): return
	r.hoor("warm_zoemt")
	await r.pauze(0.5)
	if r.gestopt: return
	r.hoor("kussen_pof")
	r.zet("baba", GAT + "/baba_luik", {"plaat": "baba@bol", "houding": "pof"})
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", _dier("baba").vlak().get_center(), 14, 22.0)
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 500)
	await r.pauze(0.9)
	r.houding("baba", "")
	_haal_opschrift_weg("luik")
	Torentrap.bord_mee(r)
	r.houding("baba", "bord")
	await _zeg("baba_drie_borden_heb_ik_nu")
	if r.gestopt: return
	var zij := _dier("maatje")                               # Stip kijkt ernaar. Ze zegt niets, en dat doet ze nooit
	if zij != null and _dier("baba") != null: zij.kijk_naar(_dier("baba").voet())
	await r.pauze(1.6)
	r.houding("baba", "")

func _erin() -> void:
	var hij := _dier("baba")
	if hij == null or Hoofd.rust: return
	var van := hij.position
	var t := hij.create_tween()
	t.tween_method(func(q: float) -> void: hij.position = (van + Vector2(0.0, -14.0 * q - absf(sin(q * PI)) * 8.0)).round(), 0.0, 1.0, 0.45)
	t.parallel().tween_property(hij, "modulate:a", 0.0, 0.2).set_delay(0.3)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)

func _bonkt() -> void:
	r.hoor("warm_puf", -3.0)
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("luikje").get_center(), 4, 16.0)

func _haal_opschrift_weg(waar: String) -> void:
	var o: Variant = r._opschriften.get(waar)
	if is_instance_valid(o): o.queue_free()
	r._opschriften.erase(waar)

# ------------------------------------------------------------------ 6: er zoemt iets

func _zon() -> void:
	await _naar_half()
	_op_je_plek()
	await Torentrap.zon(r)
	if r.gestopt: return
	r.hoor("hommel_ver")
	if r.op_plek(): r.wereld.beef(Vector2(0, 1.0), 0.8)        # zo laag dat de trap ervan trilt
	r.grapje("trapgat")
	await r.pauze(0.9)
	r.kijk_naar("trapgat")
	await r.zeg("wie_zoemt_daar_zo_dik")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(GAT)
	var uit := Reis.vooruit([GAT], ["baba", "baba@dun", "baba@bol", "wachter@mand"])
	uit.append_array(Roepen.vooruit([TAA], hier, [["raam", REGEN], ["trommel", TROMMEL], ["luik", KAT]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(DIK, float(hier["trommel"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(DIK, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(DIK + "_los", hoog))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:" + SAAD]))
	uit.append_array(load("res://kern/regie/trapgat.gd").klaar())
	uit.append_array(load("res://kern/regie/druppels.gd").klaar("trap"))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([REGEN, KAT]))
	for woord: String in [REGEN, KAT]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for plaatje: String in ["regenwolk", "kat"]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij.add_child(t))
	for namen: Array in [["golf_raam", "raam_klappert", "tik_glas", "tok_groot"], ["druppel_hangt", "druppel_valt", "druppel_glas", "druppel_trommel"], ["plank_rijdt", "letter_zwelt", "letter_krimpt", "walvis_pfff"], ["raam_klap", "luikje_open", "warm_zoemt", "kussen_pof"], ["letter_taa_dik", "hommel_ver", "lantaarn", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
