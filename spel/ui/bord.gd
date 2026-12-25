# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bord
extends Control
## Een houten bord met een Arabisch woord, van dichtbij. Rechts wijst de groene pijl waar je begint; onder elk stukje hangt een hokje met hoe je het zegt.
##   var b := Bord.new()
##   add_child(b); b.position = ..; b.size = Vector2(336, 216)
##   b.zet("baab", ["dof", "dof", "dof"])      per letter: dof (zonder lichtje) · goud (met lichtje) · kaal (goud, nog zonder zijn a-streepje) · gat (hier komt een letter) · weg
##   await tekenvlak.spring(b.vak(0)); b.zet_letter(0, "goud")
##   b.licht_vak(1)                             dit vak is aan de beurt: het licht op, tot licht_vak(-1)
##   await b.lees_voor()                        eerst de namen van de letters, dan de stukjes, dan het woord
## Een tik handelt het bord zelf af (ONTWERP.md, hoofdstuk 7). Alles ligt op kunstpixels; alleen de tekst in de hokjes niet.

signal wijst(x: float)                 ## hier (op het scherm) hoort Stip nu onder te staan
signal praat(ja: bool)                 ## het bord zegt iets: dan is het oor dicht
signal zegt(latijn: String)            ## wat er nu klinkt, in gewone letters: een naam, een stukje of het hele woord. Voor in de ballon van Stip. "" = het is weer uit
signal getikt(soort: String, nr: int)  ## "letter", "hokje", "pijl" of "woord" (ernaast); het bord doet er zelf al iets mee

const KLANK := Color("1b6c8c")         ## deze kleur betekent overal in het spel: zo zeg je het
const PX := PixelVak.PX
const HOUT := {"om": Color("4d3428"), "lijst": Color("8a5a35"), "lijst_licht": Color("b07c4c"), "lijst_donker": Color("6b4227"), "vlak": Color("a8713f"),
	"naad": Color("83532e"), "nerf": Color("9b663a"), "nerf_licht": Color("b37b47"), "beslag": Color("d8b45e"), "beslag_donker": Color("8a6424"), "schaduw": Color(0.18, 0.12, 0.2, 0.28)}
const GROEN := {"rand": Color("23492b"), "licht": Color("a5d694"), "vol": Color("5a9a55"), "diep": Color("437c43")}      ## vol = de groene pijl van het tekenvlak
const LIJST := 6                       ## dikte van de lijst, in kunstpixels
const STIL := {"goud": Color(0.82, 0.7, 0.75), "dof": Color(0.84, 0.82, 0.86)}      ## zoveel stiller worden de letters ernaast
const GROEI := 1.1                     ## een letter die oplicht is zoveel groter
const HUP := 0.45                      ## s: zo lang springt een letter die er net staat
const STREEP := 0.5                    ## s: en zo lang doet zijn a-streepje erover
const BEURT := 1.5                     ## s: slapende letters brommen zacht, om de beurt, van de eerste naar de laatste
const PAUZE := 0.35                    ## s tussen twee rondes ...
const ADEM := 0.12                     ## ... en tussen twee letters
const NA := 0.32                       ## s: bij een lange klank gaat de tweede letter zoveel later aan
const NOG_EENS := 6.0                  ## s: zo lang nadat het uitgesproken is telt dezelfde tik als "nog eens"
const VAST := 0.6                      ## s: zo lang vasthouden is ook "nog eens"
const EVEN := 4.0                      ## s: zo lang is een hokje na een tik weer te lezen
const LOS := 5.0                       ## kunstpixels: zo ver blijven twee hokjes van elkaar, ook als ze allebei oplichten en groeien
const BLIJFT := 1.6                    ## s: zo lang staat het plaatje er nog na het woord

## Hoe een letter of een hokje er nu bij staat.
class Stuk:
	var stand := ""
	var aan := 0.0                     ## hoe hard het oplicht, 0 tot 1 ...
	var doel := 0.0                    ## ... en waar dat heen gaat
	var over := 0.0                    ## s: zo lang springt (letter) of blijft (hokje) het nog
	var streep := 0.0                  ## s: zo lang springt zijn a-streepje nog
	var brom := 0.0                    ## s
	var sterkte := 1.0                 ## van een hokje ...
	var te_zien := 1.0                 ## ... en hoe ver het daar al mee is

var woord := ""
var ondertitel := "hokjes":            ## hokjes regel geen
	set(w):
		ondertitel = w
		_leg()
var tikbaar := true:
	set(w):
		tikbaar = w
		if w: add_to_group("tikbaar")
		else: remove_from_group("tikbaar")

var _w := {}                           ## het woord uit kern/woorden.json
var _s: Schrift
var _letters: Array[Stuk] = []
var _hokjes: Array[Stuk] = []
var _maat := 0                         ## van de letters ...
var _nul := Vector2.ZERO               ## ... en waar de schrijfregel rechts begint
var _pijl := Rect2()
var _pijl_stuk := Stuk.new()
var _vakken: Array[Rect2] = []         ## van de hokjes; bij "regel" is het er een
var _vak := -1                         ## dit vak is aan de beurt
var _uit := -1                         ## deze letter blijft buiten het woord staan tot stap_in(): het kind schrijft hem zo na
var _los := 0                          ## deze letter stapt even uit het woord ...
var _stapt := false
var _los_ver := 0.0                    ## ... en is zo ver, 0 tot 1
var _aan := 0.0                        ## het hele woord is goud: dan geeft het bord licht
var _plaatje: Platen.Plaat
var _plaatje_aan := 0.0
var _plaatje_over := 0.0               ## s: zo lang blijft het nog
var _straks := {}                      ## letter -> s: die gaat zo ook aan
var _thee := {}                        ## letter -> hoe ver zijn glas er al is, 0 tot 1
var _thee_waar := {}                   ## en waar het staat
var _t := 0.0
var _tik := 0
var _nr := 0                           ## de hoeveelste keer het bord iets zegt: wat er nog liep houdt dan op
var _bezig := false
var _buiten := false                   ## het verhaal laat het bord voorlezen: dan doen tikken niets
var _zei := false
var _klinkt := ""                      ## deze opname loopt
var _laatst := ["", -1]                ## waar het laatst op getikt is ...
var _sinds := INF                      ## ... en hoe lang dat geleden is
var _vast := -1.0
var _lagen := {}

func _init() -> void:
	name = "bord"
	for naam: String in ["hout", "letters", "hokjes", "plaatje"]:
		_lagen[naam] = Node2D.new()
		_lagen[naam].draw.connect(Callable(self, "_teken_" + naam))
		add_child(_lagen[naam])
	tikbaar = true
	resized.connect(_leg)

func _ready() -> void: Geluid.stem_klaar.connect(_op_klaar)

## Klinkt er nu al iets anders, dan was dit de vorige, die net werd afgebroken (soms met dezelfde naam).
func _op_klaar(id: String) -> void: if id == "ar/" + _klinkt and not Geluid.praat(): _klinkt = ""

func _exit_tree() -> void: stop_voorlezen()

# ------------------------------------------------------------------ wat er staat

func zet(woord_: String, standen := []) -> void: zet_los(Woorden.woord(woord_), Schrift.woord(woord_), standen)

## Hetzelfde met een woord dat niet in woorden.json staat (Schrift.klank), of met andere letters: de streken van het kind zelf (EigenBord.letters).
func zet_los(w: Dictionary, s: Schrift, standen := []) -> void:
	stop_voorlezen()
	stap_in()
	_thee.clear()
	_vak = -1
	woord = w["latijn"]
	_w = w
	_s = s
	_letters.clear()
	_hokjes.clear()
	for i in _w["letters"].size():
		_letters.append(Stuk.new())
		_letters[i].stand = standen[i] if i < standen.size() else "dof"
	for _h: Dictionary in _w["hokjes"]: _hokjes.append(Stuk.new())
	_laatst = ["", -1]
	toon_plaatje("")
	_leg()

## Wisselt met een sprongetje; `meteen` zonder.
func zet_letter(i: int, stand: String, meteen := false) -> void:
	var hing := range(_hokjes.size()).filter(_hangt)
	var erbij: bool = _letters[i].stand == "kaal" and stand == "goud"      # alleen het streepje springt erop
	_letters[i].stand = stand
	_letters[i].over = 0.0 if meteen or erbij or Hoofd.rust else HUP
	_letters[i].streep = STREEP if erbij and not meteen and not Hoofd.rust else 0.0
	for k: int in range(_hokjes.size()).filter(_hangt): if not k in hing and not meteen: _hokjes[k].te_zien = 0.3      # het hokje groeit erbij
	for n: Node2D in _lagen.values(): n.queue_redraw()

func letter_stand(i: int) -> String: return _letters[i].stand
func schrift() -> Schrift: return _s

## Dit vak is aan de beurt: het licht zacht op, zolang het een gat is. -1 = geen.
func licht_vak(i: int) -> void:
	_vak = i
	_lagen["letters"].queue_redraw()

## Een hupje op de plaats, bijvoorbeeld als zijn buur hem een hand geeft.
func hup(i: int) -> void: if not Hoofd.rust: _letters[i].over = HUP

## Een theedrinker: deze letter houdt de volgende niet vast, want in die hand heeft hij een glas thee (Alif, Daal, Raa ...).
func geef_thee(i: int) -> void: if not _thee.has(i): _thee[i] = 1.0 if Hoofd.rust else 0.0

## 1 = vol · 0,5 = licht en klein · 0 = een klein leeg hokje: een tik en het is er weer even. Er hangt pas iets als al zijn letters goud zijn: een slapende letter zegt niets.
func zet_hokje(k: int, sterkte: float) -> void: _hokjes[k].sterkte = sterkte

func _is_goud(ls: Array) -> bool: return ls.all(func(i: int) -> bool: return _letters[i].stand == "goud")

func _hangt(k: int) -> bool: return _is_goud(_w["hokjes"][k]["letters"] if ondertitel == "hokjes" else range(_letters.size()))

## Een plaatje van licht boven het bord, uit beeld/licht; "" = weg. Bij het hele woord komt zijn eigen plaatje vanzelf even.
func toon_plaatje(naam: String, hoe_lang := INF) -> void:
	_plaatje_over = 0.0
	if naam == "" or not Platen.heeft("licht", naam): return
	_plaatje = Platen.plaat("licht", naam)
	_plaatje_over = hoe_lang

func stand() -> Dictionary: return {"woord": woord, "standen": _letters.map(func(q: Stuk) -> String: return q.stand), "praat": _bezig}

# ------------------------------------------------------------------ waar het staat

## De pijl en het woord samen in het midden, zo groot als past; de hokjes eronder.
func _leg() -> void:
	if _s == null or size.x < 100.0: return
	var b := (size / PX).floor()
	var hoog := clampf(roundf(b.y * 0.155), 24.0, 38.0) if ondertitel != "geen" and _w["leesbaar"] else 0.0
	var pijl := clampf(roundf(b.y * 0.044) * 4.0, 24.0, 40.0)
	var binnen := Rect2(Vector2.ZERO, b).grow(-LIJST - 5.0)
	var vak_ := Rect2(binnen.position, binnen.size - Vector2(pijl + 8.0, hoog + 3.0))
	var k := _s.kader()
	_maat = _s.past(vak_.size * 0.9)      # wie oplicht groeit omhoog, en blijft dan nog binnen de lijst
	var rechts := roundf(binnen.get_center().x + (k.size.x * _maat + 8.0 + pijl) * 0.5)
	_nul = Vector2(rechts - pijl - 8.0 - k.end.x * _maat, vak_.get_center().y - k.get_center().y * _maat).round()
	_pijl = Rect2(rechts - pijl, _nul.y - roundf(_maat * 0.22 + pijl * 0.375), pijl, pijl * 0.75)
	_vakken.clear()
	var y := binnen.end.y - hoog
	var grens := binnen.end.x
	if ondertitel == "regel" and hoog > 0.0:
		var b_ := ceilf(_breed(_w["latijn"], hoog, false) + hoog)
		_vakken.append(Rect2(clampf(roundf(_nul.x + k.get_center().x * _maat - b_ * 0.5), binnen.position.x, grens - b_), y, b_, hoog))
	elif ondertitel == "hokjes": for h: Dictionary in _w["hokjes"]:
		var van: float = _nul.x + _s.letters[h["letters"][-1]]["links"] * _maat
		var tot: float = _nul.x + _s.letters[h["letters"][0]]["rechts"] * _maat
		var breed := ceilf(maxf(_breed(h["tekst"], hoog, h["dik"]) + 13.0, hoog + 5.0))
		if h["letters"].size() > 1: breed = maxf(breed, roundf(tot - van - 6.0))          # een lange klank: een breed hokje
		var x := minf(roundf((van + tot - breed) * 0.5), grens - breed)
		_vakken.append(Rect2(x, y, breed, hoog))
		grens = x - LOS
	for n: Node2D in _lagen.values(): n.queue_redraw()

static func _letter(dik: bool) -> Font: return Stijl.LEES_VET if dik else Stijl.LEES

## Hoe breed een tekst in een hokje van `hoog` is, in kunstpixels.
static func _breed(tekst: String, hoog: float, dik: bool) -> float: return _letter(dik).get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, _tekst(hoog)).x / PX

static func _tekst(hoog: float) -> int: return roundi(hoog * PX * 0.74)

## Een letter met zijn lichtjes, in eenheden op dit bord.
func _vlak(i: int) -> Rect2:
	var r := _s.vlak(i)
	return Rect2((_nul + r.position * _maat) * PX, r.size * _maat * PX)

## Midden onder het hele woord: daar staat Stip als het klinkt.
func midden() -> float: return (_nul.x + _s.kader().get_center().x * _maat) * PX

## Waar letter i staat, op het scherm.
func vak(i: int) -> Rect2: return get_global_transform() * _vlak(i)

## Waar zijn lichtjes horen, op het scherm.
func lichtje_plek(i: int) -> Array[Vector2]:
	var uit: Array[Vector2] = []
	for p in _s.lichtjes(i, _maat): uit.append(get_global_transform() * ((_nul + p) * PX))
	return uit

func _wijs(x: float) -> void: wijst.emit((get_global_transform() * Vector2(x, 0.0)).x)
## Licht er nu een letter op? Dan staat Stip daaronder.
func wijst_aan() -> bool: return _letters.any(func(q: Stuk) -> bool: return q.doel > 0.0)

# ------------------------------------------------------------------ oplichten

func wijs_niets() -> void:
	for q: Stuk in _letters + _hokjes + [_pijl_stuk]: q.doel = 0.0
	_straks.clear()
	if _plaatje_over != INF: _plaatje_over = minf(_plaatje_over, BLIJFT)
	if _zei: zegt.emit("")
	_zei = false

## Een letter licht op, met het hokje waar hij bij hoort. -1 = de pijl.
func wijs_letter(i: int, met_hokje := true) -> void:
	if i < 0: return wijs_pijl()
	wijs_niets()
	_licht(i)
	if met_hokje: for k in _hokjes.size(): if i in _w["hokjes"][k]["letters"]: _hokjes[k].doel = 1.0

## Een stukje licht op. Bij een lange klank komt de tweede letter erbij terwijl de klank doorloopt.
func wijs_stuk(k: int) -> void:
	wijs_niets()
	_hokjes[k].doel = 1.0
	var ls: Array = _w["hokjes"][k]["letters"]
	for n in ls.size():
		if n == 0 or Hoofd.rust: _licht(ls[n])
		else: _straks[ls[n]] = NA * n

## Hier begin je.
func wijs_pijl() -> void:
	wijs_niets()
	_pijl_stuk.doel = 1.0
	_wijs(_pijl.get_center().x * PX)

func _licht(i: int) -> void:
	_letters[i].doel = 1.0
	_wijs(_vlak(i).get_center().x)

# ------------------------------------------------------------------ voorlezen

## Leest voor, met geluid en licht. false = afgebroken.
func lees_voor(rondes: PackedStringArray = ["namen", "stukjes", "woord"]) -> bool: return await _lees(rondes, true)

func stop_voorlezen() -> void:
	if not _bezig: return
	_nr += 1
	Geluid.zwijg()
	_af(_nr)

## Letter i stapt uit het woord en blijft staan in de vorm die hij heeft als hij alleen is: zo schrijft het kind hem.
func stap_uit(i: int) -> void:
	_uit = i
	_zet_los()

func stap_in() -> void:
	_uit = -1
	_zet_los()

func _zet_los() -> void:
	_stapt = _uit >= 0
	if _stapt: _los = _uit

## De letters lichten zonder geluid een voor een op, met hun hokje, `s` lang per letter: tijd om het zelf te lezen. Klinkt er iets of tikt het kind, dan houdt het op.
func wijs_rij(s: float) -> void:
	var nr := _nr
	for i in _letters.size():
		wijs_letter(i)
		if not await _wacht(s, nr): return
	wijs_niets()

## Een voor een lichten de hokjes op, zonder geluid: hieronder staat hoe je het zegt.
func wijs_hokjes(s: float) -> void:
	var nr := _nr
	for k in _hokjes.size():
		wijs_niets()
		_hokjes[k].doel = 1.0
		if not await _wacht(s, nr): return
	wijs_niets()

func _begin(buiten: bool) -> int:
	_nr += 1
	_buiten = buiten
	_stapt = false
	wijs_niets()
	if not _bezig: praat.emit(true)
	_bezig = true
	return _nr

func _af(nr: int) -> bool:
	if nr != _nr: return false
	_zet_los()
	wijs_niets()
	_buiten = false
	_bezig = false
	praat.emit(false)
	return true

func _lees(rondes: PackedStringArray, buiten: bool) -> bool:
	if rondes.is_empty() or not _w.get("leesbaar", false): return false
	var nr := _begin(buiten)
	if rondes[0] != "woord":                                 # Stip hupt eerst naar de pijl
		wijs_pijl()
		if not await _wacht(PAUZE, nr): return false
	for ronde in rondes:
		match ronde:
			"namen": for i in _letters.size():               # zonder hokje: een naam is iets anders dan wat je daar zegt
				wijs_letter(i, false)
				_zeg_erbij(str(Woorden.letter(_w["letters"][i]["wie"])["naam"]))
				if not await _klink("naam_" + _w["letters"][i]["wie"], nr): return false
			"stukjes": for k in _hokjes.size():
				wijs_stuk(k)
				_zeg_erbij(str(_w["hokjes"][k]["tekst"]))
				if not await _klink(_w["hokjes"][k]["klank"], nr): return false
			"woord":
				_wijs_alles()
				if _plaatje_over != INF: toon_plaatje(_w["plaatje"], 60.0)
				if not await _klink("woord_" + woord, nr): return false
		wijs_niets()
		if ronde != rondes[-1] and not await _wacht(PAUZE, nr): return false
	return _af(nr)

func _wijs_alles() -> void:
	wijs_niets()
	for q: Stuk in _letters + _hokjes: q.doel = 1.0
	if not Hoofd.rust: for q in _letters: q.over = HUP       # het springt als een geheel: de letters laten elkaar niet los
	_wijs(midden())
	_zeg_erbij(str(_w["latijn"]))

## In de ballon staat wat er nu klinkt.
func _zeg_erbij(latijn: String) -> void:
	_zei = true
	zegt.emit(latijn)

## Laat een opname horen en wacht tot hij uit is. Is hij er niet, dan duurt het ongeveer even lang en licht alles toch om de beurt op. false = er kwam iets tussen.
func _klink(klank: String, nr: int) -> bool:
	if Hoofd.rust: return nr == _nr
	_klinkt = klank
	Geluid.stem("ar/" + klank)
	var over := Geluid.stem_duur() + 1.0
	while _klinkt != "" and over > 0.0:
		await get_tree().process_frame
		if nr != _nr: return false
		over -= get_process_delta_time()
	_klinkt = ""
	return await _wacht(ADEM, nr)

func _wacht(s: float, nr: int) -> bool:
	if not Hoofd.rust: await get_tree().create_timer(s).timeout
	return nr == _nr

# ------------------------------------------------------------------ tikken

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	_vast = -1.0
	if not e.pressed or not tikbaar or _buiten: return
	var hier := _wat_ligt_op(e.position)
	var nog: bool = hier == _laatst and _sinds < NOG_EENS
	_laatst = hier if not nog else ["", -1]
	_sinds = 0.0
	_vast = 0.0
	getikt.emit(hier[0], hier[1])
	_doe(hier[0], hier[1], nog)

## Een vinger is breder dan een letter: alles is minstens 48 bij 48.
func _wat_ligt_op(p: Vector2) -> Array:
	if _ruim(Rect2(_pijl.position * PX, _pijl.size * PX)).has_point(p): return ["pijl", -1]
	if ondertitel == "hokjes": for k in _vakken.size():
		var r := _ruim(Rect2(_vakken[k].position * PX, _vakken[k].size * PX))
		if _hangt(k) and p.y > _vakken[k].position.y * PX and p.x >= r.position.x and p.x <= r.end.x: return ["hokje", k]
	var uit := -1
	for i in _letters.size():
		if _letters[i].stand != "weg" and _ruim(_vlak(i)).has_point(p) and (uit < 0 or absf(p.x - _vlak(i).get_center().x) < absf(p.x - _vlak(uit).get_center().x)): uit = i
	return ["letter", uit] if uit >= 0 else ["woord", -1]

static func _ruim(r: Rect2) -> Rect2:
	var m := r.size.max(Vector2(48, 48))
	return Rect2(r.get_center() - m * 0.5, m)

func _doe(soort: String, nr: int, nog: bool) -> void:
	var ls: Array = range(_letters.size())
	if soort == "letter": ls = [nr]
	elif soort == "hokje":
		ls = _w["hokjes"][nr]["letters"]
		_hokjes[nr].over = EVEN
	if not _is_goud(ls): _laat_brommen(ls)
	elif ls.size() == 1: _zeg_letter(ls[0], nog and soort == "letter")
	elif soort == "hokje": _zeg_stuk(nr)
	else: _lees(["woord"] if nog else ["namen", "stukjes", "woord"], false)

## Een letter zonder zijn lichtje weet niet wie hij is.
func _laat_brommen(ls: Array) -> void:
	ls = ls.filter(func(i: int) -> bool: return _letters[i].stand == "dof")
	for i: int in ls: _letters[i].brom = 0.9
	if not ls.is_empty(): Geluid.speel("brom", -6.0)

## Zijn naam, en dan wat hij hier zegt, met zijn teken. Met `los` stapt hij daarna even uit het woord, in de vorm die hij heeft als hij alleen is.
func _zeg_letter(i: int, los: bool) -> void:
	var nr := _begin(false)
	if los:
		_los = i
		_stapt = true
		_wijs(size.x * 0.5)
	else: wijs_letter(i, false)
	_zeg_erbij(str(Woorden.letter(_w["letters"][i]["wie"])["naam"]))
	if not await _klink("naam_" + _w["letters"][i]["wie"], nr): return
	if los:
		if not await _wacht(1.0, nr): return
	elif _w["leesbaar"]:
		wijs_letter(i)
		_zeg_erbij(_zegt_hier(i))
		if not await _klink(_w["letters"][i]["zegt"], nr): return
	_af(nr)

## Wat letter i op zijn plek zegt, in gewone letters, bij de opname die daar klinkt: "ba" met zijn a-streepje, "b" zonder, en "aa" voor Alif.
func _zegt_hier(i: int) -> String: return Schrift.zegt_hier(_w, i)

## De namen van de letters boven een breed hokje, en dan wat ze samen zeggen.
func _zeg_stuk(k: int) -> void:
	var nr := _begin(false)
	for i: int in _w["hokjes"][k]["letters"]:
		wijs_letter(i, false)
		_zeg_erbij(str(Woorden.letter(_w["letters"][i]["wie"])["naam"]))
		if not await _klink("naam_" + _w["letters"][i]["wie"], nr): return
	wijs_stuk(k)
	_zeg_erbij(str(_w["hokjes"][k]["tekst"]))
	if await _klink(_w["hokjes"][k]["klank"], nr): _af(nr)

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	if _s == null or not is_visible_in_tree(): return
	_sinds = 0.0 if _bezig else _sinds + delta
	if _vast >= 0.0:
		_vast += delta
		if _vast > VAST:
			_vast = -1.0
			if _laatst[0] == "letter": _doe("letter", _laatst[1], true)
			_laatst = ["", -1]
	for i: int in _straks.keys():
		_straks[i] -= delta
		if _straks[i] <= 0.0:
			_straks.erase(i)
			_licht(i)
	var vaart := INF if Hoofd.rust else delta                # in de rust is alles meteen waar het heen gaat
	var snel := 1.0 - exp(-vaart * 14.0)
	var licht := 1.0 if _is_goud(range(_letters.size())) else 0.0
	var beweegt := _stapt or _los_ver > 0.0 or _plaatje_aan > 0.0 or _aan != licht
	for q: Stuk in _letters + _hokjes + [_pijl_stuk]:
		beweegt = beweegt or absf(q.aan - q.doel) > 0.01 or q.over > 0.0 or q.streep > 0.0 or q.brom > 0.0 or absf(q.te_zien - q.sterkte) > 0.01
		q.aan = lerpf(q.aan, q.doel, snel)
		q.te_zien = lerpf(q.te_zien, 1.0 if q.over > 0.0 else q.sterkte, snel)
		q.over = maxf(0.0, q.over - delta)
		q.streep = maxf(0.0, q.streep - delta)
		q.brom = maxf(0.0, q.brom - delta)
	_plaatje_over -= delta
	for i: int in _thee: if _thee[i] < 1.0:
		_thee[i] = minf(1.0, _thee[i] + delta * 4.0)
		beweegt = true
	_aan = move_toward(_aan, licht, vaart * 1.5)
	_los_ver = move_toward(_los_ver, 1.0 if _stapt else 0.0, vaart * 3.5)
	_plaatje_aan = move_toward(_plaatje_aan, 1.0 if _plaatje_over > 0.0 else 0.0, vaart * 3.0)
	if not Hoofd.rust: _t += delta
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if get_global_transform().get_scale().x < 0.95 else CanvasItem.TEXTURE_FILTER_NEAREST      # verkleind boven het tekenvlak
	if beweegt or int(_t * 15.0) != _tik: for naam: String in ["letters", "hokjes", "plaatje"]: _lagen[naam].queue_redraw()
	_tik = int(_t * 15.0)

# ------------------------------------------------------------------ tekenen

func _teken_hout() -> void:
	var n: Node2D = _lagen["hout"]
	var b := (size / PX).floor()
	var stuk := func(r: Rect2, kleur: String, hoek := 0) -> void: PixelVak._vorm(n.get_canvas_item(), Rect2(r.position * PX, r.size * PX), HOUT[kleur], hoek)
	stuk.call(Rect2(Vector2(1, 3), b - Vector2(2, 0)), "schaduw", 4)
	stuk.call(Rect2(Vector2.ZERO, b), "om", 4)
	stuk.call(Rect2(Vector2.ZERO, b).grow(-1.0), "lijst_donker", 3)
	stuk.call(Rect2(Vector2(1, 1), b - Vector2(3, 3)), "lijst_licht", 3)
	stuk.call(Rect2(Vector2(2, 2), b - Vector2(4, 4)), "lijst", 2)
	var in_ := Rect2(Vector2.ZERO, b).grow(-LIJST)
	stuk.call(in_, "om", 1)
	in_ = in_.grow(-1.0)
	var lot := RandomNumberGenerator.new()
	lot.seed = 5
	var planken := maxi(2, roundi(in_.size.y / 48.0))
	for i in planken:
		var y0 := roundf(in_.position.y + in_.size.y * i / planken)
		var y1 := roundf(in_.position.y + in_.size.y * (i + 1) / planken)
		stuk.call(Rect2(in_.position.x, y0, in_.size.x, y1 - y0), "vlak")
		for k in int((y1 - y0) / 6.0):                   # nerven: streepjes, nooit een kwast of een spijker. Een stip is hier een letter
			var lang := roundf(lot.randf_range(10.0, in_.size.x * 0.28))
			stuk.call(Rect2(roundf(in_.position.x + lot.randf() * (in_.size.x - lang)), y0 + 3.0 + k * 6.0 + lot.randi_range(0, 2), lang, 1), "nerf_licht" if lot.randf() < 0.3 else "nerf")
		stuk.call(Rect2(in_.position.x, y0, in_.size.x, 1), "nerf_licht" if i > 0 else "naad")
		if i < planken - 1: stuk.call(Rect2(in_.position.x, y1 - 1.0, in_.size.x, 1), "naad")
	for hoek: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:      # beslag op de hoeken
		for d: Array in [[Vector2(16, 6), "beslag_donker"], [Vector2(6, 16), "beslag_donker"], [Vector2(14, 4), "beslag"], [Vector2(4, 14), "beslag"]]:
			var rand := 2.0 if d[1] == "beslag_donker" else 3.0
			stuk.call(Rect2(Vector2(rand, rand) + hoek * (b - d[0] - Vector2(rand, rand) * 2.0), d[0]), d[1])

func _teken_letters() -> void:
	if _s == null: return
	var n: Node2D = _lagen["letters"]
	var fel := 0.0                                           ## hoe hard er iets oplicht: de rest wordt dan wat stiller
	for q in _letters: fel = maxf(fel, q.aan)
	var gaten := range(_letters.size()).filter(func(i: int) -> bool: return _letters[i].stand == "gat")
	var staat := range(_letters.size()).filter(func(i: int) -> bool: return _letters[i].stand in ["dof", "goud", "kaal"])
	staat.sort_custom(func(a: int, b: int) -> bool: return _letters[a].aan < _letters[b].aan)      # wat oplicht ligt boven
	for i: int in gaten: for deel: String in ["rand", "vul"]: _teken_letter(n, i, "gat", deel, Color.WHITE)
	if _vak >= 0 and _letters[_vak].stand in ["weg", "kaal"]: _teken_plek(n, _vak)
	for i: int in gaten + staat:
		var gloed := maxf(_letters[i].aan, _aan * (0.2 + 0.04 * sin(_t * 1.3)) * (1.0 - fel))
		if i == _vak and _letters[i].stand == "gat": gloed = 0.75 if Hoofd.rust else 0.62 + 0.3 * sin(_t * 3.6)
		if gloed > 0.02: _teken_letter(n, i, "gloed" if _letters[i].stand == "goud" else "gloed_kaal", "vul", Color(1, 1, 1, gloed))
	for deel: String in ["rand", "vul"]: for i: int in staat:
		var kleur := Color.WHITE.lerp(STIL["dof" if _letters[i].stand == "dof" else "goud"], fel * (1.0 - _letters[i].aan))
		_teken_letter(n, i, _stijl(i), deel, kleur)
		if _letters[i].streep > 0.0: _teken_letter(n, i, "streepje", deel, kleur)
	for i: int in staat: if _letters[i].stand != "dof":
		var voet := _zet_neer(n, i)
		for p in _s.lichtjes(i, _maat): Schrift.teken_lichtje(n, p.floor() - voet, _s.straal_lichtje(_maat), _t + i * 1.3)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	for i: int in _thee: _teken_thee(n, i)
	_teken_pijl(n)
	if _los_ver > 0.0: _teken_los(n)

func _stijl(i: int) -> String: return "kaal" if _letters[i].streep > 0.0 else _letters[i].stand

## Het vak is aan de beurt, maar zijn vorm zeggen we niet: er gloeit alleen een plek. Mist er alleen nog een a-streepje, dan gloeit het daar.
func _teken_plek(n: Node2D, i: int) -> void:
	var v := _vlak(i).grow(6.0)
	if _letters[i].stand == "kaal":
		var s := _s.vlak_streepje(i)
		v = Rect2((_nul + s.position * _maat) * PX, s.size * _maat * PX).grow(4.0)
	var a := 0.5 if Hoofd.rust else 0.42 + 0.22 * sin(_t * 3.6)
	n.draw_set_transform(Vector2.ZERO)
	n.draw_texture_rect(TekenLicht.gloed(), v.grow(maxf(v.size.x, v.size.y) * 0.3), false, Color(1.0, 0.9, 0.6, a))

func _teken_letter(n: Node2D, i: int, stijl: String, deel: String, kleur: Color) -> void:
	var p := _s.plaat(i, _maat, stijl)
	var voet := _zet_neer(n, i)
	if stijl == "streepje":                                  # het valt van boven op zijn plek, en veert na
		var x := 1.0 - _letters[i].streep / STREEP
		voet.y += roundf(26.0 * (1.0 - minf(1.0, x * 2.0)) ** 2 + 5.0 * absf(sin(maxf(0.0, x - 0.5) * TAU)) * (1.0 - x))
		kleur.a = minf(1.0, x * 5.0)
	n.draw_texture(p[deel], p["plek"] - voet, kleur)

## De letter die uit het woord stapt: groot, in de vorm die hij heeft als hij alleen is. De rest verdwijnt zolang in het hout.
func _teken_los(n: Node2D) -> void:
	var ver := smoothstep(0.0, 1.0, _los_ver)
	var binnen := Rect2(Vector2.ZERO, (size / PX).floor()).grow(-LIJST - 1.0)
	n.draw_rect(binnen, Color(HOUT["vlak"], 0.9 * ver))
	var los := Schrift.letter(_w["letters"][_los]["wie"])
	var maat := los.past(binnen.size * 0.72)
	var midden := los.kader().get_center() * maat
	var plek := (_vlak(_los).get_center() / PX).lerp(binnen.get_center(), ver).round()
	n.draw_set_transform(plek * PX, 0.0, Vector2.ONE * lerpf(0.5, 1.0, ver) * PX)
	for laag: Array in [["gloed", "vul"], ["goud", "rand"], ["goud", "vul"]]:
		var p := los.plaat(0, maat, laag[0])
		n.draw_texture(p[laag[1]], p["plek"] - midden, Color(1, 1, 1, ver if laag[0] == "gloed" else minf(1.0, ver * 3.0)))
	if ver > 0.3: for p in los.lichtjes(0, maat): Schrift.teken_lichtje(n, (p - midden).floor(), int(Schrift.LICHTJE * maat), _t)

## Zet de tekening klaar voor letter i: waar hij staat, en hoe groot. Hij groeit vanuit de schrijfregel. Geeft het punt dat daar op nul ligt.
func _zet_neer(n: Node2D, i: int) -> Vector2:
	var q := _letters[i]
	var voet := Vector2(roundf(_s.vlak(i).get_center().x * _maat), 0.0)
	var x := 1.0 - minf(1.0, q.over / HUP)
	var hoog := _springt_zo_hoog(i)
	var s := 1.0 + (GROEI - 1.0) * q.aan + 0.22 * hoog * sin(x * PI) * (1.0 - x)
	var op := -9.0 * hoog * absf(sin(x * TAU)) * (1.0 - x)
	if q.brom > 0.0: op += [-1.0, 1.0][_tik % 2] * minf(1.5, q.brom * 3.0)
	elif q.stand == "dof" and not Hoofd.rust and int(_t / BEURT) % _letters.size() == i and fmod(_t, BEURT) < 0.5: op += [0.0, 1.0][_tik % 2]
	n.draw_set_transform((_nul + voet + Vector2(0.0, op)).round() * PX, 0.0, Vector2(s, s) * PX)
	return voet

## 1 = een gewone sprong; minder als er boven hem geen plaats is.
func _springt_zo_hoog(_i: int) -> float: return 1.0

func _teken_pijl(n: Node2D) -> void:
	var duw := 0.0 if Hoofd.rust else roundf(maxf(0.0, sin(_t * 5.0)) * 3.0 * _pijl_stuk.aan)      # hij duwt de kant op die je gaat
	for laag: ImageTexture in _pijl_plaat(int(_pijl.size.x)): n.draw_texture(laag, _pijl.position - Vector2(2.0 + duw, 2.0))

## Links naast de kop van de letter: daar houdt hij niemand vast. Staat daar iets van zijn buur (de Taa van toet), dan houdt hij zijn glas wat hoger. In kunstpixels.
func _thee_plek(i: int) -> Vector2:
	var k := [i, _maat, woord]
	if not _thee_waar.has(k): _thee_waar[k] = _hoger_als_het_moet(i, _naast_de_kop(i) - _nul, Vector2(GLAS[0].length(), GLAS.size()))
	return _nul + _thee_waar[k]

const HOOGST := 34                     ## zoveel kunstpixels mag dat zijn
func _hoger_als_het_moet(i: int, p: Vector2, maat: Vector2) -> Vector2:
	var dichtbij: Array[Rect2] = []
	for k in _letters.size():
		if k == i: continue
		for s in _s.strepen(k, _maat) + _s.strepen(k, _maat, "tekens"): if s.end.x > p.x - 2.0 and s.position.x < p.x + maat.x + 2.0: dichtbij.append(Rect2(s))
		for q in _s.lichtjes(k, _maat): dichtbij.append(Rect2(q, Vector2.ZERO).grow(_s.straal_lichtje(_maat) + 2.0))
	for op in range(0, HOOGST + 1, 2):
		var hier := Rect2(p - Vector2(0.0, op), maat).grow(1.0)
		if not dichtbij.any(func(s: Rect2) -> bool: return hier.intersects(s)): return p - Vector2(0.0, op)
	return p

func _naast_de_kop(i: int) -> Vector2:
	var x := _s.vlak(i).position.x * _maat
	if _w["letters"][i]["wie"] != "alif":                    # Raa heeft zijn kop rechts, en zijn staart loopt onder het glas door
		var kop := _s.vlak(i).position.y * _maat + _maat * 0.12
		x = INF
		for r in _s.strepen(i, _maat): if r.position.y < kop: x = minf(x, r.position.x)
	return (_nul + Vector2(x - 15.0, _s.vlak(i).position.y * _maat - 1.0)).round()

## Een glas thee.
const GLAS := ["...o....o....", "....o....o...", "...o....o....", "ggggggggggggg", "g...........g", "gtltttttttttg", "gtltttttttttg", ".gtlttttttTg.", ".gtlttttttTg.", ".gttttttttTg.", "..gtltttTTg..", "..gttttTTTg..", "...gTTTTTg...", "...ggggggg...", ".sssssssssss.", "..SSSSSSSSS.."]
const THEE := {"o": Color(1, 1, 1, 0.6), "g": Color("fff6df"), "l": Color("f6bd72"), "t": Color("dd8429"), "T": Color("b4611c"), "s": Color("f0cf7c"), "S": Color("a87a2e")}
func _teken_thee(n: Node2D, i: int) -> void: _teken_glas(n, GLAS, _thee_plek(i), _thee[i])

func _teken_glas(n: Node2D, glas: Array, hier: Vector2, er: float) -> void:
	var op := roundf((1.0 - smoothstep(0.0, 1.0, er)) * 12.0)
	for y in glas.size(): for x in glas[y].length():
		var k: String = glas[y][x]
		if k == "." or k == "o" and (_tik / 5 + y) % 2 == 0: continue
		n.draw_rect(Rect2(hier + Vector2(x, y - op), Vector2.ONE), Color(THEE[k], THEE[k].a * er))

static var _pijlen := {}
## De groene pijl, zo breed (een viervoud): [de rand, de vulling].
static func _pijl_plaat(breed: int) -> Array:
	if not _pijlen.has(breed):
		var vorm: Array[Rect2i] = []
		var half := breed * 3 / 8
		for y in range(-half, half + 1): vorm.append(Rect2i(absi(y), y + half, (breed if absi(y) <= breed / 7 else half + 3) - absi(y), 1))
		_pijlen[breed] = Schrift.relief(vorm, Rect2i(-2, -2, breed + 4, 2 * half + 5), GROEN).map(func(b: Image) -> ImageTexture: return ImageTexture.create_from_image(b))
	return _pijlen[breed]

func _teken_hokjes() -> void:
	var n: Node2D = _lagen["hokjes"]
	n.modulate.a = 1.0 - _los_ver
	if ondertitel == "regel":
		var aan := 1.0                                       # de regel licht pas op als het hele woord klinkt
		for q in _letters: aan = minf(aan, q.aan)
		if _hangt(0): for k in _vakken.size(): _teken_hokje(n, k, _w["latijn"], false, 1.0, aan)
	elif ondertitel == "hokjes": for k in _vakken.size(): if _hangt(k): _teken_hokje(n, k, _w["hokjes"][k]["tekst"], _w["hokjes"][k]["dik"], _hokjes[k].te_zien, _hokjes[k].aan)

## Hoe groot een hokje is: licht en klein of vol, en groter als het oplicht.
static func _hokje_maat(sterkte: float, aan: float) -> float: return lerpf(0.76, 1.0, clampf((sterkte - 0.5) * 2.0, 0.0, 1.0)) * (1.0 + 0.16 * aan)

## Waar hokje k dan staat, in kunstpixels op dit bord. Naar zijn buurman toe groeit het niet: anders wordt het bij het hele woord een balk, en zie je de stukjes niet meer die je
## moet lezen.
func hokje_vlak(k: int, sterkte: float, aan: float) -> Rect2:
	var r := _vakken[k]
	var ruim := INF
	for buur: int in [k - 1, k + 1]: if buur >= 0 and buur < _vakken.size(): ruim = minf(ruim, _vakken[mini(k, buur)].position.x - _vakken[maxi(k, buur)].end.x - LOS)
	var b := r.size * _hokje_maat(sterkte, aan)
	b.x = minf(b.x, r.size.x + maxf(0.0, ruim))
	b = (b * 0.5).round() * 2.0
	return Rect2((r.get_center() - b * 0.5).round(), b)

## Zo groot kan de tekst in een hokje blijven staan: licht en klein, vol, en allebei als het oplicht. Alleen op die maten worden de letters echt getekend: voor elke maat die de
## motor nog niet kent maakt hij een nieuw vel, dat kost op een telefoon vier MB, en het beeld hapert ervan.
const MATEN: Array[float] = [0.76, 0.76 * 1.16, 1.0, 1.16]

func _teken_hokje(n: Node2D, k: int, tekst: String, dik: bool, sterkte: float, aan: float) -> void:
	var r := _vakken[k]
	var c := r.get_center()
	if sterkte < 0.25:                                       # een klein leeg hokje: hier hoort een klank, en die weet je al. Geen rondje of streepje: die zijn hier van de letters
		for s: Array in [[Vector2(16, 10), KLANK, 3], [Vector2(12, 6), Stijl.PAPIER.lerp(KLANK, aan), 2]]:
			PixelVak._vorm(n.get_canvas_item(), Rect2((c - s[0] * 0.5).round() * PX, s[0] * PX), s[1], s[2])
		return
	var licht := clampf((sterkte - 0.5) * 2.0, 0.0, 1.0)     # 0 = licht en klein, 1 = vol
	var maat := _hokje_maat(sterkte, aan)
	var hier := hokje_vlak(k, sterkte, aan)
	var vak_ := Rect2(hier.position * PX, hier.size * PX)
	var kleur := KLANK.lerp(Stijl.PAPIER, 0.45 * (1.0 - licht) * (1.0 - aan))
	PixelVak._vorm(n.get_canvas_item(), vak_, kleur, 4)
	PixelVak._vorm(n.get_canvas_item(), vak_.grow(-2.0 * PX), Stijl.PAPIER.lerp(KLANK, aan), 3)
	var f := _letter(dik)
	var vast: float = MATEN.reduce(func(a: float, v: float) -> float: return v if absf(v - maat) < absf(a - maat) else a)
	var groot := roundi(_tekst(r.size.y) * vast)
	var laag := (f.get_ascent(groot) - f.get_descent(groot)) * 0.5
	var s := maat / vast
	if absf(s - 1.0) < 0.015: n.draw_string(f, Vector2(vak_.position.x, vak_.get_center().y + laag), tekst, HORIZONTAL_ALIGNMENT_CENTER, vak_.size.x, groot, kleur.lerp(Stijl.PAPIER, aan))
	else:                                                    # onderweg van de ene maat naar de andere groeien de letters mee
		n.draw_set_transform(vak_.get_center(), 0.0, Vector2(s, s))
		n.draw_string(f, Vector2(vak_.size.x * -0.5 / s, laag), tekst, HORIZONTAL_ALIGNMENT_CENTER, vak_.size.x / s, groot, kleur.lerp(Stijl.PAPIER, aan))
		n.draw_set_transform(Vector2.ZERO)

func _teken_plaatje() -> void:
	if _plaatje_aan <= 0.0 or _plaatje == null: return
	var n: Node2D = _lagen["plaatje"]
	var maat := _plaatje.maat()
	var plaats := (get_global_transform().origin.y - Hoofd.randen[1]) / maxf(get_global_transform().get_scale().y, 0.01) - 4.0      # wat er boven het bord vrij is
	var s := (1.0 if maat.y * PX <= plaats else 0.75 if maat.y * PX * 0.75 <= plaats else 0.5) * lerpf(0.6, 1.0, smoothstep(0.0, 1.0, _plaatje_aan))
	var zweef := 0.0 if Hoofd.rust else roundf(sin(_t * 1.6) * 2.0)
	n.draw_set_transform(Vector2(size.x * 0.5, -4.0 + zweef * PX), 0.0, Vector2(s, s) * PX)
	n.draw_texture(_plaatje.tex, Vector2(-roundf(maat.x * 0.5), -maat.y), Color(1, 1, 1, _plaatje_aan))
