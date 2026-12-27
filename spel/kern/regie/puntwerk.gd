# SPDX-License-Identifier: GPL-3.0-or-later
class_name Puntwerk
extends TuinBasis
## Een bord met een kaal tandje, en het kind kiest de lichtjes: hoeveel, en aan welke kant (docs/VERHAAL-4.md: het bed van de beer met vier uitkomsten, en de ijskar, waar het tandje midden
## in het woord staat). Elke keuze is een echt woord, en er gebeurt iets. Bij elk woord wisselen de klinkertekens mee.
##   var wie := await r.kies_puntjes("nawm", 0, {"anders": {"baa": "boem", "jaa": "jawm", "thaa": "thoem"}, "zinnen": ["luister_naar_het_bed"], "zeg": func(wie, keer): ...})
##   var wie := await r.kies_puntjes("kabier", 1, {"anders": {"thaa": "kathier"}, "zweven": 3, "zeg": func(wie, keer): ...})
##   var wie := await r.kies_puntjes("chajr", 1, {"vast": 1, "elders": {2: {"zaaj": "choebz"}}, "helpt": "jaa", "zeg": func(wie, keer): ...})
## `woord` = wat het moet worden, `i` = de plek van het tandje. `hoe`:
##   anders    wie het ook mag worden, en welk woord er dan staat      zinnen   wat Stip zegt terwijl het kind al mag kiezen (de eerste keer)
##   zeg       func(wie, keer): er staat een ander woord, en het bord las het al voor. Het bord mag daarin dicht. Daarna hupt het lichtje er weer af
##   zweven    zoveel lichtjes hangen er al boven het bord; zijn ze op, dan komen er meer van de toren
##   helpt     "noen": wie er na twee keer naast het bord komt staan (anders de letter van `woord`); na drie keer gloeit er een zacht plekje
##   vast      zoveel lichtjes zitten er al onder het tandje, en die blijven (het vlaggetje van verhaal 5: een). Het kind zet er nog bij wat erboven zweeft
##   elders    {2: {"zaaj": "choebz"}}: het lichtje mag ook boven letter 2, en dan wordt die Zaaj en staat er dat woord. Het bord fluistert dan het hele woord, tot het eind
##   vrij      true = het kind speelt ermee (r.grapjes): het kiest een keer, en het bord gaat weer weg
## Het bord fluistert eerst het begin van het woord, en nog eens als het stil blijft, of als er een letter kwam kijken die hier niet hoort. Niemand zegt wie het is.
## Geeft wie het werd: "noen", en dan hangt het bord er groot, klaar voor r.lees(). "" = gestopt.

var _w := {}
var _i := 0
var _elders := {}                      ## letter van het bord -> wie dat ook mag worden
var _vast := 0
var _was_elders := -1                  ## daar lag het lichtje de vorige keer

func kies(woord: String, i: int, hoe := {}) -> String:
	var vrij := bool(hoe.get("vrij", false))
	if r.gestopt or vrij and not _mag_spelen(): return ""
	_w = Woorden.woord(woord)
	_i = i
	var b := r.bordwerk()
	var goed := str(_w["letters"][i]["wie"])
	var woorden: Dictionary = {goed: woord}.merged(hoe.get("anders", {}))
	_vast = int(hoe.get("vast", 0))
	for k: int in hoe.get("elders", {}):
		_elders[k] = hoe["elders"][k].keys()[0]
		woorden.merge(hoe["elders"][k])
	var uit := ""
	var keer := 0
	while not r.gestopt:
		if vrij and not _nog_vrij(): break
		await _lichtjes_eraf(woorden, int(hoe.get("zweven", 1)))
		if r.gestopt or vrij and not _nog_vrij(): break
		var wie := await _kiest(woorden, keer, hoe)
		if wie == "" or vrij and not _nog_vrij(): break
		var werd := Woorden.woord(str(woorden[wie]))
		if not is_instance_valid(r.bord): break              # het bord is van het verhaal, en al weg
		if wie != goed or vrij:                              # het hele woord staat er meteen, met zijn eigen klinkertekens
			_zet_bord(werd, Schrift.woord(Woorden.id(werd)), _allemaal("goud", werd))
			r.sluit_vlak()
			await r.bord_klein(false)
			if vrij and not _nog_vrij(): break
			await r.zeg_woord()
			if r.gestopt: break
		if wie == goed or vrij:
			uit = wie
			if vrij and hoe.has("zeg") and _nog_vrij(): await hoe["zeg"].call(wie, 1)
			break
		keer += 1
		Staat.tel("andere_puntje")
		if keer == 2: b.komt_kijken(str(hoe.get("helpt", goed)))      # eerst staat hij er, dan zegt Stip dat je naar hem moet kijken
		if hoe.has("zeg"): await hoe["zeg"].call(wie, keer)
	b.niemand_kijkt()
	_ruim_los()
	if vrij:
		_speelt_niet_meer(null)
		if r.op_plek() and is_instance_valid(r.vlak) and r.vlak is Puntjesvlak: r.sluit_vlak()      # ging het verhaal al verder, dan ligt er een ander, en dat blijft
		if r.op_plek() and is_instance_valid(r.bord) and r.bord.woord in woorden.values(): r.sluit_bord()
	return uit if not r.gestopt else ""

## Zo staat het bord erbij als het kind kiest: het tandje is een gat, en bij wie in dit hokje zit hangt het klinkerteken nog van de keuze af.
func _open_standen(woorden: Dictionary) -> Array:
	var kaal := _wisselt(woorden)
	return range(_w["letters"].size()).map(func(k: int) -> String: return "gat" if k == _i else "kaal" if k in kaal else "goud")

## Bij welke letters staat er in een ander woord een ander klinkerteken? Dat weet het kind dus nog niet.
func _wisselt(woorden: Dictionary) -> Array:
	return range(_w["letters"].size()).filter(func(k: int) -> bool: return k != _i and woorden.values().any(func(q: String) -> bool: return Schrift.klinker(Woorden.woord(q), k) != Schrift.klinker(_w, k)) and Schrift.klinker(_w, k) != "")

## Hangt het bord er al, dan springen zijn lichtjes van het tandje en blijven erboven hangen. Anders komt het nu, met een kaal tandje.
func _lichtjes_eraf(woorden: Dictionary, zweven: int) -> void:
	var standen := _open_standen(woorden)
	var van: Array = []
	if r.bord == null or not is_instance_valid(r.bord) or not r.bord.woord in woorden.values():
		r.sluit_bord()
		r.toon_bord(Woorden.id(_w), standen)
		await r.pauze(0.35)
		if r.gestopt or not is_instance_valid(r.bord): return
	elif not r.bord.letter_stand(_i) in ["gat", "weg"]:
		van = Array(r.bord.lichtje_plek(_i if _was_elders < 0 else _was_elders))
		r.hoor("zwiep")
	_zet_bord(_w, Schrift.woord(Woorden.id(_w)), standen)
	_ruim_los()
	r.hoor("lichtje_op")
	var top := r.bord.get_global_rect().position.y - 16.0
	if _vast > 0:                                            # wat er al zat blijft, precies onder het midden
		var al: Array = Array(r.bord.lichtje_plek(_i))
		var hier: Vector2 = al.reduce(func(a: Vector2, b: Vector2) -> Vector2: return a + b, Vector2.ZERO) / maxf(1.0, al.size())
		(_hang_los(TekenLicht.Zwever.new()) as TekenLicht.Zwever).kom(hier, hier)
	var n := maxi(maxi(1, zweven), van.size())
	var boven: float = r.bord.vak(_i).get_center().x if _elders.is_empty() else r.bord.get_global_rect().end.x - 40.0      # kan het ook ergens anders heen, dan niet boven het tandje
	for k in n:
		var z: TekenLicht.Zwever = _hang_los(TekenLicht.Zwever.new())
		z.kom(van[k] if k < van.size() else r.bord.vak(_i).get_center(), Vector2(boven + (k - (n - 1) * 0.5) * 30.0, top))
	await r.pauze(0.8)

## Het begin van het woord, tot en met het stukje waar het tandje in zit: "na", of "ka, bie".
func _fluistert() -> void:
	for h: Dictionary in _w["hokjes"]:
		if r.gestopt or not await r.bordwerk()._klinkt(str(h["klank"]), str(h["tekst"]), Praten.ZACHT) or _i in h["letters"] and _elders.is_empty(): return

func _kiest(woorden: Dictionary, keer: int, hoe: Dictionary) -> String:
	var b := r.bordwerk()
	var vrij := bool(hoe.get("vrij", false))
	var l: Dictionary = _w["letters"][_i]
	var vorm := str(l["vorm"])
	var standen := _open_standen(woorden)
	b._woord = _w
	await r.bord_klein(true)
	if r.gestopt or vrij and not _nog_vrij(): return ""
	var v := Puntjesvlak.new()
	v.stijl = "hout"
	_hang(v)
	b._luister_naar(v)
	if not await _beeld_later(v, true): return ""            # het woord een beeld later: samen is het voor een trage telefoon te veel
	if not is_instance_valid(r.bord) or vrij and not _nog_vrij(): return ""      # het verhaal ging intussen verder, en deed het bord dicht
	var ook: Array = woorden.keys().filter(func(q: String) -> bool: return q != l["wie"] and not q in _elders.values()).map(func(q: String) -> String: return "%s_%s" % [q, vorm])
	v.wenk = keer >= 3
	v.leg_bord(_w, standen, {"schrijft": [_i], "ook": ook, "heel": true, "ook_woorden": woorden.values()})
	v.gaatje = false
	v.vraag_letter(_i, "gleuf", true)
	v.ook = ook
	r.bord.licht_vak(_i)
	if v.andere.is_connected(b._andere): v.andere.disconnect(b._andere)
	v.andere.connect(_komt_kijken)
	var n := _los.filter(func(q: Variant) -> bool: return is_instance_valid(q)).size()
	for q: Variant in _los: if is_instance_valid(q): q.queue_free()      # ze hangen nu in het tekenvlak
	_los.clear()
	v.hang_op(maxi(1, n - int(_vast > 0)))
	v.zet_vast(_vast, _elders)
	r._kom_op(v)
	b._bord_fluistert(true)
	var begin := func() -> void:
		await _fluistert()
		if keer == 0 and not r.gestopt and r.vlak == v: await r.zeg(hoe.get("zinnen", []))
	begin.call()
	var u := {}
	if vrij:
		var klaar := [{}]
		v.klaar.connect(func(q: Dictionary) -> void: klaar[0] = q, CONNECT_ONE_SHOT)
		await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty())
		u = klaar[0]
	else: u = await b._tot_klaar(v, str(l["wie"]), _fluistert)
	b._bord_fluistert(false)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var wie := str(u["letter"])
	_was_elders = int(u.get("elders", -1))
	r.hoor("letter_" + wie)
	if wie != l["wie"] or vrij: return wie
	Staat.schreef(wie, "gleuf")
	await b._landt(v, _i, "kaal" if v.bord.heeft_streepje(_i) else "goud")
	for k: int in [_i] + _wisselt(woorden):
		if r.gestopt or not is_instance_valid(v): return ""
		if v.bord.heeft_streepje(k): await b.tekens().landt(k, v)
	r.sluit_vlak()
	await r.bord_klein(false)
	return wie if not r.gestopt else ""

## Er staat een letter die hier geen woord maakt: hij komt kijken, en dan fluistert het bord nog eens. Op wie het wacht zegt niemand: dat hoort het kind zelf.
func _komt_kijken(soort: String, letter: String) -> void:
	Staat.tel("andere_" + soort)
	if soort == "zoekt": await r.zeg_nu("lichtje_zoekt")
	else:
		r._gluur(letter)
		await r.zeg_nu([])
		await r.klank("naam_" + letter)
		if not r.gestopt: await r.zeg(["die_komt_later"] if soort == "later" else ["hoi_%s_kijken" % letter])
	if not r.gestopt and is_instance_valid(r.vlak) and r.vlak is Puntjesvlak: await _fluistert()

## Een tekenvlak waar het tandje al staat, en het kind alleen lichtjes zet, zoveel als het wil. Liggen er twee of drie aan een kant, dan schikken ze zich zoals ze bij die letter horen.
class Puntjesvlak extends TekenVlak:
	const WENKT_NA := 6.0              ## s: zo vaak gloeit waar een lichtje heen kan, als het kind niets doet
	const MEER_NA := 2.0               ## s: er mag er nog een bij. Zo lang wacht het vlak voor het telt

	var hangen: Array[TekenLicht.Lichtje] = []      ## deze hangen er nog
	var vast: Array[TekenLicht.Lichtje] = []        ## deze zaten er al: ze tellen mee, en gaan er nooit af
	var elders := {}                   ## letter van het bord -> wie die ook mag worden, met een lichtje erboven
	var daar := -1                     ## boven die letter ligt het nu

	## Het hele woord staat erop, dus de letters zijn klein: dan is het tandje van licht dat ook.
	func _leg_letter() -> void:
		super()
		_dik = minf(_schaal * TekenLicht.DIK * 1.12, _dik)
		_maak_veld(Vector2i((size / PX).ceil()).maxi(1))

	func hang_op(n: int) -> void:
		while hangen.size() < n: hangen.append(_nieuw_lichtje(Vector2.ZERO))
		_schik_de_rij()
		if not resized.is_connected(_schik_de_rij): resized.connect(_schik_de_rij)

	func zet_vast(n: int, elders_: Dictionary) -> void:
		elders = elders_
		if not elders.is_empty(): _schik_de_rij()
		if n == 0: return
		var t := "%s_%s" % [Schrijver.letter_van(teken, 0, n), Schrijver.vorm(teken)]
		if not Schrijver.bron().has(t): return push_error("Puntwerk: met %d lichtjes eronder is %s geen letter" % [n, teken])
		for p: Vector2 in _op_vlak() * Schrijver.puntjes(t):
			var l := _nieuw_lichtje(p)
			l.naar = p
			vast.append(l)
			_lichtjes.append(l)

	## Een punt boven een letter die ook een lichtje mag hebben, dichter bij die dan bij het tandje? Dan ligt het straks midden boven die letter. -1 = nee.
	func _boven_wie(p: Vector2) -> int:
		for k: int in elders:
			var hij := _vak_van(k)
			var ik := _vak_van(_i)
			if absf(p.x - hij.get_center().x) < absf(p.x - ik.get_center().x) and p.x > hij.position.x - 2.0 * _dik and p.x < hij.end.x + 2.0 * _dik and p.y < hij.get_center().y and p.y > hij.position.y - 7.0 * _dik: return k
		return -1
	func _vak_van(k: int) -> Rect2: return Rect2(bord.position + bord.vlak_van(k).position, bord.vlak_van(k).size)

	func _schik_de_rij() -> void:
		for k in hangen.size():
			hangen[k].position = _hangplek(k)
			hangen[k].zweef()
	## Mag het lichtje ook boven een andere letter, dan hangt het in de hoek boven het begin van het woord: boven een van de twee waar het tussen kiest zou het al zeggen waar het hoort.
	func _hangplek(k: int) -> Vector2: return Vector2(size.x - 34.0 - k * 34.0, 34.0) if not elders.is_empty() else Vector2(clampf(bord.position.x + bord.vlak_van(_i).get_center().x - 74.0, 60.0, size.x - 90.0) + (k - (hangen.size() - 1) * 0.5) * 34.0, 40.0)

	## Een vinger pakt het lichtje dat het dichtst bij is.
	func _neer(p: Vector2, vinger: int) -> void:
		_neem_er_een(p)
		super(p, vinger)

	func _neem_er_een(p: Vector2) -> void:
		if _zwever != null: hangen.append(_zwever)
		_zwever = null
		if hangen.is_empty(): return
		hangen.sort_custom(func(a: TekenLicht.Lichtje, b: TekenLicht.Lichtje) -> bool: return a.position.distance_to(p) < b.position.distance_to(p))
		_zwever = hangen.pop_front()

	func _kijk_puntjes() -> void:
		var l := _lijnen[-1]
		var k := Schrijver.kader([l])
		var p := k.get_center()
		if daar >= 0: return                                 # het ligt al boven een ander
		daar = _boven_wie(p) if k.size.length() <= 5.0 * _dik else -1
		if daar >= 0:
			var hij := _vak_van(daar)
			if _zwever == null: _neem_er_een(p)
			return _roep(Vector2(hij.get_center().x, hij.position.y - 1.6 * _dik))
		var ver := p.distance_to(TekenLicht.dichtst(p, _punt))
		if not Schrijver.dakje(l, _schaal).is_empty() and _aan_deze_kant(p).is_empty() and _hoogst(p) == 3 and k.size.length() > 1.2 * _dik:
			for q: Vector2 in [l[0], l[-1], p]: _leg_er_een(q)      # een dakje is drie lichtjes
			return
		if k.size.length() > 5.0 * _dik or ver > 7.0 * _dik: return
		if ver < 0.9 * _dik and _lichtjes.size() <= vast.size() and elders.is_empty():      # op het tandje zelf: dan ziet het kind waar een lichtje heen kan, en Stip zegt het
			_kan_hier = KAN_HIER_S
			tikt_op_lichtje.emit()
			return
		if ver < 0.9 * _dik or _aan_deze_kant(p).size() >= _hoogst(p): return      # op het tandje zelf, of er past er geen meer bij
		_leg_er_een(p)

	## Doet het kind niets, dan gloeit steeds even waar een lichtje heen kan: boven en onder. Welke van de twee het is zegt dat niet. (Een speler tikte op letters en op zijn boekje, en merkte pas na
	## twee minuten dat hij de lichtjes kon slepen.)
	func _process(delta: float) -> void:
		var was := _stil
		super(delta)
		if _fase != "schrijft" or _pen or not elders.is_empty() or _lichtjes.size() > vast.size() or hangen.is_empty() and _zwever == null: return
		if _stil < WENKT_NA or int(was / WENKT_NA) == int(_stil / WENKT_NA): return
		if _zwever == null: _neem_er_een(hangen[0].position)
		_kan_hier = KAN_HIER_S

	func _leg_er_een(p: Vector2) -> void:
		if _zwever == null: _neem_er_een(p)
		_roep(p)
		_leg_netjes(p)

	func _aan_deze_kant(p: Vector2) -> Array: return _lichtjes.filter(func(l: TekenLicht.Lichtje) -> bool: return _boven(l.naar) == _boven(p))

	## Hoeveel kunnen er aan deze kant hoogstens: boven een tandje drie, eronder twee.
	func _hoogst(p: Vector2) -> int: return 3 if _boven(p) else 2

	func _leg_netjes(p: Vector2) -> void:
		var hier := _aan_deze_kant(p)
		var wie := Schrijver.letter_van(teken, hier.size() if _boven(p) else 0, 0 if _boven(p) else hier.size())
		var t := "%s_%s" % [wie, Schrijver.vorm(teken)]
		if wie == "" or not Schrijver.bron().has(t): return
		var vrij := Array(_op_vlak() * Schrijver.puntjes(t))
		if vrij.size() != hier.size(): return
		for l: TekenLicht.Lichtje in hier:
			if l in vast: l.naar = l.position                # die schuift alleen een stukje op
			var naar := TekenLicht.dichtst(l.naar, PackedVector2Array(vrij))
			vrij.erase(naar)
			if l.naar.distance_to(naar) < 1.0: continue
			if l.ligt(): l.vlieg(naar, 0.25)
			else: l.vlieg(naar, VLUCHT, _geland)

	func _wat_er_staat(lijnen: Array) -> Dictionary:
		return super(lijnen) if daar < 0 else super(lijnen).merged({"letter": elders[daar], "teken": "", "vorm": "", "elders": daar}, true)

	func _tel() -> Dictionary: return super() if daar < 0 else {"soort": "goed", "teken": teken, "letter": Schrijver.letter(teken)}

	func _wacht_op_lichtjes() -> void:
		if _lichtjes.size() <= vast.size(): return           # er zit alleen wat er al zat
		if daar >= 0: return super()
		if not _lichtjes.is_empty() and _stil < MEER_NA and not Hoofd.rust and _aan_deze_kant(_lichtjes[-1].naar).size() < _hoogst(_lichtjes[-1].naar): return
		super()

	## Een letter die hier niet hoort, of een aantal dat niet bestaat: de lichtjes gaan weer hangen, en het kind kiest nog eens. Vanzelf goed gaat het hier nooit.
	func _laat_los() -> void:
		_lijnen.assign(_romp_lijnen())
		_stil = 0.0
		Geluid.speel("lichtje_op")
		for l: TekenLicht.Lichtje in _lichtjes.duplicate(): if not l in vast: hangen.append(l)
		_lichtjes.assign(vast)
		daar = -1
		for l in vast: l.vlieg(_op_vlak() * Schrijver.puntjes("%s_%s" % [Schrijver.letter_van(teken, 0, vast.size()), Schrijver.vorm(teken)])[vast.find(l)], 0.3)
		for k in hangen.size(): hangen[k].vlieg(_hangplek(k), 0.5, func(l: TekenLicht.Lichtje) -> void: l.zweef())

	func _zoekt() -> void:
		_zocht = 0
		if _zeg_andere("zoekt", ""): _laat_los()

# ------------------------------------------------------------------ vast klaarzetten

## "puntjes:nawm:0:boem:jawm:thoem": het woord, de plek van het tandje, en de andere woorden
static func klaar(hoe: Array) -> Array[Callable]:
	var i := int(str(hoe[1]))
	var alle: Array = [hoe[0]] + hoe.slice(2)
	var w := Woorden.woord(str(hoe[0]))
	var ook: Array = alle.slice(1).map(func(q: String) -> String: return "%s_%s" % [Woorden.woord(q)["letters"][i]["wie"], w["letters"][i]["vorm"]])
	var standen: Array = range(w["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "goud")
	var goed := func() -> Schrift: return Streken.van_woord(w)
	var uit := _bord_klaar(func(v: TekenVlak) -> void:
		v.leg_bord(w, standen, {"schrijft": [i], "ook": ook, "heel": true, "ook_woorden": alle})
		v.gaatje = false
		v.vraag_letter(i, "gleuf", true), Puntjesvlak, [[w, goed, standen], [w, goed, _allemaal("goud", w)]])
	for q: String in alle: uit.append(func(bij: Control) -> void: _zet_vast(bij, Woorden.woord(q)))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(str(w["letters"][i]["wie"]), 36.0)))
	return uit
