# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bordwerk
extends RefCounted
## Alles wat het kind in het verhaal schrijft behalve een losse letter: in een bord, een heel bord, met de puntjes naar keuze, in de lucht, en met de kwast
## (docs/VERHAAL.md, "Zo gaat een heel bord schrijven"). De regie geeft het door; hoe je het aanroept staat in docs/BOUW.md.
##   await r.schrijf_bord("naar", {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand"]]})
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
var _op_de_rand := false               ## hij zit op de rand van het tekenvlak
var _kijkers: Meekijkers               ## wie er bij dit bord opkijkt als er een letter landt ...
var _geeft: Array = []                 ## deze letters geven straks een hand
var _doen: Variant = ""                ## ... en wat ze dan doen, per letter

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ een heel bord

## `hoe`:  hulp      "gleuf", "pijlen" of "hoofd", of een rij: per letter
##         streepje  "" = het a-streepje springt vanzelf op zijn plek; anders schrijft het kind het zelf na de letter, met deze hulp
##         zinnen    per letter wat Stip zegt terwijl het kind al mag beginnen
##         al        zoveel letters staan er al (wie halverwege wegging gaat daar verder). Allemaal: dan hoeft er niets meer geschreven, en komt het bord alleen in beeld
##         wie       per letter wie hem zet: "kind" · "tas" = hij springt van de tas, met zijn klinkerteken (een paar naast elkaar springen samen) · "er" = hij stond er al ·
##                   "teken" = hij staat er al, en het kind schrijft alleen zijn klinkerteken. Laat je het weg, dan schrijft het kind alles
##         volgorde  [2, 0]: eerst de laatste, dan de eerste, een voor een; wie er niet in staat komt er niet bij. Zonder dit gaat het van voren naar achteren. Voor een bord waar onderweg iets anders
##                   zou staan dan het woord (samak: eerst Kaaf, en dan springt Sien erbij)
##         erbij     "taa": deze letter springt eerst van de tas, en gaat smal op de rand van het bord zitten kijken
##         na        func(i): letter i staat erop, met alles erbij. Om te bewaren
##         hand      [0]: is de letter na deze geschreven, dan laat het kind ze elkaar een hand geven, en dan pas zegt het bord iets (kern/regie/handen.gd). Anders pakken ze elkaar vanzelf
##         kwast     "blauw": schilderen, op leeg hout; bewaard als `eigen` ("nabil")
##         verf      "goud": de letters staan al op het bord, en het kind schrijft de zijne met gouden verf (de naam van de stad, verhaal 5)
##         plaatje   "slagtand": dit licht zolang op naast het kleine bord (beeld/licht)
##         kijkers   per letter wat wie eromheen staat doet als hij landt: "op" (hij kijkt op), "schrik" (de letter landt hard), "juich", of "" (kern/regie/meekijkers.gd)
## Hangt het bord er nog niet, dan komt het nu. Daarna staat het er groot, klaar om te lezen. false = gestopt.
func schrijf_bord(woord: String, hoe := {}) -> bool:
	if r.gestopt: return false
	_woord = Woorden.woord(woord)
	var al := int(hoe.get("al", 0))
	var kleur := str(hoe.get("kwast", ""))
	var eigen: Streken = Streken.leeg(_woord, EigenBord.KLEUR[kleur]) if kleur != "" else null
	var wie: Array = range(_woord["letters"].size()).map(func(i: int) -> String: return "er" if i < al else str(_per(hoe.get("wie", "kind"), i)))
	var standen: Array = wie.map(func(w: String) -> String: return {"er": "goud", "teken": "kaal"}.get(w, "dof" if eigen == null else "weg"))
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != woord: await toon(woord, standen)
	if r.gestopt: return false
	if eigen != null: _zet(r.bord, eigen, standen)
	if al >= standen.size(): return true
	var v := await _open_vlak(standen, {"letters": eigen} if eigen != null else {}, EigenBord.KLEUR.get(kleur, {}) if str(hoe.get("verf", "")) != "goud" else TekenLicht.GOUD)
	if v == null: return false
	if hoe.has("plaatje"): laat_zien(str(hoe["plaatje"]))
	_kijkers = Meekijkers.new(r) if hoe.has("kijkers") else null
	_doen = hoe.get("kijkers", "")
	_geeft = hoe.get("hand", [])
	if hoe.has("erbij"): await _gaat_op_de_rand_zitten(str(hoe["erbij"]))
	_bord_fluistert(true)
	var rij: Array = hoe.get("volgorde", range(al, standen.size()))
	if wie[rij[0]] == "tas": await r.pauze(0.3)                  # het tekenvlak komt nog tevoorschijn
	while not rij.is_empty():
		if _is_weg(v): return false
		var i: int = rij[0]
		var tot := i + 1
		var teken := str(_per(hoe.get("streepje", ""), i))
		match wie[i]:
			"er": pass
			"tas":
				while tot < standen.size() and wie[tot] == "tas" and not hoe.has("volgorde"): tot += 1
				if not await _springen(v, i, tot, _rij(hoe.get("zinnen", []), i)): return false
			"teken": if not await _streepje(v, i, teken if teken != "" else "pijlen", _rij(hoe.get("zinnen", []), i), true): return false
			_: if not await _letter(v, i, _per(hoe.get("hulp", "gleuf"), i), teken, _rij(hoe.get("zinnen", []), i)): return false
		if wie[i] != "er" and hoe.has("na"): for k in range(i, tot): hoe["na"].call(k)
		rij = rij.slice(tot - i)
	if eigen != null: EigenBord.bewaar(str(hoe.get("eigen", "eigen")), eigen, kleur)
	await r.pauze(0.35)
	if _kijkers != null and not r.gestopt: _kijkers.weg()
	_kijkers = null
	r.sluit_vlak()
	niemand_kijkt()
	_bord_fluistert(false)
	if wie.any(func(w: String) -> bool: return w in ["kind", "teken"]): r._deed[woord] = true      # een letter op dit bord is van het kind: dan leest het hem straks, en schrijft het hem niet nog eens (r.gelezen)
	await r.bord_klein(false)
	return not r.gestopt

# ------------------------------------------------------------------ van de tas in het bord

const SPRONG_S := 0.55
const NA_ELKAAR_S := 0.22              ## s: springen er twee samen, dan net na elkaar: zo zie je wie er eerst staat

## Is het kind weg? Dan is het scherm ook weg, met dit vlak en het bord erbij, en loopt het verhaal nog even leeg. Zonder type: een ding dat er niet meer is mag je niet doorgeven als TekenVlak.
func _is_weg(v: Variant) -> bool: return r.gestopt or not is_instance_valid(v) or v.bord == null or r.bord == null or not is_instance_valid(r.bord)

## De letters `van` tot `tot` springen van de tas in het bord, elk met zijn klinkerteken: groot onder de hand, en ook in het kleine bord. Daarna zegt het bord wat erbij kwam: het hele
## stukje als dat nu af is ("raa"), en anders wat die letter daar zegt ("toe"). false = gestopt.
func _springen(v: TekenVlak, van: int, tot: int, zinnen: Array = []) -> bool:
	await r.tot(r._vrij)
	if _is_weg(v) or not await _bord_schuift(v, van, v.bord.samen_in_beeld(van)): return false
	r.zeg(zinnen)
	var over := [tot - van]
	for i in range(van, tot):
		if _is_weg(v): return false
		var een := func() -> void:
			await _springt(v, i)
			over[0] -= 1
		een.call()
		if i + 1 < tot: await r.pauze(NA_ELKAAR_S)
	await r.tot(func() -> bool: return over[0] <= 0, 4.0)
	for i in range(van, tot):                                # en hun klinkertekens springen mee
		if _is_weg(v): return false
		if not v.bord.heeft_streepje(i): continue
		if not await _bord_schuift(v, i, true): return false
		for b: Bord in [r.bord, v.bord]: b.zet_letter(i, "goud")
		r.hoor("tik")
		await r.pauze(Bord.STREEP + 0.1)
	if r.gestopt or r.bord == null: return false
	for h: Dictionary in _woord["hokjes"]:
		var mijn: Array = h["letters"].filter(func(i: int) -> bool: return i >= van and i < tot)
		if mijn.is_empty(): continue
		if h["letters"].all(func(i: int) -> bool: return r.bord.letter_stand(i) == "goud"): await zeg_stuk(h)
		else: for i: int in mijn: await _klinkt(str(_woord["letters"][i]["zegt"]), Schrift.zegt_hier(_woord, i))
		if r.gestopt: return false
	return true

func _springt(v: TekenVlak, i: int) -> void:
	var wie := str(_woord["letters"][i]["wie"])
	r.paneel.hup("speld/" + wie)
	r.hoor("zwiep")
	if not Hoofd.rust:
		var s := Vlieger.new(v.bord, i)
		r._boven.add_child(s)
		var tas := r.paneel.vakje("speld/" + wie)
		var a: Vector2 = tas.get_global_rect().get_center() if tas != null else Vector2(r.wereld.size.x * 0.5, r.paneel.position.y)
		var b: Vector2 = v.bord.global_position + v.bord.vlak_van(i).get_center()
		var top := Vector2((a.x + b.x) * 0.5, minf(a.y, b.y) - 40.0)
		var klein := minf(1.0, 30.0 / v.bord.vlak_van(i).size.y)      # zo groot als op zijn speldje
		var t := s.create_tween()
		t.tween_method(func(d: float) -> void:
			s.global_position = a.lerp(top, d).lerp(top.lerp(b, d), d)
			s.scale = Vector2.ONE * PixelVak.PX * lerpf(klein, 1.0, d * d), 0.0, 1.0, SPRONG_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 1.2)
		if is_instance_valid(s): s.queue_free()
	if _is_weg(v): return
	var heeft := v.bord.heeft_streepje(i)
	for b: Bord in [r.bord, v.bord]: b.zet_letter(i, "kaal" if heeft else "goud")
	v.pakt_een_hand(i)
	r.hoor("plop", -6.0)
	r.hoor("letter_" + wie)
	_er_landt(i)
	await r.pauze(0.2)

## Een letter van het bord onder de hand, los, zonder zijn klinkerteken: zo vliegt hij van de tas naar zijn plek. Het zijn de plaatjes waarmee het bord hem straks ook tekent: dat kost niets
## extra, en je ziet niet waar het een in het ander overgaat. (0, 0) is zijn midden.
class Vlieger extends Node2D:
	var _s: Schrift
	var _maat := 0
	var _i := 0

	func _init(bord: TekenBord, i: int) -> void:
		_s = bord.schrift()
		_maat = bord._maat
		_i = i
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var m := (_s.vlak(_i).get_center() * _maat).round()
		var p := _s.plaat(_i, _maat, "kaal")
		for deel: String in ["rand", "vul"]: draw_texture(p[deel], p["plek"] - m)
		for q in _s.lichtjes(_i, _maat): Schrift.teken_lichtje(self, q.floor() - m, _s.straal_lichtje(_maat), 0.0)

## Het bord onder de hand schuift tot letter i goed ligt, of zijn klinkerteken. false = gestopt.
func _bord_schuift(v: TekenVlak, i: int, erboven: bool) -> bool:
	if r.gestopt or not is_instance_valid(v) or v.bord == null: return false
	v.bord.kijk_naar(i, erboven, false, false)
	var hier := [v]
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or hier[0].bord == null or not hier[0].bord.schuift, 1.5)
	return not r.gestopt and is_instance_valid(v) and v.bord != null

## Letter i ligt er net, of zijn klinkerteken als het kind alleen dat schreef: wie eromheen staat merkt het.
func _er_landt(i: int, plof := false) -> void: if _kijkers != null: _kijkers.landt(str(_per(_doen, i)), plof)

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
	_bij_het_lichtje = []
	v.romp_af.connect(func() -> void:
		gezegd[0] = false
		var vraag: Array = Schrijver.vraag_om_lichtjes(v.teken, true) if v.zonder_stok() else _bij_het_lichtje if not _bij_het_lichtje.is_empty() else Schrijver.vraag_om_lichtjes(v.teken)
		if not vraag.is_empty(): r.vraag_erbij(vraag))
	v.lichtje_geland.connect(func(nr: int) -> void:
		if gezegd[0] or not v.klopt() or nr + 1 < v.hoeveel_lichtjes(): return
		gezegd[0] = true
		r.zeg_nu(["stip", "stip_stip", "stip_stip_stip"][mini(nr, 2)]))
	v.nog.connect(r.zeg_nog.bind(v))
	v.raak.connect(r.krul_is_er)
	v.andere.connect(_andere)
	v.ander_teken.connect(_ander_teken)
	v.te_klein.connect(func() -> void: r.zeg_nu(_groot))     # er kwam een lichtje kijken, en dat zag niets
	v.tikt_op_lichtje.connect(func() -> void: r.tussendoor(["lichtje_zoekt"]))      # fluistert het bord net, dan zegt Stip het daarna
	v.niets.connect(func() -> void:                          # het vuurvliegje doet het al voor
		var nu := Time.get_ticks_msec() / 1000.0
		if r._spreekt != "" or nu - float(gezegd[1]) < NIETS_S: return
		gezegd[1] = nu
		r.begin_bij_de_pijl())
	return v

## Een andere letter komt dag zeggen, en zijn plek is weer leeg (docs/VERHAAL.md, "Zo gaat een andere letter"). Is het geen bord dat op iemand wacht, maar de lucht of de muur, dan vraagt
## Stip het daarna nog eens. En is er geen rand waar hij overheen kan kijken (in de lucht, of bij de toeter: daar staat de hoorn), dan komt hij van achter de balk.
func _andere(soort: String, letter: String) -> void:
	if soort == "bekend" and _op_de_rand and is_instance_valid(_erbij) and (_erbij as LetterFiguur).letter == letter:
		await _zegt_hallo_van_de_rand(_erbij)
		return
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

## Schrijft het kind de letter die op de rand zit te kijken (Taa, bij de naam van Yara), dan hoeft hij nergens vandaan te komen: hij springt op, en zegt hallo.
func _zegt_hallo_van_de_rand(hij: LetterFiguur) -> void:
	Staat.tel("andere_bekend")
	var letter := hij.letter
	var wacht := str(r._wacht["wat"])
	hij.doe("stuiter")
	await r.zeg_nu([])
	if is_instance_valid(hij): hij.praat = true
	await r.klank("naam_" + letter)
	if is_instance_valid(hij): hij.praat = false
	if not r.gestopt: await r.zeg(r._die_er_zijn(["hoi_%s_kijken" % letter, r._wie_zocht_je(wacht)]))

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
	if hulp != "hoofd" and v.kwast.is_empty(): r.bord.zet_letter(i, "gat")      # uit het hoofd licht alleen de plek op, en niet de vorm. Op leeg hout ook: daar staat nog geen letter
	v.hand_straks = i - 1 in _geeft
	r.bord.licht_vak(i)
	v.vraag_letter(i, hulp)
	r.zeg(zinnen)
	var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
	if u.is_empty(): return false
	Staat.schreef(wie, str(u["hulp"]))
	var heeft := v.bord.heeft_streepje(i)
	await _landt(v, i, "kaal" if heeft else "goud")
	if _is_weg(v): return false
	if v.hand_straks:
		await r.geeft_hand(i - 1, v)
		if _is_weg(v): return false
	if heeft: r.hoor("letter_" + wie)
	else: _wijsje_erna(wie)                                      # zo meteen zegt het bord al wat er staat
	var verf := v.bord.schrift() as Streken                      # met de kwast is er alleen wat het kind schreef: het teken dat vanzelf meespringt komt erbij, in dezelfde verf
	if heeft and streepje == "" and verf != null and not v.kwast.is_empty(): verf.zet_streepje(i, Streken._teken_van(verf, i))
	if heeft and streepje != "": return await _streepje(v, i, streepje)
	if heeft: await tekens().landt(i, v)
	else: await tekens().zegt_nu(i)                              # maakt hij de klank van zijn buurman lang, dan hoort het nu het hele stukje: "naa"
	return not r.gestopt

## Het wijsje van een letter terwijl het bord iets zegt: een tiende tel later. De eerste klank van een stukje is zacht ("daa"), en daar gaat het juist om.
func _wijsje_erna(wie: String) -> void:
	await r.pauze(Geluid.KLINKER_S)
	r.hoor("letter_" + wie)

## Zo komt een klinkerteken bij zijn letter (kern/regie/tekenkomst.gd).
var _tekens: Tekenkomst
func tekens() -> Tekenkomst:
	if _tekens == null: _tekens = Tekenkomst.new(r)
	return _tekens

## Welke klinkertekens kent het kind? (kern/staat.gd)
func kent_tekens() -> Array: return Staat.tekens().filter(func(t: String) -> bool: return Schrijver.KLINKERS.has(t))      # de opgerolde Taa staat daar ook bij, maar die zet je niet op een letter

## Het kind schrijft het klinkerteken zelf, bij de letter die er staat. Dan zegt het bord wat er nu staat: "ra". Stond de rest van het stukje er al, dan dat hele stukje: "rie". `stond_er`: de
## letter was er al, en het kind schrijft alleen dit.
func _streepje(v: TekenVlak, i: int, hulp: String, zinnen: Array = [], stond_er := false) -> bool:
	var l: Dictionary = _woord["letters"][i]
	r.bord.licht_vak(i)
	v.vraag_streepje(i, hulp)
	if not zinnen.is_empty(): r.zeg(zinnen)
	var kort := str(l["zegt"])
	var leest := Schrift.zegt_hier(_woord, i)
	var u := await _tot_klaar(v, str(l["wie"]), func() -> void: _klinkt(kort, leest))
	if u.is_empty(): return false
	Staat.schreef(v.bord.klinker(i), str(u["hulp"]))
	if stond_er: _er_landt(i)
	r.bord.zet_letter(i, "goud")
	r.bord.licht_vak(-1)
	var h := _hokje(i)
	if h["letters"].size() > 1 and h["letters"].all(func(k: int) -> bool: return r.bord.letter_stand(k) == "goud"): await zeg_stuk(h)
	else: await _klinkt(kort, leest)
	return not r.gestopt

## Het kind zette een ander klinkerteken dan er hoort. Dat is nooit fout. Op de toeter klinkt wat er staat ("ba!"), en bij een teken dat het kind nog niet kent komt er lucht uit; dan springt
## het er weer af. Op een bord waait het weg, en zegt het bord nog eens wat daar hoort. (In verhaal 1 is er maar een teken: daar blijft het zoals het was.)
func _ander_teken(klinker: String) -> void:
	var ken := kent_tekens()
	if ken.size() < 2 or r.gestopt: return
	Staat.tel("ander_teken")
	var v := r.vlak
	if not is_het_leitje(v):
		_klinkt(str(_woord["letters"][v._i]["zegt"]), Schrift.zegt_hier(_woord, v._i))
		return
	var wie := str(v.bord.letter(0)["wie"])
	var hoort := v.bord.klinker(0)
	var lang := v.bord.aantal() > 1
	var keus := _toeter.keus
	_toeter.zet(wie, false, ["goud"], klinker if klinker != "vogeltje" else hoort, keus)      # een los vogeltje past nergens op: daar komt alleen lucht uit
	if klinker in ken and klinker != "vogeltje": await _stoot()
	else: await toeter_pfff()
	if r.gestopt or r.vlak != v or not is_instance_valid(v): return
	_teken_springt_eraf(v, klinker)
	_toeter.zet(wie, lang, ["kaal", "goud"], hoort, keus)
	v.vraag_streepje_weer(0)

func _teken_springt_eraf(v: TekenVlak, klinker: String) -> void:
	r.hoor("zwiep", -6.0)
	if Hoofd.rust: return
	var s := Sprite2D.new()
	var teken: String = Schrijver.KLINKERS[klinker]
	s.texture = TekenVlak.plaat(teken, v.bord.schaal() * 100.0)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	var a: Vector2 = v.global_position + v.bord.past(0, true) * Schrijver.kader(Schrijver.romp(teken)).get_center()
	s.global_position = a
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.global_position = a + Vector2(90.0 * d, -150.0 * sin(d * PI * 0.62) + 60.0 * d * d), 0.0, 1.0, 0.6)
	t.parallel().tween_property(s, "modulate:a", 0.0, 0.2).set_delay(0.4)
	t.tween_callback(s.queue_free)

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
	_er_landt(i, stand == "kaal")                            # hoort er nog een klinkerteken bij, dan zegt het bord nog niets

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
##   tandje    true: zijn tandje staat er al, het kind kiest alleen de lichtjes. Hoeveel het er worden telt ook: op de dadelkraam maakt een lichtje er namir van, en twee tamr
##   kaal      [1]: bij deze letters hangt het klinkerteken van de keuze af. Het springt er pas op als het woord er staat
## Daarna hupt die ander er weer af. Het tandje blijft staan, het lichtje zweeft boven het bord, en het kind zet het nog eens. Na de tweede keer komt de goede letter uit de tas
## naast het bord staan; na de derde gloeit er een zacht plekje. Geeft hoe vaak het een ander werd. Het bord staat er daarna groot.
func kies_puntje(woord: String, i: int, hoe: Dictionary) -> int:
	if r.gestopt: return 0
	_woord = Woorden.woord(woord)
	var l: Dictionary = _woord["letters"][i]
	var wie := str(l["wie"])
	var anders: Dictionary = hoe["anders"]
	var straks: Array = hoe.get("kaal", [])
	var standen: Array = range(_woord["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "kaal" if k in straks else "goud")
	var keer := 0
	if r.bord == null or not is_instance_valid(r.bord): await toon(woord, standen)
	elif r.bord.woord != woord or r.bord.stand()["standen"] != standen: await _hupt_eraf(standen, i)
	var ook: Array = anders.keys().map(func(a: String) -> String: return "%s_%s" % [a, l["vorm"]])
	while not r.gestopt:
		var v := await _open_vlak(standen, {"schrijft": [i], "ook": ook, "heel": true})      # het hele woord past erop: dan zie je ook de letters ernaast, met hun lichtjes
		if v == null: break
		v.gaatje = false
		v.wenk = keer >= 3
		v.vraag_letter(i, "gleuf", keer > 0 or bool(hoe.get("tandje", false)))
		v.ook = ook
		_zweeft_mee(v, i)
		if keer == 0: r.zeg(hoe.get("zinnen", []))
		var u := await _tot_klaar(v, wie, func() -> void: r.klank("naam_" + wie))
		if u.is_empty(): break
		if u["letter"] == wie:
			Staat.schreef(wie, "gleuf")
			await _landt(v, i, "kaal")
			r.hoor("letter_" + wie)
			for k: int in [i] + straks:
				if r.gestopt or not is_instance_valid(v): return keer
				await tekens().landt(k, v)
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
	_zet(b, Schrift.woord(Woorden.id(_woord)), standen)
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
const REGEL := 0.57                    ## op dit deel van de hoogte loopt de lijn waar de letters op staan, als de plek er een wil (`lucht_lijn`): zo past Jaa erboven, en zijn kom eronder

## Groot, over de lucht van de plek (`lucht` in <plek>.json), zonder hout: `letters` = wat goed is, de eerste is waar Stip om vraagt. Het kind mag overal schrijven. Geeft welke het
## werd; "" = gestopt. De letter blijft staan tot r.sluit_vlak(), of tot de volgende.
##   await r.schrijf_een_van(["baa", "noen", "raa", "alif"], "hoofd", "lucht", ["eerst_baa"])
## `waar`: "lucht", of een ondergrond van TekenGrond op de gewone plek van het tekenvlak: "hout", "muur". `lichtje`: wat Stip zegt als de romp er staat. `groot`: wat er klinkt als het
## kind in de lucht te klein schreef om het van ver te zien ("Schrijf groot!"); leeg = de vraag nog eens.
func schrijf_een_van(letters: Array, hulp := "hoofd", waar := "lucht", zinnen: Array = [], lichtje: Array = [], groot: Array = []) -> String:
	if r.gestopt: return ""
	var v: TekenVlak = r.vlak
	if v == null or not is_instance_valid(v) or v.stijl != waar or v.bord != null:
		if waar == "lucht" and bool(r.kade.get("lucht_lijn", false)) and not await _kijk_omhoog(): return ""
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

## Staan de letters op een lijn boven de haven, dan moet die hele lucht te zien zijn. Op een tablet kijkt het beeld daarvoor eerst omhoog, en dat blijft zo tot deze taak uit is (wachten.gd):
## tussen twee letters gaat het niet steeds op en neer. false = gestopt.
func _kijk_omhoog() -> bool:
	if not r.op_plek(): return false
	r.wereld.kijk_omhoog()
	await r.tot(func() -> bool: return not r.op_plek() or r.wereld.omhoog() < 1.5, 1.5)
	return r.op_plek()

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
	v.regel = REGEL if bool(r.kade.get("lucht_lijn", false)) else 0.0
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
## die het kind schrijft, en "toeter" of "kwast" als dat erin zit. "toeter:baa:krul" = met die letter en dat klinkerteken, en ook wie er straks zelf achter kruipt (toeter_lang()). "toeter:raa:istreepje:streepje" = eerst doet hij het voor met het a-streepje. "kwast:banaat" = dat hele woord, geschilderd.
static func vooruit(wat: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for w: String in wat:
		if w.begins_with("toeter"):
			var hoe := w.split(":")
			var toeter_ := func(bij: Control) -> Toeter:
				var t := Toeter.new()
				t.size = _maat_toeter(Rect2(0.0, Hoofd.randen[1], bij.size.x - Hoofd.randen[0] - Hoofd.randen[2], 0.0), Regie.maten(bij.size)["vlak"].end.y)
				bij.add_child(t)
				return t
			if hoe.size() < 3: for stand: String in ["kaal", "goud"]: uit.append(func(bij: Control) -> void: toeter_.call(bij).zet("raa", false, [stand]))
			else:
				var plaats: Array = [hoe[3], hoe[2]] if hoe.size() > 3 else []
				uit.append(func(bij: Control) -> void: toeter_.call(bij).zet(hoe[1], false, ["kaal"], hoe[2], plaats))
				if not plaats.is_empty(): uit.append(func(bij: Control) -> void: toeter_.call(bij).zet(hoe[1], false, ["goud"], hoe[3], plaats))
				if not Schrift.LANG.has(hoe[2]): continue      # achter een rondje of een vogeltje kruipt niemand
				var schaal := [0.0]
				uit.append(func(bij: Control) -> void:
					var t: Toeter = toeter_.call(bij)
					t.zet(hoe[1], true, ["goud", "weg"], hoe[2])
					schaal[0] = t.vlak.bord.schaal())
				uit.append(func(_bij: Control) -> void: if schaal[0] > 0.0: LetterFiguur.maak(Schrift.LANG[hoe[2]][0], KRUIPT_HOOG * schaal[0]).free())
		else:
			var kwast := w.begins_with("kwast")
			var woord := "naab" if w == "kwast" else w.trim_prefix("kwast:")
			var standen: Array = Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "dof" if not ":" in w else "weg")
			var vlak := [null]
			uit.append(func(bij: Control) -> void:
				var v := TekenVlak.new()
				v.size = Regie.maten(bij.size)["vlak"].size.round()
				if kwast: v.kwast = EigenBord.KLEUR["blauw"]
				v.hide()
				bij.add_child(v)
				v.leg_bord(woord, standen, {"letters": Streken.leeg(Woorden.woord(woord), EigenBord.KLEUR["blauw"])} if ":" in w else {})      # een leeg bord ligt anders dan een met letters
				vlak[0] = v)
			for i in standen.size(): if standen[i] != "weg": uit.append(func(_bij: Control) -> void:      # letter voor letter: samen duurt het op een trage telefoon ruim een tiende tel
				if is_instance_valid(vlak[0]): vlak[0].bord._s.plaat(i, vlak[0].bord._maat, vlak[0].bord._stijl(i)))
			uit.append(func(_bij: Control) -> void:
				if not is_instance_valid(vlak[0]): return
				vlak[0].show()
				vlak[0].vraag_letter(0, "gleuf"))
	return uit

# ------------------------------------------------------------------ de toeter

var _toeter: Toeter

## De toeter komt naar je toe (ui/toeter.gd), met deze letter op zijn leitje, nog zonder klinkerteken. Is hij er al, dan wisselt alleen wat erop staat. `lang` = met de letter erachter
## die lang maakt. `klinker` = welk teken het kind straks zet: "streepje", "krul" of "istreepje". `plaats` = voor deze tekens is er alvast plaats (toeter_doet_voor(true)).
func toeter(letter: String, lang := false, klinker := "streepje", plaats: Array = []) -> void:
	if r.gestopt: return
	_toeter_komt()
	_toeter.zet(letter, lang, ["kaal", "goud"], klinker, plaats)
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

## Het kind schrijft het klinkerteken bij de letter op het leitje, en de toeter zegt wat er nu staat: kort, of lang als er al een letter achter staat. false = gestopt.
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
	Staat.schreef(v.bord.klinker(0), str(u["hulp"]))
	await _stoot()
	return not r.gestopt

## De letter die lang maakt komt erachter (Alif, Waaw of Jaa, bij het teken dat er staat), en de toeter toetert lang. Zonder `hulp` kruipt hij er zelf achter; anders schrijft het kind hem.
## false = gestopt.
func toeter_lang(hulp := "", zinnen: Array = []) -> bool:
	if r.gestopt or toeter_in_beeld() == null: return false
	var v := _toeter.vlak
	var klinker := v.bord.klinker(0)
	var lange: String = Schrift.LANG[klinker][0]
	_toeter.zet(str(v.bord.letter(0)["wie"]), true, ["goud", "weg"], klinker)      # hij maakt plaats
	r.zeg(zinnen)
	if hulp == "": await _kruipt_erachter(v, lange)
	else:
		r.vlak = v
		v.vraag_letter(1, hulp)
		var u := await _tot_klaar(v, lange, func() -> void: r.klank("naam_" + lange))
		r.vlak = null
		if u.is_empty(): return false
		Staat.schreef(lange, str(u["hulp"]))
		r.hoor("letter_" + lange)
	if r.gestopt or toeter_in_beeld() == null: return false
	await _stoot()
	return not r.gestopt

const KRUIPT_HOOG := 102.0             ## letterhonderdsten: dan is hij met zijn ogen net zo groot als de letters op het leitje

## Hij komt van de tas, landt links op het leitje, en kruipt over de regel tot achter de letter die er staat. Die pakt zijn hand.
func _kruipt_erachter(v: TekenVlak, lange: String) -> void:
	r.paneel.hup("speld/" + lange)
	r.hoor("zwiep")
	if not Hoofd.rust:
		var hij := LetterFiguur.maak(lange, KRUIPT_HOOG * v.bord.schaal())
		r._boven.add_child(hij)
		var teken := "%s_%s" % [lange, v.bord.letter(1)["vorm"]]
		var doel: Vector2 = v.global_position + v.bord.past(1) * Schrijver.kader(Schrijver.romp(teken)).get_center()
		var rand := Vector2(v.global_position.x + hij.vlak().size.x * 0.5 + 4.0, doel.y)
		var tas := r.paneel.vakje("speld/" + lange)
		hij.position = tas.get_global_rect().get_center() if tas != null else rand + Vector2(0.0, 200.0)
		hij.scale = Vector2.ONE * 0.3
		hij.create_tween().tween_property(hij, "scale", Vector2.ONE, 0.45)
		await _vliegt(hij, rand, 0.5)
		if r.gestopt or not is_instance_valid(hij): return
		r.hoor("plop", -6.0)
		await r.pauze(0.25)
		if r.gestopt or not is_instance_valid(hij): return
		var t := hij.create_tween()
		var stappen := maxi(2, roundi((doel.x - rand.x) / 26.0))
		t.tween_method(func(d: float) -> void:                 # als een rups: krimpen, en weer lang worden
			var golf := sin(d * stappen * PI)
			hij.position = rand.lerp(doel, (floorf(d * stappen) + smoothstep(0.0, 1.0, fposmod(d * stappen, 1.0))) / stappen) - Vector2(0.0, 5.0 * absf(golf))
			hij.scale = Vector2(1.0 - 0.1 * absf(golf), 1.0 + 0.12 * absf(golf)), 0.0, 0.999, 0.26 * stappen)
		await r.tot(func() -> bool: return not t.is_running(), 4.0)
		if is_instance_valid(hij): hij.queue_free()
	if r.gestopt or not is_instance_valid(v) or v.bord == null: return
	v.bord.zet_letter(1, "goud")
	v.pakt_een_hand(1)
	r.hoor("letter_" + lange, -4.0)                         # zacht, en dan even rust: meteen erna zegt de toeter het, en onder het gezoem van Waaw was de b van "boe" niet te horen
	await r.pauze(0.55)

## Alleen deze letters van dit ene bord in de plek worden goud, een voor een, met hun toon. 0 is de eerste letter, de meest rechtse. Hun lichtjes komen van de toren, zoals bij r.wek.
func wek_op(waar: String, nummers: Array) -> void:
	var o: Variant = r._opschriften.get(waar)
	if not r.op_plek() or not is_instance_valid(o): return
	var slaapt := nummers.filter(func(i: int) -> bool: return not o.is_wakker(i))
	if Hoofd.rust: for i: int in slaapt: o.wek(i)
	if Hoofd.rust or slaapt.is_empty(): return
	var van: Vector2 = r.roep._toren()
	var lucht := Roepen.Lichtjes.new()
	lucht.z_index = 4040
	r.wereld.toneel().add_child(lucht)
	var over := [slaapt.size(), o]
	for k in slaapt.size():
		var i: int = slaapt[k]
		var land := func() -> void:
			over[0] -= 1
			if not is_instance_valid(over[1]) or r.gestopt: return
			over[1].wek(i)
			r.wereld.deeltjes().strooi("ster", over[1].midden(i), 5, 6.0)
			r.hoor("letter_" + str(over[1].letters[i]), -3.0)
		var plekken: Array[Vector2] = o.lichtjes(i)
		for n in plekken.size(): lucht.stuur(van, plekken[n], k * Roepen.NA_S + n * 0.08, land if n == plekken.size() - 1 else Callable())
		if plekken.is_empty(): lucht.stuur(o.midden(i), o.midden(i), k * Roepen.NA_S - Roepen.LICHT_S + 0.15, land)
	if not o.lichtjes(slaapt[0]).is_empty(): r.hoor("lichtje_vlieg")
	await r.tot(func() -> bool: return over[0] <= 0, 6.0)

## Het kind knijpt in de bal: wat er op het leitje staat klinkt nog eens. Staat er nog geen streepje, dan komt er alleen lucht uit.
func _knijp() -> void:
	_niets_s = 0.0
	if r.gestopt or _toeter == null or not is_instance_valid(_toeter) or r._spreekt != "": return
	if _toeter.vlak.bord != null and _toeter.vlak.bord.letter_stand(0) == "goud": _stoot()
	else: _toeter.pfff()

## Wat er op het leitje staat klinkt: de stem, met de hoorn eroverheen. Is er geen opname, dan alleen de hoorn.
func _stoot() -> void:
	if not is_instance_valid(_toeter): return
	var b := _toeter.vlak.bord
	var lang := b.aantal() > 1 and b.letter_stand(1) == "goud"                    # is er alleen nog plaats voor Alif, dan is het nog kort
	var k := Schrift.klank(str(b.letter(0)["wie"]), lang, b.klinker(0))
	var w: String = k["latijn"]
	var op: String = k["hokjes"][0]["klank"]
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt or _toeter == null or not is_instance_valid(_toeter): return
	if b.klinker(0) == "rondje":                             # met een rondje stoot hij niet: er komt een pufje, en de letter zegt alleen zichzelf. Alif zegt dan niets
		_toeter.pufje(w)
		if w != "": _klinkt(op, w, Toeter.ZACHT_STEM if _toeter.zacht else 0.0)
		await r.pauze(0.9)
		return
	var stem := ResourceLoader.exists("res://stem/ar/%s.ogg" % op)
	if b.klinker(0) == "dubbel":                             # hij stoot twee keer, vlak achter elkaar: "b", en dan staat er "bb"
		for zegt: String in [str(Woorden.letter(str(b.letter(0)["wie"]))["hokje"]), w]:
			if r.gestopt or toeter_in_beeld() == null: return
			_toeter.stoot(zegt, false, 6.0 if stem else 0.0, Geluid.KLINKER_S if stem else 0.0)
			r._beurt += 1
			r._spreekt = op
			var beurt := r._beurt
			r.praten.kop_van_stip()
			r.paneel.zeg_klank(zegt)
			await r._klink("ar/" + op, beurt, Toeter.ZACHT_STEM if _toeter != null and _toeter.zacht else 0.0)
			if r.gestopt or beurt != r._beurt: return
			r._spreekt = ""
			await r.pauze(0.06)
		await r.pauze(0.5)
		return
	_toeter.stoot(w, lang, 6.0 if stem else 0.0, Geluid.KLINKER_S if stem else 0.0)
	var klinkt := _klinkt.bind(op, w, Toeter.ZACHT_STEM if _toeter.zacht else 0.0)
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

## Het kind speelt met de toeter, zo lang het wil: een leeg leitje. Het schrijft een letter die het kent, met een klinkerteken dat het kent: "ba!" Schrijft het de letter erachter die
## daarbij hoort (Alif bij het a-streepje, Waaw bij de oe-krul, Jaa bij het i-streepje), dan "baaa!" Een nieuwe letter begint opnieuw, een kneep in de bal is nog een keer, en een tik op
## het vinkje is klaar. Het verhaal wacht intussen gewoon. Loopt het kind weg, dan is het ook klaar.
## Doet het er niets mee, dan gaat hij na een tijdje vanzelf weg, en helpt Stip weer: niet elk kind snapt het vinkje.
const UITGESPEELD_S := 20.0
var _speelt := false
var _legde_uit := false                ## Stip zei al wat je ermee kunt: een keer is genoeg
var _niets_s := 0.0                    ## zo lang doet het kind al niets met de toeter
func toeter_vrij() -> void:
	if r.gestopt or _speelt: return
	var ken: Array = Staat.gegevens["thuis"].filter(func(l: String) -> bool: return (l != "alif" or "vogeltje" in kent_tekens()) and Schrijver.bron().has(l + "_los"))      # Alif kan pas vooraan met zijn vogeltje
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
	var tekens: Array = kent_tekens().filter(func(t: String) -> bool: return t != "vogeltje")      # het vogeltje komt vanzelf mee met Alif
	if tekens.is_empty(): tekens = ["streepje"]
	var letter := ""
	while _speelt_nog(hier):                                 # na elk wachten opnieuw gevraagd: het kind kan intussen weg zijn
		if letter == "":                                     # een leeg leitje
			v.vraag(ken[0], "los", "hoofd")
			v.ook = los.slice(1)
			letter = str((await _speel_door(v, hier)).get("letter", ""))
			if letter == "" or not _speelt_nog(hier): continue
		_toeter.zet(letter, false, ["kaal"], tekens[0], tekens if tekens.size() > 1 else [])      # die letter, en waar is zijn klinkerteken?
		_toeter.pfff()
		v.vraag_streepje(0, "hoofd")
		v.tekens = tekens
		v.ook = los
		var wat := str((await _speel_door(v, hier)).get("letter", ""))
		if not _speelt_nog(hier): break
		if not wat in Schrijver.KLINKERS:
			letter = wat
			continue
		Staat.schreef(wat, "hoofd")
		await _stoot()
		if not _speelt_nog(hier): break
		if not Schrift.LANG.has(wat) or letter == "alif":    # achter een rondje komt niemand, en achter een Alif vooraan ook niet
			await r.pauze(1.2)
			letter = ""
			if _speelt_nog(hier): _toeter.maak_leeg()
			continue
		var lange: String = Schrift.LANG[wat][0]
		_toeter.zet(letter, true, ["goud", "weg"], wat)      # hij maakt plaats, want er kan nog iemand achter
		wat = "alif"
		while wat == "alif" and _speelt_nog(hier):
			v.vraag_letter(1, "hoofd")
			v.ook = [lange + "_los", "alif_los"].slice(0, 1 if lange == "alif" else 2) + los.filter(func(t: String) -> bool: return t != lange + "_los")
			wat = str((await _speel_door(v, hier)).get("letter", ""))
			if wat != "alif" or lange == "alif": break
			r.hoor("zwiep", -6.0)                            # Alif hoort bij het a-streepje: hij hupt er weer af, en de toeter zegt het korte stukje nog eens
			await _stoot()
		letter = wat if wat != lange else ""
		if wat != lange: continue
		await _stoot()
		await r.pauze(1.2)
	_speelt = false
	if not wacht_er_iets: r._zet_wacht("")
	for ding: String in ["toeter", "leitje"]: r._zei_bij.erase(ding)      # hij mag meteen weer
	toeter_weg()

func _nog_op(plek: int) -> bool: return is_instance_valid(r.wereld) and r.wereld.get_instance_id() == plek
func _speelt_nog(plek: int) -> bool: return _speelt and not r.gestopt and is_instance_valid(_toeter) and _nog_op(plek)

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
	if Paneel.heeft_boekje(): r.paneel.hup("speld/" + letter)      # hij komt uit je boekje: dat gaat eerst open
	var tas := r.paneel.vakje("speld/" + letter)
	hij.position = tas.get_global_rect().get_center() if tas != null else hier
	r.paneel.hup("speld/" + letter)
	r.hoor("zwiep")
	await hij.vlieg(hier, 0.6)
	if is_instance_valid(hij): hij.doe("stuiter")

## Een letter die het kind al heeft springt van de tas, en gaat smal op de rand van het bord onder de hand zitten: zo ziet het hem naast de letter die het schrijft.
func _gaat_op_de_rand_zitten(letter: String) -> void:
	niemand_kijkt()
	await r.pauze(0.25)                                      # het tekenvlak komt nog omhoog
	if r.gestopt or r.bord == null: return
	var hij := LetterFiguur.maak(letter, 44.0, "begin")
	_erbij = hij
	_op_de_rand = true
	r._boven.add_child(hij)
	leg()
	var hier := hij.position
	if Paneel.heeft_boekje(): r.paneel.hup("speld/" + letter)      # hij komt uit je boekje: dat gaat eerst open
	var tas := r.paneel.vakje("speld/" + letter)
	hij.position = tas.get_global_rect().get_center() if tas != null else hier
	r.paneel.hup("speld/" + letter)
	r.hoor("zwiep")
	await _vliegt(hij, hier, 0.7)
	if r.gestopt or not is_instance_valid(hij): return
	hij.doe("stuiter")
	r.hoor("plop", -6.0)
	await r.pauze(0.3)

## Een letter met ogen vliegt ergens heen. Gaat het kind intussen weg, dan is hij er niet meer, en houdt het wachten ook op.
func _vliegt(hij: LetterFiguur, naar: Vector2, s: float) -> void:
	hij.vlieg(naar, s)
	var wie := [hij]
	await r.tot(func() -> bool: return not is_instance_valid(wie[0]) or wie[0].position.distance_to(naar) < 0.5, s + 0.3)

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
	if _kijkers != null and not r.gestopt: _kijkers.weg()
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord) or _erbij == null or not is_instance_valid(_erbij): return
	var hier := _naast_het_bord()
	var rand: float = r.wereld.veilig().end.x
	if _erbij is LetterFiguur:
		hier.x = minf(hier.x, rand - (_erbij as LetterFiguur).ruimte().end.x - 2.0)
		if _op_de_rand and r.vlak != null and is_instance_valid(r.vlak): hier.y = r.vlak.position.y + 8.0 - (_erbij as LetterFiguur).vlak().end.y
	else:                                                        # met acht letters op je tas is er boven het tekenvlak minder plaats: dan wordt het plaatje kleiner
		var maat := (_erbij as Sprite2D).texture.get_size()
		var van: float = r.wereld.veilig().position.y + 1.0
		var tot := r._vlak_top() - 1.0
		var s := minf(minf(PixelVak.PX, (rand - hier.x) * 2.0 / maat.x), (tot - van) / maat.y)
		_erbij.scale = Vector2.ONE * s
		hier.y = clampf(hier.y, van + maat.y * s * 0.5, tot - maat.y * s * 0.5)
	_erbij.position = hier

func niemand_kijkt() -> void:
	if _erbij != null and is_instance_valid(_erbij): _erbij.queue_free()
	_erbij = null
	_op_de_rand = false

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
	r.onthoud_handschrift(klaar[0])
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
