# SPDX-License-Identifier: GPL-3.0-or-later
class_name Sleep
extends ZeeSpel
## De sleep (docs/VERHAAL-6.md, "Zo gaat de sleep"): het kind stuurt de walvis met zijn vinger, letters haken achter de boot aan, en geven elkaar een hand.
##   await r.sleep({"zinnen": ["jij_mag_sturen"], "hand": ["ze_geven_elkaar_een_hand"]}) -> bool      de les: Miem, Ajn en Alif. Verder als ze er alle drie aan hangen en de golf voorbij is.
##                                                   De eerste bel ligt recht voor de walvis. Doet het kind niets, dan zwemt hij zelf. false = gestopt
##       "letters": ["miem", "ajn", "alif"]          alleen uit Sleep.LETTERS; de eerste is die recht voor hem
##       "mist": true, "lantaarns": ["faa", "qaaf"]  in de wolken (hoofdstukje 29): twee bootjes met een lantaarn in plaats van bellen. Waar het kind vaart wordt het helder
##       "door": true                                na de golf mag het kind (als het stuurde) meteen verder varen, met meer bellen, tot het op het vinkje tikt of twintig tellen niets doet
##       "blijft": true                              het beeld blijft staan: daarna r.sleep_weg()
##   r.grapjes["water"] = r.sleep_vrij               vrij spelen, zo lang het kind wil: acht bellen, en bij vijf gooit de staart ze weer op
## Wat er te zien is staat in ui/sleepzee.gd. De plek zegt in <plek>.json onder "sleep" waar het water begint, wat er zolang weg moet, en welke kleuren het heeft (in de mist: "sleep_wolken"; bij de rots: "sleep_rots").

## Met deze acht kan er in geen enkele volgorde iets uit grof.txt komen te staan, ook niet met een letter dubbel. Zet er dus nooit een bij (docs/VERHAAL-6.md; tests/test_sleep.gd).
const LETTERS := ["haa_dik", "qaaf", "ajn", "ghajn", "miem", "noen", "faa", "alif"]
const LES := ["miem", "ajn", "alif"]
const PLEKKEN := [Vector2(228, 0.45), Vector2(262, 0.02), Vector2(318, 0.95), Vector2(352, 0.3), Vector2(408, 0.75)]      ## x op de zee, en hoe laag op het water (0 tot 1)
const NIETS_S := 10.0                  ## s: doet het kind zo lang niets, dan zwemt de walvis zelf langs de bellen
const VANZELF_S := 1.6                 ## s: en de eerste keer al na zoveel: dan ziet het wat er gebeurt
const DRIJFT_NA := 14.0                ## s na de vorige: dan drijven de bellen langzaam naar hem toe
const WAT_NU_S := 7.0                  ## s: stuurt het kind zo lang niet terwijl het zomaar mag varen, dan zegt Stip nog eens dat het mag, en komen er geen golven meer
const GOLF_S := 15.0                   ## s: om de zoveel tellen komt er een golf, als het kind zomaar speelt
const HOE_LAAG := [0.45, 0.0, 0.95, 0.25, 0.7, 0.1, 0.85, 0.5]      ## zo laag op het water drijven de bellen, als het kind vrij vaart
const TONEN := [0, 2, 4, 7, 9]         ## elke letter die aanhaakt klinkt een beetje hoger dan de vorige

var zee: SleepZee
var greep: Greep
var _verborgen: Array = []
var _dieren: Array = []
var _letters: Array = []               ## de opschriften van borden die zolang weg zijn
var _wolken: Variant = null
var _stuurde := false
var _stil_s := 0.0
var _golf_klaar := false
var _lus := false                      ## je hoort het water langs de boot
var _klanken: Array = []               ## wat er nog gezegd moet worden

func hangt() -> bool: return is_instance_valid(r) and is_instance_valid(zee) and not zee.is_queued_for_deletion() and _is_groot(greep) and r.op_plek() and r.wereld.is_ancestor_of(zee)

## Drie soorten water: open zee, in de wolken, en bij de rots (als die er staat).
func _gegevens(mist: bool) -> Dictionary:
	var g: Dictionary = r.kade.get("sleep", {})
	if mist:                                                 # waar het kind vaart wordt het helder: het water is er dus blauwer dan de wolken eromheen
		var grijs: Dictionary = r.kade.get("sleep_wolken", {})
		var kleuren := {}
		for k: String in grijs.get("kleuren", {}): kleuren[k] = "#" + Color(str(g.get("kleuren", {}).get(k, grijs["kleuren"][k]))).lerp(Color(str(grijs["kleuren"][k])), 0.3).to_html(false)
		return g.merged(grijs, true).merged({"kleuren": kleuren}, true) if not kleuren.is_empty() else g
	var rots: String = str(r.reis.beelden.get("%s/rots" % r.reis.plek, ["niets"])[0])
	return g.merged(r.kade.get("sleep_rots", {}), true) if rots != "niets" else g

func _begin(hoe: Dictionary) -> void:
	weg(true)
	var g := _gegevens(hoe.get("mist", false))
	zee = SleepZee.van(g)
	zee.z_index = 3000
	r.wereld.toneel().add_child(zee)
	greep = Greep.new()
	greep.s = self
	_zet_groot(greep)
	greep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_leg()
	zee.walvis = Vector2(150, zee.midden())
	zee.boot = Vector2(56, zee.midden())
	if hoe.get("mist", false): zee.zet_mist(true)
	for id: String in g.get("weg", []): _verberg(id)
	for bord: String in r._opschriften:                      # en de letters op die borden: anders zweven ze los boven het water
		var o: Variant = r._opschriften[bord]
		if is_instance_valid(o) and o.visible and ["", "bord", "kaart"].any(func(q: String) -> bool: return bord + q in g.get("weg", [])):
			o.visible = false
			_letters.append(o)
	zee.zet_wie(r.wereld.dieren().keys().filter(func(id: String) -> bool: return r.wereld.dier(id) != null and r.wereld.dier(id).visible))
	for id: String in r.wereld.dieren(): if r.wereld.dier(id).visible:      # ze zitten nu in het kleine bootje
		r.wereld.dier(id).visible = false
		_dieren.append(id)
	var wolken: Node = r.wereld.toneel().get_node_or_null("zeemist")      # de mist van de plek zelf (plekken/zee/zeemist.gd)
	if wolken != null and wolken.visible:
		wolken.visible = false
		_wolken = wolken
	zee.ving.connect(_ving)
	zee.hangt.connect(_hangt)
	zee.boven.connect(func(letter: String, _nr: int) -> void: _zeg_klank(letter))
	zee.golf_af.connect(func() -> void: _golf_klaar = true)
	zee.getikt.connect(_getikt)
	_stuurde = false
	_stil_s = 0.0
	_golf_klaar = false
	if not Hoofd.rust:
		r.hoor("golf_zacht", -4.0)
		zee.modulate.a = 0.0
		zee.create_tween().tween_property(zee, "modulate:a", 1.0, 0.45)

func _leg() -> void:
	var z: Rect2 = r.wereld.zicht()
	z.size.y = minf(z.size.y, r.wereld.van_scherm(Vector2(0.0, r.paneel.position.y)).y - z.position.y)
	zee.zet_zicht(z)

func _verberg(id: String) -> void:
	if not r.wereld._dingen.has(id): return
	r.wereld.toon_ding(id, false)
	_verborgen.append(id)

func weg(meteen := false) -> void:
	if is_instance_valid(r) and r.op_plek():
		for id: String in _verborgen: r.wereld.toon_ding(id, true)
		for id: String in _dieren: if r.wereld.dier(id) != null: r.wereld.dier(id).visible = true
	for o: Variant in _letters: if is_instance_valid(o): o.visible = true
	_letters.clear()
	if is_instance_valid(_wolken): _wolken.visible = true
	_verborgen.clear()
	_dieren.clear()
	_wolken = null
	if _lus: Geluid.lus("")
	_lus = false
	for n: Variant in [zee, greep]: if is_instance_valid(n):
		if n == greep and is_instance_valid(r) and r.groot == greep: r.groot = null
		if meteen or n is Control: n.queue_free()
		else: _dooft(n)
	zee = null
	greep = null

# ------------------------------------------------------------------ wat er klinkt

func _ving(letter: String, nr: int) -> void:
	_stil_s = 0.0
	Geluid.speel("bel_plop")
	Geluid.toon("sleep_ting", TONEN[nr % TONEN.size()], -5.0)
	_zeg_klank(letter)

func _hangt(_letter: String, nr: int) -> void:
	Geluid.speel("plons_klein", -8.0)
	if nr > 0 and is_instance_valid(zee) and nr <= zee.rij.size() and SleepZee.geeft_hand(zee.rij[nr - 1]["letter"]): Geluid.speel("hand_klik", -5.0)

## Praat Stip nog, dan komt de klank erna: een letter die aanhaakt hoor je altijd.
func _zeg_klank(letter: String) -> void: if not _zegt("klank_" + letter): _klanken = [letter]

func _getikt(wat: String, nr: int) -> void:
	match wat:
		"walvis":
			zee.spuit()
			Geluid.speel("walvis_spuit", -4.0)
		"boot":
			zee.juich()
			Geluid.speel("bel_boot", -6.0)
		"letter":
			zee.hup(nr)
			_zeg_klank(zee.rij[nr]["letter"])

## Elk beeld, zolang de zee er is.
func _stap(dt: float) -> void:
	if not hangt(): return
	_leg()
	if not _klanken.is_empty() and _zegt("klank_" + _klanken[0]): _klanken.clear()
	if zee.stuurt(): _stil_s = 0.0
	elif not _praat() and zee.bezig == "" and not zee.in_golf(): _stil_s += dt
	if r.gestopt or Hoofd.rust: return
	_lus = true
	Geluid.lus("vaart", lerpf(-22.0, -4.0, clampf(zee.vaart() / 150.0, 0.0, 1.0)))

# ------------------------------------------------------------------ in het verhaal

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	var lampen: Array = hoe.get("lantaarns", [])
	var wie: Array = hoe.get("letters", LES if lampen.is_empty() else []).filter(func(l: String) -> bool: return l in LETTERS)
	_begin(hoe)
	for i in wie.size(): zee.leg_bel(wie[i], _waar(PLEKKEN[i % PLEKKEN.size()]))
	for i in lampen.size(): zee.leg_bel(lampen[i], _waar([Vector2(240, 0.1), Vector2(420, 0.9), Vector2(600, 0.4)][i % 3]), true)
	var nodig: int = mini(wie.size() + lampen.size(), SleepZee.VOL)
	zee.meest = nodig
	if not await _beeld_na_beeld(): return false
	r._zet_wacht("tik", "water")
	_hints = hoe.get("hints", []).duplicate()
	r.zeg(hoe.get("zinnen", []))
	var hand := [hoe.get("hand", [])]
	var sinds := [0.0]
	var eerst: bool = not hoe.get("mist", false)                  # in de mist kent het kind het al
	var aan := [0]
	await r.tot(func() -> bool:
		if not hangt(): return true
		var dt := minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 0.5
		r._stil = 0.0
		sinds[0] += dt
		if zee.rij.size() != aan[0]:
			aan[0] = zee.rij.size()
			sinds[0] = 0.0
			if zee.zelf and eerst and aan[0] == 1 and not _stuurde: zee.zelf = false      # nu is het kind aan de beurt
		if aan[0] >= 2 and not hand[0].is_empty() and not _praat() and _klanken.is_empty() and zee.rij[1]["vlieg"] < 0.0:
			r.zeg(hand[0])
			hand[0] = []
		if aan[0] > 0 and not _stuurde and not zee.zelf and _hint_na(_stil_s): _stil_s = 0.0
		if not zee.stuurt() and not zee.zelf and _stil_s > (VANZELF_S if eerst and aan[0] == 0 and not _stuurde else NIETS_S): zee.zelf = true
		zee.dicht_bij = 0.0 if sinds[0] < DRIJFT_NA else 9.0 if sinds[0] < DRIJFT_NA * 2.5 else 34.0      # wie rondjes vaart vindt ze vanzelf
		return aan[0] >= nodig)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	await r.tot(func() -> bool: return not hangt() or zee.rij[-1]["vlieg"] < 0.0 and _klanken.is_empty() and not _praat(), 6.0)
	if not hangt(): return false
	if not hand[0].is_empty():                               # haakten ze zo vlug aan dat Stip er niet tussen kwam, dan zegt ze het nu: je ziet ze elkaar vasthouden
		await r.zeg(hand[0])
		if r.gestopt or not hangt(): return false
	_golf_klaar = false
	r.hoor("golf_komt", -3.0)
	zee.golf()
	await r.tot(func() -> bool: return not hangt() or _golf_klaar and not _praat(), 12.0)
	if r.gestopt or not hangt(): return false
	if hoe.get("door", false) and _stuurde and not Hoofd.rust:      # wie toekeek hoeft niet nog eens twintig tellen te wachten
		await _door(wie, hoe.get("zinnen", []))
		if r.gestopt or not r.op_plek(): return false
	if not hoe.get("blijft", false):
		await r.pauze(1.2 if not hoe.get("door", false) else 0.2)
		if r.gestopt: return false
		weg()
	return true

func _beeld_na_beeld() -> bool:
	if not Hoofd.rust: await r.get_tree().process_frame
	return not r.gestopt and hangt()

func _waar(q: Vector2) -> Vector2: return Vector2(q.x, lerpf(zee.hoogst() + 8.0, zee.laagst() + 8.0, q.y))

# ------------------------------------------------------------------ zomaar spelen

func vrij() -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	_begin({})
	var wie := _wie_vaart_er_rond()
	if not Hoofd.rust: wie.shuffle()
	for i in wie.size(): zee.leg_bel(wie[i], _waar(Vector2(225.0 + i * SleepZee.RONDE / 8.0 * 0.86, HOE_LAAG[i])))
	await _vaart_rond()
	weg()
	_uitgespeeld()

## Na de les mag het kind meteen door ("door": true): dezelfde zee, dezelfde sleep, en er komen bellen bij. Niemand zegt er iets over, en het houdt op als het kind klaar is.
func _door(wie: Array, zinnen: Array = []) -> void:
	_speelt = true
	_hier = r.wereld.get_instance_id()
	_wachtte = false
	_stuurde = false
	r._zet_wacht("tik", "toeter_klaar")
	zee.meest = SleepZee.VOL
	zee.dicht_bij = 0.0
	zee.zelf = false
	var nog := _wie_vaart_er_rond()
	for l: String in wie: nog.erase(l)
	if not Hoofd.rust: nog.shuffle()
	for i in nog.size(): zee.leg_bel(nog[i], _waar(Vector2(zee.boot.x + 190.0 + i * (SleepZee.RONDE - 240.0) / nog.size(), HOE_LAAG[i % HOE_LAAG.size()])))
	await _vaart_rond(zinnen)
	_speelt = false
	if not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")

## Zo lang het kind wil. Bij vijf op een rij komt er nog een golf, en dan gooit de staart ze weer in hun bellen.
func _vaart_rond(zinnen: Array = []) -> void:
	_vinkje(greep, r.wereld.veilig().position + Vector2(6.0, 6.0))
	_golf_klaar = false
	var golf_na := [GOLF_S]
	var wacht_vol := [0.0]
	var zei := [zinnen.is_empty()]
	await _speelt_door(greep, func() -> bool:
		if not hangt(): return false
		var dt := minf(r.get_process_delta_time(), 0.5)
		if not zei[0] and _stil_s > WAT_NU_S and not _praat():      # het kind weet niet dat het nog mag: dan zegt Stip het nog eens
			zei[0] = true
			r.zeg(zinnen)
		if zee.rij.size() >= SleepZee.VOL and zee.bezig == "" and not zee.in_golf() and _klanken.is_empty() and not _praat():      # vol: nog een golf, en dan gaan ze de lucht in
			wacht_vol[0] += dt
			if wacht_vol[0] > 0.7:
				if not _golf_klaar: _golf_op()
				else:
					wacht_vol[0] = 0.0
					zee.staart()
					_golf_klaar = false
					golf_na[0] = GOLF_S
		elif zee.rij.size() >= 2 and zee.rij.size() < SleepZee.VOL and not zee.in_golf() and _stil_s < WAT_NU_S:      # stuurt er niemand, dan blijft het stil: elke golf telde als spelen, en zo zat een speler hier ruim twee minuten
			golf_na[0] -= dt
			if golf_na[0] < 0.0 and not _praat():
				golf_na[0] = GOLF_S
				_golf_op()
		if zee.rij.size() < SleepZee.VOL and not zee.in_golf(): _golf_klaar = false
		return zee.stuurt() or zee.vaart() > 40.0 or zee.bezig != "" or zee.in_golf() or _praat())

## De acht letters, maar alleen wie het kind al kent: in hoofdstukje 28 slaapt Ghajn nog. Voor wie er niet is komt er een tweede bij van de nieuwste (een letter dubbel mag, zie LETTERS).
static func _wie_vaart_er_rond() -> Array:
	var thuis: Array = Staat.gegevens["thuis"]
	var kent := LETTERS.filter(func(l: String) -> bool: return l in thuis)
	if kent.is_empty(): return LETTERS.duplicate()
	var nieuwste: String = kent.reduce(func(a: String, b: String) -> String: return a if thuis.find(a) > thuis.find(b) else b)
	while kent.size() < LETTERS.size(): kent.append(nieuwste if kent.count(nieuwste) < 2 else kent[kent.size() % 4])
	return kent

func _golf_op() -> void:
	Geluid.speel("golf_komt", -3.0)
	zee.golf()

# ------------------------------------------------------------------ de vinger

## Ligt onzichtbaar over de plek heen, tot aan de balk.
class Greep extends Control:
	const RAND := 14.0                         ## eenheden
	var s: Sleep
	var _vinger := -1
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func _has_point(p: Vector2) -> bool: return s.hangt() and p.y < s.r.paneel.position.y
	func ga_weg() -> void: s.weg()
	func vlakken() -> Dictionary:
		if not s.hangt() or s.r._wacht["wat"] != "water": return {}
		var i := s.zee.dichtstbij()                          # daar mag het kind heen: de proefspeler tikt er een aan
		if i < 0: return {}
		var v := s.zee.bel_vlak(i)
		var p: Vector2 = s.r.wereld.op_scherm(v.position)
		var scherm := Rect2(8, 60, size.x - 16.0, s.r.paneel.position.y - 70.0)
		var m: Vector2 = (p + v.size * float(s.r.wereld.maat()) * 0.5).clamp(scherm.position + Vector2(24, 24), scherm.end - Vector2(24, 24))
		return {"ding:water": Rect2(m - Vector2(24, 24), Vector2(48, 48))}
	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or not s.hangt(): return
		var hier: Vector2 = s.r.wereld.van_scherm(e.position) if e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag else Vector2.ZERO
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			var nr: int = e.index if e is InputEventScreenTouch else 0
			if e.pressed and (e.position.x < RAND or e.position.x > size.x - RAND): return      # hier houdt het kind zijn toestel vast: een duim stuurt niet
			if e.pressed:                                    # ligt er al een vinger, dan gaat deze voor
				_vinger = nr
				s._stuurde = true
				Geluid.speel("water_tik", -8.0)
				s.zee.druk(hier)
			elif not e.pressed and nr == _vinger: _los()
		elif _vinger >= 0 and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion): s.zee.stuur(hier)
	func _los() -> void:
		_vinger = -1
		if s.hangt(): s.zee.laat_los()
	func _notification(wat: int) -> void: if wat == NOTIFICATION_APPLICATION_FOCUS_OUT and _vinger >= 0: _los()
	func _process(delta: float) -> void: s._stap(minf(delta, 0.5) if not Hoofd.rust else 0.5)

# ------------------------------------------------------------------ vast klaarzetten

## Voor `vooruit()` van een hoofdstukje: load("res://kern/regie/sleep.gd").klaar()
static func klaar(_hoe: Array = []) -> Array[Callable]:
	var uit: Array[Callable] = [func(_bij: Control) -> void:
		SleepBeeld.walvis(1.0)
		SleepBeeld.walvis(0.0), func(_bij: Control) -> void:
		SleepBeeld.boot()
		SleepBeeld.bel(), func(_bij: Control) -> void:
		SleepBeeld.staart()
		SleepBeeld.staart(true)
		SleepBeeld.lantaarnboot()]
	for r_ in range(3, 8): uit.append(func(_bij: Control) -> void: SleepBeeld.spat(r_))
	return uit
