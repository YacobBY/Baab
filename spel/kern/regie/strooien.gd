# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strooien
extends TuinBasis
## De bakplaat en het deeg van verhaal 5 (docs/VERHAAL-5.md, "Zo gaat strooien" en "Zo gaat schrijven in het deeg"). Het lichtje maakt de letter, en je weet pas wie het is als de oven opengaat.
##   await r.bakplaat({"zinnen": ["boven_onder_of_in_zijn_buik"], "bij": func(nr, wie)}) -> bool      in het verhaal: tot er een plaat uit de oven kwam en het kind klaar is. Strooit het niets, dan
##                                      strooit de bakker er zelf twee, met haar ogen dicht. false = gestopt
##   r.grapjes["bakplaat"] = r.bakplaat_vrij      zo lang het kind wil
##   await r.bak("dhaal", "pijlen", {"zinnen": [...]}) -> String      het kind schrijft een letter in een lap deeg, en bakt hem. Dan staat hij voor het raam. "" = gestopt
##   r.grapjes["deeglap"] = r.bak_vrij            elke letter die het kind kent
##   r.zet_broden()                     in de functie van de plek: de broden die er al staan, op de plekken uit "broden" in <plek>.json, met een rond broodje ertussen
## De bakplaat zelf is ui/strooivlak.gd, en een brood ui/deegbrood.gd.

const EERSTE := ["glijbaan", "sprong", "kop"]      ## van rechts naar links: zo staat er met geen enkel lichtje iets naars (Woorden.deeg, "naast")
const NIETS_S := 10.0                  ## s: strooit het kind niets, dan doet de bakker het
const KLAAR_S := 6.0                   ## s: na de eerste plaat, en dan gaat het verhaal verder
const LOKT_S := 8.0
const BAK_NA := 4.0                    ## s: een letter die het kind schreef gaat dan vanzelf de oven in
const PLEKKEN := 4                     ## voor het raam
const GROEF := {"rand": Color("fff6e0"), "licht": Color("b98b57"), "vol": Color("d9b27c"), "diep": Color("e6c794")}

var _klaar := false                    ## het vinkje

# ------------------------------------------------------------------ strooien

func _open(vormen: Array) -> StrooiVlak:
	r.sluit_vlak()
	r.snuit_weg()
	var v := StrooiVlak.new()
	v.kent = _letters()
	v.zegt = _springt_eruit
	r.groot = v
	r._boven.add_child(v)
	_leg_vlak_neer(v)
	var hij := [v]
	r.wereld.resized.connect(func() -> void:
		_leg_vlak_neer(hij[0])
		if not is_instance_valid(hij[0]): return
		await r.get_tree().create_timer(0.6).timeout         # kwam hij net omhoog, dan komt hij op de oude plek uit: straks nog eens
		_leg_vlak_neer(hij[0]))
	if not vormen.is_empty(): v.leg(vormen)
	v.getikt.connect(_op_brood)
	r.tree_exiting.connect(v.queue_free)                     # het verhaal is weg en de plek hangt er nog
	r._kom_op(v)
	return v

func _leg_vlak_neer(v: Variant) -> void:
	if not is_instance_valid(v) or not r.op_plek(): return
	var q: Rect2 = r._vak_vlak()
	v.position = q.position.round()
	v.size = q.size.round()

func _weg(v: Variant) -> void:
	if not is_instance_valid(v): return
	if r.groot == v: r.groot = null
	if Hoofd.rust or not v.is_inside_tree():
		v.queue_free()
		return
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)

## Alles wat het kind schrijven kan, en de opgerolde Taa als het die kent.
static func _letters() -> Array: return Staat.gegevens["thuis"] + (["marboeta"] if "marboeta" in Staat.tekens() else [])

## De vormen die er mogen liggen: daar kan een letter van worden die het kind kent. Het rondje komt pas als het de opgerolde Taa kent, ook al is het zonder lichtjes Haa.
static func vormen() -> Array:
	var ken := _letters()
	return Woorden.bron()["deeg"].keys().filter(func(v: String) -> bool:
		if v == "rondje": return "marboeta" in ken
		return Woorden.deeg(v)["letters"].values().any(func(l: String) -> bool: return l in ken))

## Drie nieuwe, van rechts naar links, die naast elkaar mogen liggen; en liever niet dezelfde drie als net.
static func kies(vorige: Array) -> Array:
	var ken := vormen()
	for poging in 60:
		var uit := []
		for i in 3:
			var mag: Array = ken.filter(func(v: String) -> bool: return not v in uit and (i == 0 or v in Woorden.deeg(uit[-1])["naast"]))
			if mag.is_empty(): break
			uit.append(mag[randi() % mag.size()])
		if uit.size() == 3 and (poging > 30 or uit.filter(func(v: String) -> bool: return v in vorige).size() < 2): return uit
	return EERSTE.duplicate()

## Er springt een brood uit de oven: het zegt wie het is.
var _bij := Callable()
var _telt := 0
func _springt_eruit(wie: String, brood: Node2D) -> void:
	if r.gestopt: return
	_telt += 1
	if wie in DeegBrood.GRAPPEN:
		Geluid.speel("brood_" + wie, -2.0)
		await r.pauze(0.65)
	elif wie == "slaapt":
		Geluid.speel("snurk", -8.0)
		await r.pauze(1.0)
	elif wie == "later": await r.zeg("die_komt_later")
	else:
		brood.praat = true
		r.hoor("letter_" + wie, -8.0)
		if wie == "marboeta":                                # hij heeft een naam, en geen klank: hij slaapt
			if is_instance_valid(brood): brood.slaapt = true
			await r.klank("naam_marboeta", true, -6.0)
			r.hoor("marboeta_snurkt")
		else: await r.naam_en_klank(wie, true)
		if is_instance_valid(brood): brood.praat = false
	if _bij.is_valid() and not r.gestopt: await _bij.call(_telt, wie)

func _op_brood(brood: Node2D) -> void:
	var wie := str(brood.get_meta("wie", ""))
	if wie in DeegBrood.GRAPPEN: Geluid.speel("brood_" + wie, -4.0)
	elif wie == "slaapt": Geluid.speel("snurk", -10.0)
	elif wie not in ["", "later"] and r._spreekt == "": r.naam_en_klank(wie, true)

func _zet_klaar_knop(v: StrooiVlak) -> void:
	if v.has_node("toeter_klaar"): return
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.position = Vector2(-4.0, -16.0)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_klaar = true)
	v.add_child(k)

func _is_open(v: Variant) -> bool: return is_instance_valid(v) and r.groot == v and not r.gestopt and not v.is_queued_for_deletion()

## Een plaat: strooien tot hij de oven in gaat, en dan tot alles eruit is. true = er kwam brood uit. `op`: () -> bool, dan houdt het op.
func _een_plaat(v: Variant, op: Callable) -> bool:
	if not _is_open(v): return false                         # het kind liep intussen weg
	var uit := [false]
	v.gebakken.connect(func(_wie: Array) -> void: uit[0] = true, CONNECT_ONE_SHOT)
	var hij := [v]
	await r.tot(func() -> bool:
		if uit[0] or not _is_open(hij[0]): return true
		r._stil = 0.0
		var w: StrooiVlak = hij[0]
		w.gloeit = "" if w.bezig() else "schep" if w.alleen_bakken or w.hoeveel() > 0 else "potje"
		if w.stilte() < 1.5: w.gloeit = ""
		w.queue_redraw()
		if not _speelt and r._wacht["soort"] in ["", "tik"]:      # bakt hij, dan is er even niets te doen
			if w._fase == "bakt": r._zet_wacht("")
			else: r._zet_wacht("tik", "schep" if w.alleen_bakken or w.hoeveel() >= 2 else "bakplaat")
		return not w.bezig() and op.call())
	return uit[0]

func strooien(hoe := {}) -> bool:
	if r.gestopt: return false
	_telt = 0
	_klaar = false
	_bij = hoe.get("bij", Callable())
	var v := _open(EERSTE)
	if not Hoofd.rust: await r.get_tree().process_frame
	if r.gestopt or not _is_open(v): return false
	r.zeg(hoe.get("zinnen", []))
	var hij := [v]
	if not await _een_plaat(v, func() -> bool: return r._spreekt == "" and hij[0].stilte() > NIETS_S):
		if not _is_open(v): return not r.gestopt
		if v.hoeveel() == 0: await _bakker_strooit(v, hoe)
		if _is_open(v): v.bak()
		if not await _een_plaat(v, func() -> bool: return false): return not r.gestopt
	# en nu is het van het kind: nog een plaat, en nog een. Doet het niets meer, dan gaat het verhaal verder
	if not _is_open(v): return not r.gestopt
	_zet_klaar_knop(v)
	var lokt: Callable = hoe.get("lokt", Callable())
	var lok := [LOKT_S]
	while _is_open(v) and not _klaar:
		v.leg(kies(v.vormen()))
		if not await _een_plaat(v, func() -> bool:
			lok[0] -= minf(r.get_process_delta_time(), 0.5)
			if lok[0] < 0.0 and lokt.is_valid():
				lok[0] = LOKT_S
				lokt.call()
			return _klaar or r._spreekt == "" and hij[0].stilte() > KLAAR_S): break
	_bij = Callable()
	if r.gestopt: return false
	r._zet_wacht("")
	_weg(v)
	return true

## Met haar ogen dicht: twee bolletjes boven op de kop. Dat is geen letter, en dus een krab.
func _bakker_strooit(v: StrooiVlak, hoe: Dictionary) -> void:
	if hoe.has("bakker_strooit"): await hoe["bakker_strooit"].call()
	for x: float in [-16.0, 14.0]:
		if not _is_open(v): return
		v.strooi(v.stuk_midden(2) + Vector2(x, -52.0), Vector2(v.size.x * 0.5, 0.0))
		await r.pauze(0.45)

func vrij() -> void:
	if not _mag_spelen(): return
	_klaar = false
	_telt = 0
	var v := _open(kies([]))
	_zet_klaar_knop(v)
	var hij := [v]
	while _is_open(v) and _nog_vrij() and not _klaar:
		if not await _een_plaat(v, func() -> bool: return _klaar or not _nog_vrij() or hij[0].stilte() > UITGESPEELD_S): break
		if not _is_open(v) or not _nog_vrij(): break
		if r.kade.get("strooien_erbij", false): _erbij(v)
		if _klaar: break
		v.leg(kies(v.vormen()))
	_speelt_niet_meer(null)
	_weg(v)

## Op de kade gaan de letters die uit de oven kwamen naast de andere broden op tafel staan.
func _erbij(v: StrooiVlak) -> void:
	for b: DeegBrood in v._plank: if not b.has_meta("bewaard") and b.get_meta("wie", "") in _letters():
		b.set_meta("bewaard", true)
		_bewaar_brood(str(b.get_meta("wie")), [])
	zet_broden()

# ------------------------------------------------------------------ schrijven in het deeg

## `hoe`:  zinnen   wat er gezegd wordt terwijl het kind al mag beginnen      weer   wat er gezegd wordt als het kind eerst een andere bakte      voor   func(): als de letter er staat, en voor hij de oven in gaat
## Schrijft het een andere letter die het kent, dan wordt die ook gebakken, en komt hij ook voor het raam. Daarna vraagt het vlak de eerste nog eens. De oude letter van een nieuwe (Daal bij Dhaal)
## groet, en wacht op zijn lichtje: er gaat geen brood de oven in zonder.
func bak(letter: String, hulp := "pijlen", hoe := {}) -> String:
	var zinnen: Array = hoe.get("zinnen", [])
	while not r.gestopt:
		var ook := _kent_los().filter(func(l: String) -> bool: return l != letter and l != Schrijver.OUD.get(letter, ""))
		var v := _lap(letter, hulp, ook)
		r.bordwerk()._gevraagd = zinnen
		r._kom_op(v)
		if not await _beeld_later(v): return ""
		r.zeg(zinnen)
		var u: Dictionary = await r.bordwerk()._tot_klaar(v, letter, func() -> void: r.klank("naam_" + letter))
		if u.is_empty(): return ""
		var wie := str(u["letter"])
		Staat.schreef(wie, str(u["hulp"]))
		r.hoor("letter_" + wie)
		if wie == letter and hoe.has("voor"):
			await hoe["voor"].call()
			if not is_instance_valid(r) or r.gestopt: return ""      # de oven gaat open, en het kind loopt weg
		if not await _de_oven_in(wie, u["lijnen"], wie != letter): return ""
		if wie == letter: return letter
		zinnen = hoe.get("weer", [])
	return ""

func _kent_los() -> Array: return Staat.gegevens["thuis"].filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_los"))

func _lap(letter: String, hulp: String, ook: Array) -> TekenVlak:
	var v: TekenVlak = r.bordwerk()._maak_vlak("deeg")
	if hulp != "gleuf": v.kwast = GROEF
	r._leg_vlak()
	v.vraag(letter, "los", hulp)
	v.ook = ook.map(func(l: String) -> String: return l + "_los")
	Geluid.speel("deeg_plets", -4.0)
	return v

## De lap ligt op de schep; een tik, en hij gaat de oven in. Dan springt het brood eruit, in de vorm die het kind schreef, en het hupt naar het raam. false = gestopt.
func _de_oven_in(letter: String, lijnen: Array, zegt: bool, mag := Callable()) -> bool:
	r.sluit_vlak()
	_bij = Callable()
	var v := _open([])
	v.leg_een(letter, lijnen)
	if not zegt: v.zegt = func(wie: String, _b: Node2D) -> void:
		r.hoor("letter_" + wie, -4.0)
		await r.pauze(0.7)
	var hij := [v]
	if not await _een_plaat(v, func() -> bool: return hij[0].stilte() > BAK_NA or mag.is_valid() and not mag.call()):
		if mag.is_valid() and not mag.call(): return false
		if _is_open(v): v.bak()
		await _een_plaat(v, func() -> bool: return false)
	if r.gestopt: return false
	if r._wacht["wat"] in ["schep", "bakplaat"]: r._zet_wacht("")
	_bewaar_brood(letter, lijnen)
	_weg(v)
	zet_broden()
	return true

func bak_vrij() -> void:
	var ken := _kent_los()
	if ken.is_empty() or not _mag_spelen(): return
	var v := _lap(ken[0], "hoofd", ken.slice(1))
	v.rustig = true
	r.bordwerk()._gevraagd = []
	r._kom_op(v)
	var klaar := [{}]
	v.klaar.connect(func(d: Dictionary) -> void: klaar[0] = d, CONNECT_ONE_SHOT)
	r.tussendoor(["schrijf_er_een_letter_op"])                 # anders ligt er ineens een lege lap deeg, en weet een kind niet waarom
	if not await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty()): return _speelt_niet_meer(v)
	Staat.schreef(str(klaar[0]["letter"]), "hoofd")
	await _de_oven_in(str(klaar[0]["letter"]), klaar[0]["lijnen"], true, _nog_vrij)
	_speelt_niet_meer(null)

# ------------------------------------------------------------------ voor het raam

## Er passen er vier. Een nieuwe komt op de plaats van de oudste.
func _bewaar_brood(letter: String, lijnen: Array) -> void:
	var al: Array = _bewaard()
	var nieuw := {"wie": letter, "lijnen": lijnen.map(func(l: PackedVector2Array) -> String: return EigenBord._schrijf(l, l.size() > 2)), "nr": int(Staat.gegevens.get("brood_nr", 0)) + 1}
	Staat.gegevens["brood_nr"] = nieuw["nr"]
	if al.size() < PLEKKEN: al.append(nieuw)
	else:
		var oudste := 0
		for i in al.size(): if int(al[i].get("nr", 0)) < int(al[oudste].get("nr", 0)): oudste = i
		al[oudste] = nieuw
	Staat.gegevens["broden"] = al
	Staat.bewaar()

## Wat er bewaard is, alleen wat klopt.
static func _bewaard() -> Array:
	var al: Variant = Staat.gegevens.get("broden", [])
	return al.filter(func(q: Variant) -> bool: return q is Dictionary and q.get("lijnen") is Array and Schrijver.bron().has(str(q.get("wie", "")) + "_los")).slice(0, PLEKKEN) if al is Array else []

var _voor_het_raam: Array[Node] = []

func zet_broden() -> void:
	if not r.op_plek() or not r.kade.has("broden"): return
	for n: Variant in _voor_het_raam: if is_instance_valid(n): n.queue_free()
	_voor_het_raam.clear()
	var al := _bewaard()
	var plekken: Array = r.kade["broden"]
	for i in mini(al.size(), plekken.size()):
		var g: Array = plekken[i]
		var laag: int = r.kade.get("broden_laag", r.wereld.laag(Vector2(g[0], g[1])) + 1)      # staat de plank achter iets, zet dan zelf "broden_laag" in <plek>.json
		if i > 0:                                            # naast elkaar zouden ze een woord zijn: er ligt altijd een rond broodje tussen
			var rond := Sprite2D.new()
			rond.texture = StrooiVlak.rond_brood(maxi(3, roundi(g[2] * 0.2)))
			rond.position = Vector2((g[0] + plekken[i - 1][0]) * 0.5, g[1] - g[2] * 0.2).round()
			rond.z_index = laag
			_in_de_plek(rond)
		var b := DeegBrood.brood(str(al[i]["wie"]), float(g[2]) * 1.6, (al[i]["lijnen"] as Array).map(EigenBord._lees))
		var keer := minf(1.0, float(g[2]) * PixelVak.PX / b.vlak().size.y) / PixelVak.PX
		b.scale = Vector2.ONE * keer
		b.position = Vector2(g[0], g[1] - b.vlak().size.y * 0.5 * keer)
		b.z_index = laag
		_in_de_plek(b)
		var knop := Raam.new()
		knop.r = r
		knop.brood = b
		knop.set_meta("van_de_plek", true)
		_voor_het_raam.append(knop)
		r._boven.add_child(knop)
		r._boven.move_child(knop, 0)

func _in_de_plek(n: Node2D) -> void:
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_voor_het_raam.append(n)
	r.wereld.toneel().add_child(n)

## Een tik op een brood voor het raam: het stuitert, het geurt, en het zegt zijn naam en zijn klank.
class Raam extends Control:
	var r: Regie
	var brood: DeegBrood
	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _has_point(p: Vector2) -> bool:
		if not is_instance_valid(r) or not is_instance_valid(brood) or not r.op_plek() or r.les() or r._wacht["soort"] in ["roep", "zelf", "schrijf"]: return false
		var v := Rect2(r.wereld.op_scherm(brood.position), Vector2.ZERO).grow(24.0)
		return v.has_point(p) and not r.verhaal_wil(p)
	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		r._stil = 0.0
		r.wereld.deeltjes().strooi("kruimel", brood.position, 5, 6.0)
		r._zeg_wie(brood.letter, brood.doe.bind("stuiter"))

# ------------------------------------------------------------------ vast klaarzetten

## De bakplaat met de eerste drie, en de vier grappige broodjes. Voor `vooruit()`: load("res://kern/regie/strooien.gd").klaar([])
static func klaar(_hoe: Array = []) -> Array[Callable]:
	var uit: Array[Callable] = [func(bij: Control) -> void:
		var v := StrooiVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		v.modulate.a = 0.01
		bij.add_child(v)
		v.leg(EERSTE)]
	for g: String in DeegBrood.GRAPPEN: uit.append(func(_bij: Control) -> void: DeegBrood.grap(g, 1, 60.0).free())
	return uit
