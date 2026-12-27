# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 28, het derde van verhaal 6. Het touw: Ajn. Wat er gebeurt staat in docs/VERHAAL-6.md (hoofdstukje 3); de nummers hieronder zijn die van de stappen daar.
## Eerst op de steiger, en dan op zee: het verhaal brengt het kind daar zelf heen, en terug kan niet. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## De sleep wacht nooit op een bel: stuurt het kind niet, dan zwemt de walvis zelf. Daarna vaart het door zo lang het wil.
## Let op: zonder lichtje is het habl (touw), met het lichtje in zijn buik djabal (berg). Met het lichtje erboven is het geen woord: Chaa komt alleen kijken (Woorden, grof.txt).

const STEIGER := "steiger"
const ZEE := "zee"
const HAA := "haa_dik"
const DJIEM := "djiem"
const LAAM := "laam"
const AJN := "ajn"
const BERG := "djabal"
const TOUW := "habl"
const OPEN := "fataha"
const OOG := "ajn_oog"
const MET := "ma_a"
const SLEUTEL := "miftaah"
const WALVIS := "hoet"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const HET_TOUW := ["tik:touw", "dier:walvis"]
const DE_HAVEN := ["tik:haven", "dier:speler", "dier:maatje"]
const DE_BOOT := ["tik:boot", "tik:mast", "tik:zeil"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"kist": [2.4, 5.5], "luister": [2.2, 5.0], "sleutel": [2.0, 5.0], "touw": [2.2, 5.0], "boot": [2.2, 5.0], "zwaai": [1.8, 5.0], "oog": [3.4, INF], "bordje": [2.4, 7.0], "spelen": [2.2, 6.0]}
const TWEE_KEER := 2                   ## zo vaak mag Djiem in het gat; daarna springt de diepe Haa van je tas en gaat ernaast staan
const HINT_S := [9.0, 18.0]            ## s stil bij het gat: dan de eerste hint, en dan de tweede
const VEST := {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"}
const DOBBERT := [Vector2(34, 298), Vector2(96, 302), Vector2(64, 300)]      ## kunstpixels van de zee: hier komen er even bellen boven, na de sleep
const SCHADUW := Color(0.09, 0.2, 0.34, 0.34)

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {STEIGER: _steiger, ZEE: _zee}
	r.reis.waar_zin[ZEE] = ""                                # het verhaal brengt het kind er zelf heen
	r.sluit("zeepoort", "nog_niet_klaar")
	if r.van_voren():
		for id: String in Reis.SPELERS: r.zet(id, "%s/%s28" % [STEIGER, id], {"plaat": Reis.SPELERS[id]})
		r.zet("nabil", STEIGER + "/nabil28", {"houding": "bang"})
		r.zet("ooievaar", STEIGER + "/qamar_paal", {"houding": "een_poot"})
		r.zet("hond", STEIGER + "/hond_mand28", {"plaat": "hondje", "houding": "slaapt"})
	await r.begin(STEIGER)
	await r.taken([
		r.taak("begin", STEIGER, "vanzelf", _begin),
		r.taak("kist", STEIGER, "tik:kist", _kist).na("begin").zegt("nabil_lees_het_maar_zachtjes").anders_vanzelf(),
		r.taak("letters", STEIGER, "vanzelf", _letters).na("kist"),
		r.taak("berg", STEIGER, "vanzelf", _berg).na("letters"),
		r.taak("luister", STEIGER, "tik:kist", _luister).na("berg").zegt("de_kist_zegt_iets_anders").anders_vanzelf(),
		r.taak("haa", STEIGER, "vanzelf", _haa).na("luister"),
		r.taak("habl", STEIGER, "vanzelf", _habl).na("haa"),
		r.taak("sleutel", STEIGER, "tik:sleutel", _sleutel).na("habl").anders_vanzelf(),
		r.taak("fataha", STEIGER, "vanzelf", _fataha).na("sleutel"),
		r.taak("touw", STEIGER, "tik:touw", _touw).na("fataha").anders_vanzelf(),
		r.taak("boot", STEIGER, DE_BOOT, _boot).na("touw").anders_vanzelf(),
		r.taak("zwaai", ZEE, DE_HAVEN, _zwaai).na("boot").brengt().anders_vanzelf(),
		r.taak("bult", ZEE, "vanzelf", _bult).na("zwaai"),
		r.taak("oog", ZEE, "dier:walvis", _oog, ["hint_kijk_naast_de_boot", "hint_de_grote_blauwe_bult"]).na("bult").zegt("een_oog_er_kijkt_iemand"),
		r.taak("ajn", ZEE, "vanzelf", _ajn).na("oog"),
		r.taak("woord", ZEE, "vanzelf", _woord).na("ajn"),
		r.taak("slap", ZEE, "vanzelf", _slap).na("woord"),
		r.taak("bordje", ZEE, HET_TOUW, _bordje, ["hint_kijk_naar_het_touw", "hint_het_bordje_eraan"]).na("slap").zegt("dan_zetten_wij_met_erop").anders_vanzelf(),
		r.taak("met", ZEE, "vanzelf", _met).na("bordje"),
		r.taak("sleep", ZEE, "vanzelf", _sleep).na("met"),
		r.taak("spelen", ZEE, "tik:torenvoet", _naar_het_grijs).na("sleep").anders_vanzelf(),
		r.taak("grijs", ZEE, "vanzelf", _grijs).na("spelen"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _steiger() -> void:
	_jullie()
	if r.van_voren(): Steiger.dag_van_het_touw(r)
	Steiger.borden28(r, _in_de_mand())
	if r.is_af("haa"): r.opschrift("kist", TOUW, "alles")
	else: r.opschrift("kist", BERG, "alles" if r.is_af("letters") else [0] if r.is_af("djiem") else [])
	if not r.is_af("letters"): _lichtjes_op_de_kist()
	if r.is_af("fataha"): r.opschrift("pet", OPEN, "alles")
	if r.is_af("berg") and not r.is_af("habl"): r.praten.fluisteraars["kist"] = TOUW
	_leg_grapjes()
	_lokt()

func _zee() -> void:
	_jullie()
	Zee.open_zee(r)
	r.opschrift("zeil", "nahnoe_hoenaa", "alles")
	if r.is_af("woord"): r.opschrift("oog", OOG, "alles")
	if r.is_af("met"): r.opschrift("touw", MET, "alles")
	elif r.is_af("slap"): r.opschrift("touw", MET, [0])
	if r.is_af("met"): Zee.vaart(r)
	if r.is_af("bordje") and not r.is_af("met"): r.praten.fluisteraars["touw"] = MET
	_leg_grapjes()
	_lokt()

## Jij en Stip staan waar het verhaal ze liet, en houden hun zwemvest aan. (De plek zet ze anders op haar eigen begin, zoals ze altijd zijn.)
func _jullie() -> void: for id: String in Reis.SPELERS: if r.reis.dieren.get(id, {}).get("plek", "") == r.reis.plek: r.wereld.zet_dier(r.reis._dier(id))

## Een letter die slaapt heeft geen lichtje. Hier wel: zonder is de eerste niet Djiem, maar de diepe Haa, en dan kan een kind hem niet roepen.
var _op_de_kist := {}
func _lichtjes_op_de_kist() -> void:
	_op_de_kist = {}
	var o: Opschrift = r._opschriften["kist"]
	for i in 2: if not o.is_wakker(i): _op_de_kist[i] = _lichtje(o.lichtjes(i)[0], Opschrift.stip(int(o._hoe()["maat"])))

func _lichtje(p: Vector2, n: int) -> Node2D:
	var hij := Node2D.new()
	hij.z_index = 3001
	hij.position = (p - Vector2(n - 1, n - 1) * 0.5).floor()
	for q: Array in [[Rect2(-1, 0, n + 2, n), Schrift.STIJL["goud"]["rand"]], [Rect2(0, -1, n, n + 2), Schrift.STIJL["goud"]["rand"]], [Rect2(0, 0, n, n), Schrift.LICHT]]:
		var c := ColorRect.new()
		c.position = q[0].position
		c.size = q[0].size
		c.color = q[1]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hij.add_child(c)
	r.wereld.toneel().add_child(hij)
	return hij

func _wip_lichtje(i: int) -> void:
	var hij: Variant = _op_de_kist.get(i)
	if not is_instance_valid(hij) or Hoofd.rust: return
	var y: float = hij.position.y
	var t: Tween = hij.create_tween()
	for d: float in [-3.0, 0.0, -2.0, 0.0]: t.tween_property(hij, "position:y", y + d, 0.12)

func _lichtje_weg(i: int) -> void:
	if is_instance_valid(_op_de_kist.get(i)): _op_de_kist[i].queue_free()
	_op_de_kist.erase(i)

## In hoofdstukje 27 schreef het kind zelf wie er in de mand ligt: een hart, of een hond.
func _in_de_mand() -> String: return "kalb" if Staat.heeft("mand_kalb") else "qalb"

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	if r.reis.plek == ZEE:
		r.grapjes = {}
		if r.is_af("oog"): r.grapjes["walvis"] = _knipoogt
		if r.is_af("woord"): r.grapjes["oogbord"] = r.lees_bord.bind(OOG)
		if r.is_af("met"): r.grapjes["touw"] = _rukje
		if r.is_af("sleep"): for ding: String in ["water", "zee"]: r.grapjes[ding] = _vrij.bind(ding)
	else:
		r.grapjes = {"sleutel": _sleutel_zegt, "zeil": r.lees_bord.bind("nahnoe_hoenaa"), "mand28": r.lees_bord.bind(_in_de_mand()), "paalbord": r.lees_bord.bind("laqlaq")}
		r.grapjes["hond"] = _blaft
		if not r.is_af("berg"): r.grapjes["kist"] = ["nabil_achter_de_lijn_blijven"]
		elif r.is_af("habl"): r.grapjes["kist"] = r.lees_bord.bind(TOUW)
		if r.is_af("fataha"): r.grapjes["petkaart"] = _pet_zegt
	r.grapjes["ooievaar"] = _klep
	for d: String in r.grapjes: if d in STEEDS: r.grapjes[d] = _steeds.bind(d, r.grapjes[d])

# ------------------------------------------------------------------ waar je op kunt tikken

## Waar niemand iets bij zegt mag het zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer.)
const STEEDS := ["sleutel", "zeil", "mand28", "paalbord", "petkaart", "touw", "oogbord", "ooievaar"]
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

## Hij rinkelt, en zijn bordje leest zichzelf voor.
func _sleutel_zegt() -> void:
	await r.lees_bord(SLEUTEL)
	if _kan_nu(): r.tussendoor(["miftaah_dat_is_een_sleutel"])

## "fataha!" En Nabil staat iets rechter.
func _pet_zegt() -> void:
	r.houding("nabil", "trots")
	await r.lees_bord(OPEN)

## Het hondje slaapt in zijn mand. Een blaf, en het slaapt weer verder.
func _blaft() -> void:
	var hij := _dier("hond")
	if hij == null or hij.houding != "slaapt": return
	hij.houding = "blaft"
	r.hoor("hond_blaft")
	await r.pauze(0.9)
	if is_instance_valid(hij) and hij.houding == "blaft": hij.houding = "slaapt"

## Haar kop in haar nek, en klepperen maar.
func _klep() -> void:
	r.hoor("klepper_kort")
	var zij := _dier("ooievaar")
	if zij == null or Hoofd.rust: return
	var was: String = zij.houding
	zij.houding = "een_poot_klepper" if was == "een_poot" else "klepper"
	await r.pauze(1.0)
	if is_instance_valid(zij) and zij.houding.ends_with("klepper"): zij.houding = was

## Het oog knipoogt. Nog een tik binnen acht tellen, en er staat een bordje van licht: hoet.
var _knipoog_ms := -INF
var _knipt := false
func _knipoogt() -> void:
	if _knipt or not _kan_nu(): return
	_knipt = true
	var nog_eens := Time.get_ticks_msec() - _knipoog_ms < 8000.0
	_knipoog_ms = Time.get_ticks_msec() if not nog_eens else -INF
	await _knipoog()
	if nog_eens and _kan_nu():
		await r.lees_bord(WALVIS)
		if _kan_nu(): r.tussendoor(["hoet_dat_is_een_walvis"])
	_knipt = false

func _knipoog(ms := 520) -> void:
	var hij := _dier("walvis")
	if hij == null: return
	var was: String = hij.houding
	if was in ["touw", "trekt"]: _doe("walvis", "blij", ms)    # met het touw in zijn mond kan hij zijn oog niet dichtknijpen
	else: hij.houding = "knipoog"
	r.hoor("water_tik", -8.0)
	await r.pauze(ms / 1000.0)
	if is_instance_valid(hij) and hij.houding == "knipoog": hij.houding = was

## "ma'a", en de walvis geeft een klein rukje.
func _rukje() -> void:
	r.hoor("touw_strak", -4.0)
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 350)
	await r.lees_bord(MET)

## Zomaar sturen, zo lang als het kind wil.
func _vrij(ding: String) -> void:
	r._zei_bij.erase(ding)
	if not _kan_nu(): return
	_bellen_weg()
	await r.sleep_vrij()
	r._stil = 0.0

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
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null:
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
			"kist", "luister": r.grapje("kist")
			"sleutel": r.grapje("sleutel")
			"touw": r.grapje("touw")
			"boot": r.grapje("boot")
			"zwaai": _doe("maatje", "wuif", 1300)
			"oog": _knipoog()
			"bordje": r.grapje("touw")
			"spelen": _bel_op(keer)

## Er komt een bel boven, met een plop: tik je op het water, dan mag je weer sturen.
var _bellen: Array = []
func _bel_op(nr: int) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var s := Sprite2D.new()
	s.texture = load("res://ui/sleepbeeld.gd").bel()
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = 3005
	var p: Vector2 = DOBBERT[nr % DOBBERT.size()]
	s.position = p + Vector2(0, 8)
	s.scale = Vector2.ZERO
	r.wereld.toneel().add_child(s)
	_bellen.append(s)
	r.hoor("bel_plop", -6.0)
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(s, "position", p, 0.3)
	t.tween_method(func(q: float) -> void: s.position = (p + Vector2(0.0, sin(q * TAU) * 2.0)).round(), 0.0, 2.0, 3.4)
	t.tween_property(s, "modulate:a", 0.0, 0.2)
	t.tween_callback(s.queue_free)

func _bellen_weg() -> void:
	for s: Variant in _bellen: if is_instance_valid(s): s.queue_free()
	_bellen.clear()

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

## Jij en Stip staan achter de lijn van krijt.
func _achter_de_lijn() -> void: for q: Array in [["speler", "speler28"], ["maatje", "maatje28"]]: if _dier(q[0]) != null: r.loop(q[0], q[1])

static func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

## Een bord dat het kind leest, met zijn plaatje van licht. Dat blijft hangen tot Stip gezegd heeft wat het is. false = gestopt.
func _lees(woord: String, zin: String) -> bool:
	if await r.lees(woord, false) == "" or r.gestopt: return false
	if is_instance_valid(r.bord): r.bord.toon_plaatje(str(Woorden.woord(woord)["plaatje"]))
	await r.zeg(zin)
	return not r.gestopt

## Waar een bord van de plek op het scherm hangt: dat blijft vrij als er een tekenvlak komt.
func _bord_vak(waar: String) -> Rect2:
	if not r.op_plek(): return Rect2()                       # het kind ging net weg
	var b: Dictionary = r.kade["borden"][waar]
	var maat := Vector2(b["breed"], b["hoog"])
	return Rect2(r.wereld.op_scherm(Vector2(b["midden"][0], b["midden"][1]) - maat * 0.5), maat * r.wereld.maat())

func _haal_opschrift_weg(waar: String) -> void:
	var o: Variant = r._opschriften.get(waar)
	if is_instance_valid(o): o.queue_free()
	r._opschriften.erase(waar)

# ------------------------------------------------------------------ 1: er staat berg op

func _begin() -> void:
	await r.pauze(0.3)
	await Steiger.rommelt(r)
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 400)
	r.zeg("nabil_iets_heel_groots")                          # het kind mag al tikken

## Een tik op de kist: ze schudt ervan. En dan komt het bord naar je toe.
func _kist() -> void:
	_achter_de_lijn()
	await Steiger.rommelt(r)
	_doe("maatje", "schrik", 400)
	r.hoor("krijt", -4.0)                                    # hij trekt zijn lijn nog eens na
	await _zeg(["nabil_achter_de_lijn_blijven", "nabil_lees_het_maar_zachtjes"])

func _letters() -> void:
	r.zoom("kist")
	await r.roep._zoom_klaar()
	_wip_lichtje(0)
	await r.zeg("wie_staat_erop")
	if r.gestopt: return
	if not r.is_af("djiem"):
		if await r.roepen(DJIEM, _bord_vak("kist")) == "": return
		_lichtje_weg(0)
		await r.wek_op("kist", [0])
		if r.gestopt: return
		r.af("djiem")
		await r.zeg("roep_zijn_naam")
	if await r.roepen(LAAM, _bord_vak("kist")) == "": return
	_lichtje_weg(1)
	await r.wek_op("kist", [2, 1])

func _berg() -> void:
	if not _net("letters"): r.zoom("kist")
	r._deed[BERG] = true                                     # Djiem en Laam riep het kind net: dan hoeft het de eerste niet nog eens te schrijven
	r.toon_bord(BERG, _goud(BERG))
	await r.zeg("nu_is_het_bord_wakker")
	if not await _lees(BERG, "djabal_die_ken_je_al"): return
	r.sluit_bord()
	r.zoom("")
	r.paneel.stil()
	await _zeg(["nabil_een_hele_berg", "nabil_laat_je_hem_eruit"])
	if r.gestopt: return
	await _stip_luistert()
	await r.fluister(TOUW, "kist")
	r.zeg("de_kist_zegt_iets_anders")                        # het kind mag al tikken

## Stip legt haar oor tegen de kist.
func _stip_luistert() -> void:
	await r.loop("maatje", "stip_kist")
	if _dier("maatje") != null: _dier("maatje").houding = "luistert"

# ------------------------------------------------------------------ 2: de kist zegt iets anders

func _luister() -> void:
	r.zoom("kist")
	await r.fluister(TOUW, "kist")
	if _dier("maatje") != null: _dier("maatje").houding = ""

## Qamar strijkt met haar vleugel over het bord, en de eerste letter waait eraf. Wie er dan in komt kiest het kind: met het lichtje is het weer een berg.
func _haa() -> void:
	r.zoom("")
	r.praten.fluisteraars["kist"] = TOUW
	await _qamar_veegt()
	if r.gestopt: return
	var keer := 0
	while keer < TWEE_KEER:
		_hint_bij_het_gat()
		var wie: String = await r.vul_het_gat(TOUW, 0, {"ook": {DJIEM: BERG}, "hulp": "hoofd", "kaal": [1], "zinnen": ["wie_hoor_je_schrijf_hem"] if keer == 0 else ["fluister:%s:kist" % TOUW]})
		if wie == "" or r.gestopt: return
		if wie == HAA: break
		keer += 1
		await _weer_een_berg(keer)
		if r.gestopt: return
	if keer == TWEE_KEER:
		r.sluit_bord()
		if not await r.schrijf_bord(TOUW, {"wie": ["kind", "er", "er"], "hulp": "pijlen", "erbij": HAA, "zinnen": [["wie_hoor_je_schrijf_hem"]]}): return
	r._deed[TOUW] = true
	r.opschrift("kist", TOUW, "alles")

func _qamar_veegt() -> void:
	await r.springt("ooievaar", "ooievaar", "qamar_kist")
	if not r.op_plek(): return
	var zij := _dier("ooievaar")
	if zij != null: zij.draai(3)                             # met haar neus naar de kist
	r.houding("ooievaar", "veegt")
	r.hoor("veeg")
	await r.pauze(0.45)
	if not r.op_plek(): return
	r.hoor("vleugels", -4.0)
	await _eraf()

## De eerste letter waait van de kist, het beeld uit; zijn lichtje blijft los hangen, naast het bord.
func _eraf() -> void:
	var o: Opschrift = r._opschriften["kist"]
	var van := o.midden(0)
	var licht := o.lichtjes(0)
	r.opschrift("kist", TOUW, [1, 2])
	o = r._opschriften["kist"]
	for rij: Array in [o.standen, o._was]: rij[0] = "weg"
	o.queue_redraw()
	if Hoofd.rust: return
	if not licht.is_empty():
		var los := _lichtje(licht[0], 4)
		var hier: Vector2 = los.position
		var t := los.create_tween()
		t.tween_property(los, "position", hier + Vector2(24, -16), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_method(func(q: float) -> void: los.position = (hier + Vector2(24, -16.0 + sin(q * TAU) * 2.0)).round(), 0.0, 5.0, 9.0)
		t.tween_callback(los.queue_free)
	var hij := LetterFiguur.maak(DJIEM, 30.0)
	hij.toont = 0
	hij.scale = Vector2.ONE * 270.0 / r.wereld.size.x
	hij.position = van
	hij.z_index = 4050
	r.wereld.toneel().add_child(hij)
	var f := hij.create_tween()
	f.tween_method(func(q: float) -> void:
		hij.position = van + Vector2(70.0 * q + sin(q * 9.0) * 8.0, -150.0 * q)
		hij.rotation = sin(q * 8.0) * 0.5
		hij.modulate.a = 1.0 - smoothstep(0.7, 1.0, q), 0.0, 1.0, 1.4)
	f.tween_callback(hij.queue_free)
	await r.pauze(1.3)

## Er staat weer djabal. Er rommelt iets, en Nabil gaat nog een stap achteruit.
func _weer_een_berg(keer: int) -> void:
	await r.zeg_woord()
	if r.gestopt: return
	Steiger.rommelt(r)
	_nabil_achteruit()
	_doe("maatje", "schrik", 500)
	if keer == 1: await r.zeg("nabil_hij_wordt_wakker")
	else: await r.pauze(1.2)

func _nabil_achteruit() -> void:
	var hij := _dier("nabil")
	if hij == null or Hoofd.rust: return
	var van := hij.position
	var t := hij.create_tween()
	t.tween_method(func(q: float) -> void: hij.position = (van + Vector2(9.0 * q, -absf(sin(q * TAU)) * 4.0)).round(), 0.0, 1.0, 0.5)
	t.tween_interval(2.4)
	t.tween_method(func(q: float) -> void: hij.position = (van + Vector2(9.0 * (1.0 - q), 0.0)).round(), 0.0, 1.0, 0.6)

## Blijft het lang stil bij het gat, dan zegt Stip waar het kind kan kijken: op zijn tas, en dan bij de letter zonder lichtje.
func _hint_bij_het_gat() -> void:
	var zei := 0
	var begon := false
	while not r.gestopt and zei < HINT_S.size():
		await r.get_tree().process_frame
		if r.vlak == null or not is_instance_valid(r.vlak):
			if begon: return
			continue
		begon = true
		if r._spreekt == "" and r.vlak.stilte() > HINT_S[zei]:
			r.tussendoor([["hint_op_je_tas", "hint_de_letter_zonder_lichtje"][zei]])
			zei += 1

# ------------------------------------------------------------------ 3: touw

func _habl() -> void:
	if r.bord == null or not is_instance_valid(r.bord): r.toon_bord(TOUW, _goud(TOUW))
	r._deed[TOUW] = true
	if not await _lees(TOUW, "habl_dat_is_touw"): return
	r.sluit_bord()
	r.zoom("")
	r.houding("nabil", "")
	r.houding("ooievaar", "")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("kist")
	await _zeg("nabil_een_touw_kan_ik_tillen")
	if r.gestopt: return
	r.af("habl")
	_leg_grapjes()
	r.kijk_naar("sleutel")
	r.grapje("sleutel")

## Nabil draait hem om, met zijn ogen dicht. Krak.
func _sleutel() -> void:
	_achter_de_lijn()
	r.grapjes.erase("sleutel")
	await r.loopt("nabil", "nabil_sleutel")
	r.houding("nabil", "sleutel")
	await r.pauze(0.3)
	await Steiger.open(r)
	r.houding("nabil", "krak")
	r.hoor("muis_mmm", -4.0)
	for id: String in ["speler", "maatje", "ooievaar"]: _doe(id, "blij", 700)
	await r.pauze(0.9)

## Stip schrijft een kaartje, en hangt het aan Nabils pet. De letters kent het kind allemaal.
func _fataha() -> void:
	await r.loopt("nabil", "nabil28")
	r.houding("nabil", "")
	Steiger.petkaart(r)
	r.opschrift("pet", OPEN, "alles")
	await r.pauze(0.5)
	if r.gestopt: return
	r.toon_bord(OPEN, _goud(OPEN))
	await r.zeg("die_letters_ken_je_allemaal")
	if not await _lees(OPEN, "fataha_hij_deed_open"): return
	r.sluit_bord()
	r.houding("nabil", "trots")
	await _zeg("nabil_met_mijn_ogen_dicht")
	if r.gestopt: return
	r.af("fataha")                                           # hier kan een kind ook stoppen
	_leg_grapjes()
	r.houding("nabil", "")
	await Steiger.touw(r)

# ------------------------------------------------------------------ 4: de zee op

## Het touw gaat aan de boeg, en jullie krijgen een zwemvest.
func _touw() -> void:
	if r.op_plek() and str(r.reis.beelden.get("steiger/touw", [""])[0]) != "touw#rol": await Steiger.touw(r)
	Steiger.aan_de_boeg(r)
	await r.pauze(0.5)
	if r.gestopt: return
	for id: String in ["speler", "maatje"]:
		r.hoor("doek", -4.0)
		r.zet(id, "%s/%s28" % [STEIGER, id], {"plaat": VEST[id]})
		if r.op_plek(): r.wereld.deeltjes().strooi("ster", _dier(id).vlak().get_center(), 5, 8.0)
		_doe(id, "blij", 700)
		await r.pauze(0.55)
	r.grapje("boot")

func _boot() -> void:
	await r.samen([_erin, r.loopt.bind("nabil", "nabil_boot")])      # hij loopt er vast heen terwijl jullie springen
	if r.gestopt: return
	_qamar_vooruit()
	r.houding("nabil", "duwt")
	await r.pauze(0.5)
	await Steiger.vaart_weg(r)
	if r.gestopt: return
	await r.reis.ga(ZEE, {}, func() -> void:                 # pas als het doek dicht is: tot dan zitten jullie nog in de boot bij de steiger
		for id: String in ["speler", "maatje"]: r.zet(id, "%s/%s" % [ZEE, id], {"plaat": VEST[id], "houding": "zit"})
		r.zet("ooievaar", ZEE + "/qamar_rand")
		r.houding("nabil", "")
		r.beeld(ZEE + "/haven", "haven#zwaait", true)
		r.af("boot")
		_zee())

func _erin() -> void:
	for q: Array in [["speler", "boot_speler"], ["maatje", "boot_maatje"]]:
		if r.gestopt: return
		await r.springt(q[0], q[0], q[1])
		r.houding(q[0], "zit")
		r.hoor("boot_klopt", -6.0)

## Zij hoeft niet te springen: een ooievaar vliegt. Op zee zit ze al op de rand.
func _qamar_vooruit() -> void:
	r.hoor("vleugels", -4.0)
	r.vliegt("ooievaar", Vector2(-40, -330), 1.6)

## Op de muur staat Baba, met zijn lap. Je zwaait terug, en dan wordt de haven klein.
func _zwaai() -> void:
	for id: String in ["speler", "maatje"]: _doe(id, "wuif", 2600)
	r.hoor("bootje_vaart", -6.0)
	await r.samen([Zee.uitvaren.bind(r), func() -> void:
		await r.pauze(2.4)
		r.hoor("meeuw", -6.0)                                # de haven wordt klein
		r.grapje("meeuw")
		await r.pauze(1.8)
		r.hoor("klots", -4.0)])

## Het is stil. Onder de boot schuift iets langs, heel groot en heel langzaam.
func _bult() -> void:
	r.kijk_naar_ons()
	await r.pauze(0.9)
	await _zeg("qamar_en_wie_trekt_er_nu")
	await _schaduw()
	if r.gestopt: return
	r.hoor("adem_groot")
	r.zet("walvis", ZEE + "/walvis", {"houding": "dicht"})
	await _komt_op(_dier("walvis"))
	await r.pauze(0.8)
	r.houding("walvis", "bult")
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 500)
	_doe("ooievaar", "schrik", 500)
	r.zeg("een_oog_er_kijkt_iemand")                         # het kind mag al tikken

func _schaduw() -> void:
	r.hoor("blub", -5.0)
	if not r.op_plek() or Hoofd.rust: return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("dieren", "walvis/dicht/0").tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.modulate = Color(SCHADUW, 0.0)
	s.self_modulate = Color(0.2, 0.3, 0.45)
	s.scale = Vector2(1.0, 0.45)
	s.z_index = r.wereld.ding("boot")["s"].z_index + 2
	s.position = Vector2(20, 304)
	r.wereld.toneel().add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.55, 0.6)
	t.parallel().tween_method(func(q: float) -> void: s.position = Vector2(lerpf(-10.0, 222.0, q), 304.0).round(), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.tween_callback(s.queue_free)
	await r.pauze(2.5)

## Hij komt langzaam boven.
func _komt_op(hij: Node2D) -> void:
	if hij == null or Hoofd.rust: return
	hij.modulate.a = 0.0
	var t := hij.create_tween()
	t.tween_property(hij, "modulate:a", 1.0, 0.5)
	r.wereld.deeltjes().strooi("ster", hij.vlak().get_center(), 6, 30.0)
	await r.pauze(0.6)

# ------------------------------------------------------------------ 5: Ajn

func _oog() -> void:
	r.zoom("oog")
	r.hoor("plons_groot", -6.0)
	r.houding("walvis", "rust")
	await _knipoog()
	await _het_oog_wordt_ajn()
	await r.zeg(["hij_heet_ajn", "knijp_even_in_je_keel"])
	if r.gestopt: return
	_knijpt_mee()
	await r.snuit("keel_ajn", {"tong": ["zeg_eens_aaa"], "klank": "klank_ajn"})
	r.snuit_weg()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(AJN)
	if r.gestopt: return
	r.af("oog")
	await _schrijf_ajn()

func _het_oog_wordt_ajn() -> void:
	var oog_weg := func() -> void:                           # anders kijken er drie ogen
		await r.pauze(0.3)
		r.houding("walvis", "letter")
	oog_weg.call()
	await r.verschijn(AJN, "walvis", true, true)
	if r.gestopt: return
	r.houding("walvis", "letter")
	await r.pauze(0.2)

## Zolang Stips snuit er staat knijpt de letter zijn ogen dicht bij elke klank.
func _knijpt_mee() -> void:
	var was := ""
	await r.pauze(0.1)
	while not r.gestopt and is_instance_valid(r.groot):
		if r._spreekt != was:
			was = r._spreekt
			if was == "klank_" + AJN and r.figuur != null and is_instance_valid(r.figuur): r.figuur.doe("stuiter")
		await r.get_tree().process_frame

## Het kind ging na het oog weg: Ajn komt nog eens uit het oog.
func _ajn() -> void:
	if r.is_af("ajn"): return
	r.zoom("oog")
	await _het_oog_wordt_ajn()
	await r.zeg("hij_heet_ajn")
	await _schrijf_ajn()

func _schrijf_ajn() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	r.houding("walvis", "rust")
	if (await r.schrijf(AJN, "los", "gleuf", ["een_klein_boogje_dan_een_groot"])).is_empty(): return
	r.hoor("letter_" + AJN)
	_knipoog()
	await r.zeg("geen_lichtje_ajn_is_thuis")
	await r.meeroepen(AJN)
	await r.thuis(AJN)
	if r.gestopt: return
	r.af("ajn")
	_leg_grapjes()

# ------------------------------------------------------------------ 6: zijn naam is een woord

func _woord() -> void:
	r.houding("walvis", "bult")                              # zijn kop zakt: dan is er plaats voor het bord
	r.beeld("oogbord", "oogbord#dof")
	r.opschrift("oog", OOG, [1, 2])
	r.hoor("tinkel")
	await r.pauze(0.3)
	await r.zeg("zijn_naam_is_ook_een_woord")
	await r.fluister(OOG, "oogbord")
	if not await r.schrijf_bord(OOG, {"wie": ["kind", "er", "er"], "hulp": "gleuf", "al": 3 if r.is_af("woord_0") else 0, "na": func(_i: int) -> void: r.af("woord_0"), "zinnen": [["vooraan_alleen_kleine_boogje"]]}): return
	r._deed[OOG] = true
	if not await _lees(OOG, "ajn_dat_is_een_oog"): return
	r.sluit_bord()
	r.wakker("oog")
	r.beeld("oogbord", "oogbord#licht")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("oogbord")
	r.af("woord")
	_leg_grapjes()
	await r.pauze(0.3)

# ------------------------------------------------------------------ 7: met

## Qamar gooit het touw naar de walvis. Hij kijkt ernaar, en doet niets.
func _slap() -> void:
	r.houding("ooievaar", "gooit")
	r.hoor("zwiep")
	await r.pauze(0.5)
	Zee.touw(r, "slap")
	r.opschrift("touw", MET, [0])
	r.hoor("plons_klein")
	r.houding("ooievaar", "")
	r.houding("walvis", "kijk")
	await r.pauze(1.0)
	await _zeg("qamar_of_hij_mee_mag")
	if r.gestopt: return
	r.kijk_naar("touw")
	r.zeg("dan_zetten_wij_met_erop")                         # het kind mag al tikken

func _bordje() -> void:
	r.zoom("touw")
	await r.fluister(MET, "touw")

func _met() -> void:
	if not _net("bordje"): await r.fluister(MET, "touw")
	r.zoom("")
	if not await r.schrijf_bord(MET, {"wie": ["er", "kind"], "hulp": "gleuf", "al": 2 if r.is_af("met_1") else 0, "na": func(_i: int) -> void: r.af("met_1"), "zinnen": [[], ["achteraan_is_hij_dicht"]]}): return
	r._deed[MET] = true
	if not await _lees(MET, "ma_a_met_ons_mee"): return
	r.sluit_bord()
	r.praten.fluisteraars.erase("touw")
	r.wakker("touw")
	Zee.touw(r, "licht")
	r.houding("walvis", "wijd")
	r.hoor("lantaarn")
	await r.pauze(0.8)
	await _daar_gaan_we()
	r.af("met")
	_leg_grapjes()

## Hij pakt het touw heel voorzichtig in zijn mond, en het water schuimt langs de boeg.
func _daar_gaan_we() -> void:
	r.houding("walvis", "touw")
	await r.pauze(0.6)
	if r.gestopt: return
	Zee.touw(r, "strak")
	r.houding("walvis", "trekt")
	Zee.vaart(r)
	r.hoor("walvis_spuit", -4.0)
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 900)
	await r.groet("ooievaar", "hajjaa")

# ------------------------------------------------------------------ 8: de sleep

func _sleep() -> void:
	if not await r.sleep({"zinnen": ["jij_mag_sturen"], "hints": ["hint_kijk_naar_het_water", "hint_je_vinger_voor_de_walvis"], "hand": ["ze_geven_elkaar_een_hand"], "door": true}): return
	r.af("sleep")
	_leg_grapjes()

# ------------------------------------------------------------------ 9: grijs

func _naar_het_grijs() -> void:
	_bellen_weg()
	await r.pauze(0.1)

func _grijs() -> void:
	_bellen_weg()
	r.kijk_naar("torenvoet")
	await r.samen([Zee.wolken_komen.bind(r), func() -> void:      # de mast is bijna weg, en dan vraagt ze het
		await r.pauze(3.0)
		await r.zeg("waar_is_de_toren_gebleven")])
	if r.gestopt: return
	Zee.vaart(r, 0.0)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([STEIGER, ZEE], ["nabil", "nabil6", "ooievaar", "walvis", "hondje", "konijn@zwemvest", "stip@zwemvest"])
	var op_zee := Platen.punten(ZEE)
	uit.append_array(Roepen.vooruit([DJIEM, LAAM], Platen.punten(STEIGER), [["kist", BERG], ["kist", TOUW], ["pet", OPEN]]))
	uit.append_array(Roepen.vooruit([], op_zee, [["oog", OOG], ["touw", MET]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(AJN, float(op_zee["walvis"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(AJN, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(AJN + "_los", hoog))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["gat:%s:%s" % [TOUW, BERG]]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([OOG, MET]))
	for woord: String in [OPEN, OOG, MET]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, _goud(woord)))
	for woord: String in [BERG, TOUW, OPEN, OOG, MET]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", str(Woorden.woord(woord)["plaatje"])).tex
		bij.add_child(t))
	uit.append_array(load("res://kern/regie/sleep.gd").klaar())
	for namen: Array in [["kist_rommelt", "sleutel_rinkelt", "slot_krak", "touwkist_open"], ["touw_rolt", "touw", "kaart_wappert", "bootje_vaart"], ["adem_groot", "plons_boot", "touw_strak", "tinkel", "letter_ajn"], ["bel_plop", "sleep_ting", "plons_klein", "golf_komt", "wind_grijs", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
