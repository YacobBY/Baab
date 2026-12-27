# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 35, het laatste van verhaal 7 en van het hele spel: licht. Wat er gebeurt staat in docs/VERHAAL-7.md (hoofdstukje 5); de nummers hieronder zijn die van de stappen daar.
## De deur van de lamp, de lamp zelf, van de leuning naar beneden (de toren door, langs de zomer, tot in het zeewier), het feest op de kade, en thuis. Overal brengt het verhaal het kind zelf heen; elke
## uitgang is dicht. Alles gaat na elkaar, en na elke taak kan een kind stoppen.
## Het is nergens druk: na de lamp en na de dans is er tijd om te spelen. Baba gaapt dan af en toe, en pas als het kind op hem tikt (of lang niets doet) gaan jullie naar huis.
## De naam die het kind schrijft leest, telt en verstuurt niemand (kern/regie/eigennaam.gd). Er staan nooit meer dan twee dieren naast jou en Stip. De wachter praat hier voor het laatst.

const Kadenacht7 := preload("res://plekken/kade/kadenacht7.gd")
const Werknacht7 := preload("res://plekken/werkplaats/werknacht7.gd")
const Bed := preload("res://plekken/werkplaats/bed.gd")

const DEUR := "lampdeur"
const LAMP := "lamp"
const TRAP := "trapgat"
const VIER: Array[String] = ["saad", "taa_dik", "dhaa_dik", "daad"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"saad": "eerst_saad", "taa_dik": "nu_taa_dik", "dhaa_dik": "nu_dhaa_dik", "daad": "en_de_laatste"}
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const ALLES_GOUD := ["goud", "goud", "goud", "goud", "goud", "goud"]
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_DEUR := ["tik:lampdeur", "tik:lampbord"]
const HET_WIEL := ["tik:wiel", "tik:lamp", "tik:kan"]
const BABA_WACHT_S := 11.0             ## s: wil het kind niet van de leuning, dan gaat Baba na zoveel tellen alvast
const GAAPT_S := 6.0                   ## s: zo vaak gaapt Baba, als het tijd is om naar huis te gaan
## De leuning in het trapgat (kunstpixels, waar de voeten zijn): eerst langs het raam, en dan andersom langs de zomer. Een tekening van zichzelf (Leuning): de plek heeft er geen.
const BAAN_HALF := [[-34, 176], [30, 196], [110, 216], [190, 244], [304, 290]]
const BAAN_ONDER := [[304, 206], [250, 226], [190, 244], [150, 254]]
const BAAN_VERDER := [[150, 254], [90, 268], [30, 286], [-40, 316]]
const ZOMER := Vector2(45, 96)         ## daar zoekt het lichtje: boven het bord van de zomer
const PLEKJE := Vector2(61, 108)       ## en daar hoort het: op de eerste letter

var r: Regie
var _licht: Node2D                     ## het lichtje bij het bord van de zomer
var _dans: Control

## Zegt Stip «Kijk eens bij Baba», dan telt een tik op Baba ook: bij de leuning, het bord van de grond en het bed. Alleen de verf kiest het kind zelf; daar wijst ze meteen naar de potten.
func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.plekken = {DEUR: _bij_de_deur, LAMP: _in_de_lamp, TRAP: _in_het_trapgat, "rots": _op_de_rots, "kade": _op_de_kade, "werkplaats": _thuis}
	if r.van_voren(): _hoe_het_begint()
	await r.begin(DEUR, {"avond": true})
	await r.taken([
		r.taak("deur", DEUR, "vanzelf", _voor_de_deur),
		r.taak("bord", DEUR, DE_DEUR, _het_laatste_bord, ["hint_kijk_bij_sabir", "hint_de_grote_gele_deur"]).na("deur").zegt("nu_het_bord_van_de_deur").gloeit(),
		r.taak("erdoor", DEUR, DE_DEUR, _erdoor, ["hint_de_grote_gele_deur"]).na("bord").gloeit().anders_vanzelf(),
		r.taak("olie", LAMP, "vanzelf", _olie_en_vuur).na("erdoor").brengt(),
		r.taak("wiel", LAMP, HET_WIEL, _het_wiel, ["hint_kijk_bij_de_lamp", "hint_het_grote_wiel"]).na("olie").zegt("wachter_doe_jij_het_wiel").gloeit(),
		r.taak("mooi", LAMP, "vanzelf", _wat_is_het_hier_mooi).na("wiel"),
		r.taak("bootjes", LAMP, "vanzelf", _vier_bootjes).na("mooi"),
		r.taak("zwaai", LAMP, "dier:wachter", _hij_zwaait, ["hint_kijk_naar_de_wachter"]).na("bootjes").anders_vanzelf(),
		r.taak("trap", LAMP, "vanzelf", _weer_driehonderd_treden).na("zwaai"),
		r.taak("leuning", LAMP, ["tik:leuning", "dier:baba"], _van_de_leuning, ["hint_kijk_bij_baba", "hint_de_lange_leuning"]).na("trap").zegt("de_leuning_tik_maar").gloeit().anders_vanzelf(),
		r.taak("zomer", TRAP, "vanzelf", _langs_de_zomer).na("leuning").brengt(),
		r.taak("wier", "rots", "vanzelf", _in_het_wier).na("zomer").brengt(),
		r.taak("grond", "rots", ["tik:treebord", "dier:baba"], _grond, ["hint_kijk_bij_baba"]).na("wier").gloeit().anders_vanzelf(),
		r.taak("walvis", "rots", ["tik:boot", "tik:walvis", "tik:binnen", "tik:mast"], _de_walvis_brengt_ons, ["hint_kijk_bij_de_boot"]).na("grond").gloeit().anders_vanzelf(),
		r.taak("feest", "kade", "vanzelf", _aan_wal).na("walvis").brengt(),
		r.taak("trommel", "kade", "tik:trommel7", _tok, ["hint_wie_doet_tok", "hint_bij_het_krukje"]).na("feest").gloeit().anders_vanzelf(),
		r.taak("dans", "kade", "vanzelf", _de_schaduwdans).na("trommel"),
		r.taak("naar_huis", "kade", "dier:baba", _naar_huis, ["hint_kijk_bij_baba"]).na("dans").anders_vanzelf(),
		r.taak("leeuw", "werkplaats", "vanzelf", _op_een_naam_na).na("naar_huis").brengt(),
		r.taak("pot", "werkplaats", POTTEN.map(func(p: String) -> String: return "tik:" + p), _een_pot, ["hint_drie_potten"]).na("leeuw").zegt("baba_nu_jouw_eigen_naam").gloeit(),
		r.taak("naam", "werkplaats", "vanzelf", _jouw_naam).na("pot"),
		r.taak("anaa", "werkplaats", "vanzelf", _en_nu_hard).na("naam"),
		r.taak("bed", "werkplaats", ["tik:verfkast", "dier:baba"], _in_bed, ["hint_kijk_bij_baba"]).na("anaa").gloeit().anders_vanzelf(),
		r.taak("welterusten", "werkplaats", "vanzelf", _drie_plankjes).na("bed"),
		r.taak("ookjij", "werkplaats", "vanzelf", _jij_ook).na("welterusten"),
		r.taak("twee_borden", "werkplaats", "vanzelf", _twee_borden).na("ookjij"),
		r.taak("nacht", "kade", "vanzelf", _alles_is_thuis).na("twee_borden").brengt(),
	])
	await r.slot()

func _hoe_het_begint() -> void:
	r.zet("baba", DEUR + "/baba", {"plaat": "baba@wachter"})
	for d: Array in [["haak_0", "haak_0#licht"], ["haak_1", "haak_1#licht"], ["haak_2", "haak_2#leeg"]]: r.beeld(DEUR + "/" + d[0], d[1])
	# de toren zoals hij na hoofdstukje 34 is: het raam dicht en droog, de trommel mee naar boven, en de zomer open
	for d: Array in [["raamlijst", "raamlijst#dicht"], ["raambord", "raambord#licht"], ["trommel", "niets"], ["trommelbord", "niets"], ["plas", "niets"], ["regent", "niets"], ["luikje", "luikje#dicht"], ["luikbord", "luikbord#weg"], ["zomerdeur", "zomerdeur#open"], ["zomerbord", "zomerbord#licht"],
			["sabirbord", "niets"], ["slak", "slak#weg"]]: r.beeld(TRAP + "/" + d[0], d[1])
	for waar: String in [DEUR, TRAP, "rots", "plein", "dak"]: r.sluit(waar, "nog_niet_klaar")      # het verhaal brengt je hier overal zelf heen

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _bij_de_deur() -> void:
	Lampdeur.zet(r, "deur")
	r.opschrift("lamp", "daw", "alles" if r.is_af("bord") else [1, 2])
	for q: Array in [[0, "arnab"], [1, "qitt"]]:
		r.opschrift("haak_%d" % q[0], q[1], "alles")
		r.grapjes["haak_%d" % q[0]] = r.ding_zegt.bind("haak_%d" % q[0], q[1])

func _in_de_lamp() -> void:
	Lampkamer.zet(r, VIER.filter(_is_thuis))
	if r.is_af("wiel"):
		r.grapjes["wiel"] = r.lampje_vrij.bind(true)
		Geluid.sfeer("lamp_draait")
	if r.is_af("bootjes"): r.grapjes["glas"] = r.glas_vrij
	if r.is_af("trap"): _baba_gaat_alvast()

func _in_het_trapgat() -> void:
	r.zet("baba", TRAP + "/baba", {"plaat": "baba@leuning"})
	Torentrap.zet(r, "half")
	_nacht_achter_het_raam()
	if Torentrap.waar(r) == "onder": r.opschrift("zomer", "sajf", "alles")
	else: r.opschrift("raam", "matar", "alles")
	_op_de_leuning()
	_hang_leuning(BAAN_HALF if Torentrap.waar(r) == "half" else BAAN_ONDER + BAAN_VERDER.slice(1))

func _op_de_rots() -> void:
	Rots.zet(r)
	Rots.nacht(r)
	r.opschrift("deur", "boerdj", "alles")
	r.opschrift("tree", "ard", "alles" if r.is_af("grond") else [])
	if r.is_af("grond"): r.grapjes["treebord"] = _heerlijk_grond
	if not r.is_af("wier"):
		r.zet("baba", "rots/hoop", {"plaat": "baba@leuning"})
		_op_de_leuning()
	_zet_ons_neer("hoop_speler", "hoop_maatje")

func _op_de_kade() -> void:
	Geluid.sfeer("nacht")
	for d: Array in [["poort", "poort#open"], ["poortbord", "poortbord#licht"]]: r.beeld(d[0], d[1])
	r.opschrift("poort", "baab", "alles")
	Kadenacht7.zet7(r)
	if r.is_af("twee_borden"):                               # het laatste beeld: iedereen slaapt
		for id: String in ["speler", "maatje"]: _dier(id).visible = false
		return
	r.grapjes["poortbord"] = r.lees_bord.bind("baab")
	r.geen_grapje("toren7")                                  # het zwaaien doet _de_toren zelf, van dichtbij
	r.grapjes["toren7"] = _de_toren
	if not r.is_af("dans"): r.grapjes["muurlicht7"] = Kadenacht7.tok.bind(r)
	r.zet("baba", "kade/baba7" if r.is_af("feest") else "kade/baba7_thuis", {"plaat": "baba"})
	_zet_ons_neer("speler7" if r.is_af("feest") else "speler7_thuis", "maatje7" if r.is_af("feest") else "maatje7_thuis")
	if r.is_af("dans"): _baba_gaapt("baba", "naar_huis")

func _thuis() -> void:
	r.grapjes = {}
	Werknacht7.zet7(r)
	if EigenBord.is_er("deur"): r.eigen_bord("deur", "bed")
	else: r.opschrift("bed", "arnab", "alles")
	if r.is_af("anaa"): _misbaah_wakker()
	if not r.is_af("naam"): r.grapjes.erase("naambord")      # eerst de verf
	if r.is_af("naam"): Werknacht7.hangt(r)
	elif r.is_af("leeuw") and not r.is_af("pot"): Werknacht7.potten7(r)
	r.zet("baba", "werkplaats/baba7", {"plaat": "baba"} if not r.is_af("bed") else {"plaat": "baba@deur", "houding": "slaapt" if r.is_af("welterusten") else ""})
	if r.is_af("leeuw"): _zet_ons_neer("bed", "bed_maatje")
	if r.is_af("bed"):
		r.beeld("werkplaats/verfkast", "bedstee#kier")
		_wij_slapen()
	elif r.is_af("anaa"): _baba_gaapt("baba", "bed")

## Jij en Stip liggen in bed: in de kamer zie je jullie niet. (Een groot bord dat weggaat zet Stip anders weer neer.)
func _wij_slapen() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: _dier(id).visible = false

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)

# ------------------------------------------------------------------ kleine dingen

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _juich(ms := 900) -> void: for id: String in ["speler", "maatje"]: _doe(id, "juich", ms)
## Jij en Stip kijken hierheen (kunstpixels).
func _kijk(px: Vector2) -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null and not _dier(id).loopt(): _dier(id).kijk_naar(px, true)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt(): continue
		if id == wie: d.draai(0)
		else: d.kijk_naar(hij.voet())

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id).get("wie", "stip")).replace("stip", "maatje"))
		await r.zeg(id)

func _gaan_naar(speler: String, maatje: String) -> void: await r.samen([r.loop.bind("speler", speler), r.loop.bind("maatje", maatje)])

## Jij en Stip staan hier al als het doek opengaat: er loopt niemand meer binnen.
func _zet_ons_neer(speler: String, maatje: String) -> void:
	r.wereld._nieuw("")
	for q: Array in [["speler", speler], ["maatje", maatje]]:
		var d := _dier(q[0])
		if d == null: continue
		d.halt()
		d.zet_neer(r.wereld.staplek(q[1]))
		d.draai(r.wereld.staplek_kijkt(q[1]))

## Een van jullie met een ander vel, op dezelfde plaats.
func _vel(id: String, plaat: String) -> void:
	var d := _dier(id)
	if d == null: return
	d.halt()
	r.wereld.zet_dier({"id": id, "plaat": plaat, "x": d.voxel.x, "z": d.voxel.y, "kijkt": d.kijkt})

## Het verhaal wacht nu hierop, en niemand praat.
func _wacht_op(ding: String) -> bool: return r.wachten.wacht_nu and r._wacht["wat"] == ding and r._vrij() and Hoofd.nu.blad() == null and not is_instance_valid(r.groot)

## Een lichtje dat vliegt.
class Lichtje extends Node2D:
	var zweeft := true
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var p := Vector2(sin(_t * 1.3) * 16.0, sin(_t * 2.6) * 4.0).round() if zweeft and not Hoofd.rust else Vector2.ZERO
		draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(15, 15), Vector2(30, 30)), false, Color(1.0, 0.9, 0.5, 0.75 + 0.2 * sin(_t * 5.0)))
		draw_rect(Rect2(p - Vector2(2, 1), Vector2(4, 2)), Color("#FFF8D8"))
		draw_rect(Rect2(p - Vector2(1, 2), Vector2(2, 4)), Color("#FFF8D8"))

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf

## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken; dan `wijst` ze het aan. Zoals in hoofdstukje 5, 10, 15, 25 en 30.
## En schrijft het kind op het glas een letter van eerder, dan knippert zijn bootje in de haven terug (_knippert).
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
		if not r.vlak.has_meta("knippert"):
			r.vlak.set_meta("knippert", true)
			r.vlak.andere.connect(func(soort: String, letter: String) -> void: if soort == "bekend": _knippert(letter))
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

## Wie al thuis is schijnt ook even over de zee: de baan draait naar de haven, en zijn lantaarn knippert terug.
func _knippert(letter: String) -> void:
	if not r.op_plek() or r.reis.plek != LAMP: return
	var thuis: Array = r.kade["boot"]["thuis"]
	var p := _punt(thuis[absi(hash(letter)) % thuis.size()])
	Lampkamer.licht(r).richt(p.x)
	await r.pauze(0.9)
	for i in 3:
		if not r.op_plek() or r.reis.plek != LAMP: return
		r.wereld.deeltjes().strooi("ster", p - Vector2(0, 4), 3, 5.0)
		if i == 0: r.hoor("letter_" + letter, -6.0)
		await r.pauze(0.35)
	if r.op_plek() and r.reis.plek == LAMP: Lampkamer.licht(r).richt(-1.0)

# ------------------------------------------------------------------ 1: het bord van de deur

func _voor_de_deur() -> void:
	await r.pauze(0.6)
	if not r.op_plek(): return
	r.kijk_naar("lampbord")
	if r._opschriften.has("lamp"): r._opschriften["lamp"].brom()
	r.hoor("brom")
	await r.pauze(0.4)
	r.zeg("nu_het_bord_van_de_deur")                         # het kind mag al tikken

func _het_laatste_bord() -> void:
	r.kijk_naar("lampbord")
	r.toon_bord("daw", ["dof", "goud", "goud"])
	await r.pauze(0.4)
	await r.fluister("daw")                                  # da... w... en een hikje
	if r.gestopt: return
	if not await r.schrijf_bord("daw", {"hulp": "pijlen", "wie": ["kind", "er", "er"]}): return
	r.stap("bord_lezen")
	if await r.lees("daw", false) == "" or r.gestopt: return
	r.sluit_bord()
	r.wakker("lamp")
	_juich()
	await Lampdeur.schijnt(r)                                # geen plaatje: het bord zelf is het licht
	if r.gestopt: return
	await r.zeg("daw_dat_is_licht")
	if r.gestopt: return
	r.kijk_naar("lampdeur")
	await Lampdeur.deur_open(r)                              # zonder een piepje
	await r.pauze(0.3)

func _erdoor() -> void:
	r.hoor("stap_steen_1")
	r.zet("baba", LAMP + "/baba", {"plaat": "baba@wachter"})
	await r.reis.ga(LAMP)

# ------------------------------------------------------------------ 2: de lamp

func _olie_en_vuur() -> void:
	await r.pauze(0.5)
	if r.gestopt: return
	r.samen([Lampkamer.wachter_eraf.bind(r), func() -> void: r.zet("baba", "", {"plaat": "baba@dicht"})])      # hij heeft zijn ogen nog dicht
	await r.pauze(1.2)
	await _zeg("wachter_olie_en_vuur")
	if r.gestopt: return
	await r.tot(func() -> bool: return _dier("wachter") == null or not _dier("wachter").loopt(), 6.0)
	if not await r.lok("tik:kan", _de_kan_klotst, 1.6, 3.5): return      # hij is oud: jij wijst hem de kan
	await Lampkamer.olie(r)
	if r.gestopt: return
	await Lampkamer.vlam(r)
	if r.gestopt: return
	await r.loopt("wachter", "wachter_wiel")
	_kijk_naar("wachter")
	r.zeg("wachter_doe_jij_het_wiel")                        # het kind mag al draaien

func _de_kan_klotst() -> void:
	r.hoor("olie_klotst")
	r.toon("kan", [{"schud": 1}, {"schud": 1}])

## Niemand zegt iets. Het glas pakt het vlammetje op, en dan schijnt er een baan over de hele zee.
func _het_wiel() -> void:
	r.paneel.stil()
	r.houding("wachter", "")
	await Lampkamer.gaat_aan(r)
	if r.gestopt: return
	_schenen = 0
	if not await r.lampje({"groot": true, "bij": _schijnt}): return
	r.af("wiel")                                             # wie nu weggaat ziet haar straks branden
	r.grapjes["wiel"] = r.lampje_vrij.bind(true)
	Lampkamer.stad_aan(r)
	await r.pauze(3.3)                                       # tot de lichtjes stil zijn (lichtjes_sliert duurt 3,4 tellen): wat de wachter straks zegt is maar een woord

var _schenen := 0
## Elke letter die over de zee schijnt zet een straat aan. Zag het kind er zoveel als er zijn, dan is dit stuk af: gaat het nu weg, dan hoeft het niet nog eens het hele liedje te draaien.
func _schijnt(letter: String, nr: int) -> void:
	Lampkamer.straat(letter, nr, r)
	_schenen += int(letter != "")
	if _schenen == LampVlak.N: r.af("wiel")

func _wat_is_het_hier_mooi() -> void:
	_kijk_naar("wachter")
	r.houding("wachter", "")
	await r.groet("wachter", "daw")
	if r.gestopt: return
	_kijk_naar("baba")
	r.zet("baba", "", {"plaat": "baba@dicht", "houding": "kijk"})      # een oog ...
	await r.pauze(1.1)
	r.houding("baba", "wijd")                                # ... en dan het andere
	r.hoor("glinster")
	await r.pauze(0.7)
	await r.zeg("baba_wat_is_het_hier_mooi")
	if r.gestopt: return
	r.zet("baba", "", {"plaat": "baba", "houding": ""})
	r.kijk_naar_ons()
	await r.pauze(0.5)

# ------------------------------------------------------------------ 3: vier bootjes

func _vier_bootjes() -> void:
	await Lampkamer.aan_het_glas(r)
	if r.gestopt: return
	r.zet("baba", LAMP + "/glas_baba", {"plaat": "baba"})
	r.zet("wachter", LAMP + "/glas_wachter")
	while not r.gestopt:
		var over := VIER.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()
		var zinnen: Array = (["op_zee_zoeken_er_nog_vier"] if over.size() == VIER.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], _wijs_het_speldje, r.schrijf_een_van.bind(over, "hoofd", "lucht", zinnen, [], ["groter_zo_groot_als_de_lucht"]))
		if wie == null or not wie in over: continue          # gestopt; of iets haalde het glas weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	r.grapjes["glas"] = r.glas_vrij
	await r.samen([r.zeg.bind("achtentwintig_bootjes"), _ze_wippen])
	if r.gestopt: return
	_kijk_naar("wachter")
	r.zeg("wachter_iemand_moet_zwaaien")                     # en dan mag het kind hem aantikken

## De letter gaat als een baan licht over de zee, zijn bootje komt dichterbij, en je ziet wat er aan dek ligt. Vier keer hetzelfde verveelt: bij Saad wacht iedereen, bij de dikke Taa hup je mee,
## Zaa zoemt, en in het laatste bootje staat iemand.
func _komt_thuis(l: String) -> void:
	r.kijk_naar_ons()
	_juich()
	await r.over_zee(l, r.kade["letters"][l])
	if r.gestopt: return
	await r.samen([Lampkamer.draait_bij.bind(r, l), func() -> void:
		if l in ["dhaa_dik", "daad"]:                        # Stip zei net «Stip!» bij zijn lichtje: dan hoor je eerst zijn naam, en staat er in de ballon weer wat het kind mag doen
			await r.klank("naam_" + l)
			await r.zeg("roep_zijn_naam")
		await r.meeroepen(l)])
	if r.gestopt: return
	r.zoom("boot_" + l)
	await r.pauze(0.8)
	match l:
		"saad": r.hoor("slinger_ritselt")
		"taa_dik": for i in 3:
			r.hoor("druppel_trommel", -4.0)
			await r.pauze(0.3)
		"dhaa_dik": r.hoor("lampion_wip")
		"daad":
			await r.pauze(0.4)
			await r.zeg("rana_daar_is_oma")                  # van heel ver beneden
	await r.pauze(0.7)
	if r.gestopt: return
	r.zoom("")
	_onderweg(l)
	await Lampkamer.vaart_binnen(r, l)

func _onderweg(l: String) -> void:
	match l:
		"saad":                                              # dit duurt het langst: iedereen wacht
			await r.pauze(1.3)
			_doe("baba", "wijs", 900)
			await r.pauze(1.3)
			_doe("maatje", "telt", 1800)
		"taa_dik": for i in 4:
			for wie: String in ["speler", "maatje"]: _doe(wie, "blij", 260)
			await r.pauze(0.55)
		"dhaa_dik":
			await r.pauze(0.8)
			_doe("maatje", "luistert", 1500)
		"daad":
			for wie: String in ["speler", "maatje", "baba"]: _doe(wie, "wuif", 2200)
			await r.pauze(0.4)
			_doe("wachter", "wuif", 2400)

## De vier van nu wippen op, van waar je begint met lezen, elk met zijn eigen toon: het eind van het liedje.
func _ze_wippen() -> void:
	await r.pauze(0.4)
	for l: String in VIER:
		if not r.op_plek(): return
		var b := Lampkamer.boot(r, l)
		if b != null: b.hop()
		r.hoor("letter_" + l, -4.0)
		await r.pauze(0.36)

## Hij zwaait alvast, heel langzaam, naar vier bootjes tegelijk.
func _hij_zwaait() -> void:
	r.kijk_naar_ons()
	_doe("wachter", "wuif", 3200)
	await r.pauze(0.7)
	_ze_wippen()
	for wie: String in ["speler", "maatje", "baba"]: _doe(wie, "wuif", 1700)
	await r.pauze(2.4)

# ------------------------------------------------------------------ 4: naar beneden

func _weer_driehonderd_treden() -> void:
	r.paneel.stil()
	await Lampkamer.terug(r)
	if r.gestopt: return
	r.zet("wachter", LAMP + "/wachter_wiel", {"plaat": "wachter@bril", "houding": "draait"})      # hij blijft
	r.zet("baba", LAMP + "/baba_trap", {"plaat": "baba"})
	await r.pauze(0.4)
	await _zeg("baba_weer_driehonderd_treden")
	if r.gestopt: return
	_doe("baba", "kijk", 1200)                               # hij kijkt naar de trap; hij kijkt naar de leuning
	await r.pauze(0.7)
	Lampkamer.leuning(r)
	await r.pauze(0.9)
	await _zeg("baba_niet_verder_vertellen")
	if r.gestopt: return
	_baba_gaat_alvast()
	r.zeg("de_leuning_tik_maar")                             # het kind mag al tikken

## Wil het kind niet, dan gaat Baba na een poosje alvast, en komt het beeld achter hem aan.
func _baba_gaat_alvast() -> void:
	var w := r.wereld
	var s := 0.0
	while true:
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or not is_instance_valid(w) or w != r.wereld or r.is_af("leuning") or r._stap == "zomer": return
		if not _wacht_op("leuning"): continue
		s += r.get_process_delta_time()
		if s > BABA_WACHT_S and r.wachten.dan_maar_vanzelf(): return

## Met z'n drieen op de leuning, elk met zijn eigen vel daarvoor.
func _op_de_leuning() -> void:
	if not r.op_plek(): return
	r.wereld._nieuw("")
	_vel("speler", "konijn@leuning")
	_vel("maatje", "stip@leuning")
	for id: String in ["speler", "maatje", "baba"]: if _dier(id) != null and r.reis.plek != LAMP: _dier(id).visible = false      # tot ze langskomen

func _roetsj(hoe: Dictionary) -> void:
	if not r.op_plek(): return
	for id: String in ["speler", "maatje", "baba"]: if _dier(id) != null: _dier(id).visible = true
	await r.roetsj(["baba", "speler", "maatje"], hoe)

func _hang_leuning(baan: Array) -> void:
	var l := Leuning.new()
	l.name = "leuning"
	l.baan = PackedVector2Array(baan.map(_punt))
	l.z_index = 880                                          # achter wie erop zit, voor de muur en het raam
	r.wereld.toneel().add_child(l)

func _van_de_leuning() -> void:
	r.kijk_naar_ons()
	r.houding("wachter", "draait")
	r.zet("baba", "", {"plaat": "baba@leuning"})
	_op_de_leuning()
	_vel("speler", "konijn@leuning")
	await _roetsj({"blijft": true})
	if r.gestopt: return
	r.paneel.stil()
	r.zet("baba", TRAP + "/baba", {"plaat": "baba@leuning"})
	r.reis.beelden[Torentrap.VERDIEPING] = ["half", false]
	await r.reis.ga(TRAP)

## Langs het raam, met de lamp die buiten langskomt, en dan nog een keer rond, langs de zomer. Boven dat bord zoekt een lichtje: het sprong uit de grote lamp.
func _langs_de_zomer() -> void:
	if Torentrap.waar(r) == "half":
		await _roetsj({"baan": BAAN_HALF, "blijft": true, "s": 1.9})
		if r.gestopt: return
		r.reis.beelden[Torentrap.VERDIEPING] = ["onder", false]
		await r.reis.ga(TRAP)
		if r.gestopt: return
	_lichtje_zoekt()
	await _roetsj({"baan": BAAN_ONDER, "blijft": true, "s": 1.1})
	if r.gestopt: return
	if not await r.lok("tik:zomerbord", _lichtje_tinkelt, 1.5, 3.5): return
	await _lichtje_landt()
	if r.gestopt: return
	await r.ding_zegt("zomerbord", "dajf")
	if r.gestopt: return
	await r.zeg("dajf_dat_is_een_gast")
	if r.gestopt: return
	await _roetsj({"baan": BAAN_VERDER, "blijft": true, "s": 1.0})
	if r.gestopt: return
	r.zet("baba", "rots/hoop", {"plaat": "baba@leuning"})
	r.af("zomer")
	await r.reis.ga("rots")

func _lichtje_zoekt() -> void:
	if not r.op_plek(): return
	_licht = Lichtje.new()
	_licht.z_index = 4000
	_licht.position = ZOMER
	r.wereld.toneel().add_child(_licht)

func _lichtje_tinkelt() -> void:
	r.hoor("tinkel", -4.0)
	r.toon("zomerbord", [{"hop": 2}, {"hop": 1}])

## Het zakt op het lege plekje boven de eerste letter. Zo wordt sajf dajf.
func _lichtje_landt() -> void:
	if not r.op_plek(): return
	if is_instance_valid(_licht):
		_licht.zweeft = false
		r.hoor("lichtje_vlieg")
		if not Hoofd.rust:
			var t := _licht.create_tween()
			t.tween_property(_licht, "position", PLEKJE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			await r.tot(func() -> bool: return not t.is_running(), 1.5)
	if not r.op_plek(): return
	r.hoor("lichtje_land")
	if is_instance_valid(_licht): _licht.queue_free()
	r.opschrift("zomer", "dajf", "alles")
	r.wereld.deeltjes().strooi("ster", PLEKJE, 8, 14.0)
	await r.pauze(0.4)

func _in_het_wier() -> void:
	r.zoom("")
	await _roetsj({"blijft": true, "s": 1.0})
	if r.gestopt: return
	r.zet("baba", "rots/hoop", {"plaat": "baba"})
	_vel("speler", "konijn")
	_vel("maatje", Stipje.nu())
	_zet_ons_neer("hoop_speler", "hoop_maatje")
	r.samen([Rots.in_het_wier.bind(r)])
	if r.op_plek():
		r.wereld.deeltjes().strooi("stof", _dier("baba").voet(), 10, 24.0)
		r.wereld.beef(Vector2(0, 2), 0.3)
	_juich(1200)
	_doe("baba", "juich", 1200)
	await r.pauze(0.7)
	await r.zeg("baba_nog_een_keer")
	if r.gestopt: return
	_doe("baba", "kijk", 1500)                               # en dan ziet hij het bordje op de tree
	r.hoor("tinkel")
	r.toon("treebord", [{"hop": 3}, {"hop": 1}])
	await r.pauze(0.5)

func _grond() -> void:
	Rots.treebord(r)
	r.wakker("tree")
	r.hoor("bord_aan")
	r.kijk_naar("treebord")
	await r.pauze(0.3)
	await r.ding_zegt("treebord", "ard")
	if r.gestopt: return
	_doe("baba", "juich", 900)
	await _zeg("baba_mijn_lievelingsbord")
	if r.gestopt: return
	r.grapjes["treebord"] = _heerlijk_grond
	r.hoor("walvis_pfff")                                    # daar ligt hij al te wachten
	r.toon("walvis", [{"beeld": "walvis#blaast1", "ms": 160}, {"beeld": "walvis#blaast2", "ms": 160}, {"beeld": "walvis#blaast3", "ms": 220}])

func _heerlijk_grond() -> void:
	r._zei_bij.erase("treebord")
	if r.bezig(): return
	await r.ding_zegt("treebord", "ard")
	if r.op_plek(): r.tussendoor(["baba_heerlijk_grond"])

# ------------------------------------------------------------------ 5: het feest

func _de_walvis_brengt_ons() -> void:
	r.kijk_naar("boot")
	r.hoor("walvis_pfff")
	r.toon("walvis", [{"beeld": "walvis#blaast1", "ms": 160}, {"beeld": "walvis#blaast2", "ms": 160}, {"beeld": "walvis#blaast3", "ms": 220}])
	_juich()
	await r.pauze(0.9)
	if r.gestopt: return
	r.hoor("boot_glijdt")
	r.zet("baba", "kade/baba7_thuis", {"plaat": "baba"})
	await r.reis.ga("kade")

## Aan wal. Geen woorden: er hangen slingers, en op de muur staat iedereen al klaar.
func _aan_wal() -> void:
	_de_walvis_zwemt_weg()
	r.hoor("slinger_ritselt")
	_kijk(Vector2(150, 60))
	await r.pauze(1.2)
	if r.gestopt: return
	r.loopt("baba", "baba7")
	await _gaan_naar("speler7", "maatje7")
	if r.gestopt: return
	_kijk(Vector2(40, 180))
	r.toon("trommel7", [{"hop": 5}, {"hop": 2}])
	r.hoor("druppel_trommel", -10.0)
	await r.pauze(0.4)

## De walvis bracht jullie: je hoort hem nog, en er spat water op de kade.
func _de_walvis_zwemt_weg() -> void:
	if not r.op_plek(): return
	r.hoor("adem_groot", -8.0)
	r.wereld.deeltjes().strooi("druppel", _punt(r.kade["vloot"]["jaa"]) + Vector2(-16, 14), 12, 22.0)
	await r.pauze(0.8)
	r.hoor("splasj", -12.0)

func _tok() -> void:
	r.paneel.stil()
	_juich()
	await Kadenacht7.tok(r)
	await r.pauze(0.3)

## De lamp schijnt op de muur, en daar dansen ze allemaal, zo groot als huizen. Elke tik is een tok. Kreeg Rana of Nabil in verhaal 5 het belletje, dan hoor je het in de maat.
func _de_schaduwdans() -> void:
	_dans = await Kadenacht7.Schaduwdans.open(r)
	if not is_instance_valid(_dans) or r.gestopt: return
	_dans.tok()
	_belletje_in_de_maat()
	r._zet_wacht("tik", "trommel7")                          # het kind mag meetrommelen
	await _dans.dans(4.5)
	if not is_instance_valid(_dans) or r.gestopt: return
	await r.zeg("ik_ben_heel_groot")
	if not is_instance_valid(_dans) or r.gestopt: return
	await _dans.dans(9.0)
	if not is_instance_valid(_dans) or r.gestopt: return
	r._zet_wacht("")
	r.paneel.stil()
	await _dans.dicht()
	if r.gestopt: return
	r.zoom("toren")                                          # en boven draait de wachter aan het wiel
	await r.pauze(0.7)
	await Kadenacht7.zwaait(r, 1)
	r.zoom("")
	if r.gestopt: return
	r.paneel.stil()
	r.af("dans")
	r.grapjes["muurlicht7"] = Kadenacht7.Schaduwdans.vrij.bind(r)
	_baba_gaapt("baba", "naar_huis")

func _belletje_in_de_maat() -> void:
	if not Staat.heeft("belletje_rana") and not Staat.heeft("belletje_nabil"): return
	var d := [_dans]
	var was := -1
	while is_instance_valid(r) and not r.gestopt and is_instance_valid(d[0]) and d[0].is_inside_tree():
		var maat := int(d[0]._t / d[0].TEL) >> 2
		if maat != was: r.hoor("belletje_klein", -9.0)
		was = maat
		await r.get_tree().process_frame

var _keek := 0
var _kijkt := false
## De toren van ver: in het hoogste raam zwaait iemand, heel langzaam. En nog een tik: twee koppen, met een kopje thee ertussen.
func _de_toren() -> void:
	r._zei_bij.erase("toren7")
	if _kijkt or r.les(): return
	_kijkt = true
	var w := r.wereld
	await r.tot(r._vrij, 4.0)                                # praat Stip net, dan komt het daarna: de tik gaat niet verloren
	if r.op_plek() and w == r.wereld: await _naar_de_toren(w)
	_kijkt = false

func _naar_de_toren(w: Scherm) -> void:
	_keek += 1
	r.zoom("toren" if _keek % 2 == 1 else "zomerraam")
	await r.pauze(0.6)
	if not r.op_plek() or w != r.wereld: return
	if _keek % 2 == 1: await Kadenacht7.zwaait(r, 2)
	else:
		r.hoor("lepel_tinkt")
		await r.pauze(0.5)
		await r.tot(r._vrij, 4.0)
		if r.op_plek() and w == r.wereld: await r.ding_zegt("toren7", "dajf")
		await r.pauze(0.6)
	if r.op_plek() and w == r.wereld: r.zoom("")

## Het is laat. Baba gaapt af en toe, en pas als het kind op hem tikt gaan jullie verder: tot dan mag het spelen.
func _baba_gaapt(wie: String, taak: String) -> void:
	var w := r.wereld
	var s := GAAPT_S * 0.6
	while true:
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or not is_instance_valid(w) or w != r.wereld or r.is_af(taak): return
		if not r.wachten.wacht_nu or not r._vrij() or is_instance_valid(r.groot) or w.toneel().has_node("schaduwdans") or w._zoom.z > 1.0:
			r._stil = 0.0 if w.toneel().has_node("schaduwdans") else r._stil
			continue
		s += r.get_process_delta_time()
		if s < GAAPT_S or _dier(wie) == null: continue
		s = 0.0
		r.hoor("gaap", -6.0)
		_doe(wie, "gaapt" if _dier(wie).heeft("gaapt") else "hap", 1300)

func _naar_huis() -> void:
	r.zoom("")
	r.hoor("gaap")
	_doe("baba", "hap", 1000)
	_kijk_naar("baba")
	await r.pauze(0.9)
	if r.gestopt: return
	for id: String in ["speler", "maatje", "baba"]: _doe(id, "wuif", 900)      # dag, iedereen
	await r.pauze(0.7)
	r.zet("baba", "werkplaats/baba7", {"plaat": "baba"})
	await r.reis.ga("werkplaats")

# ------------------------------------------------------------------ 6: je eigen naam

func _op_een_naam_na() -> void:
	await r.pauze(0.7)
	if r.gestopt: return
	_kijk(Vector2(70, 80))
	await Werknacht7.leeuw(r)
	if r.gestopt: return
	await r.zeg("leeuw_op_een_naam_na")
	if r.gestopt: return
	await _gaan_naar("bed", "bed_maatje")                    # achter de potten
	if r.gestopt: return
	Werknacht7.potten7(r)
	_kijk_naar("baba")
	r.zeg("baba_nu_jouw_eigen_naam")                         # het kind mag al kiezen

func _een_pot() -> void:
	var koos: String = r.wachten._op
	if not koos in POTTEN: koos = POTTEN[1]
	r.hoor("plop")
	for p in POTTEN: if p != koos:
		if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(p)["px"], 6, 10.0)
		r.beeld("werkplaats/" + p, "niets")
	await r.pauze(0.3)

## De pot die er nog staat is de kleur die het kind koos.
func _kleur() -> String:
	for p in POTTEN: if str(r.reis.beelden.get("werkplaats/" + p, [""])[0]) == p: return Werknacht7.kleur(p)
	return Werknacht7.kleur(POTTEN[1])

## Een leeg bord. Wat het kind schrijft blijft staan, en niemand zegt er iets over.
func _jouw_naam() -> void:
	await r.eigen_naam({"kleur": _kleur(), "zinnen": ["schrijf_hem_zoals_jij_wilt"]})
	if r.gestopt: return
	r.af("naam")                                             # het is bewaard: dit hoeft het nooit over te doen
	r.zoom("naam")
	await r.pauze(0.4)
	Werknacht7.hangt(r)
	r.grapjes["naambord"] = r.eigen_naam_vrij                # en verder schrijven mag altijd
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", _punt(r.kade["borden"]["naam"]["midden"]), 12, 28.0)
	_kijk(_punt(r.kade["borden"]["naam"]["midden"]))
	await r.pauze(1.6)
	r.zoom("")

func _en_nu_hard() -> void:
	r.kijk_naar_ons()
	await r.zeg("leeuw_zo_zet_ik_hem_in_het_boek")
	if r.gestopt: return
	r.hoor("pen_krast")
	await r.pauze(0.6)
	await r.zeg("en_nu_hard_anaa")
	if r.gestopt: return
	await r.antwoorden()                                     # wat het zei weet alleen het kind
	if r.gestopt: return
	_juich()
	await r.pauze(0.5)
	await Werknacht7.leeuw_weg(r)                            # hij knikt, en zakt weg. Niemand zegt nog iets
	if r.gestopt: return
	r.paneel.stil()
	r.hoor("bord_aan", -4.0)
	_misbaah_wakker()
	r.af("anaa")
	_baba_gaapt("baba", "bed")

## Het achtste bord op de wand sliep al sinds verhaal 1.
func _misbaah_wakker() -> void:
	Werknacht7.misbaah(r)
	r.grapjes["misbaahbord"] = func() -> void:
		r._zei_bij.erase("misbaahbord")
		if r.bezig(): return
		await r.ding_zegt("misbaahbord", "misbaah")
		if r.op_plek(): r.tussendoor(["misbaah_dat_is_een_lamp"])

# ------------------------------------------------------------------ 7: welterusten

func _in_bed() -> void:
	r.zoom("")
	r.geen_grapje("misbaahbord")
	var bed: Control = await Bed.open(r)
	if r.gestopt or not is_instance_valid(bed): return
	await bed.erin()
	if r.gestopt or not is_instance_valid(bed): return
	await r.pauze(0.8)
	r.zet("baba", "werkplaats/baba7", {"plaat": "baba@deur"})      # intussen leunt Baba in de deur
	await bed.dicht()

func _drie_plankjes() -> void:
	r.hoor("gaap")
	_doe("baba", "gaapt", 1500)
	await r.pauze(1.4)
	if r.gestopt: return
	r.houding("baba", "half")
	await r.groet("baba", "toesbihoena")                     # en verder komt hij niet
	if r.gestopt: return
	r.houding("baba", "slaapt")
	r.hoor("snurk", -14.0)
	await r.pauze(1.0)
	if r.gestopt: return
	var h: Control = await Werknacht7.Havenraam.open(r)
	if r.gestopt or not is_instance_valid(h): return
	await h.lamp_langs()
	if r.gestopt or not is_instance_valid(h): return
	await r.zeg("daar_staat_het_zeg_jij_het")
	if r.gestopt or not is_instance_valid(h): return
	if not await r.lok("tik:raam", _plankje_wipt.bind(h), 1.6, 3.5) or not is_instance_valid(h): return      # een tik, en het eerste plankje komt naar je toe
	h.wijs(0)
	await r.pauze(0.4)
	if r.gestopt or not is_instance_valid(h): return
	r.toon_bord("toesbihoena", ALLES_GOUD)
	r.stap("toesbihoena_lezen")
	if await r.lees("toesbihoena", true) == "" or r.gestopt or not is_instance_valid(h): return
	r.sluit_bord()
	for i: int in [1, 2]:                                    # die twee kent het kind al
		h.wijs(i)
		await r.pauze(0.35)
		if r.gestopt or not is_instance_valid(h): return
	r.toon_bord("alaa_chajr", ALLES_GOUD)
	r.stap("chajr_lezen")
	if await r.lees("alaa_chajr", false) == "" or r.gestopt or not is_instance_valid(h): return
	r.sluit_bord()
	r.paneel.stil()
	_de_haven_zegt_het_na()
	await h.zegt_na()
	if r.gestopt or not is_instance_valid(h): return
	_wij_slapen()
	await h.dicht()
	_wij_slapen()

func _plankje_wipt(h: Variant) -> void: if is_instance_valid(h): h.wijs(0)

## Heel zacht, over het water.
func _de_haven_zegt_het_na() -> void:
	await r.pauze(0.3)
	if not r.gestopt: r.hoor("lichtjes_sliert", -10.0)

## Hij doet zijn ogen niet open, maar hij lacht.
func _jij_ook() -> void:
	_wij_slapen()
	r.houding("baba", "lacht")
	await r.pauze(0.7)
	await r.groet("baba", r.jij("wa_anta_bichajr", "wa_anti_bichajr"))
	if r.gestopt: return
	await r.zeg("jij_ook_zegt_hij")
	if r.gestopt: return
	await r.pauze(0.5)
	await r.zeg("slaap_lekker")
	if r.gestopt: return
	r.houding("baba", "slaapt")
	await r.pauze(0.8)

# ------------------------------------------------------------------ 8: het laatste beeld, zonder woorden

## De werkplaats, met twee borden boven je deurtje: arnab, en jouw naam.
func _twee_borden() -> void:
	_wij_slapen()
	r.paneel.stil()
	r.zoom("naam")
	await r.pauze(1.4)
	r.hoor("snurk", -14.0)                                   # Baba, in de deur
	await r.pauze(1.8)
	if r.gestopt: return
	r.zoom("")
	r.weg("baba")
	await r.pauze(0.6)

## Dan de daken en de haven: achtentwintig bootjes, twee aan de thee, en bovenin de lamp, rond en rond. Er glimt nergens een nieuwe deur.
func _alles_is_thuis() -> void:
	r.paneel.stil()
	Kadenacht7.slot7(r)
	r.hoor("lamp_langs", -8.0)
	await r.pauze(1.6)
	if r.gestopt: return
	r.zoom("haven")
	await r.pauze(0.8)
	await Kadenacht7.vloot_zingt(r)                          # het liedje van de stad, van de eerste tot de achtentwintigste
	if r.gestopt: return
	r.zoom("zomerraam")
	await r.pauze(0.8)
	r.hoor("lepel_tinkt", -6.0)
	await r.pauze(1.8)
	if r.gestopt: return
	r.zoom("")
	if r.op_plek(): r.wereld.kijk_omhoog(true, true)
	await r.pauze(0.8)
	r.hoor("lamp_langs", -8.0)                               # rond en rond
	await r.pauze(2.2)

# ------------------------------------------------------------------ de leuning in de toren

## Een koperen leuning langs deze baan, met spijlen eronder: zo zie je waar jullie overheen glijden.
class Leuning extends Node2D:
	const DIK := 4.0
	const KOPER: Array[Color] = [Color("#5A3420"), Color("#B8743A"), Color("#E9B266")]
	var baan := PackedVector2Array()
	func _hoog(x: float) -> float:
		for i in baan.size() - 1:
			var a := baan[i]
			var b := baan[i + 1]
			if x >= minf(a.x, b.x) and x <= maxf(a.x, b.x): return lerpf(a.y, b.y, inverse_lerp(a.x, b.x, x))
		return INF
	func _draw() -> void:
		for x in range(-10, 280, 22):                        # de spijlen, tot de trap eronder
			var y := _hoog(x)
			if y == INF: continue
			draw_rect(Rect2(x - 1, roundf(y), 4, 34), KOPER[0])
			draw_rect(Rect2(x, roundf(y), 2, 33), KOPER[1].darkened(0.25))
		for x in range(-10, 280, 2):
			var y := roundf(_hoog(x))
			if y == INF: continue
			draw_rect(Rect2(x, y - 1, 2, DIK + 2), KOPER[0])
			draw_rect(Rect2(x, y, 2, DIK), KOPER[1])
			draw_rect(Rect2(x, y, 2, 1), KOPER[2])

## Het is nacht: in het trapgat is het donker buiten het raam, met een paar sterren, en binnen schemerig. Alleen bij de zomer brandt licht.
func _nacht_achter_het_raam() -> void:
	if not r.op_plek(): return
	var l := Torenlicht.zet(r.wereld, 0.42)
	l.lampen.clear()
	if Torentrap.waar(r) == "onder": l.lamp("zomer", Vector2(45, 190), 110.0, 1.0)
	l.lamp("raam", Vector2(206, 190), 70.0, 0.55)
	r.wereld.toon_ding("regent", false)
	var d: Dictionary = r.wereld.ding("raam")
	if d.is_empty(): return
	var n := Nacht.new()
	n.vlak = r.wereld.vlak_van("raam")
	var v: Array = [d["px"] + (d["s"] as Sprite2D).offset, Vector2(70, 80)]
	n.vak = Rect2(v[0], v[1])
	(d["s"] as Sprite2D).add_sibling(n)
	n.z_index = d["s"].z_index

class Nacht extends Node2D:
	var vlak := Rect2()
	var vak := Rect2()
	func _draw() -> void:
		draw_rect(vak, Color("#141A45"))
		for i in 14: draw_rect(Rect2(vak.position + Vector2(5 + (i * 29) % 60, 4 + (i * 17) % 46), Vector2.ONE * (1 + i % 2)), Color(0.86, 0.88, 1.0, 0.85))
		draw_rect(Rect2(vak.position + Vector2(0, 58), Vector2(vak.size.x, vak.size.y - 58)), Color("#1E2A66"))

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([DEUR, LAMP, TRAP, "rots", "kade", "werkplaats"], ["baba@wachter", "wachter@bril", "baba@dicht", "baba", "baba@leuning", "konijn@leuning", "stip@leuning", "leeuw@raam", "baba@deur"], true)
	uit.append_array(load("res://kern/regie/lampje.gd").klaar(true))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["daw"]))
	for l in VIER:
		uit.append(func(bij: Control) -> void:               # zijn bootje, met wat er aan dek ligt
			var b := Bootje.maak(l, Platen.punten(LAMP)["boot"])
			b.lading = Lampkamer.LADING[l]
			b.doek = false
			b.wakker = true
			bij.add_child(b))
		uit.append(func(bij: Control) -> void:               # en het glas, zo groot als het beeld
			var bordwerk: GDScript = load("res://kern/regie/bordwerk.gd")
			var v := TekenVlak.new()
			v.stijl = "lucht"
			v.vlak = false
			v.size = Vector2(bij.size.x, bij.size.y * 0.66)
			v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, bordwerk.LUCHT))
			bij.add_child(v)
			v.vraag(l, "los", "hoofd"))
	for q: Array in [["daw", "goud"], ["toesbihoena", "goud"], ["alaa_chajr", "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "havenmaan"], ["licht", "handgrond"], ["figuren", "schaduw/jij#0"], ["figuren", "schaduw/nabil#0"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for q: Array in [["kade", "dansmuur7"], ["kade", "vlootje7/baa"], ["werkplaats", "havenzicht7"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.ding(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["bord_schijnt", "koper_open", "brom", "stap_steen_1", "plof"], ["olie_klotst", "olie_giet", "klop", "lucifer", "vlammetje"], ["wiel_kraakt", "wiel_ratelt", "lamp_gaat_aan", "lichtjes_sliert", "glinster"],
			["lamp_vlam", "lantaarn", "slinger_ritselt", "bootje_vaart", "bootje_trommelt", "bootje_zoemt", "bootje_aan"], ["leuning_ting", "roets", "tinkel", "lichtje_vlieg", "lichtje_land", "wier_plof", "bord_aan"],
			["walvis_pfff", "boot_glijdt", "adem_groot", "splasj", "druppel_trommel", "lampion_wip", "gaap"], ["leeuw_leunt", "plop", "pen_krast", "beddeurtje_open", "beddeurtje_dicht", "snurk", "lamp_langs", "plankje_aan", "lepel_tinkt", "einde"]]:
		uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
