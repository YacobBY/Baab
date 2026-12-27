# SPDX-License-Identifier: GPL-3.0-or-later
class_name Praten
extends RefCounted
## De andere stemmen naast Stip: Baba, Rana en de anderen praten, groeten in het Arabisch, en een ding of een dier fluistert zijn woord (docs/VERHAAL.md; docs/ONTWERP.md,
## hoofdstuk 7 en 10). Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   await r.zeg(["nabil_kan_niet_weg", "hallo_nabil"])      wie er praat staat in zinnen.json: hij kijkt naar jou, zijn mond gaat, en zijn portret staat naast de ballon
##   await r.groet("nabil", "marhaban")                      in de ballon staat hoe je het zegt, in de kleur van de hokjes, en hij zwaait of buigt
##   await r.groet("rana@weg", "anaa_hoenaa")                je hoort haar, maar weet nog niet wie het is: dan staat er niemand naast de ballon
##   await r.groet("zusjes", "hajjaa")                       Noera zegt het, en Yara doet mee; Rana ook, als ze erbij staat
##   await r.fluister("naar", "fornuis")                     zacht, in stukjes: "naa… r". Daarna zegt het dat nog eens bij elke tik
##   r.laat_praten("baba", func(ja: bool) -> void: ...)      hij staat niet op de plek maar is wel te zien (in zijn raam): zo gaat ook daar zijn mond
## Een groet en een fluistering mogen ook tussen gewone zinnen staan: r.zeg(["groet:nabil:marhaban", "hallo_nabil"]), r.tussendoor(["fluister:naar:fornuis"]).
## Staat een dier niet op de plek, dan is er alleen zijn portret. Heeft het nog geen portret, dan is er alleen de ballon.
## Rana, Noera en Yara lijken op elkaar. Staan ze bij elkaar, dan stapt wie er praat een stukje naar voren en wipt op; is ze klaar, dan staat ze weer op haar plek.

const ZACHT := -8.0                    ## dB: zo zacht fluistert een ding, en zegt een letter iets voor
const STIL_S := 1.5                    ## s: van een groet is nog geen opname; zo lang staat hij in de ballon
const NA_S := 0.45                     ## s: en zo lang nog als hij klonk ...
const TUSSEN_S := 0.4                  ## ... en tussen twee stukjes van een gefluisterd woord
const EERST_S := 1.5                   ## s: zo lang wacht een ding dat fluistert hoogstens tot het klaar is met het grapje van de tik ...
const UITPUF_S := 0.35                 ## ... en dan nog even: het laatste geluidje daarvan klinkt dan nog
const PRAAT_ZO: Array[String] = ["", "achter_om", "leest"]      ## staat hij zo, dan gaat zijn mond als hij praat, en daarna staat hij weer zo
const PRAAT_OOK := "_praat"             ## ... en heeft hij een houding `schrijft_praatA` en `B`, dan gaat zijn mond ook terwijl hij schrijft
const DRIE: Array[String] = ["rana", "noera", "yara"]      ## wie er naar voren stapt als ze bij elkaar staan ...
const NAAR_VOREN := Vector2(3.0, 3.0)  ## ... zo ver (voxels: zes kunstpixels naar je toe) ...
const TERUG_S := 0.5                   ## ... en zoveel tellen nadat ze klaar is staat ze weer op haar plek
## Hoe hij erbij kijkt, en wat hij doet: een houding uit zijn vel, "buig", of "nee".
const GEBAAR := {
	"marhaban": ["blij", "wuif"], "aasif": ["sip", "buig"], "sjoekran": ["blij", "buig"], "jaa_salaam": ["blij", "juich"], "anaa_hoenaa": ["blij", "juich"],
	"jaa_baabaa": ["blij", "wuif"], "hajjaa": ["blij", "juich"], "laa": ["neutraal", "nee"], "anaa_ranaa": ["blij", "juich"],
	"ahlan_wasahlan": ["blij", "buig"], "anaa_noeraa": ["blij", "wuif"], "anaa_jaaraa": ["blij", "juich"],
	"man_hoewa": ["denkt", "kijk"], "hoewa_nabiel": ["blij", "juich"], "man_antoem": ["schrik", "schrik"], "nahnoe_hoenaa": ["blij", "juich"],
	"sabaahoe_l_chajr": ["blij", "wuif"], "toesbihoena_alaa_chajr": ["blij", "wuif"], "wa_antoem_bichajr": ["blij", "wuif"],
	"man_anta": ["denkt", "kijk"], "man_anti": ["denkt", "kijk"], "salaam": ["blij", "wuif"], "anaa_asad": ["blij", "buig"], "anaa_nabiel": ["blij", "buig"],
	"jaa_naas": ["blij", "kraai"], "anaa_diek": ["blij", "kraai"], "tamr": ["blij", "kraai"], "wasamak": ["blij", "kraai"],
	"sabaahoe_n_noer": ["blij", "wuif"], "wa_anta": ["blij", "kijk"], "wa_anti": ["blij", "kijk"],
	"ladhiedh": ["blij", "juich"], "ajna_anaa": ["denkt", "kijk"], "maadhaa": ["blij", "schrik"], "manaara": ["blij", "kijk"],
	"anaa_haaris": ["blij", "buig"], "daw": ["blij", "kijk"], "toesbihoena": ["neutraal", "kijk"], "wa_anta_bichajr": ["blij", "kijk"], "wa_anti_bichajr": ["blij", "kijk"],
}

var r: Regie
var laatste := {}                      ## wie -> wat hij het laatst zei: dat zegt hij nog eens bij een tik
var fluisteraars := {}                 ## ding of dier -> het woord dat het fluistert, of "daar:deurtje" als iets anders het voor hem zegt
var monden := {}                       ## wie -> Callable(ja): zie laat_praten
var _nu := ""                          ## wie er nu praat
var _zelf := -1                        ## in deze beurt van de regie zegt hij het Arabisch zelf (een groet, een fluistering); anders zegt een letter of een bord het
var _gebaart := -1                     ## en in deze zwaait of buigt hij: dan gaat alleen de mond van zijn portret
var _stond := {}                       ## wie -> zijn houding van voor hij begon te praten
var _gedaante := {}                    ## hoe hij er het laatst uitzag: nabil -> "nabil@kaal"
var is_er := Zinnen.is_er              ## een proef doet hier alsof een opname er is
var _wipt: Tween
var _voorop := ""                      ## wie van de drie er nu naar voren staat
var _samen: Array = []                 ## wie er nu samen groeten: ["noera", "yara", "zusjes"]

func _init(regie: Regie) -> void: r = regie

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() and wie != "" else null

# ------------------------------------------------------------------ wie er praat

## Iemand begint aan een zin: de vorige houdt zijn mond, en hij kijkt naar jou. Geeft wiens portret erbij hoort. `samen`: hij zegt het voor hen allemaal.
func begin(wie: String, id: String, samen: Array = []) -> String:
	mond(false)                                          # ook als hij het zelf was: bij een groet blijft iedereen daarna van zijn houding af
	_nu = wie
	_samen = samen
	if wie != _voorop: _voorop = ""                      # praat er een ander, dan gaat wie vooraan stond terug (_stap_naar_voren wacht daarop)
	if wie == "stip": return wie
	laatste[wie] = id
	fluisteraars.erase(wie)                              # hij zegt nu iets anders
	var d := _dier(wie)
	if d != null and not d.loopt() and d.houding in ["", "praat"] and _dier("speler") != null: d.kijk_naar(_dier("speler").voet())
	if wie in DRIE and wie != _voorop and samen.is_empty(): _stap_naar_voren(wie)
	return gedaante(wie)

## Wie van de drie er praat zie je zo: ze komt een stukje naar je toe, met een wipje. Alleen als er nog een bij staat, en als ze zelf gewoon staat.
func _stap_naar_voren(wie: String) -> void:
	var d := _dier(wie)
	if d == null or Hoofd.rust or d.loopt() or d.hoogte > 0.0 or not d.houding in ["", "praat"] or d.offset_lucht != Vector2.ZERO: return
	if DRIE.filter(func(w: String) -> bool: return _dier(w) != null).size() < 2: return
	_voorop = wie
	var thuis: Vector2 = d.voxel
	await _wip_naar(d, thuis + NAAR_VOREN)
	var hij := [d, 0.0]                                  # in een rij: gaat ze intussen weg, dan mag de functie hieronder dat merken
	await r.tot(func() -> bool:
		hij[1] = 0.0 if r._spreekt != "" else hij[1] + r.get_process_delta_time()
		return _voorop != wie or hij[1] > TERUG_S or not is_instance_valid(hij[0]))
	if _voorop == wie: _voorop = ""
	if is_instance_valid(d) and not d.loopt() and d.voxel.distance_to(thuis + NAAR_VOREN) < 0.1: _wip_naar(d, thuis)      # liep ze intussen weg, dan hoeft ze niet terug

func _wip_naar(d: Node2D, waar: Vector2) -> void:
	var van: Vector2 = d.voxel
	var t := d.create_tween()
	t.tween_method(func(q: float) -> void:
		if d.loopt(): return
		d.zet_neer(van.lerp(waar, q))
		if d.houding in ["", "praat"]: d.offset_lucht = Vector2(0.0, -4.0 * sin(q * PI)), 0.0, 1.0, 0.18)
	await r.tot(func() -> bool: return not t.is_running(), 0.6)      # gaat ze weg, dan houdt haar tween ook op

## Nabil met of zonder pet: zoals hij op de plek staat, of anders zoals hij er het laatst stond. Heeft hij iets vast (nabil@kruk), dan is het zijn gewone portret.
func gedaante(wie: String) -> String:
	var d := _dier(wie)
	if d != null: _gedaante[wie] = d.plaat if PratendPortret.figuren.has(d.plaat) else wie
	return _gedaante.get(wie, wie)

## Beweegt bij deze opname de mond van wie er praat? Een letter of een leeswoord in zijn zin zegt de Arabische stem, dus dan niet.
func eigen(id: String) -> bool: return id.begins_with("nl/") or _zelf == r._beurt

## De mond van het dier op de plek. Staat het met zijn rug naar ons, dan kijkt het om zolang het praat. Doet het iets anders (het zit, het wijst), dan blijft het zo, en
## wipt het alleen een beetje.
func mond(ja: bool) -> void:
	for wie: String in (_samen if not _samen.is_empty() else [_nu]): if monden.has(wie) and monden[wie].is_valid(): monden[wie].call(ja)
	var d: Node2D = _dier(_nu) if ja else r.wereld.dier(_nu) if is_instance_valid(r.wereld) else null      # dicht mag altijd: ook als er net iets afgebroken wordt (r.gestopt)
	if d == null or _gebaart == r._beurt: return
	if ja and d.houding in PRAAT_ZO:
		_stond[_nu] = d.houding
		d.houding = "praat"
	elif ja and d.heeft(d.houding + PRAAT_OOK + "A"):    # wie dat kan praat ook terwijl hij wijst of schrijft (de leeuw)
		_stond[_nu] = d.houding
		d.houding += PRAAT_OOK
	elif not ja and (d.houding == "praat" or d.houding.ends_with(PRAAT_OOK)):
		d.houding = _stond.get(_nu, "")
		_stond.erase(_nu)
	if _wipt != null: _wipt.kill()
	_wipt = null
	d.offset_lucht = d.hangt
	if not ja or d.houding == "praat" or d.houding.ends_with(PRAAT_OOK) or not d.mag_wippen() or d.loopt() or Hoofd.rust: return
	_wipt = d.create_tween().set_loops()
	for y: float in [-1.0, 0.0]:
		_wipt.tween_property(d, "offset_lucht", d.hangt + Vector2(0.0, y), 0.02)
		_wipt.tween_interval(0.14)

## Wat er klonk is afgekapt: elke mond gaat dicht.
func zwijg() -> void:
	mond(false)
	if is_instance_valid(r.paneel): r.paneel.hoofd.praat = false
	if is_instance_valid(r.figuur): r.figuur.praat = false

## De letters en het bord praten in de ballon van Stip, en zij is het die luistert: dan staat haar kop ernaast, ook als er net een ander praatte.
func kop_van_stip() -> void:
	begin("stip", "")
	if r.paneel.hoofd.wie != "stip": r.paneel.hoofd.zet("stip")

## Het kind mag roepen of lezen. Zolang dat duurt staat in de ballon wat er van hem gevraagd werd: zei er na die vraag nog iemand iets (het kind tikte op Nabil, of op de toren), dan komt ze terug
## zodra die uit is. Zei een letter net zijn naam voor, dan staat die er nog. Is het oor open, dan staat de kop van Stip ernaast, ook als een ander het vroeg ("Roep jij ze?").
func vraag_weer(oor_open: bool) -> void:
	if r.paneel.toont_klank() or r.paneel._gezegd == r.gevraagd: return
	if r.gevraagd.is_empty(): r.paneel.stil()
	else: r.paneel.zeg(r.gevraagd[0], r.gevraagd[1], r.gevraagd[2])
	if oor_open: kop_van_stip()

# ------------------------------------------------------------------ groeten en fluisteren

## Wat geen gewone zin is: "groet:<wie>:<groet>" of "fluister:<woord>:<wie of wat>".
func spreek(id: String) -> void:
	r._beurt += 1
	var b := r._beurt
	r._spreekt = id
	if id.begins_with("groet:"): await _groet(id.get_slice(":", 1), id.get_slice(":", 2), id, b)
	else: await _fluister(id.get_slice(":", 1), id.get_slice(":", 2), b)
	if b == r._beurt and not r.gestopt: r._spreekt = ""

func _groet(wie: String, welke: String, id: String, b: int) -> void:
	var g := Woorden.groet(welke)
	if g.is_empty(): return push_error("Praten: de groet '%s' staat niet in GROETEN.md" % welke)
	var allen: Array = [wie] if not Reis.SAMEN.has(wie) else Reis.SAMEN[wie] + (["rana"] if _dier("rana") != null else [])
	r.paneel.hoofd.zet(begin(allen[0], id, allen + [wie] if allen.size() > 1 else []), GEBAAR.get(welke, ["blij", ""])[0])
	if allen.size() > 1: for q: String in allen: laatste[q] = id
	r.paneel.zeg_klank(g["latijn"])
	var d := _dier(allen[0])
	var las: bool = d != null and d.houding == "leest"
	if las: d.houding = "achter_om"                          # met zijn rug naar ons: dan kijkt hij om
	if d == null or d.houding != "achter_om": _gebaart = b
	for q: String in allen: _gebaar(q, GEBAAR.get(welke, ["", "wuif"])[1])
	var klinkt := opname(welke, wie)
	if klinkt != "":
		_zelf = b
		await r._klink(klinkt, b)
	await r.tot(func() -> bool: return b != r._beurt, NA_S if klinkt != "" else STIL_S)
	if b == r._beurt: _gebaart = -1
	if las and is_instance_valid(d) and d.houding == "achter_om": d.houding = "leest"

## De opname van een groet; een eigen stem van dit dier gaat voor, en hoe hij er nu bij zit nog eerder: rana@vol zegt groet_anaa_hoenaa_vol_rana, met haar mond vol dadels.
## "" = er is er nog geen: dan staat hij alleen in de ballon.
func opname(welke: String, wie: String) -> String:
	var zelf := wie.get_slice("@", 0)
	for id: String in (["ar/groet_%s_%s_%s" % [welke, wie.get_slice("@", 1), zelf]] if "@" in wie else []) + ["ar/groet_%s_%s" % [welke, zelf]] + (["ar/groet_%s_zusjes" % welke] if zelf in Reis.SAMEN["zusjes"] else []) + ["ar/groet_" + welke]: if is_er.call(id): return id
	return ""

func _gebaar(wie: String, wat: String) -> void:
	var d := _dier(wie)
	if d == null or d.loopt() or wat == "": return
	if not d.houding in ["", "praat"]: d.opdracht("buig", true)      # op zijn kruk, of met zijn rug naar ons: een knikje
	elif wat == "buig": d.opdracht("buig")
	elif wat == "nee": _schud(d)
	else: d.doe(wat, 1100)

## Nee: zijn kop gaat heen en weer.
func _schud(d: Node2D) -> void:
	var was: int = d.kijkt
	for i in 4:
		d.draai([3, 0][i % 2] if was in [0, 1] else [0, 3][i % 2])
		await r.pauze(0.15)
		if not is_instance_valid(d): return
	d.draai(was)

func _fluister(woord: String, wie: String, b: int) -> void:
	var w := Woorden.woord(woord)
	if not w.get("leesbaar", false): return push_error("Praten: '%s' is geen leeswoord" % woord)
	_zelf = b
	var ding: Dictionary = r.wereld.ding(wie) if r.op_plek() else {}
	if ding.get("bezig", false):                             # het fornuis puft als je het aantikt: daar doorheen is fluisteren niet te horen
		await r.tot(func() -> bool: return not ding["bezig"] or b != r._beurt, EERST_S)
		await r.pauze(UITPUF_S)
	if r.gestopt or b != r._beurt: return
	_wie_fluistert(wie)                                      # nu pas: anders staat het fornuis naast wat Baba net zei
	var hier := ""
	for k: int in w["hokjes"].size():
		var laatst: bool = k == w["hokjes"].size() - 1
		hier += str(w["hokjes"][k]["tekst"]) + ("" if laatst else "…")
		r.paneel.zeg_klank(hier)
		_wip(wie)
		await r._klink("ar/" + str(w["hokjes"][k]["klank"]), b, ZACHT)
		if r.gestopt or b != r._beurt: return
		await r.pauze(NA_S if laatst else TUSSEN_S)
		if r.gestopt or b != r._beurt: return
		hier += " "

## Een dier staat met zijn kop naast de ballon, en een ding staat er zelf. Is er niets te zien (een leeg bord van dichtbij), dan alleen de ballon.
func _wie_fluistert(wat: String) -> void:
	if wat != _nu: mond(false)
	_nu = wat
	if PratendPortret.figuren.has(wat): return r.paneel.hoofd.zet(gedaante(wat))
	var d: Dictionary = r.wereld.ding(wat) if r.op_plek() else {}
	r.paneel.hoofd.zet_ding(r.wereld.plaat_van(d, str(d.get("naam", d["g"]["plaat"]))) if not d.is_empty() else null)

## Een ding wipt bij elk stukje een beetje op, en glinstert.
func _wip(wat: String) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var w := r.wereld
	var d: Dictionary = w.ding(wat)
	if d.is_empty() or d["bezig"]: return
	var vak: Rect2 = w.vlak_van(wat)
	for i in 3: w.deeltjes().glans((vak.position + vak.size * Vector2(randf_range(0.2, 0.8), randf_range(0.1, 0.6))).round(), i * 0.08)
	w.create_tween().tween_method(func(q: float) -> void: if not d["bezig"]: w.schuif_op(d, Vector2(0.0, -roundf(2.0 * sin(q * PI)))), 0.0, 1.0, 0.34)

# ------------------------------------------------------------------ er wordt op iemand getikt

## Fluistert dit ding of dier zijn woord, dan doet het dat bij elke tik nog eens; alleen niet als het kind net mag roepen. true = gedaan.
func fluister_weer(wat: String) -> bool:
	if not fluisteraars.has(wat) or r._wacht["soort"] in ["roep", "zelf"]: return false
	r.tussendoor(["fluister:" + (str(fluisteraars[wat]) if ":" in str(fluisteraars[wat]) else "%s:%s" % [fluisteraars[wat], wat])])
	return true

## Een dier zegt zijn laatste zin nog eens. Midden in de les, of als het verhaal zelf op deze tik wacht, zegt het niets.
func getikt(wie: String) -> void:
	if wie == "speler" or r._wacht["soort"] == "tik" and str(r._wacht["wat"]) == wie or fluister_weer(wie): return
	if laatste.has(wie) and not r.les() and not r._wacht["soort"] in ["roep", "zelf", "schrijf"]: r.tussendoor([laatste[wie]])
