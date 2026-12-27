# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bakken
extends TuinBasis
## Letterbroden bakken (docs/VERHAAL-5.md, "Zo gaat letterbroden bakken"): klanten aan de toonbank, een letter schrijven in het deeg, en ondertussen op tijd op de oven tikken. Het enige stuk van Baab met
## haast erin; de eigenaar vroeg erom. Het verhaal wacht er niet op.
##   r.grapjes["oven"] = r.bakken_vrij      zomaar spelen, ronde na ronde, tot het kind klaar is
##   await r.bakken({...}) -> bool          in een verhaal: een ronde, en daarna zo vaak het kind wil. false = gestopt
##       "bestellingen": [["beer", "baa"], ["yara", "choebz", true]]      deze klanten, in plaats van een eigen keus (de eerste ronde)
##       "vakken": 2                        meteen twee ovens; anders pas na de eerste ronde
##       "opening": false                   zonder dat de bakker eerst zegt dat ze gaat slapen
##       "rondes": 1                        en dan is het uit, zonder te vragen of het nog een keer wil
##       "avond": true                      buiten is het avond
##       "baktijd": 12.0                    s: zo lang bakt een brood; anders BakVlak.BAKTIJD
##   Bakken.kort(3, ["chaa", "faa"])        zoveel klanten, die alleen deze letters willen: voor "bestellingen"
## De winkel zelf, en hoe lang een brood bakt, staat in ui/bakvlak.gd (BAKTIJD, KLAARTIJD, SIS_S).
## Niemand blijft steken: het eerste brood wacht op het kind, een klant loopt nooit weg, en doet het kind niets, dan haalt Stip het brood eruit en schrijft ze de letter.

const RONDE := 6                       ## klanten, en dus bolletjes deeg
const NIETS_S := 20.0                  ## s: zo lang deed het kind niets, en dan helpt Stip
const DAN_ZIJ_S := 12.0                ## s: en zo lang daarna schrijft ze de letter zelf
const VAAK_DONKER := 2                 ## werd het brood van een klant zo vaak donker, dan haalt Stip het er de volgende keer op tijd uit
const NA_ELKAAR_S := 0.7               ## s tussen twee klanten
const BORDJE_S := 5.0                  ## s: tikt het kind niet op het bordje met een woord, dan leest dat zichzelf voor
const KLAAR_S := 14.0                  ## s: na een ronde in het verhaal; zomaar spelen heeft UITGESPEELD_S
const KLANTEN := ["beer", "noera", "goudsmid", "baba", "yara", "wasbeer", "rana", "haan"]      ## dieren die het kind al kent. Nabil niet: die is van de donkere broden
## Letters die op elkaar lijken, of bijna hetzelfde klinken, staan nooit samen op de toonbank.
const LIJKT := [["baa", "taa", "thaa", "noen", "jaa"], ["chaa", "djiem", "haa_dik"], ["daal", "dhaal", "raa", "zaaj"], ["sien", "sjien", "saad", "daad"], ["taa_dik", "dhaa_dik"], ["ajn", "ghajn"], ["faa", "qaaf", "waaw"], ["kaaf", "laam", "alif"],
	["haa", "haa_dik"], ["taa", "taa_dik"], ["sien", "thaa", "saad"], ["dhaal", "dhaa_dik", "zaaj"], ["daal", "daad"], ["kaaf", "qaaf"]]
## Woorden die op een brood passen: twee of drie letters, met elke uitkomst van puntjes.py bekeken. Brood gaat voor.
const WOORDEN := ["choebz", "tamr", "mawz", "sjaaj", "baab", "samak", "doebb", "lajl"]

var vlak: BakVlak
var _klaar := false                    ## het vinkje
var _wil: Array = []                   ## wie er nog moet komen: [wie, wat, woord?]
var _rij: Array = []                   ## klanten van wie de letter nog geschreven moet worden
var _na := 0.0
var _niets := 0.0                      ## s: het kind raakte niets aan
var _vast := 0.0                       ## s: de letter kwam niet verder
var _was := 0.0                        ## en zo ver was hij
var _zij := false                      ## Stip schrijft
var _zei_vroeg := -INF
var _legde_uit := false
var _nabil := 0
var _laatste := {}                     ## de laatste losse letter die het kind schreef, voor zijn eigen brood
var _tikte := ""
var _leest := false
var _vrij_spel := false

func leeft() -> bool: return hangt()
func hangt() -> bool: return is_instance_valid(r) and is_instance_valid(vlak) and not vlak.is_queued_for_deletion() and r.op_plek() and r.groot == vlak
## Houdt het spelletje op? Vraag dit na elke await.
func _op() -> bool: return _klaar or not hangt() or _vrij_spel and not _nog_vrij()
static func haast() -> bool: return bool(Staat.instelling("haast", true))

# ------------------------------------------------------------------ open en dicht

func _open(vakken: int) -> void:
	r.snuit_weg()
	r.sluit_vlak()
	_klaar = false
	_niets = 0.0
	_legde_uit = false
	_nabil = 0
	_laatste = {}
	_leest = false
	vlak = BakVlak.new()
	vlak.vakken = vakken
	vlak.wacht_op_kind = func(_b: Dictionary) -> bool: return not haast() or not Staat.heeft("bakken_bel")
	r.groot = vlak
	r._boven.add_child(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	var k := Paneel.Knopje.maak("bakken_klaar", "sluit")
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_klaar = true)
	vlak.add_child(k)
	vlak.beeld.connect(_stap)
	vlak.ting.connect(_op_ting)
	vlak.oven_getikt.connect(_op_oven)
	vlak.donker.connect(_op_donker)
	vlak.bezorgd.connect(_op_bezorgd)
	vlak.klant_getikt.connect(_op_klant)
	vlak.getikt.connect(func(wat: String) -> void:
		_niets = 0.0
		_tikte = wat)
	if not Hoofd.rust:
		vlak.modulate.a = 0.0
		vlak.create_tween().tween_property(vlak, "modulate:a", 1.0, 0.3)
		r.hoor("blad")

func _leg() -> void:
	var top: float = r.wereld.veilig().position.y
	var hier := Rect2(0.0, top, r.wereld.size.x, roundf(r.paneel.position.y) - top)
	if vlak.position.distance_to(hier.position) + vlak.size.distance_to(hier.size) > 0.5:
		vlak.position = hier.position
		vlak.size = hier.size
	if is_instance_valid(r.vlak): _leg_deeg(r.vlak)

func _leg_deeg(v: TekenVlak) -> void:
	var q := vlak.lap_vlak()
	if v.position.distance_to(vlak.position + q.position) + v.size.distance_to(q.size) < 0.5: return      # niet == : een Control rekent zijn maat terug uit zijn randen, en bij elke nieuwe maat begint de letter opnieuw
	v.position = vlak.position + q.position
	v.size = q.size
	v.vandaan = vlak.global_position + vlak.oven_vlak().get_center() * PixelVak.PX

func weg() -> void:
	if not is_instance_valid(vlak): return
	var v := vlak
	vlak = null
	if not is_instance_valid(r): return v.queue_free()
	if r._bord_praat and _leest: r._bord_praat = false
	_ruim_los()
	r.sluit_vlak()
	if r.groot == v: r.groot = null
	if r._wacht["wat"] in ["bakoven", "deegbal", "bakken_klaar", "bordje"]: r._zet_wacht("")
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.staat_stil = true
	_dooft(v)

# ------------------------------------------------------------------ wie er komt

static func _lijken(a: String, b: String) -> bool: return a == b or LIJKT.any(func(g: Array) -> bool: return a in g and b in g)

## Zoveel letters die het kind thuis heeft, met die het nog weinig schreef vooraan, en nooit twee naast elkaar die op elkaar lijken. `van`: alleen uit deze.
static func letters(n: int, van: Array = []) -> Array:
	var ken: Array = Staat.gegevens["thuis"].filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_los") and (van.is_empty() or l in van))
	if ken.is_empty(): return []
	if not Hoofd.rust: ken.shuffle()
	var vaak := {}
	for l: String in ken:
		var g: Dictionary = Staat.gegevens["geschreven"].get(l, {})
		vaak[l] = int(g.get("gleuf", 0)) + 2 * int(g.get("pijlen", 0)) + 3 * int(g.get("hoofd", 0))
	ken.sort_custom(func(a: String, b: String) -> bool: return vaak[a] < vaak[b])
	var uit: Array = []
	while uit.size() < n:
		var mag := ken.filter(func(l: String) -> bool: return not l in uit and (uit.is_empty() or not _lijken(l, uit[-1])))
		if mag.is_empty(): mag = ken.filter(func(l: String) -> bool: return uit.is_empty() or l != uit[-1])
		uit.append((mag if not mag.is_empty() else ken)[0])
	return uit

## Een woord dat het kind al las, met alleen letters en tekens die het kent. "" = er is er nog geen.
static func woord(al: Array = []) -> String:
	var mag := WOORDEN.filter(func(id: String) -> bool:
		var w := Woorden.woord(id)
		if w.is_empty() or not id in Staat.woorden(): return false
		return range(w["letters"].size()).all(func(i: int) -> bool: return Staat.is_thuis(w["letters"][i]["wie"]) and (Schrift.klinker(w, i) == "" or Schrift.klinker(w, i) in Staat.tekens())))
	if mag.is_empty(): return ""
	var nieuw := mag.filter(func(id: String) -> bool: return not id in al)
	return (nieuw if not nieuw.is_empty() else mag)[0]

## Een korte rij klanten voor in een verhaal: zoveel, en ze willen alleen deze letters.
static func kort(n: int, van: Array) -> Array:
	var ls := letters(n, van)
	return range(ls.size()).map(func(i: int) -> Array: return [KLANTEN[i], ls[i]])

static var _had: Array = []            ## deze woorden stonden al op een brood
static func bestellingen() -> Array:
	var w := woord(_had)
	var ls := letters(RONDE - int(w != ""))
	var wie := KLANTEN.duplicate()
	if not Hoofd.rust and Staat.heeft("bakken_ronde"): wie.shuffle()
	var uit: Array = []
	for i in ls.size(): uit.append([wie[i % wie.size()], ls[i]])
	if w != "":
		_had.append(w)
		uit.append([wie[ls.size() % wie.size()], w, true])
	return uit

# ------------------------------------------------------------------ spelen

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	weg()                                                    # was het kind net zelf aan het bakken, dan begint het hier opnieuw
	_vrij_spel = false
	await _winkel(hoe, KLAAR_S)
	return not r.gestopt

func vrij() -> void:
	if not _mag_spelen(): return
	_vrij_spel = true
	await _winkel({}, UITGESPEELD_S)
	_vrij_spel = false
	_speelt_niet_meer(null)

func _winkel(hoe: Dictionary, blijft: float) -> void:
	if letters(1).is_empty(): return
	_open(int(hoe.get("vakken", 2 if Staat.heeft("bakken_ronde") else 1)))
	vlak.avond = bool(hoe.get("avond", false))
	vlak.baktijd = float(hoe.get("baktijd", BakVlak.BAKTIJD))
	if hoe.has("bestellingen"): vlak.bolletjes = hoe["bestellingen"].size()
	if hoe.get("opening", true): await _bakker_gaat_slapen()
	var wil: Array = hoe.get("bestellingen", [])
	var rondes := 0
	while not _op():
		await _ronde(wil if not wil.is_empty() else bestellingen())
		wil = []
		rondes += 1
		if _op() or not await _nog_een(blijft, rondes < int(hoe.get("rondes", 1 << 30))): break
	if r.gestopt: return
	weg()
	await r.pauze(0.25)

func _bakker_gaat_slapen() -> void:
	vlak.bakker_komt()
	await r.tot(func() -> bool: return _op() or vlak.bakker_staat(), 5.0)
	if _op(): return
	vlak.bakker = "praat"
	await r.zeg("bakker_pas_jij_op_de_winkel")
	if _op(): return
	vlak.bakker = "gaapt"
	r.hoor("gaap", -4.0)
	await r.pauze(0.9)
	if _op(): return
	vlak.bakker = "rust"
	vlak.bakker_gaat()

func _ronde(wil: Array) -> void:
	_wil = wil.duplicate()
	_rij = []
	_na = 0.2
	vlak.bolletjes = _wil.size()
	while not _op():
		var deeg := [false]
		await r.tot(func() -> bool:
			if _op() or _ronde_af(): return true
			if not deeg[0] and not vlak.ligt_er_deeg() and (_rij.is_empty() or not vlak.plaats()) and not _wil.is_empty():      # er is even niemand om voor te schrijven, maar er ligt al wel nieuw deeg
				deeg[0] = true
				vlak.nieuw_deeg()
			return not _leest and not _rij.is_empty() and vlak.staat(_rij[0]) and vlak.plaats())
		if _op() or _ronde_af(): break
		await _schrijf(_rij.pop_front())
	if _op(): return
	vlak.aan_de_beurt = {}
	r._zet_wacht("")
	if wil.size() >= RONDE: Staat.vlag("bakken_ronde")       # een hele ronde: de volgende keer is er een tweede oven. De korte van hoofdstukje 24 telt daar niet voor

func _ronde_af() -> bool: return _wil.is_empty() and _rij.is_empty() and vlak.klanten.is_empty() and not vlak.bakt_er_iets()

## Alle bolletjes zijn op: de bakker is er weer, en het kind krijgt zelf een brood. true = nog een ronde.
func _nog_een(blijft: float, mag_nog := true) -> bool:
	await r.tot(func() -> bool: return _op() or vlak.weg.is_empty(), 6.0)      # eerst de laatste klant de deur uit
	if _op(): return false
	vlak.bakker_komt("rust")
	await r.tot(func() -> bool: return _op() or vlak.bakker_staat(), 4.0)
	if _op(): return false
	vlak.bakker = "juich"
	r.hoor("klant_blij", -3.0)
	await r.zeg("bakker_alles_verkocht")
	if _op(): return false
	vlak.bakker = "geeft"
	vlak.ronde_uit(_laatste if not _laatste.is_empty() else BakBeeld.letter(letters(1)[0]))
	await r.zeg("bakker_deze_is_voor_jou")
	if _op(): return false
	vlak.bakker = "blij"
	if not mag_nog:                                          # hierna gaat het verhaal verder: even kijken naar je eigen brood, en dan is het klaar
		await r.pauze(1.2)
		return false
	vlak.wenk = "bal"
	_tikte = ""
	_niets = 0.0
	r._zet_wacht("tik", "bakken_klaar")
	r.zeg("nog_een_keer_deeg")
	await r.tot(func() -> bool:
		if _op() or _tikte == "bal": return true
		if _tikte == "mijn": _hap()
		_tikte = ""
		return _niets > blijft and r._spreekt == "")
	if _op() or _tikte != "bal": return false
	r._zet_wacht("")
	r.zeg_nu([])
	Geluid.speel("deeg_klapt")
	vlak.wenk = ""
	vlak.eind = {}
	vlak.bakker_gaat()
	if vlak.vakken < 2:                                      # en nu is er een oven bij
		vlak.vakken = 2
		vlak._ready()
		Geluid.speel("vuur_gloeit")
	return true

func _hap() -> void:
	r.hoor("hap_korst", -4.0)
	vlak._spetter(vlak._eind_vlak("mijn").get_center(), 8)
	if r._spreekt == "" and _laatste.has("wie"): r.naam_en_klank(_laatste["wie"], true)

# ------------------------------------------------------------------ schrijven in het deeg

func _hulp(k: Dictionary) -> String:
	if k["mis"] > 0 or not Staat.heeft("bakken_bel") and _laatste.is_empty(): return "gleuf"      # een donker brood gaat zo vlug nog eens; en de allereerste keer is het spel al nieuw genoeg
	return ["gleuf", "pijlen", "hoofd"][Staat.trede(k["wat"])]

func _maak_deeg(hulp: String) -> TekenVlak:
	var v: TekenVlak = r.bordwerk()._maak_vlak("deeg")
	v.vlak = false                                           # de lap tekent de winkel zelf
	if hulp != "gleuf": v.kwast = GROEF
	v.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventScreenTouch or e is InputEventMouseButton: _niets = 0.0)
	_leg_deeg(v)
	r.bordwerk()._gevraagd = ["schrijf_hem_in_het_deeg"]
	_vast = 0.0
	_was = 0.0
	return v
const GROEF := {"rand": Color("fff6e0"), "licht": Color("b98b57"), "vol": Color("d9b27c"), "diep": Color("e6c794")}      ## dezelfde groef als in strooien.gd

func _schrijf(k: Dictionary) -> void:
	vlak.aan_de_beurt = k
	k["hup"] = 1.0
	if k["woord"]:
		await _schrijf_woord(k)
		return
	var wat: String = k["wat"]
	if not await _deeg(k): return
	r.klank("naam_" + wat, true)
	if not _legde_uit:
		_legde_uit = true
		r.zeg("schrijf_hem_in_het_deeg")
	var hulp := _hulp(k)
	var v := _maak_deeg(hulp)
	v.vraag(wat, "los", hulp)
	_licht_op(v)
	if not await _beeld_later(v): return
	var u: Dictionary = await r.bordwerk()._tot_klaar(v, wat, func() -> void: r.klank("naam_" + wat, true))
	if u.is_empty() or _op(): return
	Staat.schreef(wat, str(u["hulp"]))
	r.hoor("letter_" + wat, -4.0)
	var brood := BakBeeld.letter(wat, u["lijnen"] if u["hulp"] != "gleuf" else [])      # in de gleuf liep het licht precies goed; anders is het de vorm van het kind zelf
	_laatste = brood.merged({"wie": wat})
	_naar_de_oven(k, brood)
	r.klank("naam_" + wat, true)

func _naar_de_oven(k: Dictionary, brood: Dictionary) -> void:
	var v := r.vlak
	r.vlak = null
	if is_instance_valid(v): v.queue_free()
	vlak.aan_de_beurt = {}
	vlak.wordt_brood(k, brood)

## Er ligt nieuw deeg op de tafel. false = opgehouden.
func _deeg(k: Dictionary) -> bool:
	if not vlak.ligt_er_deeg(): vlak.nieuw_deeg(k["mis"] > 0)
	elif k["mis"] > 0: vlak.bolletjes += 1                   # dit deeg lag klaar voor de volgende klant: die krijgt straks een ander bolletje
	await r.tot(func() -> bool: return _op() or vlak.deeg_klaar())
	if not Hoofd.rust and not _op(): await r.pauze(0.12)
	return not _op()

func _licht_op(v: TekenVlak) -> void:
	if Hoofd.rust: return
	Regie._dekking(v, 0.0)
	v.create_tween().tween_method(func(d: float) -> void: Regie._dekking(v, d), 0.0, 1.0, 0.2)

## Een heel woord op een lang brood: eerst leest het bordje zichzelf voor, en dan schrijft het kind het letter voor letter. Zijn klinkertekens springen er vanzelf op.
func _schrijf_woord(k: Dictionary) -> void:
	var id: String = k["wat"]
	var w := Woorden.woord(id)
	if k["mis"] == 0:
		vlak.wenk = "bordje"
		_tikte = ""
		r._zet_wacht("tik", "bordje")
		await r.zeg("een_heel_woord")
		await r.tot(func() -> bool: return _op() or k.get("las", false), BORDJE_S)
		if _op(): return
		r._zet_wacht("")
		vlak.wenk = ""
		if not k.get("las", false): _lees(k)
		await r.tot(func() -> bool: return _op() or not _leest)
	if _op() or not await _deeg(k): return
	var v := _maak_deeg("pijlen")
	var s := Streken.leeg(w, GROEF)
	v.leg_bord(id, w["letters"].map(func(_l: Dictionary) -> String: return "weg"), {"letters": s})
	_licht_op(v)
	if not await _beeld_later(v): return
	for i: int in w["letters"].size():
		var wie: String = w["letters"][i]["wie"]
		v.vraag_letter(i, "gleuf" if k["mis"] > 0 or Staat.trede(wie) == 0 else "pijlen")
		_vast = 0.0
		_was = 0.0
		r.klank("naam_" + wie, true)
		var u: Dictionary = await r.bordwerk()._tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie, true))
		if u.is_empty() or _op() or not is_instance_valid(v): return
		Staat.schreef(wie, str(u["hulp"]))
		r.hoor("letter_" + wie, -6.0)
		if u["hulp"] == "gleuf":
			netjes(s, i, u["teken"])
			v.bord.queue_redraw()
		if v.bord.heeft_streepje(i):
			s.zet_streepje(i, Streken._teken_van(s, i))
			await v.streepje_erbij(i)
			if _op() or not is_instance_valid(v): return
			await r.bordwerk()._klinkt(str(w["letters"][i]["zegt"]), Schrift.zegt_hier(w, i))
			if _op() or not is_instance_valid(v): return
	_naar_de_oven(k, BakBeeld.woord(s))
	await r.pauze(0.5)                                       # het deeg klapt om: daaronder was de ch niet te horen
	if _op(): return
	r.bordwerk()._klinkt("woord_" + id, str(w["latijn"]))

## In de gleuf telt een letter zodra die vol is, ook met een losse streep eroverheen. Op het brood staat hij dan zoals de gleuf: anders maakt die streep het hele woord klein en onleesbaar.
static func netjes(s: Streken, i: int, teken: String) -> void:
	var waar := s.van_letter(i)
	s.zet(i, Array(Schrijver.romp(teken)).map(func(l: PackedVector2Array) -> PackedVector2Array: return waar * l), waar * PackedVector2Array(Schrijver.puntjes(teken)))
	s.geef_hand(i)

## Het bordje komt naar je toe, op de tafel, en leest zichzelf voor: de letters, de stukjes, en dan het woord.
func _lees(k: Dictionary) -> void:
	if _leest or _op(): return
	_leest = true
	k["las"] = true
	var b := Bord.new()
	var q := vlak.lap_vlak()
	b.size = Vector2(minf(q.size.x - 12.0, 440.0), minf(q.size.y - 8.0, 250.0)).round()
	b.position = (vlak.position + q.get_center() - b.size * 0.5).round()
	var schrijft := is_instance_valid(r.vlak)
	if schrijft: r.vlak.hide()
	_hang_los(b)
	b.zet(k["wat"], Woorden.woord(k["wat"])["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	b.praat.connect(func(ja: bool) -> void: if is_instance_valid(r): r._bord_praat = ja)
	b.zegt.connect(func(latijn: String) -> void:
		if latijn == "" or r.gestopt: return
		r.praten.kop_van_stip()
		r.paneel.zeg_klank(latijn))
	r._kom_op(b)
	await r.tot(func() -> bool: return _op() or r._spreekt == "", 4.0)
	if not _op() and is_instance_valid(b): await b.lees_voor(["namen", "stukjes", "woord"])
	if not _op(): await r.pauze(0.6)
	_leest = false
	if is_instance_valid(r): r._bord_praat = false
	if is_instance_valid(b):
		_los.erase(b)
		_dooft(b)
	if not r.gestopt and is_instance_valid(r.vlak): r.vlak.show()
	_niets = 0.0
	_vast = 0.0

# ------------------------------------------------------------------ elk beeld: wie er aankomt, en of het kind hulp nodig heeft

func _stap(dt: float) -> void:
	if not hangt(): return
	vlak.staat_stil = false
	if Hoofd.nu.blad() != null: return
	if _op():                                                # het vinkje, of het verhaal gaat verder: wie op de letter wacht houdt dan ook op
		r.sluit_vlak()
		return
	r._stil = 0.0
	_leg()
	_na -= dt
	if not _wil.is_empty() and vlak.klanten.size() < 2 and _na < 0.0 and (_wil[0].size() < 3 or vlak.klanten.size() < 2):
		var q: Array = _wil.pop_front()
		_rij.append(vlak.komt(q[0], q[1], q.size() > 2 and q[2]))
		_na = NA_ELKAAR_S
	_niets = 0.0 if _leest else _niets + dt
	if r._wacht["soort"] == "" and vlak.bakt_er_iets() and not _leest: r._zet_wacht("tik", "bakoven")
	elif r._wacht["wat"] == "bakoven" and not vlak.bakt_er_iets(): r._zet_wacht("")
	_help_de_oven()
	_help_de_letter(dt)

func _help_de_oven() -> void:
	var i := vlak.klaar_vak()
	if i < 0: return
	var o: Dictionary = vlak.ovens[i]
	var wacht: bool = vlak.wacht_op_kind.call(o["brood"])
	if _niets < NIETS_S and o["brood"]["klant"]["mis"] < VAAK_DONKER: return
	if wacht and _niets < NIETS_S or not wacht and o["t"] < BakVlak.KLAARTIJD - 0.5: return
	Geluid.speel("giechel", -8.0)
	r.paneel.hoofd.hop()
	vlak.haal_eruit(i)

## Hoe ver is de letter? Alleen als dit verandert is het kind echt aan het schrijven.
func _ver(v: TekenVlak) -> float: return v._raak.count(1) + v._lichtjes.size() * 10.0 + v._i * 1000.0 if v.hulp == "gleuf" else v._lijnen.reduce(func(n: float, l: PackedVector2Array) -> float: return n + (Schrijver.lengte(l) if Schrijver.lengte(l) > TekenVlak.SCHUIF else 0.0), 0.0) + v._keer * 10000.0 + v._lichtjes.size() * 10.0

func _help_de_letter(dt: float) -> void:
	var v := r.vlak
	if not is_instance_valid(v) or r._wacht["soort"] != "schrijf" or _zij or _leest or v._fase != "schrijft": return
	var nu := _ver(v)
	if nu != _was:
		_was = nu
		_vast = 0.0
	_vast += dt
	if _vast < NIETS_S: return
	if v.hulp != "gleuf":
		v._help()
		v.doe_voor()
		_vast = NIETS_S - DAN_ZIJ_S
	elif _vast > NIETS_S + DAN_ZIJ_S or _niets > NIETS_S + DAN_ZIJ_S: _zij_schrijft(v)

## Stip schrijft hem: het licht loopt vanzelf door de gleuf, haal voor haal, zoals een vinger. Begint het kind zelf weer, dan houdt ze op.
func _zij_schrijft(v: TekenVlak) -> void:
	_zij = true
	r.paneel.hoofd.hop()
	Geluid.speel("giechel", -10.0)
	for keer in 14:
		if _op() or not is_instance_valid(v) or r.vlak != v or v._fase != "schrijft" or v._pen: break
		var haal := v.vlakken()
		if haal.is_empty():
			await r.pauze(0.2)
			continue
		var punten := [haal["pen_van"]] + range(1, 200).filter(func(i: int) -> bool: return haal.has("pen_%d" % i)).map(func(i: int) -> Rect2: return haal["pen_%d" % i]) + [haal["pen_naar"]]
		v._neer(punten[0].get_center(), ZIJ)
		for i in range(1, punten.size()):
			if not Hoofd.rust: await r.pauze(clampf(1.4 / punten.size(), 0.02, 0.12))
			if not is_instance_valid(v) or not v._pen: break
			v._sleep(punten[i].get_center())
		if is_instance_valid(v) and v._pen: v._op()
		await r.pauze(0.3)
	_vast = 0.0
	_zij = false
const ZIJ := 77                        ## de vinger van Stip

# ------------------------------------------------------------------ wat er gebeurt

func _op_ting(b: Dictionary) -> void:
	if not b.get("ging", false) and vlak.wacht_op_kind.call(b): _niets = 0.0      # wie netjes op de bel wachtte krijgt nu nog alle tijd
	b["ging"] = true
	if not Staat.heeft("bakken_bel") and not _leest: r.zeg_nu(["hoor_je_de_bel"])

func _op_oven(hoe: String) -> void:
	_niets = 0.0
	match hoe:
		"op_tijd":
			if not Staat.heeft("bakken_bel"): Staat.vlag("bakken_bel")
			r.paneel.hoofd.hop()
		"vroeg":
			var nu := Time.get_ticks_msec() / 1000.0
			if nu - _zei_vroeg > 5.0 or Hoofd.rust: r.tussendoor(["nog_even"])
			_zei_vroeg = nu

func _op_donker(b: Dictionary) -> void:
	_rij.push_front(b["klant"])                              # dezelfde letter nog eens, en nu staat hij er al
	_nabil += 1
	if not _leest: r.zeg_nu(["oei_een_donkere", "die_is_voor_nabil"] if _nabil < 3 else ["oei_een_donkere"])

static func _dankt(wie: String) -> bool: return ["_" + wie, "_zusjes" if wie in ["noera", "yara"] else "_"].any(func(s: String) -> bool: return ResourceLoader.exists("res://stem/ar/groet_sjoekran%s.ogg" % s))

func _op_bezorgd(b: Dictionary) -> void:
	var wie: String = b["klant"]["wie"]
	if _leest or r._spreekt != "" or not _dankt(wie): return
	r.groet(wie, "sjoekran")

func _op_klant(k: Dictionary) -> void:
	_niets = 0.0
	if k["woord"]:
		if k == vlak.aan_de_beurt or k["mis"] > 0: _lees(k)
		else: r.bordwerk()._klinkt("woord_" + str(k["wat"]), str(Woorden.woord(k["wat"])["latijn"]))
	elif r._spreekt == "" or r._spreekt.begins_with("naam_"): r.klank("naam_" + str(k["wat"]), true)

# ------------------------------------------------------------------ vast klaarzetten

## Voor vooruit(): load("res://kern/regie/bakken.gd").klaar()
static func klaar() -> Array[Callable]:
	var uit: Array[Callable] = [func(bij: Control) -> void:
		var v := BakVlak.new()
		v.size = Vector2(bij.size.x, roundf(Regie.maten(bij.size)["vlak"].end.y + 6.0))
		v.modulate.a = 0.01
		bij.add_child(v)]
	for wie: String in KLANTEN: uit.append(func(_bij: Control) -> void: Platen.dier(wie, "rust", 3))
	for hoe: String in ["rauw", "bruin", "donker"]: uit.append(func(_bij: Control) -> void: BakBeeld.brood(BakBeeld.letter("baa"), hoe))
	return uit
