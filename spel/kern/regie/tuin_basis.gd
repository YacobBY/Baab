# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinBasis
extends RefCounted
## Wat de spelstukken van verhaal 2 samen gebruiken: het tekenvlak ophangen, zomaar spelen, wat er los in beeld hangt, en letters vast uitrekenen.
## De spelstukken zelf staan elk in een eigen bestand: tuin_vegen.gd, tuin_groeien.gd, tuin_ruilen.gd, tuin_gat.gd (met tuin_rand.gd) en tuin_instap.gd. De regie maakt er een als het nodig is:
##   r.tuinwerk("ruilen")       wat er waar in zit zegt tuinwerk.gd
## Het was een bestand. Dat inlezen duurde op een trage telefoon ruim een halve tel aan een stuk, en al die tijd stond alles stil. Nu gaat het in stukken, met steeds een paar beelden
## ertussen, en leest een hoofdstukje alleen wat het nodig heeft (VERHAAL_2 in hoofd.gd). Noem het ene stuk dus niet bij naam in het andere: dan komen ze weer samen mee. Bouw ze ook niet op
## elkaar: wat er onder zit rekent de motor bij elk nieuw stuk weer helemaal uit.

var r: Regie

func _init(regie: Regie) -> void: r = regie

## Dit tekenvlak ligt nu voor het kind.
func _hang(v: TekenVlak) -> void:
	r.sluit_vlak()
	v.kent = PackedStringArray(Staat.gegevens["thuis"])
	v.eigen_hulp = true
	r.vlak = v
	r._boven.add_child(v)
	r._leg_vlak()

## Een beeld later is er weer tijd voor het volgende stukje werk. `onzichtbaar`: het vlak komt straks pas op. false = het verhaal ging intussen weg, of dit vlak is er niet meer.
func _beeld_later(v: Variant, onzichtbaar := false) -> bool:
	if Hoofd.rust: return not r.gestopt
	if onzichtbaar: r._dekking(v, 0.0)
	await r.get_tree().process_frame
	return not r.gestopt and is_instance_valid(v) and r.vlak == v

# ------------------------------------------------------------------ zomaar spelen

## Het kind speelt met iets dat vrij is: de ruit, het lege stokje, het bord van het bloembed. Het verhaal houdt dat niet op, en andersom ook niet: tikt het kind op het vinkje, loopt
## het weg, gaat het verhaal verder, of doet het een tijdje niets, dan is het klaar.
const UITGESPEELD_S := 20.0

var _speelt := false
var _hier := 0                         ## op deze plek
var _ding := ""                        ## met dit ding
var _wachtte := false                  ## het verhaal wachtte op het kind toen het begon te spelen
var _niets_s := 0.0

func _mag_spelen() -> bool:
	if r.gestopt or _speelt or r.les() or r._wacht["soort"] in ["roep", "zelf", "schrijf"]: return false
	_speelt = true
	_hier = r.wereld.get_instance_id()
	_wachtte = r.wachten.wacht_nu
	_niets_s = 0.0
	_ding = ""                                                   # hierop tikte het kind net
	for id: String in r._zei_bij: if _ding == "" or r._zei_bij[id] > r._zei_bij[_ding]: _ding = id
	if not _wachtte: r._zet_wacht("tik", "toeter_klaar")     # niemand wacht: dan lijkt het voor de proefspeler alsof er niets meer gebeurt
	return true

func _speelt_nog(v: Variant) -> bool: return _nog_vrij() and is_instance_valid(v) and not v.is_queued_for_deletion() and r.vlak == v

## Ging het verhaal intussen verder, dan zijn het bord en het tekenvlak nu van het verhaal: vraag dit na elke await, voor je er iets mee doet.
func _nog_vrij() -> bool:
	if not _speelt or r.gestopt or not is_instance_valid(r.wereld) or r.wereld.get_instance_id() != _hier: return false
	return not _wachtte or r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""

## Wacht tot `klaar` waar is. false = het kind is uitgespeeld, of er gebeurt nu iets anders.
func _speelt_tot(v: TekenVlak, klaar: Callable) -> bool:
	_zet_vinkje(v)
	var hij := [v]                                               # in een rij: is het vlak weg, dan houdt het wachten op
	await r.tot(func() -> bool:
		if klaar.call() or not _speelt_nog(hij[0]): return true
		r._stil = 0.0                                            # zolang het speelt komen er geen hints van het verhaal
		var bezig: bool = hij[0].stilte() < 0.5 or r._spreekt != "" or Hoofd.nu.blad() != null
		_niets_s = 0.0 if bezig else _niets_s + minf(r.get_process_delta_time(), 0.5)
		return _niets_s > UITGESPEELD_S)
	return klaar.call() and _speelt_nog(hij[0])

## Een vinkje op de hoek, net als bij de toeter. Het heet ook zo: dan weet de proefspeler wat het is.
func _zet_vinkje(v: TekenVlak) -> void:
	if v.has_node("toeter_klaar"): return
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.position = Vector2(-4.0, -16.0)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_speelt = false)
	v.add_child(k)

func _speelt_niet_meer(v: Variant) -> void:
	_speelt = false
	r._zei_bij.erase(_ding)                                      # het mag meteen nog eens, zo vaak als het kind wil
	if not _wachtte and not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")
	if is_instance_valid(v) and r.vlak == v: r.sluit_vlak()

# ------------------------------------------------------------------ wat meer spelstukken nodig hebben

## Andere letters op het grote bord. Het bordwerk weet dan ook welk woord het is.
func _zet_bord(w: Dictionary, s: Schrift, standen: Array) -> void:
	r.bordwerk()._woord = w
	r.bordwerk()._zet(r.bord, s, standen)

static func _allemaal(stand: String, w: Dictionary) -> Array: return w["letters"].map(func(_l: Dictionary) -> String: return stand)

## Wat hier los in beeld hangt: lichtjes, plaatjes, letters op de rand. Gaat weg als het stuk klaar is.
var _los: Array[Node] = []

func _hang_los(n: Node) -> Node:
	_los.append(n)
	r._boven.add_child(n)
	return n

func _ruim_los() -> void:
	for n: Variant in _los:
		if not is_instance_valid(n): continue
		if n is TekenLicht.Zwever: n.ga_weg()
		else: _dooft(n)
	_los.clear()

static func _dooft(n: CanvasItem) -> void:
	if Hoofd.rust or not n.is_inside_tree(): return n.queue_free()
	var t := n.create_tween()
	t.tween_property(n, "modulate:a", 0.0, 0.25)
	t.tween_callback(n.queue_free)

## Een woord onthoudt hoe zijn letters eruitzien, want dat uitrekenen duurt op een trage telefoon een tiende tel per letter. Ook een woord dat hier wat anders ligt wordt dus maar een keer gemaakt.
static var _gemaakt := {}

static func _een_keer(sleutel: Array, maak: Callable) -> Schrift:
	if not _gemaakt.has(sleutel): _gemaakt[sleutel] = maak.call()
	return _gemaakt[sleutel]

## In welke letters deze twee woorden verschillen, en welke daarvan nog kaal zijn als het kind kiest.
static func _paar(w: Dictionary, a: Dictionary) -> Array: return range(w["letters"].size()).filter(func(i: int) -> bool: return w["letters"][i]["wie"] != a["letters"][i]["wie"])

static func _hokje_van(w: Dictionary, i: int) -> Dictionary:
	for h: Dictionary in w["hokjes"]: if i in h["letters"]: return h
	return {}

## De gouden letter vliegt met een boog van hier naar daar.
func _vlieg_plaat(teken: String, hoog: float, van: Vector2, naar: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = TekenVlak.plaat(teken, hoog)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	s.position = van
	r._boven.add_child(s)
	r.hoor("zwiep")
	var top := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 70.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = van.lerp(top, d).lerp(top.lerp(naar, d), d), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 1.2)
	if is_instance_valid(s): s.queue_free()

# ------------------------------------------------------------------ vast klaarzetten

## Het bord onder de hand rekent een letter pas uit als hij er komt te staan. Hier gebeurt dat vast, letter voor letter, op een vlak dat niemand ziet.
## `soort` = de klasse van het tekenvlak, `leg` = func(v): zo ligt het woord erop, `borden` = [woord, func() -> Schrift, standen] van alles wat erop kan komen te staan.
static func _bord_klaar(leg: Callable, soort: GDScript, borden: Array) -> Array[Callable]:
	var hier := [null]
	var uit: Array[Callable] = [func(bij: Control) -> void:
		var v: TekenVlak = soort.new()
		v.stijl = "hout"
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		v.hide()
		bij.add_child(v)
		leg.call(v)
		hier[0] = v]
	var al := {}
	for q: Array in borden: for k in q[2].size():
		var er := func(n: int) -> bool: return n >= 0 and n < q[2].size() and q[2][n] in ["goud", "kaal"]
		var zo := [q[1], k, q[2][k], er.call(k - 1), er.call(k + 1)]      # wie er naast hem ligt hoort erbij: daar loopt de glans in door
		if not er.call(k) or al.has(zo): continue
		al[zo] = true
		uit.append(func(_bij: Control) -> void:
			if not is_instance_valid(hier[0]): return
			var b: TekenBord = hier[0].bord
			b.zet_los(q[0], q[1].call(), q[2])
			b._s.plaat(k, b._maat, b._stijl(k))
			if q[2][k] == "kaal" and Schrift.klinker(q[0], k) != "": b._s.plaat(k, b._maat, "streepje"))
	uit.append(func(_bij: Control) -> void: if is_instance_valid(hier[0]): hier[0].show())
	return uit

## Het grote bord met dit woord erop, een beeld lang achter wat er te zien is. `gloed` = van deze letter ook het licht eromheen: dat hoort er bij als het hele bord even oplicht.
static func _zet_vast(bij: Control, w: Dictionary, s: Schrift = null, standen: Array = _allemaal("goud", w), gloed := -1) -> void:
	var b := Bord.new()
	b.size = Regie.maten(bij.size)["bord"]
	bij.add_child(b)
	b.zet_los(w, s if s != null else Schrift.woord(str(w["latijn"])), standen)
	if gloed >= 0: b._s.plaat(gloed, b._maat, "gloed" if standen[gloed] == "goud" else "gloed_kaal")
	if "kaal" not in standen: b.toon_plaatje(str(w.get("plaatje", "")))      # als het voorgelezen is komt zijn plaatje erboven

func _toon(woord: String) -> void:
	r.sluit_bord()
	if not Woorden.woord(woord).is_empty(): r.toon_bord(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
