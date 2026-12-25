# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bordwerk
extends RefCounted
## Alles wat het kind in het verhaal schrijft behalve een losse letter: in een bord, een heel bord, met de puntjes naar keuze, in de lucht, en met de kwast
## (docs/VERHAAL.md, "Zo gaat een heel bord schrijven"). De regie geeft het door; hoe je het aanroept staat in docs/BOUW.md.
##   await r.schrijf_bord("naar", {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand", "hij_morst_niet_graag"]]})
## Elke functie houdt meteen op als het verhaal gestopt is.

const HELP: Array[float] = [6.0, 20.0, 34.0, 52.0, 75.0]      ## s stil: het vak zegt wie er hoort; de volgende keer zegt Stip haar zin nog eens, en zo om en om
const NIETS_S := 6.0                   ## s: zo vaak zegt Stip haar zin nog eens als er in de gleuf geen licht meeloopt
const LANDT_S := 0.32                  ## s: zo lang vliegen de sterren naar het kleine bord

var r: Regie
var _help_nr := 0
var _woord := {}                       ## het woord dat onder de hand ligt
var _bij_het_lichtje: Array = []       ## wat Stip zegt als de romp er staat en er nog een lichtje bij hoort
var _gevraagd: Array = []              ## wat Stip in de lucht vroeg
var _groot: Array = []                 ## en wat er klinkt als het kind daar te klein schreef
var _erbij: Node2D                     ## wie of wat er naast het kleine bord staat: een letter, of een plaatje van licht

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ een heel bord

## `hoe`:  hulp      "gleuf", "pijlen" of "hoofd", of een rij: per letter
##         streepje  "" = het a-streepje springt vanzelf op zijn plek; anders schrijft het kind het zelf na de letter, met deze hulp
##         zinnen    per letter wat Stip zegt terwijl het kind al mag beginnen
##         al        zoveel letters staan er al (wie halverwege wegging gaat daar verder). Allemaal: dan hoeft er niets meer geschreven, en komt het bord alleen in beeld
##         na        func(i): letter i staat erop, met alles erbij. Om te bewaren
##         kwast     "blauw": schilderen, op leeg hout; bewaard als `eigen` ("nabil")
##         plaatje   "slagtand": dit licht zolang op naast het kleine bord (beeld/licht)
## Hangt het bord er nog niet, dan komt het nu. Daarna staat het er groot, klaar om te lezen. false = gestopt.
func schrijf_bord(woord: String, hoe := {}) -> bool:
	if r.gestopt: return false
	_woord = Woorden.woord(woord)
	var al := int(hoe.get("al", 0))
	var kleur := str(hoe.get("kwast", ""))
	var eigen: Streken = Streken.leeg(_woord, EigenBord.KLEUR[kleur]) if kleur != "" else null
	var standen: Array = range(_woord["letters"].size()).map(func(i: int) -> String: return "goud" if i < al else "dof" if eigen == null else "weg")
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != woord: await toon(woord, standen)
	if r.gestopt: return false
	if eigen != null: _zet(r.bord, eigen, standen)
	for i in al: _geef_thee(i)
	if al >= standen.size(): return true
	var v := await _open_vlak(standen, {"letters": eigen} if eigen != null else {}, EigenBord.KLEUR.get(kleur, {}))
	if hoe.has("plaatje"): laat_zien(str(hoe["plaatje"]))
	for i in al: _geef_thee(i)                                   # nu ook onder de hand
	_bord_fluistert(true)
	for i in range(al, standen.size()):
		if r.gestopt: return false
		if not await _letter(v, i, _per(hoe.get("hulp", "gleuf"), i), str(_per(hoe.get("streepje", ""), i)), _rij(hoe.get("zinnen", []), i)): return false
		if hoe.has("na"): hoe["na"].call(i)
	if eigen != null: EigenBord.bewaar(str(hoe.get("eigen", "eigen")), eigen, kleur)
	await r.pauze(0.35)
	r.sluit_vlak()
	niemand_kijkt()
	_bord_fluistert(false)
	await r.bord_klein(false)
	return not r.gestopt

func _bord_fluistert(ja: bool) -> void:
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.getikt.is_connected(_op_het_kleine_bord) == ja: return
	if ja: r.bord.getikt.connect(_op_het_kleine_bord)
	else: r.bord.getikt.disconnect(_op_het_kleine_bord)

## Het kind weet het niet meer en tikt op het bord: dat fluistert zijn woord nog eens, in stukjes, en de plek van elk stukje licht op. Tikt het op iets dat al af is, dan zegt het bord zelf
## wat dat is.
func _op_het_kleine_bord(soort: String, nr: int) -> void:
	var b := r.bord
	var ls: Array = [nr] if soort == "letter" else _woord["hokjes"][nr]["letters"] if soort == "hokje" else range(_woord["letters"].size())
	if r._spreekt != "" or ls.all(func(i: int) -> bool: return b.letter_stand(i) == "goud"): return
	for k: int in _woord["hokjes"].size():
		if not is_instance_valid(b): return
		b.wijs_stuk(k)
		if not await zeg_stuk(_woord["hokjes"][k]): break
		await r.pauze(0.25)
	if is_instance_valid(b): b.wijs_niets()

## Een ding per letter, of een voor allemaal.
static func _per(wat: Variant, i: int) -> Variant: return wat if not wat is Array else wat[i] if i < wat.size() else wat[-1]
static func _rij(wat: Array, i: int) -> Array: return wat[i] if i < wat.size() else []

## Het bord komt naar je toe, en ligt even.
func toon(woord: String, standen: Array) -> void:
	r.sluit_bord()
	r.toon_bord(woord, standen)
	await r.pauze(0.3)

## Andere letters op het bord dat er al hangt.
func _zet(b: Bord, s: Schrift, standen: Array) -> void:
	b.zet_los(_woord, s, standen)
	r._zet_hokjes(b.woord)

## Het tekenvlak, met het hele woord onder de hand. Het gewone bord staat er klein boven, en laat zien hoe ver het is.
func _open_vlak(standen: Array, hoe := {}, verf := {}) -> TekenVlak:
	await r.bord_klein(true)
	if r.gestopt: return null
	var v := _maak_vlak("hout" if verf.is_empty() else "kaal")
	v.kwast = verf
	r._leg_vlak()
	v.leg_bord(_woord, standen, hoe)
	v.bord.toon_pijl = not verf.is_empty()                       # een leeg bord: hier begin je
	r._kom_op(v)
	return v

func _maak_vlak(stijl: String) -> TekenVlak:
	r.sluit_vlak()
	var v := TekenVlak.new()
	v.stijl = stijl
	r.vlak = v
	r._boven.add_child(v)
	return _luister_naar(v)

## Wat Stip zegt bij wat er op een tekenvlak gebeurt.
func _luister_naar(v: TekenVlak) -> TekenVlak:
	v.kent = PackedStringArray(Staat.gegevens["thuis"])
	v.eigen_hulp = true
	var gezegd := [false, -INF]
	_bij_het_lichtje = ["en_zijn_lichtje"]
	v.romp_af.connect(func() -> void:
		gezegd[0] = false
		r.zeg_nu(_bij_het_lichtje))
	v.lichtje_geland.connect(func(_nr: int) -> void:
		if gezegd[0] or not v.klopt(): return
		gezegd[0] = true
		r.zeg_nu("stip"))
	v.andere.connect(_andere)
	v.te_klein.connect(func() -> void: r.zeg_nu(_groot))     # er kwam een lichtje kijken, en dat zag niets
	v.niets.connect(func() -> void:                          # het vuurvliegje doet het al voor
		var nu := Time.get_ticks_msec() / 1000.0
		if r._spreekt != "" or nu - float(gezegd[1]) < NIETS_S: return
		gezegd[1] = nu
		r.herhaal())
	return v

## Een andere letter komt dag zeggen, en zijn plek is weer leeg (docs/VERHAAL.md, "Zo gaat een andere letter"). Is het geen bord dat op iemand wacht, maar de lucht of de muur, dan vraagt
## Stip het daarna nog eens. En is er geen rand waar hij overheen kan kijken (in de lucht, of bij de toeter: daar staat de hoorn), dan komt hij van achter de balk.
func _andere(soort: String, letter: String) -> void:
	var op: String = r.vlak.stijl
	if soort == "zoekt" or op in ["hout", "kaal"]:
		await r._andere(soort, letter)                       # `return r._andere(...)` zonder await is een motorfout
		return
	Staat.tel("andere_" + soort)
	if op == "muur": r._gluur(letter)
	else: _komt_boven_de_balk(letter)
	await r.zeg_nu([])
	await r.klank("naam_" + letter)
	if not r.gestopt: await r.zeg(["die_komt_later"] if soort == "later" else ["hoi_%s_kijken" % letter] + _gevraagd)

func _komt_boven_de_balk(letter: String) -> void:
	if Hoofd.rust: return
	var l := LetterFiguur.maak(letter, 44.0)
	r._boven.add_child(l)
	var y: float = r.paneel.position.y
	l.position = Vector2(r.wereld.size.x * 0.24, y + 50.0)
	var t := l.create_tween()
	t.tween_property(l, "position:y", y - 34.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.7)
	t.tween_property(l, "position:y", y + 50.0, 0.2)
	t.tween_callback(l.queue_free)

## Een letter op zijn plek, en zijn a-streepje. false = gestopt.
func _letter(v: TekenVlak, i: int, hulp: String, streepje: String, zinnen: Array) -> bool:
	var l: Dictionary = _woord["letters"][i]
	var wie := str(l["wie"])
	if hulp != "hoofd": r.bord.zet_letter(i, "gat")              # uit het hoofd: dan licht alleen de plek op, en niet de vorm
	r.bord.licht_vak(i)
	v.vraag_letter(i, hulp)
	r.zeg(zinnen)
	var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
	if u.is_empty(): return false
	Staat.schreef(wie, str(u["hulp"]))
	var heeft := v.bord.heeft_streepje(i)
	await _landt(v, i, "kaal" if heeft else "goud")
	if heeft: r.hoor("letter_" + wie)
	else: _wijsje_erna(wie)                                      # zo meteen zegt het bord al wat er staat
	if v.kwast.is_empty(): _geef_thee(i)                         # met de kwast staat er alleen wat het kind zelf schreef
	if heeft and streepje == "":
		r.bord.zet_letter(i, "goud")
		await v.streepje_erbij(i)
	if r.gestopt: return false
	if heeft and streepje != "": return await _streepje(v, i, streepje)
	if _al_lang(i, streepje): await zeg_stuk(_hokje(i))
	else: await r.klank("klank_" + wie)
	return not r.gestopt

## Het wijsje van een letter terwijl het bord iets zegt: een tiende tel later. De eerste klank van een stukje is zacht ("daa"), en daar gaat het juist om.
func _wijsje_erna(wie: String) -> void:
	await r.pauze(Geluid.KLINKER_S)
	r.hoor("letter_" + wie)

## Houdt letter i de volgende nooit vast (Alif, Raa), dan heeft hij een glas thee: op het bord dat er hangt, en op dat onder de hand.
func _geef_thee(i: int) -> void:
	if Schrijver.bron().has(str(_woord["letters"][i]["wie"]) + "_begin"): return
	for b: Variant in [r.bord, r.vlak.bord if is_instance_valid(r.vlak) else null]: if is_instance_valid(b): b.geef_thee(i)

## Het kind schrijft het a-streepje zelf, boven de letter die er net staat. Dan zegt het bord wat er nu staat: "ra".
func _streepje(v: TekenVlak, i: int, hulp: String) -> bool:
	var l: Dictionary = _woord["letters"][i]
	r.bord.licht_vak(i)
	v.vraag_streepje(i, hulp)
	var kort := str(l["zegt"])
	var u := await _tot_klaar(v, str(l["wie"]), func() -> void: _klinkt(kort, Woorden.zo_zeg_je(kort)))
	if u.is_empty(): return false
	Staat.schreef("streepje", str(u["hulp"]))
	r.bord.zet_letter(i, "goud")
	r.bord.licht_vak(-1)
	await _klinkt(kort, Woorden.zo_zeg_je(kort))
	return not r.gestopt

## Maakt deze letter de klank van zijn buurman lang (Alif)? En schreef het kind het streepje zelf, dan hoort het nu het hele stukje: "naa".
func _al_lang(i: int, streepje: String) -> bool:
	var h := _hokje(i)
	return streepje != "" and h.get("letters", []).size() > 1 and h["letters"][-1] == i

func _hokje(i: int) -> Dictionary:
	for h: Dictionary in _woord["hokjes"]: if i in h["letters"]: return h
	return {}

## Er vliegen sterren naar het kleine bord, en daar ligt hij dan ook.
func _landt(v: TekenVlak, i: int, stand: String) -> void:
	if not Hoofd.rust:
		v.stuur_sterren(r.bord.vak(i).get_center(), LANDT_S)
		await r.pauze(LANDT_S)
	if r.gestopt or r.bord == null: return
	r.bord.zet_letter(i, stand)
	r.bord.licht_vak(-1)
	r.hoor("plop", -6.0)

## Het bord dat het kind zelf schilderde komt weer naar je toe, groot, om te lezen.
func toon_eigen(naam: String) -> void:
	if r.gestopt or not EigenBord.is_er(naam): return
	var goud: Array = range(EigenBord.letters(naam).letters.size()).map(func(_i: int) -> String: return "goud")
	r.sluit_bord()
	r.toon_bord(EigenBord.woord(naam), goud)
	_woord = Woorden.woord(EigenBord.woord(naam))
	_zet(r.bord, EigenBord.letters(naam), goud)

## En klein op leeg hout in de plek: `waar` = een bord uit <plek>.json. Is het er nog niet, dan blijft het hout leeg.
func hang_eigen_op(naam: String, waar: String) -> void:
	if r.op_plek() and EigenBord.is_er(naam) and r.kade.get("borden", {}).has(waar): r.wereld.toneel().add_child(EigenBord.maak(naam, r.kade["borden"][waar]))

# ------------------------------------------------------------------ zelf kiezen waar het lichtje komt

## Het kind schrijft letter i van dit woord in de gleuf, maar waar zijn lichtje hoort is niet te zien: dat kiest het zelf. `hoe`:
##   anders    wie het ook mag worden, en wat het bord dan zegt: {"noen": "naab"}
##   zinnen    wat Stip zegt terwijl het kind al mag beginnen
##   zeg       func(wie, keer): het werd die ander, voor de zoveelste keer; het bord las al voor wat er nu staat
## Daarna hupt die ander er weer af. Het tandje blijft staan, het lichtje zweeft boven het bord, en het kind zet het nog eens. Na de tweede keer komt de goede letter uit de tas
## naast het bord staan; na de derde gloeit er een zacht plekje. Geeft hoe vaak het een ander werd. Het bord staat er daarna groot.
func kies_puntje(woord: String, i: int, hoe: Dictionary) -> int:
	if r.gestopt: return 0
	_woord = Woorden.woord(woord)
	var l: Dictionary = _woord["letters"][i]
	var wie := str(l["wie"])
	var anders: Dictionary = hoe["anders"]
	var standen: Array = range(_woord["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "goud")
	var keer := 0
	if r.bord == null or not is_instance_valid(r.bord): await toon(woord, standen)
	elif r.bord.woord != woord or r.bord.stand()["standen"] != standen: await _hupt_eraf(standen, i)
	var ook: Array = anders.keys().map(func(a: String) -> String: return "%s_%s" % [a, l["vorm"]])
	while not r.gestopt:
		var v := await _open_vlak(standen, {"schrijft": [i], "ook": ook})
		if v == null: break
		v.gaatje = false
		v.wenk = keer >= 3
		v.vraag_letter(i, "gleuf", keer > 0)
		v.ook = ook
		_zweeft_mee(v, i)
		if keer == 0: r.zeg(hoe.get("zinnen", []))
		var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
		if u.is_empty(): break
		if u["letter"] == wie:
			Staat.schreef(wie, "gleuf")
			await _landt(v, i, "kaal")
			r.hoor("letter_" + wie)
			r.bord.zet_letter(i, "goud")
			await v.streepje_erbij(i)
			await r.klank("klank_" + wie)
			r.sluit_vlak()
			await r.bord_klein(false)
			break
		keer += 1
		Staat.tel("andere_puntje")
		r.hoor("letter_" + str(u["letter"]))
		var hier: String = anders[u["letter"]]
		_woord = Woorden.woord(hier)
		_zet(r.bord, Schrift.woord(hier), standen.map(func(_s: String) -> String: return "goud"))
		r.sluit_vlak()
		await r.bord_klein(false)
		await r.zeg_woord()
		if keer == 2: komt_kijken(wie)                       # eerst staat hij er, dan zegt Stip dat je naar hem moet kijken
		if not r.gestopt: await hoe["zeg"].call(u["letter"], keer)
		_woord = Woorden.woord(woord)
		await _hupt_eraf(standen, i)
	niemand_kijkt()
	if _zwever != null and is_instance_valid(_zwever): _zwever.ga_weg()
	_zwever = null
	return keer

var _zwever: TekenLicht.Zwever         ## het lichtje dat boven het bord hangt te wachten

## Wie hier niet hoort springt van het bord, en zijn lichtje blijft erboven hangen. Het gat is weer open.
func _hupt_eraf(standen: Array, i: int) -> void:
	if r.gestopt: return
	var b := r.bord
	var van := b.lichtje_plek(i)[0] if not b.lichtje_plek(i).is_empty() else b.vak(i).get_center()
	if not Hoofd.rust:
		var weg := LetterFiguur.maak(_wie_staat_er(b, i), 44.0)
		r._boven.add_child(weg)
		weg.position = b.vak(i).get_center()
		weg.scale = Vector2.ONE * 0.6
		var t := weg.create_tween()
		t.tween_property(weg, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_method(func(d: float) -> void: weg.position = b.vak(i).get_center() + Vector2(120.0 * d, -190.0 * sin(d * PI * 0.62) + 40.0 * d * d), 0.0, 1.0, 0.7)
		t.parallel().tween_property(weg, "modulate:a", 0.0, 0.2).set_delay(0.5)
		t.tween_callback(weg.queue_free)
		weg.lichtjes = false
	r.hoor("zwiep")
	_zet(b, Schrift.woord(_woord["latijn"]), standen)
	b.licht_vak(i)
	if _zwever == null or not is_instance_valid(_zwever):
		_zwever = TekenLicht.Zwever.new()
		r._boven.add_child(_zwever)
	_zwever.show()
	_zwever.kom(van, _boven_het_vak(b, i))
	await r.pauze(0.8)

func _wie_staat_er(b: Bord, i: int) -> String: return str(Woorden.woord(b.woord)["letters"][i]["wie"])
func _boven_het_vak(b: Bord, i: int) -> Vector2: return Vector2(b.vak(i).get_center().x, b.get_global_rect().position.y - 16.0)

## Boven het tandje hangt het lichtje dat verkeerd zat: dat vliegt straks naar waar het kind het wil.
func _zweeft_mee(v: TekenVlak, i: int) -> void:
	var vak := v.bord.vlak_van(i)
	v.laat_zweven(v.global_position + v.bord.position + Vector2(vak.get_center().x - 74.0, 46.0))
	if _zwever != null and is_instance_valid(_zwever): _zwever.hide()

# ------------------------------------------------------------------ in de lucht

const LUCHT := 0.62                    ## zo'n deel van de plek is lucht om in te schrijven, als de plek het zelf niet zegt; en nooit minder: het moet groot
const SCHEMER := 0.58                  ## overdag wordt de lucht zolang wat donkerder

## Groot, over de lucht van de plek (`lucht` in <plek>.json), zonder hout: `letters` = wat goed is, de eerste is waar Stip om vraagt. Het kind mag overal schrijven. Geeft welke het
## werd; "" = gestopt. De letter blijft staan tot r.sluit_vlak(), of tot de volgende.
##   await r.schrijf_een_van(["baa", "noen", "raa", "alif"], "hoofd", "lucht", ["eerst_baa"])
## `waar`: "lucht", of een ondergrond van TekenGrond op de gewone plek van het tekenvlak: "hout", "muur". `lichtje`: wat Stip zegt als de romp er staat. `groot`: wat er klinkt als het
## kind in de lucht te klein schreef om het van ver te zien ("Schrijf groot!"); leeg = de vraag nog eens.
func schrijf_een_van(letters: Array, hulp := "hoofd", waar := "lucht", zinnen: Array = [], lichtje: Array = ["en_zijn_lichtje"], groot: Array = []) -> String:
	if r.gestopt: return ""
	var v: TekenVlak = r.vlak
	if v == null or not is_instance_valid(v) or v.stijl != waar or v.bord != null:
		v = _maak_vlak(waar)
		if waar == "lucht":
			v.vlak = false
			v.sluier = SCHEMER if r.wereld.licht == "dag" else 0.0
			r.leg_anders = _leg_lucht
			v.tree_exiting.connect(func() -> void: if is_instance_valid(r) and r.leg_anders == _leg_lucht: r.leg_anders = Callable())      # het verhaal kan al gestopt zijn
			_leg_lucht()
			_kom_op_in_de_lucht(v)
		else:
			r._leg_vlak()
			r._kom_op(v)
	var wie := str(letters[0])
	v.vraag(wie, "los", hulp)
	v.ook = _ook_goed(letters)
	_bij_het_lichtje = lichtje
	_gevraagd = zinnen
	_groot = groot if not groot.is_empty() else zinnen
	r.zeg(zinnen)
	var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
	if u.is_empty(): return ""
	Staat.schreef(str(u["letter"]), str(u["hulp"]))
	r.eigen_geluid(str(u["letter"]))
	return str(u["letter"])

## De andere letters, en alles in de vorm die hij vooraan in een woord heeft: die kent het kind ook.
static func _ook_goed(letters: Array) -> Array:
	return letters.slice(1).map(func(l: String) -> String: return l + "_los") + letters.map(func(l: String) -> String: return l + "_begin").filter(func(t: String) -> bool: return Schrijver.bron().has(t))

func _leg_lucht() -> void:
	var v := r.vlak
	if v == null or not is_instance_valid(v): return
	var onder: float = r.paneel.position.y
	r.wereld.zet_vrij(onder)
	v.position = Vector2.ZERO
	v.size = Vector2(r.wereld.size.x, onder).round()
	var veilig: Rect2 = r.wereld.veilig()
	var l: Array = r.kade.get("lucht", [0, 0, 270, 0])
	var tot: float = maxf(r.wereld.op_scherm(Vector2(l[0], l[1] + l[3])).y, veilig.position.y + (onder - veilig.position.y) * LUCHT)
	v.binnen = Rect2(veilig.position, Vector2(veilig.size.x, tot - veilig.position.y))
	var p: Array = r.kade.get("toren", {}).get("top", [38, 24])
	v.vandaan = r.wereld.op_scherm(Vector2(p[0], p[1]))
	v._herleg()

func _kom_op_in_de_lucht(v: TekenVlak) -> void:
	if Hoofd.rust: return
	Regie._dekking(v, 0.0)
	v.create_tween().tween_method(func(d: float) -> void: Regie._dekking(v, d), 0.0, 1.0, 0.45)

## De letter in de lucht valt uiteen in lichtjes, en elk stukje landt op een van deze punten (kunstpixels van de plek): de daken van de stad. `toren`: ze komen niet uit de letter, maar
## in een sliert van de toren. `landt`: func(nr), om daar een lichtje aan te doen. Daarna is de lucht weer leeg.
func strooi(punten: Array, toren := false, landt := Callable()) -> void:
	const DUUR := 0.75
	const PER_PUNT := 8
	if r.gestopt or not r.op_plek() or punten.is_empty(): return
	var v := r.vlak
	var ster := TekenLicht.Sterren.new()
	r._boven.add_child(ster)
	var top: Array = r.kade.get("toren", {}).get("top", [38, 24])
	var van := PackedVector2Array([r.wereld.op_scherm(Vector2(top[0], top[1]))])
	if v != null and is_instance_valid(v) and not toren:
		var korrels := func(n: int) -> Array: return Array(v._korrels([v._punt], n)).map(func(p: Vector2) -> Vector2: return v.global_position + p + Vector2.from_angle(randf() * TAU) * randf() * v._dik * 0.8)
		van = PackedVector2Array(korrels.call(punten.size() * PER_PUNT))
		for p: Vector2 in korrels.call(40): ster.een(p, Vector2(0.0, 14.0), randi_range(1, 3))      # wat er overblijft dwarrelt weg
	r.sluit_vlak()
	TekenVlak.klink("lichtjes_sliert")
	var na := minf(0.16, 1.6 / punten.size())
	for k in punten.size():
		var daar: Vector2 = r.wereld.op_scherm(Vector2(punten[k][0], punten[k][1]))
		for j in PER_PUNT: ster.vlieg(van[mini(van.size() - 1, k * PER_PUNT + j)], daar, k * na + j * 0.03, DUUR)
	var klok := [0.0, 0]
	await r.tot(func() -> bool:
		var dt := r.get_process_delta_time() if not Hoofd.rust else 9.0
		if is_instance_valid(ster): ster.stap(dt)
		klok[0] += dt
		while klok[1] < punten.size() and klok[0] >= klok[1] * na + DUUR:
			Geluid.toon("lichtje_land", TekenVlak.TOON[klok[1] % TekenVlak.TOON.size()], -6.0)
			if landt.is_valid(): landt.call(klok[1])
			klok[1] += 1
		return klok[1] >= punten.size() and klok[0] > punten.size() * na + DUUR + 0.3)
	if is_instance_valid(ster): ster.queue_free()

## Voor `vooruit()` van een hoofdstukje (docs/BOUW.md): wat er anders pas klaargezet wordt als het kind gaat schrijven, en waar een gewone telefoon dan op blijft hangen. `wat` = de woorden
## die het kind schrijft, en "toeter" of "kwast" als dat erin zit.
static func vooruit(wat: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for w: String in wat:
		if w == "toeter": uit.append(func(bij: Control) -> void:
			var t := Toeter.new()
			t.size = _maat_toeter(Rect2(0.0, Hoofd.randen[1], bij.size.x - Hoofd.randen[0] - Hoofd.randen[2], 0.0), Regie.maten(bij.size)["vlak"].end.y)
			bij.add_child(t)
			t.zet("raa"))
		else: uit.append(func(bij: Control) -> void:
			var v := TekenVlak.new()
			v.size = Regie.maten(bij.size)["vlak"].size.round()
			if w == "kwast": v.kwast = EigenBord.KLEUR["blauw"]
			bij.add_child(v)
			v.leg_bord("naab" if w == "kwast" else w, ["dof", "dof", "dof", "dof"])
			v.vraag_letter(0, "gleuf"))
	return uit

# ------------------------------------------------------------------ de toeter

var _toeter: Toeter

## De toeter komt naar je toe (ui/toeter.gd), met deze letter op zijn leitje, nog zonder a-streepje. Is hij er al, dan wisselt alleen wat erop staat. `lang` = met Alif erachter.
func toeter(letter: String, lang := false) -> void:
	if r.gestopt: return
	_toeter_komt()
	_toeter.zet(letter, lang)
	r.hoor("blad")

## Hij staat er, om naar te wijzen; null = hij is er niet.
func toeter_in_beeld() -> Control: return _toeter if _toeter != null and is_instance_valid(_toeter) and _toeter.visible else null

func _toeter_komt() -> void:
	if toeter_in_beeld() != null: return
	_toeter = Toeter.new()
	_toeter.zacht = r.avond
	r._boven.add_child(_toeter)
	_luister_naar(_toeter.vlak)
	_toeter.getikt.connect(_knijp)
	_gevraagd = []
	r.leg_anders = _leg_toeter
	_leg_toeter()
	r._kom_op(_toeter)

## Roept het kind wie er op het leitje staat (`await r.roepen("raa", r.toeter_in_beeld())`) en blijft het stil, dan komt er onderin een tekenvlak: de toeter schuift zolang omhoog, want
## die letter moet het kunnen blijven lezen (kern/regie/roepen.gd).
func _leg_toeter() -> void:
	r.wereld.zet_vrij(r.paneel.position.y)
	if _toeter == null or not is_instance_valid(_toeter): return
	var v: Rect2 = r.wereld.veilig()
	var onder: float = r._vlak_onder() if not r.roep.in_de_lucht() else r.roep.lucht_vak().position.y - 4.0      # het kind schrijft de letter eronder na: dan blijft hij op het leitje te lezen
	_toeter.size = _maat_toeter(v, onder)
	_toeter.position = Vector2(v.get_center().x - _toeter.size.x * 0.5, v.position.y + 2.0).round()
	if r.vlak != null and is_instance_valid(r.vlak) and r.vlak != _toeter.vlak: r._leg_vlak()

static func _maat_toeter(veilig: Rect2, onder: float) -> Vector2: return Vector2(minf(veilig.size.x - 16.0, maxf(344.0, (onder - veilig.position.y) * 0.86)), onder - veilig.position.y - 2.0).round()

## Zonder streepje komt er alleen lucht uit.
func toeter_pfff() -> void:
	if r.gestopt or _toeter == null: return
	_toeter.pfff()
	await r.pauze(0.9)

## Het kind schrijft het a-streepje boven de letter op het leitje, en de toeter zegt wat er nu staat: kort, of lang met Alif erachter. false = gestopt.
func toeter_streepje(hulp: String, zinnen: Array = []) -> bool:
	if r.gestopt or _toeter == null: return false
	var v := _toeter.vlak
	var wie := str(v.bord.letter(0)["wie"])
	r.vlak = v
	v.vraag_streepje(0, hulp)
	r.zeg(zinnen)
	var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
	r.vlak = null
	if u.is_empty(): return false
	Staat.schreef("streepje", str(u["hulp"]))
	await _stoot()
	return not r.gestopt

## Het kind knijpt in de bal: wat er op het leitje staat klinkt nog eens. Staat er nog geen streepje, dan komt er alleen lucht uit.
func _knijp() -> void:
	_niets_s = 0.0
	if r.gestopt or _toeter == null or not is_instance_valid(_toeter) or r._spreekt != "": return
	if _toeter.vlak.bord != null and _toeter.vlak.bord.letter_stand(0) == "goud": _stoot()
	else: _toeter.pfff()

## Wat er op het leitje staat klinkt: de stem, met de hoorn eroverheen. Is er geen opname, dan alleen de hoorn.
func _stoot() -> void:
	var b := _toeter.vlak.bord
	var lang := b.aantal() > 1 and b.letter_stand(1) == "goud"                    # is er alleen nog plaats voor Alif, dan is het nog kort
	var w: String = Schrift.klank(str(b.letter(0)["wie"]), lang)["latijn"]
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt or _toeter == null or not is_instance_valid(_toeter): return
	var stem := ResourceLoader.exists("res://stem/ar/stuk_%s.ogg" % w)
	_toeter.stoot(w, lang, 6.0 if stem else 0.0, Geluid.KLINKER_S if stem else 0.0)
	var klinkt := _klinkt.bind("stuk_" + w, w, Toeter.ZACHT_STEM if _toeter.zacht else 0.0)
	klinkt.call()
	await r.pauze(1.7 if lang else 0.9)

## Is dit het leitje van de toeter?
func is_het_leitje(v: TekenVlak) -> bool: return is_instance_valid(_toeter) and v == _toeter.vlak

func toeter_weg() -> void:
	_speelt = false                                          # speelde het kind ermee, dan is dat klaar
	if _toeter == null: return
	var t := _toeter
	_toeter = null
	if r.vlak != null and is_instance_valid(t) and r.vlak == t.vlak: r.vlak = null
	r.leg_anders = Callable()
	if not is_instance_valid(t): return
	if Hoofd.rust:
		t.queue_free()
		return
	var tw := t.create_tween()
	tw.tween_method(func(d: float) -> void:
		t.modulate.a = d
		t.vlak.dekking = d, 1.0, 0.0, 0.18)
	tw.tween_callback(t.queue_free)

## Het kind speelt met de toeter, zo lang het wil: een leeg leitje. Het schrijft een letter die het kent, met een streepje erboven: "ba!" Schrijft het Alif erachter, dan "baaa!" Een
## nieuwe letter begint opnieuw, een kneep in de bal is nog een keer, en een tik op het vinkje is klaar. Het verhaal wacht intussen gewoon. Loopt het kind weg, dan is het ook klaar.
## Doet het er niets mee, dan gaat hij na een tijdje vanzelf weg, en helpt Stip weer: niet elk kind snapt het vinkje.
const UITGESPEELD_S := 20.0
var _speelt := false
var _legde_uit := false                ## Stip zei al wat je ermee kunt: een keer is genoeg
var _niets_s := 0.0                    ## zo lang doet het kind al niets met de toeter
func toeter_vrij() -> void:
	if r.gestopt or _speelt: return
	var ken: Array = Staat.gegevens["thuis"].filter(func(l: String) -> bool: return l != "alif" and Schrijver.bron().has(l + "_los"))
	if ken.is_empty(): return
	_speelt = true
	var hier: int = r.wereld.get_instance_id()
	_toeter_komt()
	_toeter.maak_leeg()
	_toeter.zet_vinkje()
	_toeter.klaar.connect(func() -> void: _speelt = false)
	if not _legde_uit: r.tussendoor(["de_toeter_zegt"])          # een leeg leitje zegt een kind niets
	_legde_uit = true
	var v := _toeter.vlak
	v.rustig = true
	r.vlak = v
	var wacht_er_iets: bool = r._wacht["soort"] != ""
	if not wacht_er_iets: r._zet_wacht("schrijf", ken[0])        # het verhaal wacht op het kind; anders lijkt het alsof er niets meer gebeurt
	var los: Array = ken.map(func(l: String) -> String: return l + "_los")
	var letter := ""
	while _speelt and not r.gestopt and _nog_op(hier):
		if letter == "":                                     # een leeg leitje
			v.vraag(ken[0], "los", "hoofd")
			v.ook = los.slice(1)
			letter = str((await _speel_door(v, hier)).get("letter", ""))
			if letter == "": continue
		_toeter.zet(letter)                                  # die letter, en waar is zijn streepje?
		_toeter.pfff()
		v.vraag_streepje(0, "hoofd")
		v.ook = los
		var wat := str((await _speel_door(v, hier)).get("letter", ""))
		if wat != "streepje":
			letter = wat
			continue
		Staat.schreef("streepje", "hoofd")
		await _stoot()
		if not _speelt or r.gestopt: break
		_toeter.zet(letter, true, ["goud", "weg"])           # hij maakt plaats, want er kan nog iemand achter
		v.vraag_letter(1, "hoofd")
		v.ook = ["alif_los"] + los
		wat = str((await _speel_door(v, hier)).get("letter", ""))
		letter = wat if wat != "alif" else ""
		if wat != "alif": continue
		await _stoot()
		await r.pauze(1.2)
	_speelt = false
	if not wacht_er_iets: r._zet_wacht("")
	for ding: String in ["toeter", "leitje"]: r._zei_bij.erase(ding)      # hij mag meteen weer
	toeter_weg()

func _nog_op(plek: int) -> bool: return is_instance_valid(r.wereld) and r.wereld.get_instance_id() == plek

## Wacht tot er iets geschreven is; {} = het kind is klaar met spelen. Zolang het speelt komen er geen hints van het verhaal.
func _speel_door(v: TekenVlak, hier: int) -> Dictionary:
	var klaar := [{}]
	var af := func(u: Dictionary) -> void: klaar[0] = u
	v.klaar.connect(af)
	_niets_s = 0.0
	var leitje := [v]                                        # in een rij: is het weg, dan houdt het wachten op
	await r.tot(func() -> bool:
		if not klaar[0].is_empty() or not _speelt or not _nog_op(hier) or not is_instance_valid(leitje[0]): return true
		r._stil = 0.0
		var bezig: bool = leitje[0].stilte() < 1.0 or r._spreekt != "" or Hoofd.nu.blad() != null
		_niets_s = 0.0 if bezig else _niets_s + minf(r.get_process_delta_time(), 0.5)
		if _niets_s > UITGESPEELD_S: _speelt = false
		return not _speelt)
	if is_instance_valid(v): v.klaar.disconnect(af)
	return klaar[0]

# ------------------------------------------------------------------ iemand kijkt mee

## Een letter die het kind al heeft springt van de tas en gaat naast het kleine bord staan, met zijn lichtje.
func komt_kijken(letter: String) -> void:
	niemand_kijkt()
	if r.gestopt or r.bord == null: return
	var hij := LetterFiguur.maak(letter, 36.0)
	_erbij = hij
	r._boven.add_child(hij)
	leg()
	var hier := hij.position
	var tas := r.paneel.vakje("speld/" + letter)
	hij.position = tas.get_global_rect().get_center() if tas != null else hier
	r.paneel.hup("speld/" + letter)
	r.hoor("zwiep")
	await hij.vlieg(hier, 0.6)
	if is_instance_valid(hij): hij.doe("stuiter")

## Midden in de ruimte rechts van het kleine bord.
func _naast_het_bord() -> Vector2:
	var p := r._bord_plek(true)
	return Vector2((p.x + r.bord.size.x * 0.5 * (1.0 + p.z) + r.wereld.veilig().end.x) * 0.5, p.y + r.bord.size.y * p.z * 0.55)

## Een plaatje van licht naast het kleine bord: dit staat er straks op.
func laat_zien(plaatje: String) -> void:
	niemand_kijkt()
	if r.gestopt or r.bord == null or not Platen.heeft("licht", plaatje): return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("licht", plaatje).tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_erbij = s
	r._boven.add_child(s)
	leg()
	if Hoofd.rust: return
	s.modulate.a = 0.0
	s.create_tween().tween_property(s, "modulate:a", 1.0, 0.5)

## Wie of wat er naast het kleine bord staat op zijn plaats, helemaal in beeld. De regie roept dit ook als het toestel draait: het bord gaat dan ergens anders hangen.
func leg() -> void:
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord) or _erbij == null or not is_instance_valid(_erbij): return
	var hier := _naast_het_bord()
	var rand: float = r.wereld.veilig().end.x
	if _erbij is LetterFiguur: hier.x = minf(hier.x, rand - (_erbij as LetterFiguur).ruimte().end.x - 2.0)
	else: _erbij.scale = Vector2.ONE * minf(PixelVak.PX, (rand - hier.x) * 2.0 / (_erbij as Sprite2D).texture.get_width())
	_erbij.position = hier

func niemand_kijkt() -> void:
	if _erbij != null and is_instance_valid(_erbij): _erbij.queue_free()
	_erbij = null

# ------------------------------------------------------------------ wachten tot het geschreven is

## Geeft wat het tekenvlak zegt; {} = gestopt, of het vlak is weg. Blijft het stil, dan zegt het vak wie er hoort (`wie_ben_ik`), en later zegt Stip haar zin nog eens.
func _tot_klaar(v: TekenVlak, wat: String, wie_ben_ik: Callable) -> Dictionary:
	var begon := Time.get_ticks_msec()
	var klaar := [{}]
	v.klaar.connect(func(u: Dictionary) -> void: klaar[0] = u, CONNECT_ONE_SHOT)
	r._zet_wacht("schrijf", wat)
	_help_nr = 0
	var spiek := _spiek.bind(wat)
	r.paneel.getikt.connect(spiek)
	var hier := [v]                                              # in een rij: haalt iemand anders het vlak weg, dan houdt het wachten op
	await r.tot(func() -> bool:
		if not is_instance_valid(hier[0]) or hier[0].is_queued_for_deletion(): return true
		_blijft_het_stil(hier[0], wie_ben_ik)
		return not klaar[0].is_empty())
	r._zet_wacht("")
	if is_instance_valid(r.paneel): r.paneel.getikt.disconnect(spiek)
	if r.gestopt or klaar[0].is_empty(): return {}
	Staat.tel("schrijf_keer")
	Staat.tel("schrijf_s", (Time.get_ticks_msec() - begon) / 1000.0)
	return klaar[0]

## Een tik op het speldje van de letter die gevraagd wordt: hij zegt wie hij is (dat doet de regie), en laat zich even zien. Bij de deur van Baba komt hij uit de tas.
func _spiek(getikt: String, letter: String) -> void:
	if getikt != "speldje:" + letter or r.vlak == null or not is_instance_valid(r.vlak): return
	if r.vlak.gaatje: r.vlak.licht_op()
	elif _erbij == null: komt_kijken(letter)

func _blijft_het_stil(v: TekenVlak, wie_ben_ik: Callable) -> void:
	var s := v.stilte()
	if s < 1.0: _help_nr = 0
	if _help_nr >= HELP.size() or s < HELP[_help_nr] or r._spreekt != "" or Hoofd.nu.blad() != null: return
	_help_nr += 1
	if _help_nr % 2 == 1: wie_ben_ik.call()
	else: r.herhaal()

## Een stukje of een woord klinkt, en staat zolang in de ballon: _klinkt("stuk_ra", "ra"). `db` onder nul = zacht.
func _klinkt(id: String, latijn: String, db := 0.0) -> bool:
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt: return false
	r._beurt += 1
	var b := r._beurt
	r._spreekt = id
	r.praten.kop_van_stip()                                  # anders staat er soms nog een ander naast de ballon
	r.paneel.zeg_klank(latijn)
	await r._klink("ar/" + id, b, db)
	if r.gestopt or b != r._beurt: return false
	await r.pauze(r.ADEM_S)
	if r.gestopt or b != r._beurt: return false
	r._spreekt = ""
	return true

func zeg_stuk(hokje: Dictionary) -> bool: return await _klinkt(str(hokje["klank"]), str(hokje["tekst"]))
