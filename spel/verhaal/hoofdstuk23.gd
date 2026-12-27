# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 23, het derde van verhaal 5. Hij ging: Dhaal, en het kleine Alifje. Wat er gebeurt staat in docs/VERHAAL-5.md (hoofdstukje 3); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal in de winkel van de goudsmid, midden op de dag. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Let op: het streepje dat te veel is, is een los ding van de plek. De letters op het bord hangen er dus als dhahab, nooit als dhahaba: anders komt het streepje terug.

const PLEK := "goudsmid"
const CHAA := "chaa"
const DJIEM := "djiem"
const DAAL := "daal"
const DHAAL := "dhaal"
const GING := "dhahaba"
const GOUD := "dhahab"
const DIT := "haadhaa"
const DIT_IS_GOUD := "haadhaa_dhahab"
const WAT := "maadhaa"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_WINKEL := ["tik:lamp", "tik:goudbord", "tik:lepels", "tik:knopen", "tik:kroontje", "tik:bal", "tik:toeter", "tik:belletjes", "tik:kaart", "tik:klok"]
const BIJ_DANA := ["tik:dana", "tik:danabal"]
const DE_KAARTJES := ["tik:kaart", "tik:bal", "tik:lepels", "tik:knopen", "tik:kroontje", "tik:toeter", "tik:belletjes"]
const GLIMT := ["lepels", "knopen", "kroontje", "bal", "kaart"]      ## hier hangt een kaartje aan dat zelf iets zegt; de toeter en de belletjes doen hun eigen spel
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"winkel": [2.6, 6.0], "dana": [2.6, INF], "kaartje": [3.4, INF], "bril": [2.4, 6.0], "potje": [2.0, 6.0]}
const HOPS := [Vector2(207, 226), Vector2(204, 192), Vector2(201, 158), Vector2(199, 126)]      ## kunstpixels: de sporten van het laddertje waar Dhaal op landt
const DAAR := Vector2(183, 118)        ## ... en zijn plek op het bord
const KLAD := 25.0                     ## s: zo lang zegt de goudsmid zijn zin niet nog eens; het kaartje zelf wel

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _winkel}
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("winkel", PLEK, DE_WINKEL, _niemand).na("begin").zegt("hallo_is_er_iemand").anders_vanzelf(),
		r.taak("spons", PLEK, "vanzelf", _spons).na("winkel"),
		r.taak("trapje", PLEK, "vanzelf", _trapje).na("spons"),
		r.taak("plons", PLEK, "vanzelf", _plons).na("trapje"),
		r.taak("dana", PLEK, BIJ_DANA, _dana, ["hint_water", "hint_dana_met_de_gouden_bal"]).na("plons").zegt("dana_heeft_zij_hem"),
		r.taak("dhaal", PLEK, "vanzelf", _dhaal).na("dana"),
		r.taak("bord", PLEK, "vanzelf", _bord).na("dhaal"),
		r.taak("streepje", PLEK, "vanzelf", _streepje).na("bord"),
		r.taak("op", PLEK, "vanzelf", _op).na("streepje"),
		r.taak("kaartje", PLEK, DE_KAARTJES, _kaartje, ["hint_kijk_op_de_tafel", "hint_bij_de_kaartjes"]).na("op").zegt("goudsmid_aan_alles_een_kaartje"),
		r.taak("goud", PLEK, "vanzelf", _goud).na("kaartje"),
		r.taak("bril", PLEK, "dier:goudsmid", _bril).na("goud").zegt("mag_jouw_bril_schoon").anders_vanzelf(),
		r.taak("wat", PLEK, "vanzelf", _wat).na("bril"),
		r.taak("thuis", PLEK, "vanzelf", _thuis).na("wat"),
		r.taak("potje", PLEK, "tik:potje", _potje).na("thuis").zegt("goudsmid_bewaar_het").anders_vanzelf(),
		r.taak("pet", PLEK, "vanzelf", _pet).na("potje"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _winkel() -> void:
	r.opschrift("winkel", GOUD, "alles" if r.is_af("bord") else [1, 2])
	if not r.is_af("streepje"): Goudsmidwinkel.streepje(r)
	if r.is_af("goud"): r.opschrift("kaart2", DIT_IS_GOUD, "alles")
	elif r.is_af("kaartje"): r.opschrift("kaart", DIT, "alles")
	if r.is_af("wat"): r.opschrift("wat", WAT, "alles")
	if not r.is_af("spons"): r.zet_bootje(CHAA, "spons", 0, false)      # is de lading eraf, dan vaart hij weer weg: anders hangt zijn zeil voor Dana, met een lichtje erop
	if not r.is_af("trapje"): r.zet_bootje(DJIEM, "trapje", 1, false)
	if r.is_af("dhaal"): Goudsmidwinkel.luidt(r)
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"toeter": _op_de_toeter, "toren": []}
	r.grapjes["goudbord"] = r.lees_bord.bind(GOUD) if r.is_af("streepje") else _slapen_nog
	if not r.is_af("op"): r.grapjes["lamp"] = ["hij_is_net_weg"]
	if r.is_af("kaartje"): for ding: String in GLIMT: r.grapjes[ding] = _dit.bind(ding)
	if r.is_af("wat"):
		r.grapjes["goudsmid"] = _maadhaa
		r.grapjes["watbord"] = r.lees_bord.bind(WAT)
	if r.is_af("dhaal"): r.naamdier("dana", "daanaa", "dana_naam")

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

func _op_de_toeter() -> void:
	r._zei_bij.erase("toeter")
	if _kan_nu(): r.toeter_vrij()

## Het kaartje zegt het zelf: "haadhaa". En af en toe is de goudsmid het ermee eens.
var _zei_dit := -INF
func _dit(ding: String) -> void:
	r._zei_bij.erase(ding)
	if not _kan_nu() or not await r.klank("woord_" + DIT, true): return
	var nu := Time.get_ticks_msec() / 1000.0
	if nu - _zei_dit < KLAD or _dier("goudsmid") == null: return
	_zei_dit = nu
	r.tussendoor(["goudsmid_dit_dat_klopt"])

## "maadhaa?" En hij kijkt blij om zich heen.
func _maadhaa() -> void:
	if not _kan_nu(): return
	await r.groet("goudsmid", "maadhaa")
	_doe("goudsmid", "blij", 700)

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
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or r._bel != null and r._bel.hangt() and r._bel.spel.doet_iets:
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
			"winkel": r.grapje("lamp")
			"dana": _dana_springt()
			"kaartje": r.grapje(["kaart", "lepels", "kaart", "knopen", "kaart", "kroontje"][keer % 6])
			"bril": _doe("goudsmid", "voelt", 900)
			"potje":
				r.hoor("goud_glim", -6.0)
				if r.op_plek(): r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("potje").get_center(), 5, 10.0)

## Ze springt met de bal op haar neus, en kijkt dan weer met haar kop boven water.
func _dana_springt() -> void:
	await Goudsmidwinkel.dana_speelt(r)
	if r.op_plek() and not r.is_af("dana") and _wacht_op() == "dana" and r.wachten._raak == null: _dana_wacht()
func _dana_wacht() -> void: r.beeld("dana", "dana#kop")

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

func _boot(l: String) -> Bootje:
	for b: Variant in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Een bord dat het kind leest, met zijn plaatje van licht. Dat blijft hangen tot Stip gezegd heeft wat het is. false = gestopt.
func _lees(woord: String, plaatje: String) -> bool:
	if await r.lees(woord, false) == "" or r.gestopt: return false
	if is_instance_valid(r.bord): r.bord.toon_plaatje(plaatje)
	return true

static func _goud_van(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

# ------------------------------------------------------------------ 1: niemand thuis, en wat er al is

func _begin() -> void:
	r.kijk_naar("hoopje")
	await r.pauze(0.4)
	await r.zeg("het_spoor_begint_hier")
	if r.gestopt: return
	r.kijk_naar("lamp")
	r.zeg("hallo_is_er_iemand")                              # het kind mag al tikken

func _niemand() -> void:
	_op_je_plek()
	await r.pauze(0.3)
	await Goudsmidwinkel.lepel_valt(r)
	for wie: String in ["speler", "maatje"]: _doe(wie, "schrik", 400)
	await r.pauze(0.4)
	r.zeg("zijn_lamp_brandt_nog")
	await r.pauze(1.4)
	r.grapje("lamp")
	await r.tot(r._vrij)

## Chaa is dichtbij: die roept het kind. Hoort het oor eerst Djiem, dan wiebelt dat bootje: hij is te ver, dat hoort hij niet. En Stip wijst eerst naar het andere.
func _spons() -> void:
	r.zoom("zee")
	await r.zeg("een_bootje_is_dichtbij")
	if r.gestopt: return
	if _boot(DJIEM) != null: _boot(DJIEM).demp(true)
	if await r.roep_bootjes([CHAA, DJIEM] if Oor.kan() else [CHAA]) == DJIEM:
		if _boot(DJIEM) != null: _boot(DJIEM).hop()
		r.hoor("plonsje", -6.0)
		await r.pauze(0.5)
		if _boot(CHAA) != null: _boot(CHAA).hop()
		await r.zeg("een_bootje_is_dichtbij")
		await r.roep_bootjes([CHAA])
	if r.gestopt: return
	if _boot(DJIEM) != null: _boot(DJIEM).demp(false)
	var b := await r.vaart_binnen(CHAA, 0, 2.4)
	if b == null or r.gestopt: return
	await r.uitladen(b)
	_vaart_weg(b, CHAA)
	await r.zeg("een_spons_die_neem_ik_mee")

## Leeg vaart hij het beeld weer uit. Niemand wacht erop.
func _vaart_weg(b: Bootje, l: String) -> void:
	r.reis.haven.binnen.erase("%s/%s" % [PLEK, l])
	r.hoor("bootje_vaart", -6.0)
	b.lading = "leeg"
	var hij := [b]
	await b.vaar([[24, 250], [-44, 240]], 2.6)
	if is_instance_valid(hij[0]): hij[0].queue_free()

## Djiem is ver: die schrijft het kind groot in de lucht.
func _trapje() -> void:
	r.zoom("zee")
	if _boot(DJIEM) != null: _boot(DJIEM).hop()
	await r.tot(func() -> bool: return not r.op_plek() or r.wereld.staat_stil(), 2.0)
	if (await r.schrijf_een_van([DJIEM], "pijlen", "lucht", ["de_andere_is_ver"])) == "" or r.gestopt: return
	await r.zeg("roep_zijn_naam")
	await r.meeroepen(DJIEM)
	var b := _boot(DJIEM)
	if r.gestopt or b == null: return
	var half := b.zeil_maat() * 0.5
	await r.vlak.spring(Rect2(r.wereld.op_scherm(b.zeil() - half), Vector2.ZERO).expand(r.wereld.op_scherm(b.zeil() + half)))
	r.sluit_vlak()
	if r.gestopt or not is_instance_valid(b): return
	r.paneel.stil()
	b.hop()
	for wie: String in ["speler", "maatje"]: _doe(wie, "wuif", 1200)
	b = await r.vaart_binnen(DJIEM, 0, 2.0, r.punten["boot"]["vaart"][1])
	if b == null or r.gestopt: return
	r.zoom("")
	await r.uitladen(b, "trapje")                            # Stip zet het vast onder het bord
	if r.gestopt or not is_instance_valid(b): return
	r.hoor("klop")
	_doe("maatje", "juich", 700)
	_vaart_weg(b, DJIEM)
	await r.pauze(0.2)

# ------------------------------------------------------------------ 2: de gouden bal

func _plons() -> void:
	_op_je_plek()
	r.hoor("lepel_tinkt", -4.0)
	await r.pauze(0.25)
	var riep := [false]
	var roept := func() -> void:                             # ze roept het al terwijl hij de treden af stuitert
		await r.pauze(0.8)
		for wie: String in ["speler", "maatje"]: _doe(wie, "schrik", 500)
		await r.zeg("o_nee_zijn_gouden_bal")
		riep[0] = true
	roept.call()
	await Goudsmidwinkel.bal_valt(r)
	await r.tot(func() -> bool: return riep[0], 8.0)
	if r.gestopt: return
	await Goudsmidwinkel.dana_speelt(r)                      # "kek kek!"
	if r.gestopt: return
	_dana_wacht()
	r.kijk_naar("dana")
	r.zeg("dana_heeft_zij_hem")                              # het kind mag al tikken

# ------------------------------------------------------------------ 3: Dhaal, een oude letter wordt een nieuwe

func _dana() -> void:
	_op_je_plek()
	await _bij_dana()
	await r.zeg("dit_is_daal")
	await r.klank("klank_daal")
	await r.pauze(0.4)
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _de_bal_erboven()
	await r.zeg("met_een_lichtje_dhaal")
	await r.klank("klank_dhaal")
	await r.snuit("dh", {"tong": ["steek_je_tong_uit"], "blaast": ["en_nu_zoemen"], "klank": "klank_dhaal"})
	r.snuit_weg()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(DHAAL)
	if r.gestopt: return
	r.af("dana")
	await _schrijf_dhaal()

## Ze hangt boven het water, met haar rug rond: Daal. Nu wordt het stil; de klok tikt ook even niet, want naar deze klank moet je goed luisteren.
func _bij_dana() -> void:
	Geluid.sfeer("zee")
	r.zoom("dana")
	r.beeld("danabal", "niets")
	await Goudsmidwinkel.dana_komt(r)
	await r.pauze(0.5)
	await r.verschijn(DAAL, "dana", true)
	await r.pauze(0.2)

## Er staat nu een Dhaal die zijn lichtje nog niet heeft, precies waar Daal stond: aan de letter zelf verandert niets. Dan komt de gouden bal van boven, en die gaat licht geven: hij is het lichtje.
## Er is er dus altijd maar een te zien.
func _de_bal_erboven() -> void:
	var was := r.figuur
	var hij := LetterFiguur.maak(DHAAL, was.hoog)
	hij.toont = 0
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	for wat: String in ["_t", "_kop", "_mond", "_blik"]: hij.set(wat, was.get(wat))
	hij._straks = 30.0                                       # hij houdt zich stil: alleen het lichtje is nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	r.hoor("goud_glim")
	var daar := hij.lichtje_plek(0)
	await Goudsmidwinkel._gaat(r, Goudsmidwinkel.BAL, daar - Vector2(-6, 76), daar, 0.0, 0.8)
	if r.gestopt or not is_instance_valid(hij): return
	hij.toont = -1
	Geluid.toon("lichtje_land", 7)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", hij.lichtje_plek(0), 8, 8.0)
	await r.pauze(0.6)

## Het kind ging na Dana weg: Dhaal komt nog eens boven haar neus.
func _dhaal() -> void:
	if r.is_af("dhaal"): return
	await _bij_dana()
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _de_bal_erboven()
	await r.zeg("met_een_lichtje_dhaal")
	await _schrijf_dhaal()

func _schrijf_dhaal() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(DHAAL, "los", "gleuf", [], ["en_de_gouden_bal"])).is_empty(): return
	r.hoor("letter_" + DHAAL)
	await r.zeg("dhaal_is_thuis")
	await r.meeroepen(DHAAL)
	await r.thuis(DHAAL)
	if r.gestopt: return
	await _bal_terug()
	r.af("dhaal")
	_leg_grapjes()
	Goudsmidwinkel.luidt(r)
	Geluid.sfeer(PLEK)

## Ze gooit de bal met een boog terug, en hij landt precies op de tafel.
func _bal_terug() -> void:
	r.hoor("dolfijn_kek")
	r.beeld("danabal", "danabal#0")
	await r.pauze(0.35)
	Goudsmidwinkel.dana_valt(r)
	await Goudsmidwinkel.bal_terug(r)

# ------------------------------------------------------------------ 4: hij ging

func _bord() -> void:
	_op_je_plek()
	r.kijk_naar("goudbord")
	await _hupt_het_trapje_op()
	await r.wek_op("winkel", [0])
	await r.pauze(0.3)
	if r.gestopt: return
	r.toon_bord(GING, _goud_van(GING))
	r._deed[GING] = true                                     # Dhaal schreef het kind net zelf: dan hoeft het dat bij het lezen niet nog eens
	await r.zeg("nu_is_het_bord_wakker")
	if not await _lees(GING, "voetstappen"): return
	await r.zeg("dhahaba_hij_ging_weg")
	if r.gestopt: return
	r.sluit_bord()
	await Goudsmidwinkel.langs(r)
	await _zeg("goudsmid_dus_ga_ik")
	await Goudsmidwinkel.weg(r)
	await _zeg("daarom_blijft_hij_nooit_thuis")

## Van de tas naar het laddertje, sport voor sport omhoog, en dan op zijn plek op het bord.
func _hupt_het_trapje_op() -> void:
	if not r.op_plek() or Hoofd.rust: return
	var s := 270.0 / r.wereld.size.x
	var hij := LetterFiguur.maak(DHAAL, 40.0)
	hij.lichtjes = true
	hij.scale = Vector2.ONE * s
	hij.z_index = 4050
	var k := r.paneel.vakje("speld/" + DHAAL)
	hij.position = r.wereld.van_scherm(k.get_global_rect().get_center()) if k != null else Vector2(150, 330)
	r.wereld.toneel().add_child(hij)
	r.hoor("zwiep", -4.0)
	await hij.vlieg(HOPS[0], 0.5)
	for q: Vector2 in HOPS.slice(1) + [DAAR]:
		if r.gestopt or not is_instance_valid(hij): return
		r.hoor("boing", -12.0)
		await hij.vlieg(q, 0.26)
		await r.pauze(0.07)
	if is_instance_valid(hij): hij.queue_free()

## Het bord zegt zelf wat er mis is: "dha... ha... b." De spons springt uit de tas, en het kind veegt het laatste streepje weg.
func _streepje() -> void:
	r.kijk_naar("goudbord")
	if _net("bord"):
		if not await r.lok("tik:goudbord", func() -> void: _even_wiebelen(), 1.6, 3.5): return
	_op_je_plek()
	await r.fluister(GOUD, "goudbord")
	await r.zeg("hij_stopt_bij_b")
	if r.gestopt: return
	r.paneel.hup("tas/spons")
	r.hoor("plop", -4.0)
	if not await r.veeg_streepje_weg(GING, GOUD, {"zinnen": ["dat_streepje_is_te_veel"], "hints": ["hint_kijk_naar_het_bord", "fluister:%s:goudbord" % GOUD, "hint_het_laatste_streepje"]}): return
	r.praten.fluisteraars.erase("goudbord")
	r._deed[GOUD] = true                                     # hetzelfde bord, op een streepje na
	await r.zeg("nu_jij")
	if not await _lees(GOUD, "goudenbal"): return
	await r.zeg("dhahab_dat_is_goud")
	if r.gestopt: return
	r.sluit_bord()
	await Goudsmidwinkel.veeg(r)
	r.beeld("goudbord", "goudbord#licht")
	await Goudsmidwinkel.glimt(r)
	r.af("streepje")                                         # hier kan een kind ook stoppen
	_leg_grapjes()

func _even_wiebelen() -> void:
	r.hoor("klop", -8.0)
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.vlak_van("losstreepje").get_center(), 4, 8.0)

# ------------------------------------------------------------------ 5: dit is goud

func _op() -> void:
	_op_je_plek()
	await Goudsmidwinkel.komt_op(r)
	await _groet("goudsmid", "ajna_anaa")
	await _zeg("waar_ben_ik_vraagt_hij")
	_doe("goudsmid", "voelt", 1400)
	await _zeg("goudsmid_alleen_maar_zand")
	if r.gestopt: return
	r.grapje("kaart")
	_kijk_naar("goudsmid")
	r.zeg("goudsmid_aan_alles_een_kaartje")                  # het kind mag al tikken

## Haa en Alif staan er nog. Het midden is uitgeveegd: daar schrijft het kind Dhaal, en Haa pakt hem vast.
func _kaartje() -> void:
	_op_je_plek()
	r.zoom("kaart")
	r.hoor("kaartje_om")
	await r.pauze(0.7)
	if r.gestopt: return
	r.toon_bord(DIT, ["goud", "dof", "goud"])
	await r.pauze(0.3)
	if not is_instance_valid(r.bord) or r.gestopt: return
	await r.bordwerk().tekens().zeg_met_licht("een_heel_klein_alifje", r.bord, 0, "teken")
	if is_instance_valid(r.bord): r.bord.hup(0)
	await r.klank("klank_alif")
	await r.zeg("klein_is_niet_niks")
	if not await r.schrijf_bord(DIT, {"wie": ["er", "kind", "er"], "hulp": "pijlen", "zinnen": [[], ["dhaal_geen_hand"]]}): return
	await r.zeg_woord()
	await r.zeg("haadhaa_dat_is_dit")
	if r.gestopt: return
	r.sluit_bord()
	await Goudsmidwinkel.draai(r, "kaart", func() -> void: r.opschrift("kaart", DIT, "alles"))
	await r.pauze(0.4)
	r.zoom("")
	_wijst_alles_aan()
	await _zeg("goudsmid_dit_en_dit")
	if r.gestopt: return
	r.af("kaartje")
	_leg_grapjes()

## Dit. En dit. En dit hier ook: om de beurt glimt er iets.
func _wijst_alles_aan() -> void:
	for ding: String in ["lepels", "knopen", "kroontje"]:
		if not r.op_plek(): return
		r.grapje(ding)
		await r.pauze(0.85)

## Het woord van zijn bord springt achter dit, voorbij het gat, en dan staan er twee.
func _goud() -> void:
	_kijk_naar("maatje")
	await r.zeg("maar_wat_is_dit_dan")
	if r.gestopt: return
	r.toon_bord(DIT_IS_GOUD, ["goud", "goud", "goud", "weg", "weg", "weg"])
	await r.pauze(0.4)
	for i in [3, 4, 5]:
		if r.gestopt or not is_instance_valid(r.bord): return
		r.hoor("zwiep" if i == 3 else "hand_klik", -4.0)
		r.bord.zet_letter(i, "goud")
		r.bord.hup(i)
		await r.pauze(0.28)
	r._deed[DIT_IS_GOUD] = true
	if await r.lees_twee(DIT_IS_GOUD) == "" or r.gestopt: return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("goudenbal")
	await r.zeg("goudsmid_dit_is_goud")
	if r.gestopt: return
	r.sluit_bord()
	await Goudsmidwinkel.draai(r, "kaart", func() -> void: r.opschrift("kaart2", DIT_IS_GOUD, "alles"))
	if r.gestopt: return
	if is_instance_valid(r._opschriften.get("kaart")): r._opschriften["kaart"].queue_free()
	r.af("goud")
	r.kijk_naar_ons()
	_doe("goudsmid", "voelt", 1200)
	r.zeg("mag_jouw_bril_schoon")                            # het kind mag al tikken

# ------------------------------------------------------------------ 6: wat?!

func _bril() -> void:
	_op_je_plek()
	await r.geef("spons", "goudsmid")
	Goudsmidwinkel.schoon(r)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", _dier("goudsmid").gezicht().get_center() if _dier("goudsmid") != null else Vector2(228, 260), 6, 10.0)
	await r.pauze(0.7)
	_doe("goudsmid", "wat", 1100)
	await r.pauze(1.0)

## De krab met het halve bordje van zijn mand, en het stukje plank op de rug van de goudsmid: dezelfde scheur.
func _wat() -> void:
	await Goudsmidwinkel.krab_komt(r)
	await r.pauze(0.3)
	if _dier("goudsmid") != null: _dier("goudsmid").houding = "plank"
	await r.pauze(0.8)
	if _dier("goudsmid") != null: _dier("goudsmid").houding = ""
	Goudsmidwinkel.andere_helft(r)
	await r.pauze(0.5)
	if not await r.halve_borden(WAT, {"na": 2, "zinnen": ["dat_past_schuif_maar"]}): return
	await r.zeg("nu_jij")                                   # anders staat er nog dat het moet schuiven
	if not await _lees(WAT, "vraaguitroep"): return
	await r.zeg("maadhaa_dat_is_wat")
	if r.gestopt: return
	r.sluit_bord()
	await Goudsmidwinkel.klik(r)
	r.opschrift("wat", WAT, "alles")
	r.beeld("watbord", "watbord#licht")
	if _dier("goudsmid") != null: _dier("goudsmid").houding = "wat"
	await _groet("goudsmid", "maadhaa")
	if _dier("goudsmid") != null: _dier("goudsmid").houding = ""
	Goudsmidwinkel.glimt(r)
	await _zeg("goudsmid_wat_een_mooie_winkel")
	if r.gestopt: return
	r.af("wat")
	_leg_grapjes()

# ------------------------------------------------------------------ 7: hij blijft

func _thuis() -> void:
	await Goudsmidwinkel.dicht(r)
	await r.pauze(0.3)
	await _groet("goudsmid", "sjoekran")
	if r.gestopt: return
	if _dier("goudsmid") != null: _dier("goudsmid").houding = "geeft"
	await _zeg("goudsmid_een_potje_gouden_verf")
	if _dier("goudsmid") != null: _dier("goudsmid").houding = ""
	if r.gestopt: return
	r.hoor("klop")
	r.beeld("potje", "potje")
	r.zeg("goudsmid_bewaar_het")                             # het kind mag al tikken

func _potje() -> void:
	_op_je_plek()
	r.beeld("potje", "niets")
	await r.krijg("goudverf", Vector2(214, 306))

func _pet() -> void:
	if "spons" in Staat.tas: Staat.tas.erase("spons")
	r.kijk_naar("dana")
	_dana_wacht()
	r.hoor("dolfijn_kek")
	await r.pauze(0.7)
	_doe("goudsmid", "gooit", 700)
	await r.pauze(0.2)
	await Goudsmidwinkel.voor_dana(r)
	r.grapjes["dana"] = Goudsmidwinkel.dana_speelt.bind(r)
	await r.pauze(0.3)
	if r.gestopt: return
	Goudsmidwinkel.pet(r)
	await r.pauze(1.0)
	r.kijk_naar_ons()
	await r.zeg("de_pet_van_nabil")
	await r.pauze(0.6)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["goudsmid", "goudsmid@hoopje", "goudsmid@zand", "goudsmid@kruk"])
	uit.append_array(Roepen.vooruit([], hier, [["winkel", GOUD], ["kaart", DIT], ["kaart2", DIT_IS_GOUD], ["wat", WAT]]))
	for l: String in [DAAL, DHAAL]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, float(hier["dana"]["hoog"]))))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(DHAAL, 40.0)))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(DHAAL, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(DHAAL + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([DIT]))
	uit.append_array(load("res://kern/regie/luiden.gd").klaar([CHAA, DJIEM, DHAAL]))
	for woord: String in [GING, GOUD, DIT, DIT_IS_GOUD, WAT]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, _goud_van(woord)))
	for plaatje: Array in [["licht", "voetstappen"], ["licht", "goudenbal"], ["licht", "vraaguitroep"], ["spul", "snuit/dh_rust"], ["spul", "tas/spons"], ["spul", "tas/goudverf"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	for namen: Array in [["lepel_valt", "lamp_flakkert", "bootje_vaart", "bootje_aan"], ["bal_rolt", "bal_stuit", "plons", "dolfijn_kek", "goud_glim"], ["lichtje_land", "letter_dhaal", "plons_groot", "zand_op"], ["streepje_pof", "streepje_weg", "winkel_glimt", "kaartje_om"],
			["bril_piept", "borden_klik", "planken_klik", "pet_vliegt", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
