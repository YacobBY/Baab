# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 27, het tweede van verhaal 6. De ooievaar: Qaaf, en de twee streepjes. Wat er gebeurt staat in docs/VERHAAL-6.md (hoofdstukje 2); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal op de steiger, overdag. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Waar het hier om gaat: Kaaf tikt voor in je mond, en Qaaf helemaal achterin. Dat hoort het kind drie keer vlak na elkaar: bij Stips snuit (en dan zelf heen en weer), in de schelpen, en bij hart of hond.
## Let op: op de boeg mogen Raa en Baa niet allebei goud zijn zolang Qaaf slaapt (grof.txt). Baa springt er dus pas bij als Qaaf er staat.

const PLEK := "steiger"
const QAAF := "qaaf"
const KAAF := "kaaf"
const DIEP := "haa_dik"
const DANK := "sjoekran"
const VOGEL := "laqlaq"
const BOOT := "qaarib"
const HART := "qalb"
const HOND := "kalb"
const ZEIL := "nahnoe_hoenaa"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const ZIJ := "dier:ooievaar"
const DE_BOOT := ["tik:boot", "tik:mast", "tik:zeil"]
const DE_MAND := ["tik:mand", "dier:hond"]
const HET_KAARTJE := ["tik:honingpot", ZIJ]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"vogel": [1.8, 5.0], "nek": [3.2, INF], "honing": [2.4, INF], "kaartje": [1.8, 5.0], "druppels": [2.0, 5.0], "boot": [2.4, 6.0], "mand": [2.4, 6.5], "kist": [2.2, 6.0]}
const KRIEBEL_S := 0.55                ## s: zo lang is een q!
const DRUPPEL := Color(0.55, 0.78, 0.95)

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _steiger}
	if r.van_voren(): r.zet("nabil", PLEK + "/nabil", {"houding": "schrijft"})
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("vogel", PLEK, ZIJ, _vogel, ["hint_kijk_bij_de_boot", "hint_de_grote_witte_vogel"]).na("begin").zegt("een_ooievaar_gaat_het").anders_vanzelf(),
		r.taak("nek", PLEK, ZIJ, _nek, ["hint_kijk_bij_de_boot", "hint_de_grote_witte_vogel"]).na("vogel").zegt("kijk_eens_naar_haar_nek"),
		r.taak("qaaf", PLEK, "vanzelf", _qaaf).na("nek"),
		r.taak("honing", PLEK, ["tas:honingpot"], _honing, ["hint_op_je_tas", "hint_bij_het_kleine_potje"]).na("qaaf").zegt("honing_helpt").anders_vanzelf(),
		r.taak("slok", PLEK, "vanzelf", _slok).na("honing"),
		r.taak("kaartje", PLEK, HET_KAARTJE, _kaartje).na("slok").zegt("qamar_er_mist_iets").anders_vanzelf(),
		r.taak("paal", PLEK, "vanzelf", _paal).na("kaartje"),
		r.taak("druppels", PLEK, ZIJ, _druppels).na("paal").zegt("qamar_ik_heet_qamar").anders_vanzelf(),
		r.taak("boot", PLEK, DE_BOOT, _boot).na("druppels").zegt("nabil_nergens_een_boot").anders_vanzelf(),
		r.taak("plons", PLEK, "vanzelf", _plons).na("boot"),
		r.taak("mand", PLEK, DE_MAND, _mand, ["hint_kijk_bij_de_mand", "hint_letters_naast_het_bordje"]).na("plons").anders_vanzelf(),
		r.taak("zeil", PLEK, "vanzelf", _zeil).na("mand"),
		r.taak("kist", PLEK, "tik:kistdoek", _kist).na("zeil").zegt("nabil_iemand_moet_trekken").anders_vanzelf(),
		r.taak("nog_eens", PLEK, "tik:mand", _nog_eens).na("zeil").hoeft_niet(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _steiger() -> void:
	r.sluit("zeepoort", "wacht_eerst_een_plekje" if not r.is_af("paal") else "nog_niet_klaar")
	var ligt: bool = r.is_af("plons")
	r.opschrift("zeil28" if ligt else "zeil", ZEIL, "alles")
	r.opschrift("boeg28" if ligt else "boeg", BOOT, "alles" if r.is_af("boot") else [1, 2])
	r.opschrift("paal", VOGEL, "alles" if r.is_af("paal") else [0, 2])
	if r.is_af("kaartje") and not r.is_af("paal"): r.opschrift("kaartje", DANK, "alles")
	if r.is_af("paal") and not r.is_af("zeil"): r.opschrift("nest", "oessj", [1])
	r.opschrift("mand", _koos(), "alles" if r.is_af("mand") else [1, 2])
	_leg_grapjes()
	_lokt()

## Wat het kind op de mand schreef. Hoofdstukje 28 leest het ook: Staat.heeft("mand_kalb").
static func _koos() -> String: return HOND if Staat.heeft("mand_kalb") else HART

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"toren": [], "lijst": _likt, "nabil": _likt, "zeil": _lees_het.bind(ZEIL)}
	if r.is_af("paal"):
		for d: String in ["paal", "paalbord"]: r.grapjes[d] = _lees_het.bind(VOGEL)
		r.grapjes["ooievaar"] = _klappert
		r.grapjes["nestkaart"] = ["qamar_dat_is_van_mijn_nest"]
		r.naambord.dier(PLEK + "/ooievaar", "qamar", "")
	else: for d: String in ["paal", "paalbord"]: r.grapjes[d] = _niemand
	if not r.is_af("paal"): r.grapjes["ooievaar"] = _kriebelt
	if r.is_af("boot"): r.grapjes["boot"] = _lees_het.bind(BOOT)
	if r.is_af("plons"): r.grapjes["hond"] = _hondje
	if r.is_af("mand"): r.geen_grapje("mand")
	if r.is_af("qaaf"): r.grapjes["schelpenmand"] = r.schelpen_vrij
	if r.is_af("kaartje"): r.grapjes["toeter"] = _op_de_toeter

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _lees_het(woord: String) -> void:
	r._zei_bij.clear()                                       # het mag zo vaak als het kind wil
	if _kan_nu(): r.lees_bord(woord)

func _niemand() -> void:
	r.brom()
	r.tussendoor(["daar_woont_nog_niemand"])

## Hij likt aan zijn pen, en kijkt je heel ernstig aan. Dan schrijft hij verder.
var _likte := false
func _likt() -> void:
	r._zei_bij.erase("lijst")
	var hij := _dier("nabil")
	if _likte or hij == null or hij.loopt() or hij.houding != "schrijft" or not _kan_nu(): return
	_likte = true
	for wat: Array in [["likt", 0.7], ["ernstig", 1.3]]:
		if not is_instance_valid(hij) or not hij.houding in ["schrijft", "likt"]: break
		hij.houding = wat[0]
		await r.pauze(wat[1])
	if is_instance_valid(hij) and hij.houding in ["likt", "ernstig"]: hij.houding = "schrijft"
	_likte = false

## Tot de honing helpt: q! q!
func _kriebelt() -> void: if _kan_nu(): _kucht(2)

## "Klep-klep-klep!" Nog een tik, en er staat een bordje van licht naast haar: haar naam.
func _klappert() -> void:
	if not _kan_nu(): return
	if r.naambord.tik_op(PLEK + "/ooievaar"):
		await r.tot(func() -> bool: return r.naambord.hangt() or not _kan_nu(), 3.0)
		if not r.naambord.hangt(): return
		var las := [false]                                   # het bordje las zich voor
		r.naambord.bordje.praat.connect(func(ja: bool) -> void: if not ja: las[0] = true)
		await r.tot(func() -> bool: return las[0] or not r.naambord.hangt(), 20.0)
		await r.pauze(0.6)
		if r.naambord.hangt(): r.tussendoor(["dat_betekent_ook_maan"])
	else: _klep()

func _klep(lang := true) -> void:
	r.hoor("klepper_1" if lang else "klepper_kort")
	var zij := _dier("ooievaar")
	if zij == null: return
	var zo: String = {"een_poot": "een_poot_klepper", "zit": "zit_klepper", "": "klepper"}.get(zij.houding, "")
	if zo == "" or not zij.heeft(zo + "A") and not zij.heeft(zo): return
	var was: String = zij.houding
	zij.houding = zo
	await r.pauze(1.0 if lang else 0.5)
	if is_instance_valid(zij) and zij.houding == zo: zij.houding = was

## Het hondje blaft een keer, of het kwispelt.
var _blafte := false
func _hondje() -> void:
	r._zei_bij.erase("hond")
	var hij := _dier("hond")
	if hij == null: return
	_blafte = not _blafte
	if _blafte: r.hoor("hond_blaft")
	hij.houding = "blaft" if _blafte else "zitkwispelt"
	await r.pauze(0.5 if _blafte else 1.4)
	if is_instance_valid(hij) and hij.houding in ["blaft", "zitkwispelt"]: hij.houding = "zit"

func _op_de_toeter() -> void:
	r._zei_bij.erase("toeter")
	if _kan_nu(): r.toeter_vrij()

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
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or r.naambord.hangt():
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match _wacht_op():
			"vogel": r.hoor("klepper_kort", -8.0)
			"nek": if _dier("ooievaar") != null: r.wereld.deeltjes().strooi("ster", _dier("ooievaar").vlak().get_center() - Vector2(0, 18), 5, 12.0)
			"honing": r.paneel.hup("tas/honingpot")
			"kaartje": r.grapje("honingpot")
			"druppels": _schudt(false)
			"boot": r.grapje("boot")
			"mand": r.grapje("mand") if randf() < 0.5 else _hondje()
			"kist": r.grapje("kistdoek")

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

## Een bord dat het kind leest, met zijn plaatje van licht. Dat blijft hangen tot Stip gezegd heeft wat het is. false = gestopt.
func _lees(woord: String, plaatje: String) -> bool:
	if await r.lees(woord, false) == "" or r.gestopt: return false
	if is_instance_valid(r.bord): r.bord.toon_plaatje(plaatje)
	return true

## "q! q!" in haar eigen stem. Is die opname er nog niet, dan zegt Qaaf het voor haar.
func _kucht(keer := 2) -> void:
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt: return
	r._beurt += 1
	var b := r._beurt
	r._spreekt = "qamar_kriebel"
	r.praten.mond(false)
	r.paneel.hoofd.zet("ooievaar@kriebel", "sip")
	r.paneel.zeg_klank("q! q!" if keer > 1 else "q!")
	var zij := _dier("ooievaar")
	var was: String = zij.houding if zij != null else ""
	if zij != null: zij.houding = "kriebel" if zij.heeft("kriebelA") or zij.heeft("kriebel") else "praat"
	var eigen := "ar/qamar_kriebel_%d" % (1 if keer > 1 else 2)
	if ResourceLoader.exists("res://stem/%s.ogg" % eigen): await r._klink(eigen, b)
	else: for i in keer:
		if r.gestopt or b != r._beurt: break
		await r._klink("ar/klank_qaaf", b)
		await r.pauze(0.12)
	if is_instance_valid(zij) and zij.houding in ["kriebel", "praat"]: zij.houding = was if not was in ["kriebel", "praat"] else ""
	if b != r._beurt or r.gestopt: return
	await r.pauze(0.3)
	if b == r._beurt: r._spreekt = ""

## Haar houding in de reis: komt het kind terug, dan staat ze weer zo.
func _zij(waar: String, erbij: Dictionary) -> void: r.zet("ooievaar", PLEK + "/" + waar, erbij)

# ------------------------------------------------------------------ 1: bonk

func _begin() -> void:
	r.hoor("klepper_ver")
	r.kijk_naar("mast")
	await r.pauze(0.9)
	if r.gestopt: return
	await _vliegt_erin()
	Steiger.bonk(r)                                          # de mast trilt nog terwijl ze al omlaag glijdt
	for wie: String in ["speler", "maatje"]: _doe(wie, "schrik", 500)
	await _glijdt_omlaag()
	if r.gestopt: return
	_zij("qamar", {"plaat": "ooievaar@lus", "houding": "duizel"})
	r.hoor("plof", -4.0)
	r.kijk_naar_ons()
	r.zeg("een_ooievaar_gaat_het")                           # het kind mag al tikken

const DAK := Vector2(196, 20)          ## kunstpixels: hier komt ze het beeld in ...
const BONK := Vector2(136, 120)        ## ... hier vliegt ze tegen de mast ...
const NEER := Vector2(34, 266)         ## ... en hier blijft ze zitten

func _vliegt_erin() -> void: await _baan("vliegt", DAK, BONK, 0.85, 14.0)
func _glijdt_omlaag() -> void:
	r.hoor("doek", -4.0)
	await _baan("landt", BONK, NEER, 0.75, 20.0)

## Zij, een eindje door de lucht. Ze is dan nog los beeld: pas als ze zit staat ze op de plek.
func _baan(zo: String, van: Vector2, naar: Vector2, s: float, boog: float) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var beelden := ["%sA" % zo, "%sB" % zo].map(func(n: String) -> String: return "ooievaar/%s/1" % n).filter(func(n: String) -> bool: return Platen.heeft("dieren", n))
	if beelden.is_empty(): beelden = ["ooievaar/%s/1" % zo].filter(func(n: String) -> bool: return Platen.heeft("dieren", n))
	if beelden.is_empty(): return
	var k := Sprite2D.new()
	k.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	k.z_index = 4020
	r.wereld.toneel().add_child(k)
	var begin := Time.get_ticks_msec()
	r.hoor("vleugels", -4.0)
	var zet := func(q: float) -> void:
		var p := Platen.plaat("dieren", beelden[int((Time.get_ticks_msec() - begin) / 170) % beelden.size()])
		k.texture = p.tex
		k.centered = false
		k.position = (van.lerp(naar, q) - Vector2(0.0, sin(q * PI) * boog)).round() + p.schuif
	zet.call(0.0)
	var t := k.create_tween()
	t.tween_method(zet, 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await r.tot(func() -> bool: return not t.is_running(), 2.5)
	if is_instance_valid(k): k.queue_free()

func _vogel() -> void:
	_op_je_plek()
	await _kucht(2)
	await r.zeg("kriebel_in_haar_keel")
	await _zeg(["nabil_wie_aankomt_op_mijn_lijst", "nabil_wat_moet_ik_opschrijven"])
	await _kucht(1)
	if r.gestopt: return
	if _dier("ooievaar") != null: r.houding("ooievaar", "duizel")
	r.zeg("kijk_eens_naar_haar_nek")                         # het kind mag al tikken

# ------------------------------------------------------------------ 2: Qaaf, en waarin hij van Kaaf verschilt

func _haar_nek() -> void:
	r.loop("speler", "speler")
	r.loop("maatje", "stip_qamar")                           # dichterbij: anders steekt er van dichtbij alleen een stukje van haar in beeld
	r.zoom("qamar")
	r.houding("ooievaar", "rust")
	await r.pauze(0.4)
	var licht := func() -> void:
		await r.pauze(0.2)                                   # nu ligt Qaaf over haar heen: zijn lichtjes zijn haar sterretjes, dus die gaan weg
		r.houding("ooievaar", "lus")
	licht.call()
	await r.verschijn(QAAF, "qamar", true)

func _nek() -> void:
	await _haar_nek()
	await r.zeg("hij_heet_qaaf")
	await r.zeg("net_als_kaaf_maar_achterin")
	if r.gestopt: return
	await r.snuit("keel_kaaf", {"meteen": true, "tong": ["dit_is_kaaf_die_tikt_hier"], "klank": "klank_kaaf"})
	await r.snuit("keel_qaaf", {"tong": ["en_qaaf_helemaal_achterin"], "klank": "klank_qaaf", "naast": "keel_kaaf"})
	if r.gestopt: return
	if r.groot is Snuit: await r.groot.heen_en_weer()        # en nu het kind: k, q, k, q
	r.snuit_weg()
	await r.zeg("kop_in_je_nek")
	await r.nazeggen(QAAF)
	if r.gestopt: return
	r.af("nek")
	await _schrijf_qaaf()

# ------------------------------------------------------------------ 3: Qaaf schrijven

## Het kind ging na de snuit weg: Qaaf komt nog eens uit haar nek.
func _qaaf() -> void:
	if r.is_af("qaaf"): return
	await _haar_nek()
	await r.zeg("hij_heet_qaaf")
	await r.klank("klank_qaaf")
	await _schrijf_qaaf()

func _schrijf_qaaf() -> void:
	r.zoom("")
	_op_je_plek()
	await r.naar_het_vlak()
	if (await r.schrijf(QAAF, "los", "gleuf", ["eerst_een_rondje_dan_een_kom"], ["en_twee_lichtjes_erboven"])).is_empty(): return
	r.hoor("letter_" + QAAF)
	await r.zeg("qaaf_is_thuis")
	await r.meeroepen(QAAF)
	_zij("qamar", {"plaat": "ooievaar@kriebel", "houding": ""})      # ze staat weer op: de sterretjes zijn weg, de kriebel niet
	await r.thuis(QAAF)
	if r.gestopt: return
	r.af("qaaf")
	_leg_grapjes()
	r.grapje("schelpenmand")                                 # Kaaf en Qaaf wonen er nu ook in
	await r.pauze(0.3)
	await _kucht(2)
	if r.gestopt: return
	_kijk_naar("maatje")
	r.zeg("honing_helpt")                                    # het kind mag al tikken

# ------------------------------------------------------------------ 4: honing, en dank je

func _honing() -> void:
	_op_je_plek()
	await r.geef("honingpot", Vector2(87, 262))
	if "honingpot" in Staat.tas: Staat.tas.erase("honingpot")
	Steiger.honing(r)
	await r.pauze(0.4)
	r.zoom("honing")
	await r.zeg("warme_adem_wie_kan_dat")
	if not await r.veeg(DIEP, {"beeld": "ruit/honing", "zinnen": ["schrijf_de_diepe_haa_erop"]}): return
	r.zoom("")
	await r.meeroepen(DIEP)
	r.weg_met_figuur()
	await Steiger.plop(r)
	await r.pauze(0.2)

func _slok() -> void:
	r.beeld("honingpot", "niets")                            # het potje zit in haar plaatje
	_zij("qamar_honing", {"plaat": "ooievaar@kriebel", "houding": "honing"})
	r.hoor("slok")
	await r.pauze(1.2)
	r.hoor("slok", -4.0)
	r.houding("ooievaar", "slik")
	await r.pauze(1.3)                                       # even is het stil
	if r.gestopt: return
	_zij("qamar_honing", {"plaat": "ooievaar", "houding": ""})
	Steiger.kaartje(r)
	r.opschrift("kaartje", DANK, "alles", [2])
	await _zeg("qamar_dat_is_beter")
	await _groet("ooievaar", "sjoekran")
	await _zeg(["dat_zegt_nabil_ook_altijd"])
	if r.gestopt: return
	r.kijk_naar("honingpot")
	r.zeg("qamar_er_mist_iets")                              # het kind mag al tikken

## Vier letters, allemaal goud, en boven Raa een leeg plekje. De toeter doet voor wat er hoort.
func _kaartje() -> void:
	_op_je_plek()
	r.zoom("")
	r.toon_bord(DANK, ["goud", "goud", "kaal", "goud"])
	await r.pauze(0.9)
	if r.gestopt: return
	r.sluit_bord()
	r.beeld("toeter", "toeter#0")
	await _toeter_doet_voor()
	if r.gestopt: return
	if not await r.schrijf_bord(DANK, {"wie": ["er", "er", "teken", "er"], "streepje": "gleuf"}): return
	r._deed[DANK] = true
	if not await _lees(DANK, "buiging"): return
	await r.zeg("sjoekran_dat_is_dank_je")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("kaartje")
	r.hoor("lantaarn")
	r.af("kaartje")                                          # hier kan een kind ook stoppen
	_leg_grapjes()

## "ra!" En met twee: "ran!"
func _toeter_doet_voor() -> void:
	var tekens: Tekenkomst = r.bordwerk().tekens()
	var plaats := ["streepje", "anstreepjes"]
	for q: Array in [["streepje", "een_streepje_is_de_a"], ["anstreepjes", "met_twee_streepjes_an"]]:
		r.toeter("raa", false, q[0], plaats)
		var t: Toeter = r.toeter_in_beeld()
		if t == null or r.gestopt: return
		await r.pauze(0.3)
		if not is_instance_valid(t) or r.gestopt: return
		await tekens._zakt_erop([t.vlak.bord], 0, 0.7)
		if q[0] == "streepje": await r.bordwerk()._stoot()
		if not is_instance_valid(t) or r.gestopt: return
		await tekens.zeg_met_licht(q[1], t.vlak.bord, 0, "teken")
		if q[0] != "streepje": await r.bordwerk()._stoot()
		if not is_instance_valid(t) or r.gestopt: return
		await r.pauze(0.25)
	r.toeter_weg()

# ------------------------------------------------------------------ 5: wie is dat?

func _paal() -> void:
	_op_je_plek()
	_doe("nabil", "wijs", 1600)
	await _zeg("nabil_daar_mag_je_zitten")
	if r.gestopt: return
	r.kijk_naar("paalbord")
	await r.fluister(VOGEL, "paalbord")
	_klep(false)                                             # ze klappert het na, precies in de maat. Niet erdoorheen: dan hoort het kind de stem niet
	await r.pauze(0.5)
	if not await r.schrijf_bord(VOGEL, {"wie": ["er", "kind", "er", "tas"], "hulp": "pijlen", "zinnen": [[], [], [], ["de_laatste_heeft_zijn_kom_nog"]]}): return
	r._deed[VOGEL] = true
	if not await _lees(VOGEL, "ooievaar"): return
	await r.zeg("laqlaq_zo_heet_een_ooievaar")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("paal")
	r.beeld("paalbord", "paalbord#licht")
	r.praten.fluisteraars.erase("paalbord")
	r.hoor("lantaarn")
	await _zeg("qamar_zo_klinkt_mijn_snavel")
	await _klep()
	if r.gestopt: return
	Steiger.honing_weg(r)
	_zij("qamar_honing", {"plaat": "ooievaar", "houding": ""})
	r.hoor("vleugels")
	await r.springt("ooievaar", "ooievaar", "qamar_paal")
	r.houding("ooievaar", "een_poot")
	r.beeld("nestkaart", "nestkaart")
	r.opschrift("nest", "oessj", [1])
	if r.gestopt: return
	r.af("paal")
	r.sluit("zeepoort", "nog_niet_klaar")
	_leg_grapjes()
	r.kijk_naar("paal")
	r.zeg("qamar_ik_heet_qamar")                             # het kind mag al tikken

func _druppels() -> void:
	_op_je_plek()
	await _schudt(true)
	await _zeg(["qamar_daar_regent_het", "qamar_boven_op_de_toren"])
	r.grapje("toren")
	await _zeg("de_lamp_is_uit_dus")
	await _zeg("wij_gaan_ook_ga_mee")
	if r.gestopt: return
	r.kijk_naar("boot")
	_kijk_naar("nabil")
	r.zeg("nabil_nergens_een_boot")                          # het kind mag al tikken

## Ze schudt haar veren uit, en er vallen druppels uit.
func _schudt(erg: bool) -> void:
	var zij := _dier("ooievaar")
	if zij == null: return
	r.hoor("druppel_1", -4.0)
	var was: String = zij.houding
	if zij.heeft("schudtA") or zij.heeft("schudt"): zij.houding = "schudt"
	r.wereld.deeltjes().strooi("druppel", zij.vlak().get_center(), 10 if erg else 3, 16.0)
	await r.pauze(0.9 if erg else 0.4)
	if is_instance_valid(zij) and zij.houding == "schudt": zij.houding = was

# ------------------------------------------------------------------ 6: de boot

func _boot() -> void:
	_op_je_plek()
	r.grapje("boot")
	await r.tot(r._vrij, 5.0)                                # Nabil praat eerst uit: van dichtbij staat hij niet meer in beeld
	r.zoom("boot")
	await r.fluister(BOOT, "boot")
	if not await r.schrijf_bord(BOOT, {"wie": ["kind", "er", "er", "tas"], "hulp": "pijlen", "zinnen": [["geeft_hij_een_hand_kom_weg"]]}): return
	r._deed[BOOT] = true
	if not await _lees(BOOT, "bootje"): return
	await r.zeg("qaarib_dat_is_een_boot")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("boeg")
	r.beeld("boot", "boot#blok_licht")
	r.praten.fluisteraars.erase("boot")
	r.hoor("lantaarn")
	r.af("boot")
	_leg_grapjes()

func _plons() -> void:
	r.houding("nabil", "")
	await _zeg("nabil_dan_hoort_hij_in_het_water")
	if r.gestopt: return
	await r.loopt("nabil", "nabil_boot")
	r.houding("nabil", "duwt")
	await r.pauze(0.35)
	await Steiger.glijdt(r, _hondje_rolt)
	for wie: String in ["speler", "maatje"]: _doe(wie, "juich", 700)
	r.houding("nabil", "")
	if r.gestopt: return
	r.af("plons")
	_leg_grapjes()
	r.loopt("nabil", "nabil")
	await _naar_de_mand()

func _hondje_rolt() -> void:
	r.zet("hond", PLEK + "/hond_rolt", {"plaat": "hondje", "houding": "zit"})
	var hij := _dier("hond")
	if hij == null or Hoofd.rust: return
	for i in 8:
		if not is_instance_valid(hij): return
		hij.houding = "rolt%d" % (i % 4)
		await r.pauze(0.1)
	if is_instance_valid(hij): hij.houding = "zitkijk"
	r.hoor("hond_blaft")

func _naar_de_mand() -> void:
	r.houding("hond", "zitkijk")
	r.kijk_naar("mand")
	await r.pauze(0.5)
	if r.gestopt: return
	r.grapje("mand")
	_doe("maatje", "wijs", 1200)

# ------------------------------------------------------------------ 7: hart of hond?

func _mand() -> void:
	_op_je_plek()
	if _dier("nabil") != null and _dier("nabil").houding == "": r.houding("nabil", "schrijft")
	if not await _hart_of_hond(HART): return
	await _zeg("nabil_dan_ben_ik_niet_alleen")

## Luisteren, en dan schrijven wie je wilt. Allebei zijn goed.
func _hart_of_hond(eerst: String) -> bool:
	var ander := HOND if eerst == HART else HART
	var wie := await r.vul_het_gat(eerst, 0, {"ook": {_letter(ander): ander}, "hulp": "hoofd", "zinnen": ["kaaf_of_qaaf"], "kiest": ["schrijf_wie_je_wilt"], "anders": "bord_wacht_op_kaaf_of_qaaf"})
	if wie == "" or r.gestopt: return false
	var werd := HART if wie == QAAF else HOND
	r._deed[werd] = true
	await r.zeg("nu_jij")                                   # anders staat er nog "Stip! Stip!"
	if not await _lees(werd, "hart" if werd == HART else "hond"): return false
	await r.zeg("qalb_dat_is_een_hart" if werd == HART else "kalb_dat_is_een_hond")
	if r.gestopt: return false
	r.sluit_bord()
	Staat.vlag("mand_kalb", werd == HOND)
	if is_instance_valid(r._opschriften.get("mand")): r._opschriften["mand"].queue_free()
	r.opschrift("mand", werd, "alles")
	r.beeld("mand", "mand#licht")
	r.hoor("lantaarn")
	await _blij_hondje(werd)
	return not r.gestopt

static func _letter(woord: String) -> String: return str(Woorden.woord(woord)["letters"][0]["wie"])

## Bij het hart kwispelt zijn hele lijf mee. Bij de hond blaft hij, een keer, en stapt trots in zijn mand.
func _blij_hondje(werd: String) -> void:
	var hij := _dier("hond")
	if hij == null: return
	if werd == HART:
		hij.houding = "kwispelt" if not str(r.reis.dieren.get("hond", {}).get("staplek", "")) == "hond_mand" else "zitkwispelt"
		await r.pauze(1.5)
	else:
		hij.houding = "blaft"
		r.hoor("hond_blaft")
		await r.pauze(0.6)
	if r.gestopt: return
	if str(r.reis.dieren.get("hond", {}).get("staplek", "")) != "hond_mand": await r.springt("hond", "hond", "hond_mand")
	r.houding("hond", "zit")

## Tikt het kind weer op zijn bordje, dan kiest het nog eens, en hoort het de ander.
func _nog_eens() -> void:
	_op_je_plek()
	await _hart_of_hond(HOND if _koos() == HART else HART)

# ------------------------------------------------------------------ 8: geen wind

func _zeil() -> void:
	r.hoor("vleugels")
	r.beeld("nestkaart", "niets")                            # dat zit aan haar poot
	if is_instance_valid(r._opschriften.get("nest")): r._opschriften["nest"].queue_free()
	await r.springt("ooievaar", "ooievaar", "qamar_vooraan")      # ze mag mee. Op haar paal zou ze aan het slot voor de letters staan
	r.houding("ooievaar", "")
	r.kijk_naar("zeil28")
	for wie: String in ["speler", "maatje", "ooievaar"]: if _dier(wie) != null: _dier(wie).kijk_naar(Vector2(126, 118), true)
	await r.pauze(1.4)                                       # het hangt helemaal stil
	if r.gestopt: return
	Steiger.kist_erbij(r)
	_kijk_naar("nabil")
	r.zeg("nabil_iemand_moet_trekken")                       # het kind mag al tikken

func _kist() -> void:
	_op_je_plek()
	await Steiger.rommelt(r)
	r.houding("nabil", "")
	_doe("nabil", "schrik", 900)
	_doe("maatje", "schrik", 500)
	await r.pauze(0.3)
	await r.zeg("nabil_wat_zit_er_in_die_kist")
	await Steiger.rommelt(r)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["nabil", "ooievaar@lus", "ooievaar@kriebel", "ooievaar", "hondje"])
	uit.append_array(Roepen.vooruit([], hier, [["zeil", ZEIL], ["boeg", BOOT], ["paal", VOGEL], ["kaartje", DANK], ["mand", HART]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(QAAF, float(hier["qamar"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(QAAF, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(QAAF + "_los", hoog))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:" + DIEP, "gat:%s:%s" % [HART, HOND]]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["toeter:raa:streepje", DANK, VOGEL, BOOT]))
	uit.append_array(load("res://kern/regie/schelpen.gd").klaar())
	for woord: String in [DANK, VOGEL, BOOT, HART, HOND]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for plaatje: Array in [["licht", "buiging"], ["licht", "ooievaar"], ["licht", "bootje"], ["licht", "hart"], ["licht", "hond"], ["spul", "snuit/keel_kaaf_rust"], ["spul", "snuit/keel_qaaf_rust"], ["spul", "ruit/honing"], ["spul", "tas/honingpot"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	for namen: Array in [["klepper_ver", "klepper_1", "klepper_kort", "vleugels", "mast_bonk"], ["letter_qaaf", "lichtje_land", "blad", "slok", "deksel_op"], ["lantaarn", "boot_glijdt", "mand_om", "plons_groot"], ["hond_blaft", "kist_rommelt", "druppel_1", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
