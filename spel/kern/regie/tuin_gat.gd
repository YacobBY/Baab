# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinGat
extends TuinRand
## Een bord met een gat waar twee letters passen, en een letter die van plaats wisselt. Een spelstuk van verhaal 2: zie tuin_basis.gd.

const LETTERS_NA := 6.0                ## s stil: de letters die erin passen springen van je tas, en gaan onder hun plaatje zitten ...
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen van de letter die het verhaal wil

## Een bord met een gat op plek `i`. `woord` = het woord met de letter waar de pijlen straks van zijn. `hoe`:
##   ook        {"alif": "naar"}: wie er nog meer in past, en welk woord het dan is
##   hulp       "hoofd"          zinnen   wat Stip zegt terwijl het kind al mag beginnen
##   plaatjes   {"waaw": "lantaarn", "alif": "vlam"}: deze plaatjes van licht zweven erboven, het eerste vooraan; een tik, en het fluistert dat woord
##   rand       "alif": die was er al. Hij zit op de rand, aan het eind van het woord, en telt niet meer
##   anders     "bord_wacht_op_vuur_of_licht": wat Stip zegt als er een heel andere letter kwam kijken
## Geeft wie het werd. Zijn klinkerteken staat er dan bij, en het bord hangt er groot; "" = gestopt.
func vul_het_gat(woord: String, i: int, hoe := {}) -> String:
	if r.gestopt: return ""
	var w := Woorden.woord(woord)
	var b := r.bordwerk()
	var vraag := str(w["letters"][i]["wie"])
	var woorden: Dictionary = {vraag: woord}.merged(hoe.get("ook", {}))      # letter -> het woord dat er dan staat
	var rand := str(hoe.get("rand", ""))
	var standen := _met_gat(w, i)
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
	_help_bij_het_gat(v, past, woorden, i)
	var u: Dictionary = await b._tot_klaar(v, vraag, r.herhaal)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var wie := str(u["letter"])
	var werd := Woorden.woord(str(woorden[wie]))
	Staat.schreef(wie, str(u["hulp"]))
	_plaatjes_weg(wie)
	var kaal: Array = _met_gat(werd, i).map(func(s: String) -> String: return s if s != "gat" else "goud")      # alleen het klinkerteken mist nog
	_zet_bord(werd, Schrift.woord(str(werd["latijn"])), kaal.duplicate())
	r.bord.zet_letter(i, "weg", true)
	await b._landt(v, i, "goud")
	r.hoor("letter_" + wie)
	if is_instance_valid(v): v.glas_naast_zijn_kop(i)
	b._geef_thee(i)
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

	func _init() -> void:
		super()
		rustig = true

	## In het gat heeft een letter meer plaats dan hij zelf groot is, en het bord hangt een glas thee links van die plaats. Hier rekent het uit waar dat is met de letter zelf, en onthoudt het.
	func glas_naast_zijn_kop(i: int) -> void:
		if bord == null: return
		var hier: Dictionary = bord._s.letters[i]
		var ruim: Rect2 = hier["vlak"]
		hier["vlak"] = Streken.van_woord(Woorden.woord(bord.woord)).letters[i]["vlak"]
		bord._glas_plek(i)
		hier["vlak"] = ruim

	func leg_gat(w: Dictionary, i: int) -> void: leg_bord(w, _open_gat(w, i), {"schrijft": [i], "letters": _ruim_genoeg(w, i, woorden)})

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
		if not w.is_empty() and bord != null and bord.woord != w["latijn"]:
			bord.zet_los(w, _ruim_genoeg(w, _i, woorden), _open_gat(w, _i))
			bord.kijk_naar(_i, false, true)
		super(teken_)

## Een gat op plek i. Wie bij het zelfde stukje hoort weet nog niet welk klinkerteken hij krijgt: dat hangt van de letter in het gat af.
static func _met_gat(w: Dictionary, i: int) -> Array:
	var samen: Array = _hokje_van(w, i).get("letters", [])
	return range(w["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "kaal" if k in samen and Schrift.klinker(w, k) != "" else "goud")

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
func _help_bij_het_gat(v: TekenVlak, past: Array, woorden: Dictionary, i: int) -> void:
	var stil := 0.0
	var kwamen := false
	var hij := [v]
	while not r.gestopt and is_instance_valid(hij[0]) and r.vlak == hij[0] and hij[0]._fase in ["schuift", "schrijft"]:
		await r.get_tree().process_frame
		if not is_instance_valid(hij[0]): return
		var rust: bool = hij[0]._lijnen.is_empty() and not hij[0]._pen and Hoofd.nu.blad() == null
		stil = stil + minf(r.get_process_delta_time(), 0.1) if rust else 0.0
		if stil > LETTERS_NA and not kwamen and r._spreekt == "":
			kwamen = true
			_letters_onder_hun_plaatje(past, woorden, i)
		if hij[0]._mis >= 2 or stil > PIJLEN_NA:
			if is_instance_valid(hij[0]): hij[0]._help()
			return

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
	r.bordwerk()._geef_thee(i)

# ------------------------------------------------------------------ vast klaarzetten

## "gat:noer:naar": wat er kan komen te staan. Ze verschillen in een letter, en daar is het gat.
static func klaar(hoe: Array) -> Array[Callable]:
	var woorden := hoe.map(func(w: String) -> Dictionary: return Woorden.woord(w))
	if _paar(woorden[0], woorden[-1]).is_empty(): return [func(bij: Control) -> void: _zet_vast(bij, woorden[0])]      # maar een woord: dan weten we niet waar het gat is
	var i: int = _paar(woorden[0], woorden[-1])[0]
	var past := {}
	for w: Dictionary in woorden: past[str(w["letters"][i]["wie"])] = str(w["latijn"])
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
