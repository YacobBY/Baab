# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 22, het tweede van verhaal 5. De brug en de bel: Djiem, en luiden. Wat er gebeurt staat in docs/VERHAAL-5.md (hoofdstukje 2); de nummers hieronder zijn die van de stappen daar.
## Eerst bij de brug, en dan boven op de berg. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Het luiden wacht nooit op een goed antwoord: trekt het kind niet, dan doet Stip het een keer. En daarna is de bel van het kind, tot het zelf op het hoopje tikt (of niets meer doet).

const BRUG := "brug"
const BERG := "berg"
const SIEN := "sien"
const RAA := "raa"
const CHAA := "chaa"
const DJIEM := "djiem"
const BRUGWOORD := "djisr"
const BERGWOORD := "djabal"
const BELWOORD := "djaras"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_BRUG := ["tik:brug", "tik:brugbord"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"mand": [2.6, 6.5], "bel": [4.0, INF], "brug": [4.0, INF], "over": [2.6, 6.5], "pad": [3.0, 6.5], "mol": [4.0, 14.0], "spoor": [2.6, 5.0]}
const OP_DE_GROND := Vector2(30, 298)  ## hier zet jij de broodmand neer
const NAAST_HET_BORD := Vector2(224, 152)      ## daar legt Chaa zijn kop naast de eerste vorm op het bord van de brug
const SAMEN := {CHAA: Vector2(230, 290), DJIEM: Vector2(140, 296)}      ## van dichtbij, op het gras: Djiem onder zijn bel, en Chaa ernaast, met zijn lichtje in de lucht
const ZACHT := -8.0
const ROETSJ := Vector2(-70, 60)       ## kunstpixels: zo ver glijdt Rana, het beeld uit

var r: Regie
var _plaat: Control                    ## de bel van dichtbij

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {BRUG: _brug, BERG: _berg}
	r.reis.waar_zin[BERG] = "hint_boven_op_de_berg"
	r.sluit("bakker", "nog_niet_klaar")
	if r.van_voren():
		r.beeld(BRUG + "/broodmand", "niets")                # die draag jij nog
		r.sluit(BERG, "die_staat_nog_omhoog")
	await r.begin(BRUG)
	await r.taken([
		r.taak("begin", BRUG, "vanzelf", _begin),
		r.taak("mand", BRUG, "tik:broodmand", _mand).na("begin").anders_vanzelf(),
		r.taak("letters", BRUG, "vanzelf", _letters).na("mand"),
		r.taak("chaa", BRUG, "vanzelf", _chaa).na("letters"),
		r.taak("bel", BRUG, "tik:verrebel", _bel, ["hint_omhoog", "hint_boven_op_de_berg"]).na("chaa").zegt("kijk_eens_naar_de_bel"),
		r.taak("djiem", BRUG, "vanzelf", _djiem).na("bel"),
		r.taak("brug", BRUG, DE_BRUG, _bij_de_brug, ["hint_water", "hint_het_bord_van_de_brug"]).na("djiem").zegt("nu_weet_je_wie_hier_slaapt"),
		r.taak("djisr", BRUG, "vanzelf", _djisr).na("brug"),
		r.taak("zakt", BRUG, "vanzelf", _zakt).na("djisr"),
		r.taak("over", BRUG, "tik:brug", _over).na("zakt").anders_vanzelf(),
		r.taak("hoop", BRUG, "vanzelf", _hoop).na("over"),
		r.taak("pad", BRUG, "tik:hoopbord", _pad).na("hoop").zegt("dit_is_een_hoopje").anders_vanzelf(),
		r.taak("boven", BERG, "vanzelf", _boven).na("pad").zegt("daar_boven_hangt_de_bel"),
		r.taak("djaras", BERG, "vanzelf", _djaras).na("boven"),
		r.taak("touw", BERG, "tik:touw", _touw, ["hint_kijk_bij_de_bel", "hint_er_hangt_een_touw_aan"]).na("djaras").zegt("trek_maar_aan_het_touw").anders_vanzelf(),
		r.taak("mol", BERG, "tik:hoopje", _mol).na("touw").anders_vanzelf(),
		r.taak("spoor", BERG, "tik:hoopje", _spoor).na("mol").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _brug() -> void:
	var goud: Variant = "alles"
	if not r.is_af("djisr"): goud = ([0] if r.is_af("djisr_0") else []) + ([1] if r.is_af("sien") else []) + ([2] if r.is_af("raa") else [])
	r.opschrift("brug", BRUGWOORD, goud)
	if r.is_af("hoop") and not r.is_af("pad"): r.opschrift("hoop", BERGWOORD, "alles")
	if r.is_af("pad"): r.opschrift("pad", BERGWOORD, "alles")
	if r.is_af("brug") and not r.is_af("djisr"): _brug_fluistert()
	if r.is_af("over") and not r.is_af("pad"): _sta_aan_de_overkant()
	_plaat = null
	_leg_grapjes()
	_lokt()

func _berg() -> void:
	r.opschrift("bel", BELWOORD, "alles" if r.is_af("djaras") else ([0] if r.is_af("djaras_0") else []) + [1])
	if r.is_af("boven") and not r.is_af("djaras"): _bel_fluistert()
	if r.is_af("djaras"): _bel_is_los()
	_leg_grapjes()
	_lokt()

func _brug_fluistert() -> void: for d: String in ["brug", "brugbord"]: r.praten.fluisteraars[d] = BRUGWOORD
func _bel_fluistert() -> void: for d: String in ["bel", "belbord"]: r.praten.fluisteraars[d] = BELWOORD
func _bel_is_los() -> void: Bergtop.luidt(r, {"wakker": r.is_af("touw")})

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	if r.reis.plek == BERG:
		r.grapjes = {"toren": ["dat_raam_is_leeg"], "belbord": r.lees_bord.bind(BELWOORD) if r.is_af("djaras") else _slapen_nog}
		return
	r.grapjes = {"berg": r.berg_zegt_na, "rana": _duikt_weg, "brugbord": r.lees_bord.bind(BRUGWOORD) if r.is_af("djisr") else _slapen_nog}
	if not r.is_af("zakt"): r.grapjes["brug"] = ["die_staat_nog_omhoog"]
	else:
		r.geen_grapje("brug")                                # daarin rammelen de kettingen, en staat hij weer omhoog
		r.geen_grapje("broodmand")                           # Rana zit er niet meer in
		r.grapjes["brug"] = Ophaalbrug.veert.bind(r)
	for d: String in ["hoopbord", "padbord"]: r.grapjes[d] = r.lees_bord.bind(BERGWOORD)
	for d: String in STEEDS: if r.grapjes.get(d) is Callable: r.grapjes[d] = _steeds.bind(d, r.grapjes[d])

# ------------------------------------------------------------------ waar je op kunt tikken

## Waar niemand iets bij zegt mag het zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer.)
const STEEDS := ["berg", "brug", "brugbord", "hoopbord", "padbord"]
var _doet := {}
func _steeds(ding: String, doe: Callable) -> void:
	r._zei_bij.erase(ding)
	if _doet.get(ding, false) or not _kan_nu(): return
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

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Rana duikt in haar mand, en alleen haar staart steekt er nog uit. Dan komt ze weer boven.
var _duikt := false
func _duikt_weg() -> void:
	var zij := _dier("rana")
	if _duikt or zij == null or not zij.heeft("staart"): return
	_duikt = true
	r.hoor("mand_kraakt")
	zij.houding = "staart"
	await r.pauze(1.3)
	if is_instance_valid(zij) and zij.houding == "staart":
		zij.houding = ""
		r.hoor("plop", -8.0)
	_duikt = false

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var op := _wacht_op()
		if op in ["touw", "mol"] and r.bel().hangt(): r.bel().spel.gloeit = op == "touw"
		var q: Array = LOKT.get(op, [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or op == "mol" and _luidt():
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match op:
			"bel": Ophaalbrug.wind(r)
			"over": Ophaalbrug.veert(r)
			_: r.grapje({"mand": "broodmand", "brug": "brug", "pad": "hoopbord", "mol": "hoopje", "spoor": "hoopje"}[op])

## Is het kind aan het luiden, of luidt de berg nog? Dan houdt het hoopje zich stil.
func _luidt() -> bool: return r.bel().hangt() and (r.bel().spel._hand >= 0 or not r.bel().spel._net.is_empty() or not r.bel().spel._berg.is_empty())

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
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt() or d.houding != "": continue
		if id == wie: d.draai(0)
		else: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void:
	var over: bool = r.reis.plek == BRUG and r.is_af("over")
	for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, {"speler": "over", "maatje": "over_maatje"}[id] if over else id)

func _sta_aan_de_overkant() -> void:
	for q: Array in [["speler", "over"], ["maatje", "over_maatje"]]: if _dier(q[0]) != null: _dier(q[0]).zet_neer(r.wereld.staplek(q[1]))

## Een letter met ogen in de plek, zoals r.verschijn hem neerzet: `hoog` in eenheden.
func _letter(l: String, hoog: float, waar: Vector2) -> LetterFiguur:
	var hij := LetterFiguur.maak(l, hoog)
	hij.scale = Vector2.ONE * 270.0 / r.wereld.size.x
	hij.z_index = 4050
	hij.position = waar
	r.wereld.toneel().add_child(hij)
	return hij

# ------------------------------------------------------------------ 1: de berg praat terug

func _begin() -> void:
	r.kijk_naar_ons()
	await r.pauze(0.4)
	await r.geef("broodmand", OP_DE_GROND)                   # jij zet hem neer
	if r.gestopt: return
	r.beeld("broodmand", "broodmand#dicht")
	r.hoor("plof", -8.0)
	r.kijk_naar("verrebel")
	Ophaalbrug.wind(r)
	await r.zeg("daar_boven_hangt_de_bel")
	if r.gestopt: return
	r.kijk_naar("brug")
	r.grapje("brug")
	await r.zeg("maar_de_brug_staat_omhoog")
	if r.gestopt: return
	r.grapje("broodmand")                                    # hij kraakt, en er steekt een staart uit
	r.kijk_naar("broodmand")

func _mand() -> void:
	await Ophaalbrug.mand_open(r)
	await r.groet("rana", "anaa_hoenaa")
	await r.echo("woord_hoenaa")
	_doe("rana", "schrik", 700)
	r.kijk_naar("berg")
	await r.zeg("rana_wie_zegt_mij_na")
	await r.zeg("de_berg_praat_terug")

## Sien en Raa kent het kind. Wie het eerst geroepen wordt is het eerst goud, en de berg roept elke letter mee.
func _letters() -> void:
	r.zoom("bord")
	r.beeld("brugbord", "brugbord#licht")
	r.hoor("lantaarn")
	await r.zeg("de_berg_roept_mee")
	var nog := [SIEN, RAA].filter(func(l: String) -> bool: return not r.is_af(l))
	while not nog.is_empty():
		await r.roep._zoom_klaar()
		if not r.op_plek(): return
		if await r.roepen(nog[0], _bord_vak(), nog.slice(1)) == "": return
		var wie: String = r.roep.werd
		nog.erase(wie)
		await r.wek_op("brug", [1 if wie == SIEN else 2])
		await r.echo("naam_" + wie)
		if r.gestopt: return
		r.af(wie)

func _bord_vak() -> Rect2:
	var b: Dictionary = r.kade["borden"]["brug"]
	var maat := Vector2(b["breed"], b["hoog"])
	var van: Vector2 = r.wereld.op_scherm(Vector2(b["midden"][0], b["midden"][1]) - maat * 0.5)
	return Rect2(van, maat * r.wereld.maat())

# ------------------------------------------------------------------ 2: is het Chaa?

func _chaa() -> void:
	r.zoom("bord")
	_wijs_op_het_bord()
	await r.zeg("die_kop_ken_je")
	if (await r.schrijf(CHAA, "los", "pijlen", ["schrijf_hem_eens_op"])).is_empty(): return
	r.hoor("letter_" + CHAA)
	await r.zeg("roep_zijn_naam")
	await r.meeroepen(CHAA)
	if r.gestopt: return
	await _naast_het_bord()
	if r.gestopt: return
	await r.zeg("hij_is_het_niet_wie_dan")
	r.zoom("")
	await r.pauze(0.5)
	await Ophaalbrug.wind(r)                                 # dj... dj...
	if r.gestopt: return
	r.kijk_naar("verrebel")
	r.zeg("kijk_eens_naar_de_bel")                           # het kind mag al tikken

## Sterretjes bij de eerste vorm op het bord: daar gaat het om.
func _wijs_op_het_bord() -> void:
	var o: Variant = r._opschriften.get("brug")
	if r.op_plek() and is_instance_valid(o): r.wereld.deeltjes().strooi("ster", o.midden(0), 6, 8.0)

## Hij hupt naar het bord en legt zijn kop ernaast: precies hetzelfde. Dan zegt de brug zacht hoe hij begint, en Chaa schudt zijn kop.
func _naast_het_bord() -> void:
	var van: Vector2 = r.wereld.van_scherm(r.vlak.letter_vak().get_center() if is_instance_valid(r.vlak) else r.wereld.size * 0.5)
	r.sluit_vlak()
	r.zoom("bord")
	var hij := _letter(CHAA, 23.0, van)
	r.figuur = hij
	r.hoor("zwiep")
	await hij.vlieg(NAAST_HET_BORD, 0.6)
	if r.gestopt: return
	_wijs_op_het_bord()
	await r.pauze(0.5)
	r.praten._wip("brug")
	await r.klank("stuk_dji", false, ZACHT)
	if is_instance_valid(hij): hij.doe("wiebel")
	r.hoor("letter_" + CHAA, -8.0)
	await r.pauze(0.7)
	if r.gestopt: return
	r.weg_met_figuur()
	r.paneel.hup("speld/" + CHAA)

# ------------------------------------------------------------------ 3: Djiem

func _bel() -> void:
	await _djiem_verschijnt()
	if r.gestopt: return
	await r.zeg(["hij_heet_djiem", "hij_zegt_dj"])
	await r.klank("klank_djiem")
	if r.gestopt: return
	await r.snuit("dj", {"tong": ["maak_je_lippen_rond"], "klank": "klank_djiem"})
	r.snuit_weg()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(DJIEM)
	if r.gestopt: return
	r.af("bel")
	await _schrijf_djiem()

func _djiem_verschijnt() -> void:
	r.zoom("")
	_plaat = await Ophaalbrug.bel(r)
	await _plaat.waait()
	if r.gestopt: return
	if is_instance_valid(_plaat): _plaat.klepel_weg()        # die wordt zijn lichtje: anders heeft hij er twee
	await r.verschijn(DJIEM, "bel", true, true)              # zo groot als de bel, ook op een tablet

## Het kind ging na zijn naam weg: Djiem komt nog eens uit de bel.
func _djiem() -> void:
	if _net("bel") and r.is_af("djiem"): return
	await _djiem_verschijnt()
	if r.gestopt: return
	await r.zeg("hij_heet_djiem")
	await _schrijf_djiem()

func _schrijf_djiem() -> void:
	await r.naar_het_vlak()
	if (await r.schrijf(DJIEM, "los", "gleuf", ["net_als_chaa"], ["lichtje_in_zijn_buik"])).is_empty(): return
	r.hoor("letter_" + DJIEM)
	await r.zeg("roep_zijn_naam")
	await r.meeroepen(DJIEM)
	await r.echo("naam_" + DJIEM)
	if r.gestopt: return
	if is_instance_valid(_plaat): _plaat.schommelt()         # zijn lichtje is de klepel
	await r.thuis(DJIEM)
	await _naast_elkaar()
	if r.gestopt: return
	r.af("djiem")
	if is_instance_valid(_plaat): await _plaat.dicht()
	_leg_grapjes()
	r.kijk_naar("brug")
	r.grapje("brug")
	r.zeg("nu_weet_je_wie_hier_slaapt")                      # het kind mag al tikken

## Chaa en Djiem naast elkaar, onder de bel. Wie genoemd wordt stuitert, en zijn lichtje glinstert.
func _naast_elkaar() -> void:
	if not r.op_plek(): return
	var hun := {}
	for l: String in [CHAA, DJIEM]:
		hun[l] = _letter(l, 42.0, SAMEN[l] + Vector2(0, 90))
		hun[l].vlieg(SAMEN[l], 0.45)
	r.hoor("zwiep", -6.0)
	await r.pauze(0.5)
	for q: Array in [[CHAA, "chaa_boven_zijn_kop"], [DJIEM, "djiem_in_zijn_buik"]]:
		if r.gestopt: return
		var hij: Variant = hun[q[0]]
		if is_instance_valid(hij) and r.op_plek():
			hij.doe("stuiter")
			r.wereld.deeltjes().strooi("ster", hij.lichtje_plek(0), 5, 6.0)
		await r.zeg(q[1])
	for l: String in hun: if is_instance_valid(hun[l]): hun[l].queue_free()

# ------------------------------------------------------------------ 4: de brug

func _bij_de_brug() -> void:
	r.zoom("bord")
	_brug_fluistert()
	await r.fluister(BRUGWOORD, "brug")

func _djisr() -> void:
	if not _net("brug"): await r.fluister(BRUGWOORD, "brug")
	if not await r.schrijf_bord(BRUGWOORD, {"wie": ["kind", "er", "er"], "hulp": "pijlen", "al": 3 if r.is_af("djisr_0") else 0, "na": func(i: int) -> void: r.af("djisr_%d" % i), "zinnen": [["zijn_buik_blijft_lichtje_eronder"]]}): return
	r._deed[BRUGWOORD] = true
	if await r.lees(BRUGWOORD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("brug")
	await r.zeg("djisr_dat_is_een_brug")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("brug")
	r.beeld("brugbord", "brugbord#licht")
	r.hoor("lantaarn")
	for d: String in ["brug", "brugbord"]: r.praten.fluisteraars.erase(d)

func _zakt() -> void:
	r.zoom("")
	r.kijk_naar("brug")
	await r.pauze(0.3)
	if _dier("rana") != null:                                # ze springt eruit om het te zien
		r.zet("rana", BRUG + "/rana_mand", {"plaat": "rana"})
		Ophaalbrug.mand_leeg(r)
		await r.springt("rana", "broodmand", "rana")
	await Ophaalbrug.zakt(r)
	for id: String in ["speler", "maatje", "rana"]: _doe(id, "blij", 900)
	if r.gestopt: return
	r.af("zakt")
	_leg_grapjes()

func _over() -> void:
	if _dier("rana") != null: r.loopt("rana", "rana_brug")
	await r.samen([r.loop.bind("speler", "over"), func() -> void:
		await r.pauze(0.25)
		await r.loop("maatje", "over_maatje")])
	await r.tot(func() -> bool: return _dier("rana") == null or not _dier("rana").loopt(), 3.0)
	for i in 2:                                              # Rana springt extra hard
		_doe("rana", "juich", 320)
		await Ophaalbrug.veert(r)
	if r.gestopt: return
	r.af("over")                                             # hier kan een kind ook stoppen

# ------------------------------------------------------------------ 5: de berg

func _hoop() -> void:
	if r.op_plek():                                          # het hoopje lag er nog niet: zij landt erop
		r.beeld("hoopje_0", "hoopje_0#0")
		r.hoor("zand_schuift", -8.0)
	if _dier("rana") != null: await r.springt("rana", "rana", "rana_hoop")
	if r.gestopt: return
	Ophaalbrug.hoopje(r, true)
	r.opschrift("hoop", BERGWOORD, [])
	r.hoor("plof", -8.0)
	r.kijk_naar("hoopbord")
	await r.zeg(["rana_ik_sta_op_de_berg", "rana_het_staat_er"])
	if r.gestopt: return
	r.toon_bord(BERGWOORD, ["goud", "goud", "goud"])
	await r.pauze(0.4)
	if await r.lees(BERGWOORD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("berg")
	await r.zeg("djabal_dat_is_een_berg")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("hoop")
	r.hoor("lantaarn")
	r.kijk_naar("berg")
	r.zeg("dit_is_een_hoopje")                               # het kind mag al tikken

## Jij zet het bordje bij het echte pad. En dan loopt Rana's berg weg.
func _pad() -> void:
	await Ophaalbrug.bord_bij_het_pad(r)
	r.opschrift("pad", BERGWOORD, "alles")
	r.beeld("padbord", "padbord#licht")
	r.hoor("lantaarn")
	_op_je_plek()
	await r.pauze(0.7)
	r.kijk_naar("hoopje_0")
	await Ophaalbrug.hoopje_loopt_weg(r)
	await r.zeg("rana_mijn_berg_loopt_weg")
	await Ophaalbrug.meer_hoopjes(r)
	await r.zeg("er_graaft_daar_iemand")
	if r.gestopt: return
	Ophaalbrug.hoopje_leeg(r)
	r.zet("rana", BRUG + "/rana_hoop_opzij", {"plaat": "rana"})
	r.open(BERG)
	await r.loopt("rana", BERG)                              # het pad op
	if r.gestopt: return
	r.zet("rana", BERG + "/rana", {"plaat": "rana"})
	r.af("pad")
	_leg_grapjes()
	r.kijk_naar("verrebel")
	r.zeg("daar_boven_hangt_de_bel")

# ------------------------------------------------------------------ 6: de bel

func _boven() -> void:
	r.hoor("wind_berg", -8.0)                                # zacht: zo dadelijk fluistert de bel
	await r.pauze(0.9)
	r.kijk_naar("bel")
	r.zoom("bel")
	_bel_fluistert()
	await r.fluister(BELWOORD, "bel")

func _djaras() -> void:
	if not _net("boven"): await r.fluister(BELWOORD, "bel")
	var al := 3 if r.is_af("djaras_2") else 2 if r.is_af("djaras_0") else 0
	if not await r.schrijf_bord(BELWOORD, {"wie": ["kind", "er", "kind"], "hulp": "hoofd", "al": al, "na": func(i: int) -> void: r.af("djaras_%d" % i), "zinnen": [[], [], ["raa_geen_hand_sien_alleen"]]}): return
	r._deed[BELWOORD] = true
	if await r.lees(BELWOORD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("bel")
	await r.zeg("djaras_dat_is_een_bel")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("bel")
	r.beeld("belbord", "belbord#licht")
	r.hoor("lantaarn")
	for d: String in ["bel", "belbord"]: r.praten.fluisteraars.erase(d)
	await _springt_op_de_bel()
	if r.gestopt: return
	r.af("djaras")
	_leg_grapjes()
	r.kijk_naar("touw")
	r.zeg("trek_maar_aan_het_touw")                          # het kind mag al tikken

## De bel is los, en Djiem springt van het bord op zijn rug.
func _springt_op_de_bel() -> void:
	_bel_is_los()
	if not r.bel().hangt() or Hoofd.rust: return
	var s: LuidSpel = r.bel().spel
	var hier: Vector2 = s.bellen[0]["top"] + Vector2(0, s.bellen[0]["hoog"] * 0.54)
	r.hoor("glinster")
	s.zet_letter(0, DJIEM)
	r.wereld.deeltjes().strooi("ster", hier, 10, 16.0)
	await r.pauze(0.5)

## Kort en lang. Drie keer luiden, wat het ook is, en de stad is wakker. Trok het kind niet, dan doet Stip het.
func _touw() -> void:
	r.zoom("")
	if not await r.luiden({"zinnen": ["trek_kort_en_dan_lang"]}): return
	Bergtop.wakker(r)
	r.kijk_naar("stad")
	await r.zeg("rana_ze_worden_wakker")
	await _rana_roetsjt()
	if r.gestopt: return
	r.hoor("zand_schuift", -6.0)
	for naam: String in ["komt0", "komt1", "schud0", "schud1", "0"]:      # naast jouw voeten komt er iets omhoog. Tot het kind erop tikt is de bel van hem
		r.beeld("hoopje", "hoopje#" + naam)
		await r.pauze(0.16)

## Op haar buik, de berg af, naar het brood.
func _rana_roetsjt() -> void:
	var zij := _dier("rana")
	if zij == null: return
	if not Hoofd.rust and Platen.heeft("dieren", "rana@roetsj/rust/0"):
		await r.loopt("rana", "rana_rand")
		r.zet("rana", BERG + "/rana_rand", {"plaat": "rana@roetsj", "kijkt": 3})
		zij = _dier("rana")
		if zij == null: return
		zij.houding = "roetsj"
		r.hoor("roets")
		var van := zij.position
		var t := zij.create_tween()
		t.tween_method(func(q: float) -> void: zij.position = (van + ROETSJ * q * q).round(), 0.0, 1.0, 0.8)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
	r.weg("rana")

# ------------------------------------------------------------------ 7: is dit mijn winkel?

func _mol() -> void:
	r.zoom("")
	_op_je_plek()
	if r.bel().hangt():                                      # nu is het stil daarboven: ook de berg houdt op
		r.bel().spel._net.clear()
		r.bel().spel._berg.clear()
		r.bel().spel._stil = INF
	r.beeld("hoopje", "hoopje#schud1")
	await r.pauze(0.2)
	await Bergtop.hoopje_komt(r)
	r.houding("goudsmid", "neus")
	r.kijk_naar("hoopje")
	await r.pauze(0.7)
	if r.gestopt: return
	r.houding("goudsmid", "bril")
	await _zeg(["goudsmid_is_dit_mijn_winkel", "nee_dit_is_een_berg", "goudsmid_dan_ga_ik_weer"])
	await Bergtop.hij_gaat(r)
	r.kijk_naar("hoopje")                                    # leeg, en heel diep

## Door de hele stad loopt een spoor van hoopjes. Het begint bij een winkeltje aan het water.
func _spoor() -> void:
	_op_je_plek()
	await r.pauze(0.6)
	r.kijk_naar("stad")
	await Bergtop.spoor(r)
	await r.pauze(0.4)
	await r.zeg("waarom_gaat_hij_steeds_weg")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(BRUG)
	var uit := Reis.vooruit([BRUG, BERG], ["rana", "rana@broodmand", "rana@hoopje", "rana@roetsj", "goudsmid@hoopje"])
	uit.append_array(Roepen.vooruit([], hier, [["brug", BRUGWOORD]]))
	for q: Array in [[DJIEM, float(hier["bel"]["hoog"])], [CHAA, 23.0], [CHAA, 42.0], [DJIEM, 42.0]]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], q[1])))
	for l: Array in [[CHAA, "pijlen"], [DJIEM, "gleuf"]]: uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(l[0], "los", l[1]))
	for l: String in [CHAA, DJIEM]: uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(l + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([BRUGWOORD, BELWOORD]))
	for woord: String in [BRUGWOORD, BERGWOORD, BELWOORD]: for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	for plaatje: Array in [["licht", "brug"], ["licht", "berg"], ["licht", "bel"], ["spul", "snuit/dj_rust"], ["spul", "tas/broodmand"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	uit.append_array(load("res://kern/regie/luiden.gd").klaar([DJIEM]))
	for namen: Array in [["mand_kraakt", "deksel_op", "wind_berg", "bel_dof"], ["kettingen", "letter_chaa", "letter_djiem", "zand_schuift"], ["brug_zakt", "brug_plof", "lantaarn", "krak"], ["touw_trek", "touw_klik", "bel_kort", "bel_lang"], ["echo_kort", "echo_lang", "duif", "duiven_op", "luik_open", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
