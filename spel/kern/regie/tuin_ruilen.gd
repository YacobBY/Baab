# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinRuilen
extends TuinBasis
## Twee lichtjes ruilen, en er staat een ander woord. Een spelstuk van verhaal 2: zie tuin_basis.gd.

## Twee kale tandjes, en boven het bord zweven twee lichtjes: een voor boven en een voor onder. Het kind zet er een bij het eerste tandje, en het andere vliegt zelf naar het tweede,
## aan de andere kant. `woord` = wat het moet worden, `anders` = wat er ook kan staan. `hoe`:
##   zinnen   wat Stip zegt terwijl het kind al mag kiezen
##   zeg      func(keer): het bord zei het andere woord, voor de zoveelste keer. Het bord mag daarin dicht
##   helpt    "noen": na twee keer komt deze letter naast het bord staan; na drie gloeit er een zacht plekje
##   vrij     true = het kind speelt ermee: het kiest een keer, en het is klaar
## Geeft hoe vaak het eerst het andere woord werd, en het bord staat er groot; -1 = gestopt. Met `vrij`: 1 = het andere woord, 0 = het eerste, en het bord is weer weg.
func ruil_lichtjes(woord: String, anders: String, hoe := {}) -> int:
	var vrij := bool(hoe.get("vrij", false))
	if r.gestopt or vrij and not _mag_spelen(): return -1
	var w := Woorden.woord(woord)
	var a := Woorden.woord(anders)
	var paar := _paar(w, a)
	var b := r.bordwerk()
	var keer := 0
	var uit := -1
	while not r.gestopt:
		if r.bord == null or not is_instance_valid(r.bord) or not r.bord.woord in [woord, anders]:
			_toon(anders)
			await r.pauze(0.7)
			if vrij and not _nog_vrij(): break
		await _lichtjes_eraf(w, paar)
		if vrij and not _nog_vrij(): break
		var wie := await _kies_lichtje(w, a, paar, keer, hoe)
		if wie == "" or vrij and not _nog_vrij(): break
		var werd := woord if wie == w["letters"][paar[0]]["wie"] else anders
		_zet_bord(Woorden.woord(werd), Schrift.woord(werd), _allemaal("goud", w))
		r.sluit_vlak()
		await r.bord_klein(false)
		if vrij and not _nog_vrij(): break
		await r.zeg_woord()
		if r.gestopt: break
		if werd == woord:
			uit = keer
			break
		keer += 1
		Staat.tel("andere_puntje")
		if vrij:
			uit = 1
			break
		if keer == 2 and hoe.has("helpt"): b.komt_kijken(str(hoe["helpt"]))      # eerst staat hij er, dan zegt Stip dat je naar hem moet kijken
		if hoe.has("zeg"): await hoe["zeg"].call(keer)
	b.niemand_kijkt()
	_ruim_los()
	if not vrij: return uit if not r.gestopt else -1
	_speelt_niet_meer(null)
	if r.op_plek() and is_instance_valid(r.vlak) and r.vlak is Ruilvlak: r.sluit_vlak()      # ging het verhaal al verder, dan ligt er een ander, en dat blijft
	if r.op_plek() and is_instance_valid(r.bord) and r.bord.woord in [woord, anders]: r.sluit_bord()
	return uit if not r.gestopt else -1

## Dit woord, maar deze letters zijn hun lichtjes kwijt.
static func _kaal_schrift(w: Dictionary, wie: Array) -> Schrift: return _een_keer(["kaal", w["latijn"], wie], func() -> Schrift:
	var s := Schrift.new(w["teken"], w["letters"])
	for i: int in wie: s.letters[i]["lichtjes"] = PackedVector2Array()
	return s)

static func _kale_streken(w: Dictionary, wie: Array) -> Streken: return _een_keer(["streken", w["latijn"], wie], func() -> Streken:
	var goed := Streken.van_woord(w) as Streken
	if goed == null: return null
	var s := Streken.new(w)
	for i in goed.lijnen.size():
		s.zet(i, goed.lijnen[i], PackedVector2Array() if i in wie else Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * (goed.letters[i]["lichtjes"] as PackedVector2Array))
		s.zet_streepje(i, goed.tekens[i])
	return s) as Streken

static func _nog_kaal(w: Dictionary, paar: Array) -> Array: return range(w["letters"].size()).map(func(i: int) -> String: return "kaal" if i in paar else "goud")

## Op het grote bord springen de twee lichtjes van hun tandje, en blijven erboven hangen. De streepjes zijn ook weg.
func _lichtjes_eraf(w: Dictionary, paar: Array) -> void:
	if r.gestopt: return
	var b := r.bord
	var van: Array = paar.map(func(i: int) -> Vector2: return b.lichtje_plek(i)[0] if not b.lichtje_plek(i).is_empty() else b.vak(i).get_center())
	_ruim_los()
	r.hoor("lichtje_op")
	_zet_bord(w, _kaal_schrift(w, paar), _nog_kaal(w, paar))
	var top := b.get_global_rect().position.y - 18.0
	for k in paar.size():
		var z: TekenLicht.Zwever = _hang_los(TekenLicht.Zwever.new())
		z.kom(van[k], Vector2(b.vak(paar[k]).get_center().x + (14.0 if k == 0 else -14.0), top))
	await r.pauze(0.95)

## Een tekenvlak met twee lichtjes erin. Het kind mag ze allebei oppakken: het zijn dezelfde.
class Ruilvlak extends TekenVlak:
	var tweede: TekenLicht.Lichtje         ## dat andere, dat straks zelf naar het tweede tandje vliegt

	## Het hele woord staat erop, dus de letters zijn klein: dan is het tandje van licht dat ook.
	func _leg_letter() -> void:
		super()
		_dik = minf(_schaal * TekenLicht.DIK * 1.12, _dik)
		_maak_veld(Vector2i((size / PX).ceil()).maxi(1))

	func leg_ruil(w: Dictionary, paar: Array) -> void:
		leg_bord(w, TuinRuilen._nog_kaal(w, paar), {"heel": true, "letters": TuinRuilen._kale_streken(w, paar)})
		gaatje = false
		vraag_letter(paar[0], "gleuf", true)

	func hang_op(p1: Vector2, p2: Vector2) -> void:
		for q: Array in [[_zwever, p1], [tweede, p2]]:
			if q[0] == null: continue
			q[0].position = q[1]
			q[0].zweef()

	func _neer(p: Vector2, vinger: int) -> void:
		if _zwever != null and tweede != null and tweede.position.distance_to(p) < _zwever.position.distance_to(p):
			var t := _zwever
			_zwever = tweede
			tweede = t
		super(p, vinger)

## Het bord vult het tekenvlak. Geeft welke letter het eerste tandje werd, en dan staat het hele woord er al; "" = gestopt.
func _kies_lichtje(w: Dictionary, a: Dictionary, paar: Array, keer: int, hoe: Dictionary) -> String:
	var b := r.bordwerk()
	var een: int = paar[0]
	var twee: int = paar[1]
	var wie := str(w["letters"][een]["wie"])
	b._woord = w
	await r.bord_klein(true)
	if r.gestopt or hoe.get("vrij", false) and not _nog_vrij(): return ""
	var v := Ruilvlak.new()
	v.stijl = "hout"
	_hang(v)
	if not Hoofd.rust: r._dekking(v, 0.0)                       # hij komt straks pas op
	b._luister_naar(v)
	await r.get_tree().process_frame                         # het woord en de lichtjes een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v) or hoe.get("vrij", false) and not _nog_vrij(): return ""
	var ook := "%s_%s" % [a["letters"][een]["wie"], a["letters"][een]["vorm"]]
	v.wenk = keer >= 3
	v.leg_ruil(w, paar)
	if not Hoofd.rust: await r.get_tree().process_frame      # en de lichtjes en het gefluister nog een later
	if r.gestopt or not is_instance_valid(v) or hoe.get("vrij", false) and not _nog_vrij(): return ""
	v.ook = [ook]
	r.bord.licht_vak(een)
	for n: Variant in _los: if is_instance_valid(n): n.queue_free()      # ze hangen nu in het tekenvlak
	_los.clear()
	v.tweede = v._nieuw_lichtje(Vector2.ZERO)
	v.laat_zweven(v.global_position)
	var hang := func() -> void:
		var m := v.bord.position.x + v.bord.vlak_van(een).get_center().x
		v.hang_op(Vector2(m - 26.0, 40.0), Vector2(m - 86.0, 44.0))
	hang.call()
	v.resized.connect(hang)
	r._kom_op(v)
	b._bord_fluistert(true)
	var eerste := _hokje_van(w, een)
	var fluister := func() -> void: await b._klinkt(str(eerste["klank"]), str(eerste["tekst"]), Praten.ZACHT)
	var begin := func() -> void:
		await fluister.call()
		if keer == 0: await r.zeg(hoe.get("zinnen", []))
	begin.call()
	v.lichtje_geland.connect(func(_nr: int) -> void:            # het ene ligt: dan weet het andere waar het hoort
		if v.tweede == null: return
		if r._spreekt != "stip": r.zeg_nu([])                    # het kind koos al: wat Stip nog wilde vragen hoeft niet meer
		var boven: bool = v._boven(v._lichtjes[-1].naar)
		var t := "%s_%s" % [(w if boven == _staat_boven(w, een) else a)["letters"][twee]["wie"], w["letters"][twee]["vorm"]]
		Geluid.speel("lichtje_vlieg")
		v.tweede.vlieg(v.bord.past(twee) * Schrijver.puntjes(t)[0], 0.6, func(_l: TekenLicht.Lichtje) -> void: Geluid.toon("lichtje_land", 4, 0.0)))
	var u: Dictionary
	if hoe.get("vrij", false):
		var klaar := [{}]
		v.klaar.connect(func(q: Dictionary) -> void: klaar[0] = q, CONNECT_ONE_SHOT)
		u = klaar[0] if await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty()) else {}
		u = klaar[0]
	else: u = await b._tot_klaar(v, wie, fluister)
	b._bord_fluistert(false)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var werd: Dictionary = w if u["letter"] == wie else a
	r.hoor("letter_" + str(u["letter"]))
	await r.pauze(0.15)
	if r.gestopt or not is_instance_valid(v): return ""
	v.bord.zet_los(werd, Streken.van_woord(werd), _nog_kaal(w, paar))
	v._licht.hide()
	for l: TekenLicht.Lichtje in v._lichtjes + [v.tweede]: if is_instance_valid(l): l.hide()
	_zet_bord(werd, Schrift.woord(Woorden.id(werd)), _nog_kaal(w, paar))
	for i: int in paar:
		if r.gestopt or not is_instance_valid(v): return ""
		r.bord.zet_letter(i, "goud")
		await v.streepje_erbij(i)
	return str(u["letter"]) if not r.gestopt else ""

static func _staat_boven(w: Dictionary, i: int) -> bool:
	var t := "%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]]
	return Schrijver.staat_boven(t, Schrijver.puntjes(t)[0], Schrijver.romp(t))

# ------------------------------------------------------------------ vast klaarzetten

## "ruil:nabaat:banaat"
static func klaar(hoe: Array) -> Array[Callable]:
	var w := Woorden.woord(str(hoe[0]))
	var a := Woorden.woord(str(hoe[1]))
	var paar := _paar(w, a)
	var kaal := _nog_kaal(w, paar)
	var goud := _allemaal("goud", w)
	var zoekt := kaal.duplicate()
	zoekt[paar[0]] = "weg"                                   # zolang het kind kiest is het eerste tandje van licht, en ligt het niet op het bord
	var kale := func() -> Schrift: return _kale_streken(w, paar)
	var goed: Array = [w, a].map(func(q: Dictionary) -> Callable: return func() -> Schrift: return Streken.van_woord(q))
	var uit := _bord_klaar(func(v: TekenVlak) -> void: (v as Ruilvlak).leg_ruil(w, paar), Ruilvlak, [[w, kale, zoekt], [w, kale, kaal], [w, goed[0], kaal], [a, goed[1], kaal], [w, goed[0], goud], [a, goed[1], goud]])
	for q: Dictionary in [w, a]: uit.append(func(bij: Control) -> void: _zet_vast(bij, q))
	for k in kaal.size() + 1: uit.append(func(bij: Control) -> void: _zet_vast(bij, w, _kaal_schrift(w, paar), kaal, k - 1))
	for q: Dictionary in [w, a]: uit.append(func(bij: Control) -> void: _zet_vast(bij, q, null, kaal))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(str(w["letters"][paar[0]]["wie"]), 36.0)))      # wie er komt kijken als het niet lukt
	return uit
