# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 33, het derde van verhaal 7. De kamer van de wachter: Zaa, en Jaa zonder lichtjes. Wat er gebeurt staat in docs/VERHAAL-7.md (hoofdstukje 3); de nummers hieronder zijn die van
## de stappen daar. Het speelt in de kamer; het trapgat staat open, en is om te spelen.
## Waar je op let:
## - De reuzenschaduw is van Zafir: hij doet alles wat Zafir doet (_schaduw_mee). Zolang het verhaal op het raam wacht hupt Zafir, en dan hupt de schaduw mee: een kind kan zelf zien van wie hij is.
## - Zafir is geen ding van de plek: een tik op hem komt eerst in _eerst.
## - Eerst roept het kind Dhaal, en pas na de snuiten zegt het Zaa na: het oor krijgt dun en dik nooit vlak na elkaar.
## - Er is genoeg snoep voor iedereen, en het kind deelt uit: een tik op iemand geeft hem een snoepje, een tik op de doos geeft er een aan wie nog niets had (_snoep).

const PLEK := "wachterskamer"
const GAT := "trapgat"
const DHAAL := "dhaal"
const TAA := "taa_dik"
const ZAA := "dhaa_dik"
const AJN := "ajn"
const JAA := "jaa_kaal"
const TROMMEL := "tabl"
const SCHADUW := "dhill"
const BRIL := "naddhaara"
const OP := "alaa"
const SNOEP := "halwaa"
const ZAFIR := "dhaafir"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt. (Zafir zelf ook: _eerst.)
const HET_RAAM := ["tik:raam", "tik:gordijn", "tik:slak"]
const DE_DOOS := ["tik:brillendoos"]
const DE_WACHTER := ["dier:wachter"]
const BABA := ["dier:baba", "tik:kussen"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"raam": [2.4, INF], "doos": [3.0, INF], "bril": [2.2, INF], "baba": [2.2, 7.0], "snoep": [2.0, 6.0], "verder": [3.2, 9.0]}
const RONDJE := [Vector2(196, 150), Vector2(150, 178), Vector2(204, 168)]      ## kunstpixels: zo vliegt Zafir een rondje door het licht
const NAAMBORD_S := 8.0                ## s: nog een tik op Zafir binnen deze tijd, en er staat een bordje naast hem
const SCHADUW_VAK := Rect2(62, 50, 94, 80)      ## kunstpixels: hier valt de schaduw als Zafir op de vensterbank zit
const SCHADUW_VER := [70.0, 140.0]     ## kunstpixels van het raam: van hier tot daar wordt de schaduw vager, en dan is hij weg
const DE_PLANK := Vector2(72, 170)       ## kunstpixels: daar kijkt iedereen naar ...
const DE_DEUR := Vector2(20, 230)        ## ... en aan het eind hiernaar
const OP_LICHTJE := 5.0                ## kunstpixels: zo ver boven het midden van het lichtje zit Zafir

var r: Regie
var _hommel: Sprite2D                  ## Zafir

func speel(regie: Regie) -> void:
	r = regie
	_bril_op(false)
	r.tree_exiting.connect(func() -> void: PratendPortret.figuren["stip"]["portret"] = Stipje.PLAAT)      # haar bolle wangen zijn alleen van hier
	r.plekken = {PLEK: _kamer, GAT: _trapgat}
	r.reis.waar_zin[PLEK] = ""                               # loopt het kind de trap op, dan wijst Stip gewoon de deur aan
	if r.van_voren():
		r.zet("baba", PLEK + "/baba_trommel", {"plaat": "baba@trommel"})
		_zo_is_de_trap()
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("tok", PLEK, "vanzelf", _tok).na("begin"),
		r.taak("zoemt", PLEK, "vanzelf", _zoemt).na("tok"),
		r.taak("raam", PLEK, HET_RAAM, _raam, ["hint_waar_de_zon_is", "hint_bij_de_vensterbank"]).na("zoemt").zegt("wat_is_dat_bij_het_raam"),
		r.taak("dun", PLEK, "vanzelf", _dun).na("raam"),
		r.taak("zaa", PLEK, "vanzelf", _zaa).na("dun"),
		r.taak("thuis", PLEK, "vanzelf", _thuis).na("zaa"),
		r.taak("kast", PLEK, "vanzelf", _kast).na("thuis"),
		r.taak("doos", PLEK, DE_DOOS, _doos, ["hint_kijk_naast_het_bed", "hint_bij_het_haakje"]).na("kast"),
		r.taak("bril", PLEK, DE_WACHTER, _bril, ["hint_kijk_naar_de_wachter", "hint_op_zijn_kop"]).na("doos").zegt("waar_is_hij_dan"),
		r.taak("ajn", PLEK, "vanzelf", _ajn).na("bril"),
		r.taak("op", PLEK, "vanzelf", _op).na("ajn"),
		r.taak("baba", PLEK, BABA, _baba, ["hint_kijk_bij_baba"]).na("op").zegt("baba_waar_zit_jij_op").anders_vanzelf(),
		r.taak("halwaa", PLEK, "vanzelf", _halwaa).na("baba"),
		r.taak("snoep", PLEK, "tik:snoepdoos", _snoep).na("halwaa").anders_vanzelf(),
		r.taak("verder", PLEK, DE_WACHTER, _verder).na("snoep").zegt("wachter_nu_de_laatste_trap").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _kamer() -> void:
	_wie_waar()
	r.opschrift("trommel", TROMMEL, "alles")
	r.opschrift("gordijn", SCHADUW, "alles" if r.is_af("raam") else [])
	r.opschrift("doos", BRIL, "alles" if r.is_af("doos") else [0, 2, 3, 4])
	r.opschrift("plank", OP, "alles" if r.is_af("op") else [0, 1] if r.is_af("ajn") else [])
	if r.is_af("baba"): r.opschrift("snoep", SNOEP, "alles" if r.is_af("halwaa") else [0, 1, 2])
	if _nu("zafirbord") != "": r.opschrift("zafir", ZAFIR, "alles")
	_hommel = null
	if r.is_af("zoemt"): _zet_zafir()
	r.wereld.eerst = _eerst
	_leg_grapjes()
	_lokt()

static func _staat_op(plaat: String, houding := "") -> Dictionary: return {"plaat": plaat, "houding": houding}
## Naast de ballon ziet hij er net zo uit als in de kamer: zijn bril op zijn kop, of op zijn neus. (Vanaf hoofdstukje 34 doet de regie dat.)
func _bril_op(ja: bool) -> void: PratendPortret.figuren["wachter"]["portret"] = "wachter@bril" if ja else "wachter"

## Wie er staat, en waar. Ging het kind weg terwijl er iemand onderweg was, dan staat die nu waar hij hoort.
func _wie_waar() -> void:
	_bril_op(r.is_af("bril"))
	if r.van_voren(): return
	if r.is_af("baba"): r.zet("baba", PLEK + "/baba_sta", _staat_op("baba"))
	else: r.zet("baba", PLEK + "/baba", _staat_op("baba@rand", "zit"))
	if not r.is_af("tok"): r.zet("wachter", PLEK + "/wachter_mand", _staat_op("wachter@mand", "klem"))
	else: r.zet("wachter", PLEK + ("/wachter_baba" if r.is_af("kast") else "/wachter"), _staat_op("wachter@bril" if r.is_af("bril") else "wachter"))
	if r.is_af("snoep_maatje"): _bolle_wangen()

## Stip heeft een snoepje in allebei haar wangen, ook naast de ballon.
func _bolle_wangen() -> void:
	PratendPortret.figuren["stip"]["portret"] = "stip@snoep"
	r.zet("maatje", PLEK + "/maatje", _staat_op("stip@snoep"))

func _nu(ding: String) -> String: return str(r.reis.beelden.get(PLEK + "/" + ding, [""])[0])

## Het trapgat, zoals hoofdstukje 32 het achterliet: het raam is dicht, het luikje ook, en de trommel is mee naar boven. Sabir ook: niemand zag hem gaan.
const TRAP := {"trommel": "niets", "trommelbord": "niets", "raamlijst": "raamlijst#dicht", "raam": "raam#zon", "zonstreep": "zonstreep", "luikbord": "luikbord#weg", "raambord": "raambord#licht", "slak": "slak#weg",
	"zomerdeur": "zomerdeur#open", "luikje": "luikje#dicht"}
func _zo_is_de_trap() -> void: for ding: String in TRAP: r.beeld(GAT + "/" + ding, TRAP[ding], ding == "luikje")

func _trapgat() -> void:
	Torentrap.zet(r, "half")
	r.opschrift("raam", "matar", "alles")
	for ding: String in ["slak", "luikbord"]: r.geen_grapje(ding)
	r.grapjes = {"trapgat": _steeds.bind("trapgat", r.trapgat_vrij), "raambord": _steeds.bind("raambord", r.lees_bord.bind("matar"))}

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"bed": ["je_kunt_in_je_schild_slapen"], "slak": ["sabir"], "trommel": _tok_vrij, "zafirbord": r.lees_bord.bind(ZAFIR)}
	if r.is_af("raam"):
		r.geen_grapje("gordijn")
		r.grapjes["gordijn"] = _gordijn
	if r.is_af("thuis"): r.grapjes["trommel"] = r.druppels_vrij.bind("kamer")
	if r.is_af("tok") and not r.is_af("bril"): r.grapjes["wachter"] = _kriebelt
	if r.is_af("doos"): r.grapjes["brillendoos"] = r.lees_bord.bind(BRIL)
	if r.is_af("op"): r.grapjes["plank"] = _plank
	if r.is_af("snoep"): r.grapjes["snoepdoos"] = _nog_een_snoepje
	for ding: String in STEEDS: if r.grapjes.has(ding): r.grapjes[ding] = _steeds.bind(ding, r.grapjes[ding])

# ------------------------------------------------------------------ waar je op kunt tikken

## Waar niemand iets bij zegt mag het zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer.)
const STEEDS := ["trommel", "zafirbord", "gordijn", "brillendoos", "plank", "snoepdoos"]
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

## Zafir en zijn schaduw zijn geen dingen van de plek: een tik op hen komt eerst hier.
func _eerst(px: Vector2, op_een_ding: bool) -> bool:
	if is_instance_valid(_hommel) and _hommel.visible and not r.les() and _zafir_vlak().has_point(px):
		_hommel.blij()
		r.hoor("hommel_zoemt", -4.0)
		if not r.wachten.getikt("tik", "raam"): _op_zafir()
		return true
	if r._tik_eerst(px, op_een_ding): return true
	if not op_een_ding and _schaduw_is_er() and SCHADUW_VAK.has_point(px) and not r.les():
		_op_schaduw()
		return true
	return false

## Zo groot als je vinger, en niet over Sabir heen.
func _zafir_vlak() -> Rect2:
	var p: Vector2 = _hommel.plek()
	return Rect2(p.x - 22.0, p.y - 31.0, 34.0, 38.0)

## Je tikt op de schaduw, en hij schrikt net zo hard als jij: hij springt op, en Zafir ook.
func _op_schaduw() -> void:
	r._stil = 0.0
	r.hoor("hommel_schaduw", -3.0)
	_hupt()
	for id: String in ["maatje", "speler"]: _doe(id, "schrik", 500)

## Hij zoemt een rondje, en zijn schaduw vliegt mee over de muur. Nog een tik, en er staat een bordje naast hem.
var _tikte_zafir := -INF
var _vliegt := false
func _op_zafir() -> void:
	r._stil = 0.0
	if _vliegt or not _kan_nu(): return
	var nu := Time.get_ticks_msec() / 1000.0
	if nu - _tikte_zafir < NAAMBORD_S:
		_tikte_zafir = -INF
		if _nu("zafirbord") == "":
			Wachterskamer.zafir_bordje(r)
			r.opschrift("zafir", ZAFIR, "alles")
			await r.pauze(0.3)
		if _kan_nu(): await r.lees_bord(ZAFIR)
		return
	_tikte_zafir = nu
	r.tussendoor(["zafir"])
	await _rondje()

func _rondje() -> void:
	if _vliegt or not is_instance_valid(_hommel): return
	_vliegt = true
	var h := _hommel
	r.hoor("hommel_zoemt", -4.0)
	for p: Vector2 in RONDJE + [Wachterskamer.punt(r, "zafir")]:
		await h.vliegt(p, 0.55)
		if not is_instance_valid(h) or not r.op_plek():
			_vliegt = false
			return
	h.zit()
	_vliegt = false

func _tok_vrij() -> void: await Wachterskamer.tok(r, 1)

## Het bord leest zichzelf voor, het gordijn rolt omlaag, en weg is de schaduw. Nog een tik, en alles is er weer.
var _las_gordijn := false
func _gordijn() -> void:
	if Wachterskamer.is_dicht(r) or _las_gordijn:
		await Wachterskamer.gordijn_om(r)
		return
	await r.lees_bord(SCHADUW)
	if not _kan_nu(): return
	_las_gordijn = true
	await Wachterskamer.gordijn(r, true)
	if _kan_nu(): r.tussendoor(["dhill_dat_is_schaduw"])

## Hij krabt aan zijn kop. Zijn bril schuift, en hij merkt niets.
var _krabt := false
func _kriebelt() -> void:
	if _krabt or not _kan_nu(): return
	_krabt = true
	var hij := _dier("wachter")
	hij.houding = "krabt"
	r.tussendoor(["wachter_er_kriebelt_iets"])
	await r.pauze(1.8)
	if is_instance_valid(hij) and hij.houding == "krabt": hij.houding = ""
	_krabt = false

func _plank() -> void:
	await r.lees_bord(OP)
	if _kan_nu() and r.is_af("baba"): r.grapje("snoepdoos")

## Wie wil er nog? Om de beurt.
var _beurt := 0
func _nog_een_snoepje() -> void:
	var wie: String = ["speler", "maatje", "baba", "wachter"][_beurt % 4]
	_beurt += 1
	await _geef_snoep(wie)

# ------------------------------------------------------------------ Zafir en zijn schaduw

func _zet_zafir() -> void:
	if is_instance_valid(_hommel): _hommel.queue_free()
	_hommel = Wachterskamer.zafir(r)
	_vliegt = false
	_schaduw_mee(_hommel)

func _schaduw_is_er() -> bool: return r.op_plek() and _nu("schaduw") == "schaduw"

## De schaduw op de muur doet wat Zafir doet. Hoe verder hij van het raam is, hoe vager; bij de trommel is er geen schaduw meer.
func _schaduw_mee(h: Sprite2D) -> void:
	if Hoofd.rust: return
	var w := r.wereld
	var thuis := Wachterskamer.punt(r, "zafir")
	var hij := [h]
	while true:
		await r.get_tree().process_frame
		if not _hier(w) or not is_instance_valid(hij[0]): return
		var ding: Dictionary = w.ding("schaduw")
		if ding.is_empty() or not _schaduw_is_er(): continue
		var weg: Vector2 = hij[0].position - thuis            # met zijn deinen erbij
		w.schuif_op(ding, weg.limit_length(46.0).round())
		(ding["s"] as CanvasItem).modulate.a = 1.0 - smoothstep(SCHADUW_VER[0], SCHADUW_VER[1], weg.length())

## Zafir hupt even op van de vensterbank, en de schaduw springt mee.
func _hupt() -> void:
	if _vliegt or not is_instance_valid(_hommel) or Hoofd.rust: return
	_vliegt = true
	var h := _hommel
	var thuis := Wachterskamer.punt(r, "zafir")
	await h.vliegt(thuis + Vector2(-10, -15), 0.28)
	if is_instance_valid(h): await h.vliegt(thuis, 0.3)
	if is_instance_valid(h): h.zit()
	_vliegt = false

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
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or is_instance_valid(r.groot) or _vliegt:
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
			"raam":
				r.hoor("hommel_schaduw", -5.0)
				_hupt()
				_doe("maatje", "schrik", 500)
			"doos":
				r.grapje("brillendoos")
				if keer % 2 == 0: _glans("trommel")          # die mag ook: Zaa doet nu mee met de druppels
			"bril": _doe("wachter", "glim", 500)
			"baba": r.grapje("kussen")
			"snoep": r.grapje("snoepdoos")
			"verder":
				_glans(["snoepdoos", "trommel", "gordijn"][keer % 3])
				_doe("wachter", "wijs", 1100)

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

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in r.wereld.dieren():
		var d := _dier(id)
		if d.loopt() or d.houding != "": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Een bord dat het kind leest, met zijn plaatje van licht. Dat blijft hangen tot Stip gezegd heeft wat het is. false = gestopt.
func _lees(woord: String, zin: String) -> bool:
	r._deed[woord] = true                                    # er staat een letter van het kind op
	if await r.lees(woord, false) == "" or r.gestopt: return false
	if is_instance_valid(r.bord): r.bord.toon_plaatje(str(Woorden.woord(woord)["plaatje"]))
	await r.zeg(zin)
	return not r.gestopt

func _op_het_scherm(v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))
## Waar een bord van de plek op het scherm hangt: dat blijft vrij als er een tekenvlak komt.
func _bord_vak(waar: String) -> Rect2:
	if not r.op_plek(): return Rect2()                       # het kind ging net weg
	var b: Dictionary = r.kade["borden"][waar]
	var maat := Vector2(b["breed"], b["hoog"])
	return _op_het_scherm(Rect2(Vector2(b["midden"][0], b["midden"][1]) - maat * 0.5, maat))

# ------------------------------------------------------------------ 1: hij trekt nog

## Baba zet de trommel neer en gaat zitten. Voor het raam komt de mand: de wachter wil eruit, maar de mand wil door.
func _begin() -> void:
	await r.pauze(0.3)
	Wachterskamer.trommel_neer(r)
	r.zet("baba", PLEK + "/baba_trommel", _staat_op("baba"))
	await r.samen([_baba_gaat_zitten, func() -> void:
		await r.pauze(0.7)
		r.kijk_naar("raam")
		await Wachterskamer.mand_komt(r)])
	if r.gestopt: return
	r.zoom("raam")
	await Wachterskamer.mand_trekt(r)
	await _zeg("wachter_nabil_trekt_nog")

func _baba_gaat_zitten() -> void:
	await r.loopt("baba", "baba_sta")
	if r.gestopt: return
	r.hoor("kussen_pof")
	r.zet("baba", PLEK + "/baba", _staat_op("baba@rand", "zit"))

## Het kind maakt de letter van de trommel, en dan mag het erop slaan: tok, tok, tok. Bij de derde staat het touw stil.
func _tok() -> void:
	r.zoom("")
	if not r.is_af("taa"):
		await r.zeg("trommel_jij")
		if r.gestopt: return
		await r.naar_het_vlak()
		if (await r.schrijf(TAA, "los", "pijlen", ["schrijf_de_dikke_taa"])).is_empty(): return
		r.hoor("letter_" + TAA)
		await r.meeroepen(TAA)
		if r.gestopt: return
		await r.vlak.spring(_op_het_scherm(r.wereld.vlak_van("trommel")))
		r.sluit_vlak()
		r.beeld("trommel", "trommel#licht")
		r.hoor("lantaarn")
		r.af("taa")
	r.kijk_naar("trommel")                                   # nu mag het kind erop slaan
	for keer in 3:
		if r.is_af("tok_%d" % keer): continue
		if not await r.lok("tik:trommel", _glans.bind("trommel"), 1.4, 4.0 if keer == 0 else 2.0): return
		await Wachterskamer.tok(r, 1)
		if r.gestopt: return
		r.af("tok_%d" % keer)
		_doe("wachter", "kijk", 500)
	if r.gestopt: return
	await Wachterskamer.mand_zakt(r)
	await r.pauze(0.3)
	await Wachterskamer.rolt_binnen(r)
	if r.gestopt: return
	_kijk_naar("wachter")
	await r.groet("wachter", "sjoekran")

# ------------------------------------------------------------------ 2: de schaduw

## Er zoemt iets, heel laag, en op de muur komt een schaduw zo groot als een kast. Stip zit al achter jouw oren.
func _zoemt() -> void:
	r.kijk_naar_ons()
	r.hoor("hommel_schaduw")
	await r.pauze(0.5)
	if r.gestopt: return
	_zet_zafir()
	Wachterskamer.schaduw(r)
	if not Hoofd.rust and is_instance_valid(_hommel):        # hij komt aanvliegen door het raam, en de schaduw glijdt de muur op
		var h := _hommel
		h.hangt(Wachterskamer.punt(r, "zafir") + Vector2(40, -44))
		r.zoom("schaduw")
		await h.vliegt(Wachterskamer.punt(r, "zafir"), 1.3)
		if is_instance_valid(h): h.zit()
	for id: String in ["speler", "maatje", "wachter"]: _doe(id, "schrik", 700)
	await r.pauze(0.9)
	r.zoom("")
	if r.gestopt: return
	await r.loop("maatje", "stip_raam")                      # achter jouw oren
	_doe("maatje", "schrik", 700)
	r.zeg("wat_is_dat_bij_het_raam")                         # het kind mag al tikken

func _raam() -> void:
	r.zoom("raam")
	if is_instance_valid(_hommel): _hommel.blij(2.0)
	r.hoor("hommel_zoemt")
	await r.pauze(0.8)
	_kijk_naar("maatje")
	await r.zeg("het_is_maar_een_hommel")
	if r.gestopt: return
	r.beeld("gordijn", "gordijn#licht")
	r.opschrift("gordijn", SCHADUW, "alles")
	r.hoor("lantaarn", -6.0)
	r.zoom("")
	_op_je_plek()

## Het kind roept Dhaal de trap af, en een tel later komt zijn dikke broer terug.
func _dun() -> void:
	r.hoor("hommel_zoemt", -4.0)
	await r.zeg(["hij_zoemt_net_als_dhaal", "roep_dhaal_naar_beneden"])
	if await r.roepen(DHAAL, null, [ZAA]) == "": return
	if not await r.trapgat(DHAAL): return

# ------------------------------------------------------------------ 3: Zaa

## Zafir hangt boven de trommel. De trommel wordt de dikke Taa, er landt een lichtje onder Zafir, en dan is het Zaa.
func _zaa() -> void:
	r.zoom("trommel")
	if not is_instance_valid(_hommel): return
	_vliegt = true
	r.hoor("hommel_zoemt")
	await _hommel.vliegt(Wachterskamer.punt(r, "zafir_trommel"), 1.1)
	await _trommel_wordt_zaa()
	if r.gestopt: return
	await r.zeg("een_lichtje_erboven_dhaa_dik")
	if not await r.snuiten(ZAA, {"zinnen": ["tong_tussen_je_tanden"]}): return
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(ZAA)
	if r.gestopt: return
	r.weg_met_figuur()

func _trommel_wordt_zaa() -> void:
	var schuif := func() -> void:                            # hij komt los van de trommel, en het beeld schuift met hem mee: anders valt hij half buiten beeld
		await r.pauze(0.85)
		r.zoom("bed")
	schuif.call()
	await r.verschijn(TAA, "trommel", true)
	if r.gestopt or not is_instance_valid(r.figuur): return
	var was := r.figuur
	var hij := LetterFiguur.maak(ZAA, was.hoog)
	hij.toont = 0
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	for naam: String in ["_t", "_kop", "_mond", "_blik"]: hij.set(naam, was.get(naam))
	hij._straks = 30.0                                       # hij houdt zich stil: alleen het lichtje is nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	var daar := hij.lichtje_plek(0)
	if is_instance_valid(_hommel):
		_hommel._laag = hij.z_index + 2
		_hommel.z_index = _hommel._laag
		_hommel.vliegt(daar - Vector2(0, 12), 0.7)
	await r.zeg("kijk_dit_is_taa_dik")
	await r.klank("klank_" + TAA)
	if r.gestopt or not is_instance_valid(hij): return
	r.hoor("lichtje_vlieg")
	var geland := func() -> void:
		if not is_instance_valid(hij): return
		hij.toont = -1
		Geluid.toon("lichtje_land", 4)
		if is_instance_valid(_hommel):
			_hommel.zit(daar - Vector2(0.0, OP_LICHTJE))
			_hommel.blij()
		if r.op_plek(): r.wereld.deeltjes().strooi("ster", daar, 7, 7.0)
	if Hoofd.rust: geland.call()
	else:
		var lucht := Roepen.Lichtjes.new()
		lucht.z_index = hij.z_index + 1
		r.wereld.toneel().add_child(lucht)
		lucht.stuur(Vector2(22, 150), daar, 0.0, geland)      # door de deur, van heel hoog uit het trapgat
		await r.tot(func() -> bool: return not is_instance_valid(hij) or hij.toont == -1, 3.0)
	await r.pauze(0.4)

func _thuis() -> void:
	r.weg_met_figuur()
	r.zoom("")
	_zet_zafir()                                             # hij zit weer op de vensterbank, en zijn schaduw is terug
	await r.naar_het_vlak()
	if (await r.schrijf(ZAA, "los", "gleuf", [] if _net("zaa") else ["eerst_de_trommel_dan_de_stok"], ["lichtje_een_boven"])).is_empty(): return
	r.hoor("letter_" + ZAA)
	await r.zeg("dhaa_dik_is_thuis")
	await r.meeroepen(ZAA)
	await r.thuis(ZAA)
	if r.gestopt: return
	r.af("thuis")
	_leg_grapjes()
	await r.ruitje_aan(ZAA)

# ------------------------------------------------------------------ 4: de bril

## De wachter staat vlak voor Baba, en zegt netjes dag tegen de kast.
func _kast() -> void:
	r.kijk_naar_ons()
	_rondje()
	await r.loopt("wachter", "wachter_baba")
	if r.gestopt: return
	if _dier("wachter") != null and _dier("baba") != null: _dier("wachter").kijk_naar(_dier("baba").voet())
	_doe("wachter", "wuif", 1000)
	await r.zeg("wachter_dag_kast")
	await _zeg("baba_ik_ben_geen_kast")
	if r.gestopt: return
	r.grapje("brillendoos")
	r.kijk_naar("brillendoos")

func _doos() -> void:
	_op_je_plek()
	r.zoom("doos")
	await r.fluister(BRIL, "brillendoos")
	r.zoom("")
	if not await r.schrijf_bord(BRIL, {"wie": ["er", "kind", "er", "er", "er"], "hulp": "pijlen", "al": 5 if r.is_af("doos_1") else 0, "na": func(i: int) -> void: r.af("doos_%d" % i)}): return
	if not await _lees(BRIL, "naddhaara_dat_is_een_bril"): return
	r.sluit_bord()
	r.opschrift("doos", BRIL, "alles")
	r.beeld("brillendoos", "brillendoos#licht")
	r.praten.fluisteraars.erase("brillendoos")
	r.zoom("doos")
	await r.pauze(0.4)
	await Wachterskamer.doos_open(r)
	await r.pauze(0.4)
	r.zoom("")
	await _zeg("wachter_leeg_al_heel_lang")
	if r.gestopt: return
	r.af("doos")
	_leg_grapjes()
	_doe("wachter", "glim", 600)
	r.zeg("waar_is_hij_dan")                                 # het kind mag al tikken

## Plof. Hij knippert, kijkt naar Baba (geen kast!), en dan naar jou: voor het eerst echt.
func _bril() -> void:
	r.zoom("wachter")
	await r.pauze(0.35)
	var hij := _dier("wachter")
	if hij != null: hij.houding = ""
	Wachterskamer.bril(r)
	_bril_op(true)
	await r.pauze(0.8)
	if r.gestopt: return
	r.grapjes.erase("wachter")
	hij = _dier("wachter")
	if hij != null and _dier("baba") != null:
		hij.kijk_naar(_dier("baba").voet())
		_doe("wachter", "schrik", 600)
		await r.pauze(0.7)
	r.zoom("")
	if r.gestopt: return
	_doe("baba", "wuif", 900)
	await r.pauze(0.7)
	if _dier("wachter") != null: _dier("wachter").kijk_naar(_dier("speler").voet())
	await _zeg("wachter_daar_ben_je")
	_doe("speler", "blij", 900)
	await _zeg("wachter_jij_schreef_dat_bord")               # hier kan een kind ook stoppen

# ------------------------------------------------------------------ 5: op

func _ajn() -> void:
	r.kijk_naar_ons()
	await _zeg("wachter_waar_is_mijn_snoepdoos")
	if r.gestopt: return
	r.zoom("plank")
	r.grapje("plank")
	await r.roep._zoom_klaar()
	await r.zeg("roep_de_eerste_maar_wakker")
	if await r.roepen(AJN, _bord_vak("plank")) == "": return
	await r.wek_op("plank", [0, 1])

## De lichtjes van Jaa gapen, huppen eraf en gaan slapen in het stof. Zonder zegt hij aa.
func _op() -> void:
	r.zoom("plank")
	await r.roep._zoom_klaar()
	if _nu("slaaplichtjes") != "slaaplichtjes": await Wachterskamer.lichtjes(r)
	await r.zeg("dit_is_jaa_lichtjes_slapen")
	await r.klank("klank_" + JAA)
	if r.gestopt: return
	r.zoom("")
	if not await r.schrijf_bord(OP, {"wie": ["er", "er", "kind"], "hulp": "gleuf", "al": 3 if r.is_af("op_2") else 0, "na": func(i: int) -> void: r.af("op_%d" % i), "zinnen": [[], [], ["nu_zegt_hij_aa"]]}): return
	if not await _lees(OP, "alaa_dat_is_op"): return
	r.sluit_bord()
	r.opschrift("plank", OP, "alles")
	r.beeld("plank", "plank#licht")
	r.hoor("lantaarn")
	for id: String in ["speler", "maatje", "wachter"]: if _dier(id) != null: _dier(id).kijk_naar(DE_PLANK)
	await r.pauze(0.8)                                       # iedereen kijkt naar de plank. Er staat niets op
	if r.gestopt: return
	r.af("op")
	_leg_grapjes()
	_kijk_naar("baba")
	r.zeg("baba_waar_zit_jij_op")                            # het kind mag al tikken

func _baba() -> void:
	r.zoom("kussen")
	_doe("baba", "schrik", 500)
	await r.pauze(0.4)
	r.zet("baba", PLEK + "/baba_sta", _staat_op("baba"))
	r.hoor("kussen_pof")
	_doe("baba", "schrik", 700)
	await Wachterskamer.van_het_kussen(r)
	await r.pauze(0.9)                                       # het was een doos
	r.zoom("")
	if r.gestopt: return
	_doe("wachter", "blij", 1200)
	await Wachterskamer.op_de_plank(r)
	r.opschrift("snoep", SNOEP, [0, 1, 2])
	r.beeld(PLEK + "/snoepdoos", "snoepdoos")

# ------------------------------------------------------------------ 6: snoep

func _halwaa() -> void:
	r.kijk_naar("snoepdoos")
	r.zoom("snoep")
	await r.zeg("weer_zo_eentje")
	await r.fluister(SNOEP, "snoepdoos")
	r.zoom("")
	if not await r.schrijf_bord(SNOEP, {"wie": ["er", "er", "er", "kind"], "hulp": "pijlen", "al": 4 if r.is_af("halwaa_3") else 0, "na": func(i: int) -> void: r.af("halwaa_%d" % i)}): return
	if not await _lees(SNOEP, "halwaa_dat_is_snoep"): return
	r.sluit_bord()
	r.praten.fluisteraars.erase("snoepdoos")
	r.opschrift("snoep", SNOEP, "alles")
	r.beeld("snoepdoos", "snoepdoos#licht")
	r.hoor("lantaarn")
	_op_je_plek()

## Het deksel springt open, en het kind deelt uit: een tik op iemand, en die krijgt er een; een tik op de doos, en wie nog niets had krijgt er een. Doet het niets, dan gaat het vanzelf rond.
func _snoep() -> void:
	r.kijk_naar_ons()
	var over: Array = ["speler", "maatje", "wachter", "baba"].filter(func(wie: String) -> bool: return not r.is_af("snoep_" + wie))
	var wil := [""]
	for wie: String in over: r.grapjes[wie] = func() -> void:
		wil[0] = wie
		r.wachten.getikt("tik", "snoepdoos")
	if not over.is_empty(): await _deel_uit(over, over[0])      # de tik waarmee het begon geeft er meteen een
	while not over.is_empty():
		if r.gestopt: return
		wil[0] = ""
		if not await r.lok("tik:snoepdoos", _wie_wil_er.bind(over), 1.5, 3.4): return
		await _deel_uit(over, wil[0] if wil[0] in over else over[0])
	for wie: String in ["speler", "maatje", "wachter", "baba"]: r.grapjes.erase(wie)
	if r.gestopt: return
	r.houding("wachter", "snoept")
	await r.pauze(1.1)                                       # even zegt niemand iets. Alle wangen staan bol
	_kijk_naar("maatje")
	await r.zeg("nu_heb_ik_echt_een_ei")
	if r.gestopt: return
	await r.pauze(0.4)
	r.houding("wachter", "")
	_doe("wachter", "hap", 700)
	r.af("snoep")
	_leg_grapjes()
	await r.pauze(0.5)
	if _dier("wachter") != null: _dier("wachter").kijk_naar(DE_DEUR)
	r.zeg("wachter_nu_de_laatste_trap")                      # het kind mag nog blijven spelen

func _deel_uit(over: Array, wie: String) -> void:
	over.erase(wie)
	await _geef_snoep(wie)
	if not r.gestopt: r.af("snoep_" + wie)

## Wie nog niets heeft wipt op, en kijkt naar jou.
func _wie_wil_er(over: Array) -> void:
	r.grapje("snoepdoos")
	for wie: String in over: _doe(wie, "kijk" if wie == "wachter" else "blij", 700)

func _geef_snoep(wie: String) -> void:
	if not r.op_plek(): return
	await Wachterskamer.snoep(r, [wie])
	if r.gestopt or not r.op_plek(): return
	r.hoor("muis_mmm" if wie == "maatje" else "hap_korst", -6.0)
	match wie:
		"maatje":
			_bolle_wangen()
			_doe("maatje", "kauwt", 1600)
		"wachter": _doe("wachter", "snoept", 1600)
		_: _doe(wie, "hap" if wie == "baba" else "blij", 1100)

func _verder() -> void:
	for id: String in ["speler", "maatje", "baba", "wachter"]: if _dier(id) != null: _dier(id).kijk_naar(DE_DEUR)
	r.hoor("stap_steen_1", -6.0)
	await r.pauze(0.6)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK, GAT], ["baba", "baba@trommel", "baba@rand", "wachter", "wachter@mand", "wachter@bril", "stip@snoep", "zafir"])
	uit.append_array(Roepen.vooruit([DHAAL, AJN], hier, [["trommel", TROMMEL], ["gordijn", SCHADUW], ["doos", BRIL], ["plank", OP], ["snoep", SNOEP]]))
	for l: String in [TAA, ZAA]:
		uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, float(hier["trommel"]["hoog"]))))
		uit.append(func(bij: Control) -> void:
			var v := TekenVlak.new()
			v.size = Regie.maten(bij.size)["vlak"].size.round()
			bij.add_child(v)
			v.vraag(l, "los", "gleuf" if l == ZAA else "pijlen"))
		uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(l + "_los", hoog))
	uit.append_array(load("res://kern/regie/trapgat.gd").klaar())
	for wat: String in ["dun_th", "dik_th"]: uit.append(func(bij: Control) -> void: for i: String in ["rust", "0", "1", "2"]: _plaatje(bij, "spul", "snuit/%s_%s" % [wat, i]))
	uit.append_array(load("res://kern/regie/druppels.gd").klaar("kamer"))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([BRIL, OP, SNOEP]))
	for woord: String in [BRIL, OP, SNOEP]:
		uit.append(func(bij: Control) -> void:
			var b := Bord.new()
			b.size = Regie.maten(bij.size)["bord"]
			bij.add_child(b)
			b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
		uit.append(func(bij: Control) -> void: _plaatje(bij, "licht", str(Woorden.woord(woord)["plaatje"])))
	for namen: Array in [["trommel_neer", "katrol", "trommel_tok", "mand_plof", "schild_rolt"], ["hommel_schaduw", "hommel_zoemt", "lichtje_vlieg", "lichtje_land", "letter_dhaa_dik", "letter_taa_dik"], ["doos_zwaait", "doos_springt", "bril_plof", "gordijn_rolt", "lantaarn"],
			["plank_stof", "lichtjes_gapen", "lichtjes_huppen", "kleed_glijdt", "kussen_pof"], ["snoepdoos_wip", "deksel_op", "snoepje", "muis_mmm", "hap_korst", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit

static func _plaatje(bij: Control, soort: String, naam: String) -> void:
	if not Platen.heeft(soort, naam): return
	var t := TextureRect.new()
	t.texture = Platen.plaat(soort, naam).tex
	bij.add_child(t)
