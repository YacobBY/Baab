# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinGat
extends TuinRand
## Een bord met een gat waar twee letters passen, en een letter die van plaats wisselt. Een spelstuk van verhaal 2: zie tuin_basis.gd.

const LETTERS_NA := 6.0                ## s stil: de letters die erin passen springen van je tas, en gaan onder hun plaatje zitten ...
const KIEST_NA := 4.0                  ## s: tikt het kind op geen van de twee, dan laten ze zich vanzelf horen (`kiest`)
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen van de letter die het verhaal wil

## Een bord met een gat op plek `i`. `woord` = het woord met de letter waar de pijlen straks van zijn. `hoe`:
##   ook        {"alif": "naar"}: wie er nog meer in past, en welk woord het dan is
##   hulp       "hoofd"          zinnen   wat Stip zegt terwijl het kind al mag beginnen
##   plaatjes   {"waaw": "lantaarn", "alif": "vlam"}: deze plaatjes van licht zweven erboven, het eerste vooraan; een tik, en het fluistert dat woord
##   kiest      ["schrijf_wie_je_wilt"]: het kind kiest op het gehoor. De letters die erin passen springen meteen uit het boekje, en gaan naast het bordje zitten. Een tik op een van de twee, en het
##              bord fluistert wat er dan komt te staan, en zijn pijlen liggen klaar; nog een tik op de ander, en het zijn die van hem. Daarna zegt Stip dit. Allebei zijn altijd goed
##   rand       "alif": die was er al. Hij zit op de rand, aan het eind van het woord, en telt niet meer
##   straks     [2]: deze letters staan er nog niet, en komen hier ook niet bij: die schrijft het kind daarna zelf, met r.schrijf_bord(r.bord.woord, {"wie": ["er", "er", "kind"], ...})
##   kaal       [1]: bij deze letters landt het klinkerteken pas als het gat vol is (het rondje op Waaw, in mawz)
##   meteen     true: de letters die erin passen springen meteen van je tas, en niet pas als het stil blijft; ze zeggen dan niets, want Stip praat nog
##   anders     "bord_wacht_op_vuur_of_licht": wat Stip zegt als er een heel andere letter kwam kijken
## Geeft wie het werd. Zijn klinkerteken staat er dan bij, en het bord hangt er groot; "" = gestopt.
func vul_het_gat(woord: String, i: int, hoe := {}) -> String:
	if r.gestopt: return ""
	var w := Woorden.woord(woord)
	var b := r.bordwerk()
	var vraag := str(w["letters"][i]["wie"])
	var woorden: Dictionary = {vraag: woord}.merged(hoe.get("ook", {}))      # letter -> het woord dat er dan staat
	var rand := str(hoe.get("rand", ""))
	var straks: Array = hoe.get("straks", [])
	var kaal_: Array = hoe.get("kaal", [])
	var standen := _nog_niet(_met_gat(w, i), straks, kaal_)
	if r.bord != null and is_instance_valid(r.bord) and r.bord.woord in woorden.values() and r.bord.letter_stand(i) == "goud": await _springt_eraf(w, i, standen, rand)
	else:
		r.sluit_bord()
		r.toon_bord(woord, standen)
		r.bord.zet_letter(i, "weg", true)                    # niet de vorm van Waaw: die verklapt wat erin past
		await r.pauze(0.35)
	if r.gestopt: return ""
	b._woord = w
	await r.bord_klein(true)
	if r.gestopt: return ""
	var v := Gatvlak.new()
	v.stijl = "hout"
	_hang(v)
	b._luister_naar(v)
	v.woorden = woorden
	v.straks = straks
	v.kaal = kaal_
	v.leg_gat(w, i)
	v.vraag_letter(i, str(hoe.get("hulp", "hoofd")))
	r._kom_op(v)
	var past: Array = woorden.keys().filter(func(l: String) -> bool: return l != rand)
	v.ook = _vormen(past, str(w["letters"][i]["vorm"])).filter(func(t: String) -> bool: return t != v.teken)
	r.bord.zet_letter(i, "weg", true)
	r.bord.licht_vak(i)
	if v.andere.is_connected(b._andere): v.andere.disconnect(b._andere)
	v.andere.connect(_komt_kijken_bij_het_gat.bind(str(hoe.get("anders", ""))))
	await r.get_tree().process_frame                         # de rest een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v): return ""
	_zet_plaatjes(hoe.get("plaatjes", {}), past, woorden, i)
	if rand != "": _op_de_rand(rand)
	r.zeg(hoe.get("zinnen", []))
	if hoe.has("kiest"): _laat_kiezen(v, past, woorden, i, hoe["kiest"])
	_help_bij_het_gat(v, past, woorden, i, hoe.get("meteen", false), hoe.has("kiest"))
	var u: Dictionary = await b._tot_klaar(v, vraag, r.herhaal)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var wie := str(u["letter"])
	var werd := Woorden.woord(str(woorden[wie]))
	Staat.schreef(wie, str(u["hulp"]))
	_plaatjes_weg(wie)
	var kaal: Array = _nog_niet(_met_gat(werd, i), straks, kaal_).map(func(s: String) -> String: return s if s != "gat" else "goud")      # alleen het klinkerteken mist nog
	_zet_bord(werd, Schrift.woord(Woorden.id(werd)), kaal.duplicate())
	r.bord.zet_letter(i, "weg", true)
	await b._landt(v, i, "goud")
	r.hoor("letter_" + wie)
	for k in kaal.size(): if kaal[k] == "kaal" and not r.gestopt and is_instance_valid(v):
		r.bord.zet_letter(k, "goud")
		await v.streepje_erbij(k)
	await r.pauze(0.2)
	if r.gestopt: return ""
	r.sluit_vlak()
	_ruim_los()
	await r.bord_klein(false)
	return wie if not r.gestopt else ""

## Een tekenvlak met een gat waar meer letters passen, en voor allemaal is er plaats. Wordt het een andere dan die van het woord dat er lag, dan ligt daarna zijn woord er.
class Gatvlak extends TekenVlak:
	var woorden := {}                      ## letter -> het woord dat er dan staat
	var straks: Array = []                 ## deze letters staan er nog niet ...
	var kaal: Array = []                   ## ... en bij deze mist nog het klinkerteken

	func _init() -> void:
		super()
		rustig = true

	func leg_gat(w: Dictionary, i: int) -> void: leg_bord(w, TuinGat._nog_niet(_open_gat(w, i), straks, kaal), {"schrijft": [i], "letters": _ruim_genoeg(w, i, woorden)})

	static func _open_gat(w: Dictionary, i: int) -> Array: return TuinGat._met_gat(w, i).map(func(s: String) -> String: return s if s != "gat" else "weg")

	## De streken van dit woord, met in het gat zo veel plaats als de hoogste en de laagste letter nodig heeft, en als zijn buren.
	static func _ruim_genoeg(w: Dictionary, i: int, past: Dictionary) -> Streken: return TuinBasis._een_keer(["gat", w["latijn"], i, past.keys()], func() -> Streken:
		var goed := Streken.van_woord(w) as Streken
		var s := Streken.new(w)
		for k in goed.lijnen.size():
			s.zet(k, goed.lijnen[k], Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * (goed.letters[k]["lichtjes"] as PackedVector2Array))
			s.zet_streepje(k, goed.tekens[k])
		var vlak_: Rect2 = s.letters[i]["vlak"]
		for l: String in past:
			var t := "%s_%s" % [l, w["letters"][i]["vorm"]]
			if not Schrijver.bron().has(t): continue
			var k := Schrijver.kader(Schrijver.romp(t)).grow(TekenLicht.DIK)
			vlak_ = vlak_.merge(Rect2(vlak_.get_center().x, k.position.y / Schrift.HONDERD, 0.0, k.size.y / Schrift.HONDERD))
		if i > 0: vlak_ = vlak_.merge(s.letters[i - 1]["vlak"])      # wie ervoor staat is er helemaal, met zijn lichtje, en van wie erna komt het begin: anders zie je niet waar het gat tussen zit
		if i + 1 < s.letters.size():
			var erna: Rect2 = s.letters[i + 1]["vlak"]
			vlak_ = vlak_.merge(Rect2(erna.end.x - erna.size.x * 0.6, vlak_.get_center().y, erna.size.x * 0.6, 0.0))
		s.letters[i]["vlak"] = vlak_
		return s) as Streken

	## Het vlak licht niet uit zichzelf op als een van de twee: hulp komt van _help_bij_het_gat. Vraagt het kind er zelf om, dan mag het wel.
	func licht_op() -> void: if hulp != "hoofd" or not is_equal_approx(_stil, LOKT_NA * 0.4): super()

	func _word(teken_: String) -> void:
		var w := Woorden.woord(str(woorden.get(Schrijver.letter(teken_), "")))
		if not w.is_empty() and bord != null and bord.woord != Woorden.id(w):
			bord.zet_los(w, _ruim_genoeg(w, _i, woorden), TuinGat._nog_niet(_open_gat(w, _i), straks, kaal))
			bord.kijk_naar(_i, false, true)
		super(teken_)

## Een gat op plek i. Wie bij het zelfde stukje hoort weet nog niet welk klinkerteken hij krijgt: dat hangt van de letter in het gat af.
static func _met_gat(w: Dictionary, i: int) -> Array:
	var samen: Array = _hokje_van(w, i).get("letters", [])
	return range(w["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "kaal" if k in samen and Schrift.klinker(w, k) != "" else "goud")

## `straks`: deze letters zijn er nog niet. `kaal`: deze missen hun klinkerteken nog.
static func _nog_niet(standen: Array, straks: Array, kaal: Array) -> Array:
	return range(standen.size()).map(func(k: int) -> String: return "weg" if k in straks else "kaal" if k in kaal and standen[k] == "goud" else standen[k])

static func _vormen(letters: Array, vorm: String) -> Array:
	var uit := []
	for l: String in letters: for f: String in [vorm, "los"]: if Schrijver.bron().has("%s_%s" % [l, f]): uit.append("%s_%s" % [l, f])
	return uit

## Een andere letter komt even kijken. Er passen er hier twee, dus Stip zegt niet op wie het bord wacht.
func _komt_kijken_bij_het_gat(soort: String, letter: String, zin: String) -> void:
	Staat.tel("andere_" + soort)
	if soort == "zoekt":
		await r.zeg_nu("lichtje_zoekt")                      # `return r.zeg_nu(...)` zonder await is een motorfout
		return
	r._gluur(letter)
	await r.zeg_nu([])
	await r.klank("naam_" + letter)
	if not r.gestopt: await r.zeg((["die_komt_later"] if soort == "later" else ["hoi_%s_kijken" % letter]) + ([zin] if zin != "" else []))

## Blijft het stil, dan komen eerst de letters, en dan pas de pijlen. Lukt het twee keer niet, dan ook.
func _help_bij_het_gat(v: TekenVlak, past: Array, woorden: Dictionary, i: int, meteen := false, zijn_er_al := false) -> void:
	var stil := 0.0
	var kwamen := zijn_er_al
	var hij := [v]
	while not r.gestopt and is_instance_valid(hij[0]) and r.vlak == hij[0] and hij[0]._fase in ["schuift", "schrijft"]:
		await r.get_tree().process_frame
		if not is_instance_valid(hij[0]): return
		var rust: bool = hij[0]._lijnen.is_empty() and not hij[0]._pen and Hoofd.nu.blad() == null
		stil = stil + minf(r.get_process_delta_time(), 0.1) if rust else 0.0
		if not kwamen and (meteen or stil > LETTERS_NA and r._spreekt == ""):
			kwamen = true
			_letters_onder_hun_plaatje(past, woorden, i, meteen)
		if hij[0]._mis >= 2 or stil > PIJLEN_NA:
			if is_instance_valid(hij[0]): hij[0]._help()
			return

## Een letter om op te tikken, naast het bordje. Hij heet tikbaar, dus een kind dat ernaast tikt raakt hem ook.
class Kiezer extends Control:
	signal getikt()
	var hij: LetterFiguur

	static func maak(l: String) -> Kiezer:
		var k := Kiezer.new()
		k.name = "kies_" + l
		k.hij = LetterFiguur.maak(l, 40.0)
		k.add_child(k.hij)
		k.resized.connect(func() -> void:
			k.hij.position = k.size * 0.5
			k.queue_redraw())
		k.add_to_group("tikbaar")
		return k

	## Een houten plankje erachter: anders ligt hij op een tablet over een dier heen, of over een andere letter op de plek.
	func _draw() -> void: PixelVak.maak(Bord.HOUT["vlak"], Bord.HOUT["om"])._draw(get_canvas_item(), Rect2(Vector2.ZERO, size))

	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		getikt.emit()

var _kiest := ""                       ## van deze letter liggen de pijlen nu klaar
var _tikte_kiezer := false
var _horen := 0                         ## zoveel letters laten zich nu horen

func _laat_kiezen(v: TekenVlak, past: Array, woorden: Dictionary, i: int, daarna: Array) -> void:
	var hij := [v]
	var weg := func() -> bool: return r.gestopt or not is_instance_valid(hij[0]) or r.vlak != hij[0] or not hij[0]._fase in ["schuift", "schrijft"]
	var begon := func() -> bool: return weg.call() or not hij[0]._lijnen.is_empty() or hij[0]._pen
	_kiest = ""
	_tikte_kiezer = false
	for l: String in past:
		var k: Kiezer = _hang_los(Kiezer.maak(l))
		k.set_meta("nr", past.find(l))
		_plaatjes[l] = k
		k.getikt.connect(func() -> void:
			if weg.call(): return
			_tikte_kiezer = true
			_laat_horen(hij[0], l, past, woorden, i))
	_leg_plaatjes()
	var boekje := r.paneel.vakje("tas/boekje")
	for l: String in past:
		r.hoor("zwiep", -4.0)
		var f: LetterFiguur = _plaatjes[l].hij
		if boekje != null and not Hoofd.rust:
			f.position = boekje.get_global_rect().get_center() - _plaatjes[l].global_position
			f.vlieg(_plaatjes[l].size * 0.5, 0.5)
		await r.pauze(0.2)
		if weg.call(): return
	await r.tot(func() -> bool: return begon.call() or _tikte_kiezer or r._spreekt == "", 8.0)
	if not begon.call(): await r.tot(func() -> bool: return begon.call() or _tikte_kiezer, KIEST_NA)
	if begon.call(): return
	if not _tikte_kiezer:                                    # dan zeggen ze het zelf, vlak na elkaar; die van het verhaal als laatste
		var rij := past.duplicate()
		rij.reverse()
		for l: String in rij:
			if begon.call() or _tikte_kiezer: break
			await _laat_horen(hij[0], l, past, woorden, i)
	await r.tot(func() -> bool: return begon.call() or _horen == 0 and r._spreekt == "", 8.0)
	if not begon.call(): r.zeg(daarna)

## Deze letter laat horen welk woord het met hem wordt, en zijn pijlen liggen klaar. Schrijft het kind al, dan blijft dat zoals het is.
func _laat_horen(v: TekenVlak, l: String, past: Array, woorden: Dictionary, i: int) -> void:
	var k: Kiezer = _plaatjes.get(l)
	if not is_instance_valid(k): return
	Geluid.speel("tik")
	k.hij.doe("stuiter")
	r._stil = 0.0
	if _kiest != l and v._lijnen.is_empty() and not v._pen:
		_kiest = l
		var w := Woorden.woord(str(woorden[l]))
		(v as Gatvlak).leg_gat(w, i)
		v.vraag_letter(i, "pijlen")
		v.ook = _vormen(past, str(w["letters"][i]["vorm"])).filter(func(t: String) -> bool: return t != v.teken)
		r._zet_wacht("schrijf", l)
		r.bord.licht_vak(i)
	for andere: String in _plaatjes: if andere != l and _plaatjes[andere] is Kiezer: _plaatjes[andere].hij.praat = false
	r._wees_stil()                                           # tikt het kind heen en weer, dan hoort het meteen de ander
	k.hij.praat = true
	var hier := [k]
	_horen += 1
	var w2 := Woorden.woord(str(woorden[l]))
	for n: int in w2["hokjes"].size():
		var mijn: bool = i in w2["hokjes"][n]["letters"]
		var klonk: bool = await r.bordwerk()._klinkt(str(w2["hokjes"][n]["klank"]), str(w2["hokjes"][n]["tekst"]), 0.0 if mijn else Praten.ZACHT)
		if is_instance_valid(hier[0]) and mijn: hier[0].hij.praat = false
		if not klonk or r.gestopt: break
		await r.pauze(0.16)
	_horen -= 1

## Op het grote bord springt de letter van een ander woord op plek `i`, met zijn klinkerteken, en het bord zegt wat er nu staat. Terug gaat net zo.
func wissel_letter(woord: String, i: int) -> void:
	if r.gestopt: return
	var w := Woorden.woord(woord)
	var standen := _met_gat(w, i)
	if r.bord == null or not is_instance_valid(r.bord):
		r.toon_bord(woord, standen)
		await r.pauze(0.35)
	elif r.bord.woord == woord and r.bord.letter_stand(i) == "goud": return
	else: await _springt_eraf(w, i, standen)
	if r.gestopt or r.bord == null: return
	await _springt_erop(str(w["letters"][i]["wie"]), i)
	if r.gestopt or r.bord == null: return
	for k in standen.size(): if standen[k] == "kaal": r.bord.zet_letter(k, "goud")
	r.hoor("tik")
	await r.pauze(0.45)
	await r.zeg_woord()

## Een letter springt van zijn speldje naar zijn plek op het grote bord.
func _springt_erop(l: String, i: int) -> void:
	var tas := r.paneel.vakje("speld/" + l)
	if tas != null and not Hoofd.rust:
		r.paneel.hup("speld/" + l)
		await _vlieg_plaat(l + "_los", 34.0, tas.get_global_rect().get_center(), r.bord.vak(i).get_center())
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord): return
	r.bord.zet_letter(i, "goud")
	r.hoor("letter_" + l)

# ------------------------------------------------------------------ vast klaarzetten

## "gat:noer:naar": wat er kan komen te staan. Ze verschillen in een letter, en daar is het gat.
static func klaar(hoe: Array) -> Array[Callable]:
	var woorden := hoe.map(func(w: String) -> Dictionary: return Woorden.woord(w))
	if _paar(woorden[0], woorden[-1]).is_empty(): return [func(bij: Control) -> void: _zet_vast(bij, woorden[0])]      # maar een woord: dan weten we niet waar het gat is
	var i: int = _paar(woorden[0], woorden[-1])[0]
	var past := {}
	for w: Dictionary in woorden: past[str(w["letters"][i]["wie"])] = Woorden.id(w)
	var borden := []
	for w: Dictionary in woorden:
		var ruim := func() -> Schrift: return Gatvlak._ruim_genoeg(w, i, past)
		var vol := Gatvlak._open_gat(w, i)
		vol[i] = "goud"
		for standen: Array in [Gatvlak._open_gat(w, i), vol, _allemaal("goud", w)]: borden.append([w, ruim, standen])
	var uit := _bord_klaar(func(v: TekenVlak) -> void:
		(v as Gatvlak).woorden = past
		(v as Gatvlak).leg_gat(woorden[0], i)
		v.vraag_letter(i, "hoofd"), Gatvlak, borden)
	for w: Dictionary in woorden:
		uit.append(func(bij: Control) -> void: _zet_vast(bij, w))
		uit.append(func(bij: Control) -> void: _zet_vast(bij, w, null, _met_gat(w, i), 0))
	for l: String in past: for hoog: float in [OP_DE_RAND, UIT_HET_BORD]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, hoog)))
	return uit
