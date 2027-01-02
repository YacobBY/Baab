# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bord
extends Control
## Een houten bord met een Arabisch woord, van dichtbij. Rechts wijst de groene pijl waar je begint; onder elk stukje hangt een hokje met hoe je het zegt.
##   var b := Bord.new()
##   add_child(b); b.position = ..; b.size = Vector2(336, 216)
##   b.zet("baab", ["dof", "dof", "dof"])      per letter: dof (zonder lichtje) · goud (met lichtje) · kaal (goud, nog zonder zijn a-streepje) · gat (hier komt een letter) · weg
##   await tekenvlak.spring(b.vak(0)); b.zet_letter(0, "goud")
##   b.licht_vak(1)                             dit vak is aan de beurt: het licht op, tot licht_vak(-1)
##   b.open_gat(0)   b.pak_vast()               letter 0 en de letter erna staan even uit elkaar, en letter 0 steekt zijn arm uit; dan pakken ze elkaar vast (kern/regie/handen.gd)
##   await b.lees_voor()                        eerst de namen van de letters, dan de stukjes, dan het woord
## Een tik handelt het bord zelf af (ONTWERP.md, hoofdstuk 7). Alles ligt op kunstpixels; alleen de tekst in de hokjes niet.
## Twee woorden op een bord (verhaal 3) is gewoon een bord: b.zet("man_anta", [...]). De hokjes hangen alleen onder het woord dat aan de beurt is, want onder allebei passen ze niet:
##   b.zet_welk(1)                              het tweede is aan de beurt. Wie een letter of een hokje aanwijst doet dat vanzelf
##   await b.lees_voor(["namen", "stukjes"], 1) alleen het tweede      await b.lees_voor(["woord"])   eerst het ene, dan het andere, en dan samen
##   b.wijs_woord(0)                            dat hele woord licht op

signal wijst(x: float)                 ## hier (op het scherm) hoort Stip nu onder te staan
signal praat(ja: bool)                 ## het bord zegt iets: dan is het oor dicht
signal zegt(latijn: String)            ## wat er nu klinkt, in gewone letters: een naam, een stukje of het hele woord. Voor in de ballon van Stip. "" = het is weer uit
signal vast()                          ## twee letters die uit elkaar stonden houden elkaar nu vast
signal getikt(soort: String, nr: int)  ## "letter", "hokje", "pijl" of "woord" (ernaast); het bord doet er zelf al iets mee

const KLANK := Color("1b6c8c")         ## deze kleur betekent overal in het spel: zo zeg je het
const PX := PixelVak.PX
const HOUT := {"om": Color("4d3428"), "lijst": Color("8a5a35"), "lijst_licht": Color("b07c4c"), "lijst_donker": Color("6b4227"), "vlak": Color("a8713f"),
	"naad": Color("83532e"), "nerf": Color("9b663a"), "nerf_licht": Color("b37b47"), "beslag": Color("d8b45e"), "beslag_donker": Color("8a6424"), "schaduw": Color(0.18, 0.12, 0.2, 0.28)}
const GROEN := {"rand": Color("23492b"), "licht": Color("a5d694"), "vol": Color("5a9a55"), "diep": Color("437c43")}      ## vol = de groene pijl van het tekenvlak
const LIJST := 6                       ## dikte van de lijst, in kunstpixels
const STIL := {"goud": Color(0.82, 0.7, 0.75), "dof": Color(0.84, 0.82, 0.86)}      ## zoveel stiller worden de letters ernaast
const GROEI := 1.1                     ## een letter die oplicht is zoveel groter
const GROEI_TEKEN := 1.4               ## en zijn klinkerteken in zijn eentje: dat is klein, dus wat meer
const HUP := 0.45                      ## s: zo lang springt een letter die er net staat
const STREEP := 0.5                    ## s: en zo lang doet zijn klinkerteken erover
const BLAUW_S := 1.6                   ## s: zo lang gloeit een klinkerteken dat net landde ...
const BLAUW := Color("8fe0ff")         ## ... in het blauw van de hokjes, maar dan van licht. Een lichtje is rond en geel, en komt van de toren
const REK_S := 0.5                     ## s: zo lang rekt een kort hokje uit als de letter erbij komt die lang maakt
const BEURT := 1.5                     ## s: slapende letters brommen zacht, om de beurt, van de eerste naar de laatste
const PAUZE := 0.35                    ## s tussen twee rondes ...
const ADEM := 0.12                     ## ... en tussen twee letters
const NA := 0.32                       ## s: bij een lange klank gaat de tweede letter zoveel later aan
const NOG_EENS := 6.0                  ## s: zo lang nadat het uitgesproken is telt dezelfde tik als "nog eens"
const VAST := 0.6                      ## s: zo lang vasthouden is ook "nog eens"
const EVEN := 4.0                      ## s: zo lang is een hokje na een tik weer te lezen
const GAT := 0.3                       ## zo ver staan twee letters uit elkaar voor ze elkaar een hand geven, in delen van hun breedte ...
const GAT_MINST := 54.0                ## ... maar minstens zoveel eenheden: er moeten drie puntjes tussen passen, en een vinger
const GAT_S := 0.3                     ## s: zo lang gaan ze uit elkaar, en weer naar elkaar toe
const ARM := 0.26                      ## zo ver reikt de arm in dat gat
const SCHUD_S := 0.7                   ## s: zo lang schudt een letter zijn kop die links geen hand geeft
const LOS := 5.0                       ## kunstpixels: zo ver blijven twee hokjes van elkaar, ook als ze allebei oplichten en groeien
const BLIJFT := 1.6                    ## s: zo lang staat het plaatje er nog na het woord
const HALF: Array[String] = ["grotezon"]      ## zo groot dat ze half achter het bord blijft: ze komt erachter op, en alleen haar bovenste helft is te zien
const KRAP := 9.0                      ## kunstpixels: zoveel ruimer dan zijn tekst is een hokje als er weinig plaats is

## Hoe een letter of een hokje er nu bij staat.
class Stuk:
	var stand := ""
	var aan := 0.0                     ## hoe hard het oplicht, 0 tot 1 ...
	var doel := 0.0                    ## ... en waar dat heen gaat
	var over := 0.0                    ## s: zo lang springt (letter) of blijft (hokje) het nog
	var streep := 0.0                  ## s: zo lang springt zijn klinkerteken nog ...
	var blauw := 0.0                   ## ... en zo lang gloeit het nog
	var rek := 0.0                     ## s: zo lang rekt dit hokje nog uit
	var deel := ""                     ## alleen dit deel van de letter klinkt nu: "romp" of "teken". "" = de hele letter
	var teken := 0.0                   ## hoe hard zijn klinkerteken in zijn eentje oplicht, 0 tot 1
	var vaag := 0.0                    ## hoe ver hij op de achtergrond is, 0 tot 1: het gaat nu niet over hem
	var brom := 0.0                    ## s
	var schud := 0.0                   ## s: hij schudt zijn kop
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

## Hangen de hokjes er? Uit: er wordt nog iets uitgelegd, en pas als het klinkt mag je ook zien hoe je het zegt.
var toon_hokjes := true:
	set(w):
		if w and not toon_hokjes: for q in _hokjes: q.te_zien = 0.3
		toon_hokjes = w
		_lagen["hokjes"].queue_redraw()
## Een bord zonder hokjes: het kind leest het Arabisch zelf (de torendeur van verhaal 7). Vraagt het om hulp, met een tik of door stil te blijven, dan leest het bord voor, en hangen ze er weer.
func zonder_hokjes() -> void:
	toon_hokjes = false
	_tot_hulp = true
var _tot_hulp := false
func _hokjes_terug() -> void:
	if _tot_hulp: toon_hokjes = true
	_tot_hulp = false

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
var _welk := 0                         ## en van twee woorden op een bord dit
var _uit := -1                         ## deze letter blijft buiten het woord staan tot stap_in(): het kind schrijft hem zo na
var _los := 0                          ## deze letter stapt even uit het woord ...
var _stapt := false
var _los_ver := 0.0                    ## ... en is zo ver, 0 tot 1
var _aan := 0.0                        ## het hele woord is goud: dan geeft het bord licht
var _plaatje: Platen.Plaat
var _plaatje_half := false
var plaatje_keer := 1.0                ## zo groot staat het plaatje van licht er: "zomaar een" is elke keer een andere (de tweede deur, kern/regie/kopstaart.gd)
var plaatje_n := 1                     ## en zo vaak, naast elkaar
var plaatje_tint := Color.WHITE
var geen_plaatje := false             ## dit bord hangt er zelf geen plaatje boven: wat er gebeurt staat op het bordje eronder (de vierde deur, kern/regie/doe.gd)
var eigen_plaatje := Callable()        ## f(op: Node2D, hoog: float, t: float): tekent zelf wat er boven het bord hangt, in kunstpixels, met het midden van de onderkant op (0, 0) (de derde deur, ui/waarbeeld.gd)
var _plaatje_aan := 0.0
var _plaatje_over := 0.0               ## s: zo lang blijft het nog
var _straks := {}                      ## letter -> s: die gaat zo ook aan
var _open := -1                        ## na deze letter is nu een gat, en hij steekt zijn arm uit ...
var _gat := 0.0                        ## ... zoveel kunstpixels breed ...
var _gat_doel := 0.0
var _gat_vol := 1.0
var _wuif := 0.0                       ## s: ... en zo lang zwaait zijn arm nog wat harder
var _veeg := Vector2.INF               ## daar was de vinger het laatst, op dit bord
var _alleen: Array = []                ## het gaat nu alleen over deze letters; leeg = over allemaal
var _kort := {}                        ## hokje -> true: dat blijft nog even kort, ook al staat de letter erbij die lang maakt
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
	_vak = -1
	_welk = 0
	_open = -1
	_gat = 0.0
	_gat_doel = 0.0
	_alleen = []
	_kort.clear()
	woord = Woorden.id(w)
	_hokjes_terug()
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
	var kort := range(_hokjes.size()).filter(_is_kort)
	var erbij: bool = _letters[i].stand == "kaal" and stand == "goud"      # alleen het streepje springt erop
	_letters[i].stand = stand
	_letters[i].over = 0.0 if meteen or erbij or Hoofd.rust else HUP
	_letters[i].streep = STREEP if erbij and not meteen and not Hoofd.rust else 0.0
	_letters[i].blauw = BLAUW_S if erbij and not meteen and not Hoofd.rust else 0.0
	for k: int in range(_hokjes.size()).filter(_hangt): if not k in hing and not meteen:
		if k in kort and not Hoofd.rust: _hokjes[k].rek = REK_S
		else: _hokjes[k].te_zien = 0.3                       # het hokje groeit erbij
	for k: int in range(_hokjes.size()).filter(_is_kort): if not k in kort and not meteen: _hokjes[k].te_zien = 0.3
	for n: Node2D in _lagen.values(): n.queue_redraw()

## Het klinkerteken van letter i kwam aangevlogen (kern/regie/tekenkomst.gd): het ligt er al, veert alleen nog na, en de letter hupt mee.
func zet_teken(i: int) -> void:
	zet_letter(i, "goud")
	if Hoofd.rust: return
	_letters[i].streep = STREEP * 0.5
	hup(i)

func letter_stand(i: int) -> String: return _letters[i].stand
func schrift() -> Schrift: return _s

## Dit vak is aan de beurt: het licht zacht op, zolang het een gat is. -1 = geen.
func licht_vak(i: int) -> void:
	_vak = i
	_lagen["letters"].queue_redraw()

## Een hupje op de plaats, bijvoorbeeld als zijn buur hem een hand geeft.
func hup(i: int) -> void: if not Hoofd.rust: _letters[i].over = HUP

# --- een hand geven (kern/regie/handen.gd) ---

## Geeft letter i de letter erna een hand? De zes die links niemand vasthouden (ا د ذ ر ز و) niet.
func geeft_hand(i: int) -> bool: return i >= 0 and i + 1 < _letters.size() and str(_w["letters"][i]["vorm"]) in ["begin", "midden"]

## Letter i en de letter erna schuiven uit elkaar, en letter i steekt zijn arm uit. De groene pijl maakt zolang plaats.
func open_gat(i: int, meteen := false) -> void:
	if not geeft_hand(i): return
	_open = i
	_gat = 0.0
	_gat_doel = roundf(maxf(GAT_MINST / _px(), _s.vlak(i).size.x * _maat * GAT) - minf(0.0, _vrij()))      # hebben ze ronde einden, dan lagen ze een stukje over elkaar
	_gat_vol = _gat_doel
	if meteen or Hoofd.rust: _gat = _gat_doel
	for n: Node2D in _lagen.values(): n.queue_redraw()

## En weer naar elkaar toe. Zodra ze elkaar raken houden ze elkaar vast, en wippen ze samen op.
func pak_vast() -> void:
	if _open < 0: return
	_gat_doel = 0.0
	if Hoofd.rust: _houdt_vast()

func _houdt_vast() -> void:
	var i := _open
	_open = -1
	_gat = 0.0
	_gat_doel = 0.0
	for k: int in [i, i + 1]: hup(k)
	for n: Node2D in _lagen.values(): n.queue_redraw()
	vast.emit()

## Welke letter nu zijn arm uitsteekt; -1 = niemand.
func open() -> int: return _open
## Zijn arm zwaait even harder: hier!
func wuif() -> void: _wuif = 0.8
## Deze letter geeft de volgende geen hand: hij schudt zijn kop.
func schud(i: int) -> void: if not Hoofd.rust: _letters[i].schud = SCHUD_S

func _px() -> float: return PX
## Zoveel van het gat gaat naar rechts; de rest naar links.
func _naar_rechts() -> float: return 0.6
func _schuif(i: int) -> float: return 0.0 if _open < 0 else roundf(_gat * _naar_rechts()) if i <= _open else roundf(_gat * _naar_rechts()) - _gat
## Waar letter i zijn arm heeft: het punt helemaal links, en hoe dik hij daar is. In kunstpixels, vanaf het begin van het woord.
func _arm(i: int) -> Rect2:
	var links := INF
	for q in _s.strepen(i, _maat): links = minf(links, q.position.x)
	var hier := links + maxf(2.0, _maat * 0.045)             # niet op zijn puntje: dat is misschien rond
	var uit := Rect2()
	for q in _s.strepen(i, _maat): if q.position.x <= hier and q.end.x > hier: uit = Rect2(q) if not uit.has_area() else uit.merge(Rect2(q))
	return Rect2(links + _schuif(i), uit.position.y, 1.0, uit.size.y)
## Zoveel kunstpixels hout is er nu tussen die twee.
func _vrij() -> float:
	var a := _arm(_open)
	var rechts := -INF
	for q in _s.strepen(_open + 1, _maat): if q.end.y > a.position.y and q.position.y < a.end.y: rechts = maxf(rechts, q.end.x)
	return a.position.x - rechts - _schuif(_open + 1)
## Zo ver reikt hij: eerst een stukje in het gat, en als ze elkaar pakken tot de ander.
func _reikt() -> float: return maxf(0.0, _vrij()) * (lerpf(1.0, ARM, _gat / maxf(1.0, _gat_vol)) if _gat_doel <= 0.0 else ARM)

## Drie plekken in het gat, van rechts naar links, op het scherm: van de hand van de ene letter naar de andere.
func gat_punten() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	if _open < 0: return uit
	var a := _arm(_open)
	var van := a.position.x - _reikt()
	var tot := a.position.x - _vrij()
	for k in 3: uit.append(_op_scherm(Vector2(lerpf(van, tot, (k + 0.8) / 3.5), a.get_center().y)))
	return uit

## Het hele gat, van letter tot letter, op het scherm; zo hoog als die twee letters.
func gat_vlak() -> Rect2:
	var a := _arm(_open)
	var hoog := _s.vlak(_open).merge(_s.vlak(_open + 1))
	var lo := _op_scherm(Vector2(a.position.x - maxf(1.0, _vrij()), hoog.position.y * _maat))
	return Rect2(lo, _op_scherm(Vector2(a.position.x, hoog.end.y * _maat)) - lo)

func _op_scherm(p: Vector2) -> Vector2: return _lagen["letters"].get_global_transform() * ((_nul + p) * PX)

## Veegt een vinger van `van` naar `naar` (op het scherm) over de plek tussen een letter en zijn buur, en geeft die links geen hand? Dan die letter, en anders -1.
func geen_hand_onder(van: Vector2, naar: Vector2) -> int:
	for i in _letters.size() - 1:
		if geeft_hand(i) or not _letters[i].stand in ["goud", "kaal"] or not _letters[i + 1].stand in ["goud", "kaal"]: continue
		var hoog := _s.vlak(i).merge(_s.vlak(i + 1))
		var x := (_s.vlak(i).position.x + _s.vlak(i + 1).end.x) * 0.5 * _maat + _schuif(i)
		var m := _op_scherm(Vector2(x, hoog.position.y * _maat))
		var y := (van.y + naar.y) * 0.5
		if minf(van.x, naar.x) <= m.x and maxf(van.x, naar.x) >= m.x and y > m.y - 20.0 and y < _op_scherm(Vector2(x, hoog.end.y * _maat)).y + 20.0: return i
	return -1

## 1 = vol · 0,5 = licht en klein · 0 = een klein leeg hokje: een tik en het is er weer even. Er hangt pas iets als al zijn letters goud zijn: een slapende letter zegt niets.
func zet_hokje(k: int, sterkte: float) -> void: _hokjes[k].sterkte = sterkte

func _is_goud(ls: Array) -> bool: return ls.all(func(i: int) -> bool: return _letters[i].stand == "goud")

func _hangt(k: int) -> bool: return _is_goud(_w["hokjes"][k]["letters"] if ondertitel == "hokjes" else range(_letters.size())) and (ondertitel != "hokjes" or _van_welk(_w["hokjes"][k]["letters"][0]) == _welk)

## De woorden die er staan: [{"woord", "letters", "hokjes"}, ...]. Bijna altijd is dat er een.
func woorden() -> Array: return _w.get("woorden", [{"woord": woord, "letters": range(_letters.size()), "hokjes": range(_hokjes.size())}])

## Bij het hoeveelste woord hoort letter i?
func _van_welk(i: int) -> int:
	if _w.has("woorden"): for n: int in _w["woorden"].size(): if i in _w["woorden"][n]["letters"]: return n
	return 0

func zet_welk(n: int) -> void:
	if n == _welk: return
	_welk = n
	if ondertitel == "hokjes": for k: int in _w["woorden"][n]["hokjes"]: _hokjes[k].te_zien = 0.3      # ze groeien erbij
	_lagen["hokjes"].queue_redraw()

## Van een lang stukje ("baa") staat de eerste letter er al, met zijn teken, en de letter die hem lang maakt nog niet. Dan is het zolang een kort stukje, met een klein hokje: "ba". Komt die
## letter erbij, dan rekt het hokje uit.
func _is_kort(k: int) -> bool:
	var ls: Array = _w["hokjes"][k]["letters"]
	return ondertitel == "hokjes" and ls.size() > 1 and _letters[ls[0]].stand == "goud" and (_kort.has(k) or not _is_goud(ls))

## Hokje k blijft kort, of wordt het weer; onwaar = nu rekt het uit. Zo hoor en zie je kort en lang vlak na elkaar.
func houd_kort(k: int, ja := true) -> void:
	if ja: _kort[k] = true
	elif _kort.erase(k) and not _is_kort(k) and not Hoofd.rust: _hokjes[k].rek = REK_S
	_lagen["hokjes"].queue_redraw()

func _tekst_nu(k: int) -> String: return _zegt_hier(_w["hokjes"][k]["letters"][0]) if _is_kort(k) else str(_w["hokjes"][k]["tekst"])

## Een plaatje van licht boven het bord, uit beeld/licht; "" = weg. Bij het hele woord komt zijn eigen plaatje vanzelf even.
func toon_plaatje(naam: String, hoe_lang := INF) -> void:
	_plaatje_over = 0.0
	if naam == "" or geen_plaatje or not Platen.heeft("licht", naam): return
	_plaatje = Platen.plaat("licht", naam)
	_plaatje_half = naam in HALF or plaatje_keer > 1.5          # een heel grote steekt achter het bord uit, zoals de zon
	_plaatje_over = hoe_lang

func stand() -> Dictionary: return {"woord": woord, "standen": _letters.map(func(q: Stuk) -> String: return q.stand), "praat": _bezig}

# ------------------------------------------------------------------ waar het staat

## Zo breed is de groene pijl. Een bord zonder pijl (Naambordje) geeft hier -PIJL_LOS: dan staat het woord zelf in het midden.
const PIJL_LOS := 8.0
func _pijl_breed(b: Vector2) -> float: return clampf(roundf(b.y * 0.044) * 4.0, 24.0, 40.0)

## De pijl en het woord samen in het midden, zo groot als past; de hokjes eronder.
func _leg() -> void:
	if _s == null or size.x < 100.0: return
	var b := (size / PX).floor()
	var hoog := clampf(roundf(b.y * 0.155), 24.0, 38.0) if ondertitel != "geen" and _w["leesbaar"] else 0.0
	var pijl := _pijl_breed(b)
	var binnen := Rect2(Vector2.ZERO, b).grow(-LIJST - 5.0)
	var vak_ := Rect2(binnen.position, binnen.size - Vector2(pijl + PIJL_LOS, hoog + 3.0))
	if _w.has("woorden") and _w["woorden"].size() >= 3: _s = Schrift.grootst(_w, vak_.size * 0.9)      # een zin van drie woorden: op twee regels als de letters dan groter kunnen
	var k := _s.kader()
	_maat = _s.past(vak_.size * 0.9)      # wie oplicht groeit omhoog, en blijft dan nog binnen de lijst
	var rechts := roundf(binnen.get_center().x + (k.size.x * _maat + PIJL_LOS + pijl) * 0.5)
	_nul = Vector2(rechts - pijl - PIJL_LOS - k.end.x * _maat, vak_.get_center().y - k.get_center().y * _maat).round()
	_pijl = Rect2(rechts - pijl, _nul.y - roundf(_maat * 0.22 + pijl * 0.375), pijl, pijl * 0.75)
	_vakken.clear()
	var y := binnen.end.y - hoog
	var grens := binnen.end.x
	if ondertitel == "regel" and hoog > 0.0:
		var laag := hoog                                     # een hele zin (de zesde deur) is op een smal bord te breed: dan staat de regel er kleiner
		var b_ := ceilf(_breed(_w["latijn"], laag, false) + laag)
		while b_ > binnen.size.x and laag > 16.0:
			laag -= 1.0
			b_ = ceilf(_breed(_w["latijn"], laag, false) + laag)
		_vakken.append(Rect2(clampf(roundf(_nul.x + k.get_center().x * _maat - b_ * 0.5), binnen.position.x, grens - b_), y + hoog - laag, b_, laag))
	elif ondertitel == "hokjes": for q: Dictionary in woorden():
		var rij: Array[Rect2] = []
		var hokjes_: Array = q["hokjes"].map(func(k: int) -> Dictionary: return _w["hokjes"][k])
		grens = binnen.end.x                                 # die van het andere woord hangen er dan niet
		for h: Dictionary in hokjes_:
			var van: float = _nul.x + _s.letters[h["letters"][-1]]["links"] * _maat
			var tot: float = _nul.x + _s.letters[h["letters"][0]]["rechts"] * _maat
			var tekst_ := _breed(h["tekst"], hoog, h["dik"])
			var breed := ceilf(maxf(maxf(tekst_ + 13.0, tekst_ * MATEN[-1] + 5.0), hoog + 5.0))      # ook als het oplicht past de tekst erin: thoe
			if h["letters"].size() > 1: breed = maxf(breed, roundf(tot - van - 6.0))          # een lange klank: een breed hokje
			var x := minf(roundf((van + tot - breed) * 0.5), grens - breed)
			rij.append(Rect2(x, y, breed, hoog))
			grens = x - LOS
		if _w.has("woorden") or not rij.is_empty() and rij[-1].position.x < binnen.position.x: rij = _krap(hokjes_, y, hoog, binnen)      # een lang woord (al-bajtoe) op een smal bord: dan hangen ze dichter op elkaar
		_vakken.append_array(rij)
	for n: Node2D in _lagen.values(): n.queue_redraw()

## Hokjes onder smalle letters die dicht op elkaar staan (twee woorden op een bord): zo smal als hun tekst, en elk zo dicht mogelijk bij het midden van zijn letters. Zitten ze elkaar in de
## weg, dan schuiven ze samen op, allemaal evenveel.
func _krap(hokjes_: Array, y: float, hoog: float, binnen: Rect2) -> Array[Rect2]:
	var groepen: Array = []                                  # van links naar rechts: [waar de eerste hoort te beginnen, hoeveel het er zijn, hoe breed ze samen zijn]
	var maten: Array = hokjes_.map(func(h: Dictionary) -> float: return ceilf(maxf(_breed(h["tekst"], hoog, h["dik"]) + KRAP, _breed(h["tekst"], hoog, h["dik"]) * MATEN[-1] + 5.5)))      # ook als het oplicht past de tekst erin
	for k in range(hokjes_.size() - 1, -1, -1):
		var ls: Array = hokjes_[k]["letters"]
		var midden_ := _nul.x + (float(_s.letters[ls[-1]]["links"]) + float(_s.letters[ls[0]]["rechts"])) * 0.5 * _maat
		groepen.append([midden_ - maten[k] * 0.5, 1, maten[k] + LOS])
		while groepen.size() > 1 and groepen[-2][0] + groepen[-2][2] > groepen[-1][0]:      # deze raakt de vorige: dan horen ze bij elkaar
			var b: Array = groepen.pop_back()
			var a: Array = groepen[-1]
			a[0] = (a[0] * a[1] + (b[0] - a[2]) * b[1]) / (a[1] + b[1])
			a[1] += b[1]
			a[2] += b[2]
	var uit: Array[Rect2] = []
	var k := hokjes_.size() - 1
	var tot := binnen.end.x + LOS
	for g in range(groepen.size() - 1, -1, -1):              # en niemand hangt naast het bord
		groepen[g][0] = minf(groepen[g][0], tot - groepen[g][2])
		tot = groepen[g][0]
	var van_ := binnen.position.x
	for g: Array in groepen:
		var x := roundf(maxf(g[0], van_))
		van_ = x + g[2]
		for n in int(g[1]):
			uit.push_front(Rect2(x, y, maten[k], hoog))
			x += maten[k] + LOS
			k -= 1
	return uit

## Waar hokje k nu hangt, als het stilhangt: onder al zijn letters, of zolang het kort is onder de eerste.
func _vak_nu(k: int) -> Rect2:
	var r := _vakken[k]
	var kort := _is_kort(k)
	if not kort and _hokjes[k].rek <= 0.0: return r
	var i: int = _w["hokjes"][k]["letters"][0]
	var breed := minf(r.size.x, ceilf(maxf(_breed(_zegt_hier(i), r.size.y, _w["hokjes"][k]["dik"]) + 13.0, r.size.y + 5.0)))
	var midden_: float = _nul.x + (_s.letters[i]["links"] + _s.letters[i]["rechts"]) * 0.5 * _maat + _schuif(i)
	var klein := Rect2(clampf(roundf(midden_ - breed * 0.5), r.position.x, r.end.x - breed), r.position.y, breed, r.size.y)
	var ver := 0.0 if kort else smoothstep(0.0, 1.0, 1.0 - _hokjes[k].rek / REK_S)
	return Rect2(klein.position.lerp(r.position, ver).round(), klein.size.lerp(r.size, ver).round())

static func _letter(dik: bool) -> Font: return Stijl.LEES_VET if dik else Stijl.LEES

## Hoe breed een tekst in een hokje van `hoog` is, in kunstpixels.
static func _breed(tekst: String, hoog: float, dik: bool) -> float: return _letter(dik).get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, _tekst(hoog)).x / PX

static func _tekst(hoog: float) -> int: return roundi(hoog * PX * 0.74)

## Een letter met zijn lichtjes, in eenheden op dit bord.
func _vlak(i: int) -> Rect2:
	var r := _s.vlak(i)
	return Rect2((_nul + r.position * _maat + Vector2(_schuif(i), 0.0)) * PX, r.size * _maat * PX)

## Midden onder het hele woord: daar staat Stip als het klinkt.
func midden() -> float: return (_nul.x + _s.kader().get_center().x * _maat) * PX

## Waar letter i staat, op het scherm.
func vak(i: int) -> Rect2: return get_global_transform() * _vlak(i)

## Waar zijn lichtjes horen, op het scherm.
func lichtje_plek(i: int) -> Array[Vector2]:
	var uit: Array[Vector2] = []
	for p in _s.lichtjes(i, _maat): uit.append(get_global_transform() * ((_nul + p + Vector2(_schuif(i), 0.0)) * PX))
	return uit

## Waar het klinkerteken van letter i hoort, op het scherm: het midden ervan. `s`: dezelfde letter met een ander teken (het a-streepje, op een leitje dat op het i-streepje wacht).
func plek_van_teken(i: int, s: Schrift = _s) -> Vector2: return get_global_transform() * _op_het_bord((_s.nul(i) - s.nul(i) + s.vlak_streepje(i).get_center()) * _maat + Vector2(_schuif(i), 0.0))

## Van kunstpixels vanaf het begin van het woord naar eenheden op dit bord.
func _op_het_bord(p: Vector2) -> Vector2: return (_nul + p) * PX

func _wijs(x: float) -> void: wijst.emit((get_global_transform() * Vector2(x, 0.0)).x)
## Licht er nu een letter op? Dan staat Stip daaronder.
func wijst_aan() -> bool: return _letters.any(func(q: Stuk) -> bool: return q.doel > 0.0)

# ------------------------------------------------------------------ oplichten

func wijs_niets() -> void:
	for q: Stuk in _letters + _hokjes + [_pijl_stuk]: q.doel = 0.0
	for q in _letters: q.deel = ""
	_straks.clear()
	if _plaatje_over != INF: _plaatje_over = minf(_plaatje_over, BLIJFT)
	if _zei: zegt.emit("")
	_zei = false

## Een letter licht op, met het hokje waar hij bij hoort. -1 = de pijl.
func wijs_letter(i: int, met_hokje := true) -> void:
	if i < 0: return wijs_pijl()
	wijs_niets()
	zet_welk(_van_welk(i))
	_licht(i)
	if met_hokje: for k in _hokjes.size(): if i in _w["hokjes"][k]["letters"]: _hokjes[k].doel = 1.0

## Een stukje licht op. Bij een lange klank komt de tweede letter erbij terwijl de klank doorloopt.
func wijs_stuk(k: int) -> void:
	wijs_niets()
	_hokjes[k].doel = 1.0
	var ls: Array = _w["hokjes"][k]["letters"]
	zet_welk(_van_welk(ls[0]))
	for n in ls.size():
		if n == 0 or Hoofd.rust: _licht(ls[n])
		else: _straks[ls[n]] = NA * n

## Hier begin je.
func wijs_pijl() -> void:
	wijs_niets()
	_pijl_stuk.doel = 1.0
	_wijs(_pijl.get_center().x * PX)

## Alleen wat er nu klinkt licht op: "romp" = de letter zonder zijn klinkerteken ("b"), "teken" = alleen dat teken ("a"), "alles" = samen, met zijn hokje ("ba").
func licht_deel(i: int, deel: String) -> void:
	if deel == "alles": return wijs_letter(i)
	wijs_niets()
	_letters[i].deel = deel
	if deel == "romp": _licht(i)

## Het gaat nu alleen over deze letters: de andere, en de pijl, gaan naar de achtergrond. Leeg = alles is er weer.
func alleen(ls: Array) -> void: _alleen = ls

func _licht(i: int) -> void:
	_letters[i].doel = 1.0
	_wijs(_vlak(i).get_center().x)

# ------------------------------------------------------------------ voorlezen

## Leest voor, met geluid en licht. false = afgebroken. Staan er twee woorden: `welk` = alleen dat, en anders allebei.
func lees_voor(rondes: PackedStringArray = ["namen", "stukjes", "woord"], welk := -1) -> bool: return await _lees(rondes, true, welk)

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
		zet_welk(_van_welk(_w["hokjes"][k]["letters"][0]))
		_hokjes[k].doel = 1.0
		if not await _wacht(s, nr): return
	wijs_niets()

func _begin(buiten: bool) -> int:
	_nr += 1
	_hokjes_terug()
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

func _lees(rondes: PackedStringArray, buiten: bool, welk := -1) -> bool:
	if rondes.is_empty() or not _w.get("leesbaar", false): return false
	var nr := _begin(buiten)
	var ls: Array = range(_letters.size()) if welk < 0 else woorden()[welk]["letters"]
	var ks: Array = range(_hokjes.size()) if welk < 0 else woorden()[welk]["hokjes"]
	if rondes[0] != "woord":                                 # Stip hupt eerst naar de pijl
		wijs_pijl()
		if not await _wacht(PAUZE, nr): return false
	for ronde in rondes:
		match ronde:
			"namen": for i: int in ls:                       # zonder hokje: een naam is iets anders dan wat je daar zegt
				wijs_letter(i, false)
				_zeg_erbij(str(Woorden.letter(_w["letters"][i]["wie"])["naam"]))
				if not await _klink("naam_" + _w["letters"][i]["wie"], nr, SLAAPT_DB if _w["letters"][i]["wie"] in Schrijver.STIL else 0.0): return false
				if _w["letters"][i]["wie"] in Schrijver.STIL:      # de opgerolde Taa slaapt: zijn naam klinkt zacht, en dan snurkt hij even
					Geluid.speel("marboeta_snurkt")
					if not await _wacht(0.7, nr): return false
			"stukjes": for k: int in ks:
				wijs_stuk(k)
				_zeg_erbij(str(_w["hokjes"][k]["tekst"]))
				if not await _klink(_w["hokjes"][k]["klank"], nr): return false
			"woord":
				if _w.has("woorden"): for n in _w["woorden"].size():      # eerst los, en dan samen
					if welk >= 0 and n != welk: continue
					wijs_woord(n)
					if not await _klink("woord_" + str(_w["woorden"][n]["woord"]), nr): return false
					if welk < 0 and not await _wacht(PAUZE, nr): return false
				if welk >= 0 and _w.has("woorden"): continue
				_wijs_alles()
				if _plaatje_over != INF: toon_plaatje(str(_w.get("plaatje", "")), 60.0)
				if not await _klink("woord_" + woord, nr): return false
		wijs_niets()
		if ronde != rondes[-1] and not await _wacht(PAUZE, nr): return false
	return _af(nr)

## Een van de twee woorden licht op, met zijn hokjes; Stip staat eronder.
func wijs_woord(n: int) -> void:
	wijs_niets()
	zet_welk(n)
	var q: Dictionary = woorden()[n]
	var om := _vlak(q["letters"][0])
	for i: int in q["letters"]:
		_letters[i].doel = 1.0
		if not Hoofd.rust: _letters[i].over = HUP
		om = om.merge(_vlak(i))
	for k: int in q["hokjes"]: _hokjes[k].doel = 1.0
	_wijs(om.get_center().x)
	_zeg_erbij(_met_vraag(Woorden.woord(q["woord"])))

## Dit woord las het kind al: het blijft aan. Nu is het volgende aan de beurt, en Stip hupt over het gat.
func gelezen(n: int) -> void:
	wijs_niets()
	for i: int in woorden()[n]["letters"]:
		_letters[i].doel = 1.0
		if not Hoofd.rust: _letters[i].over = HUP
	zet_welk(n + 1)
	_wijs(_vlak(woorden()[n + 1]["letters"][0]).get_center().x)

## Wat er in de ballon staat: bij een vraag met een vraagteken erachter.
static func _met_vraag(w: Dictionary) -> String: return str(w["latijn"]) + ("?" if "?" in str(w["nl"]) else "")

func _wijs_alles() -> void:
	wijs_niets()
	for q: Stuk in _letters + _hokjes: q.doel = 1.0
	if not Hoofd.rust: for q in _letters: q.over = HUP       # het springt als een geheel: de letters laten elkaar niet los
	_wijs(midden())
	_zeg_erbij(_met_vraag(_w))

## In de ballon staat wat er nu klinkt.
func _zeg_erbij(latijn: String) -> void:
	_zei = true
	zegt.emit(latijn)

## Laat een opname horen en wacht tot hij uit is. Is hij er niet, dan duurt het ongeveer even lang en licht alles toch om de beurt op. false = er kwam iets tussen.
const SLAAPT_DB := -8.0
func _klink(klank: String, nr: int, db := 0.0) -> bool:
	if Hoofd.rust: return nr == _nr
	klank = Woorden.naam_van(klank)
	_klinkt = klank
	Geluid.stem("ar/" + klank, db)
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
	if _veeg != Vector2.INF and tikbaar and (e is InputEventScreenDrag or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT) and e.device != InputEvent.DEVICE_ID_EMULATION:
		var g := get_global_transform()
		var i := geen_hand_onder(g * _veeg, g * e.position)
		if i >= 0 and _letters[i].schud <= 0.0: schud(i)
		_veeg = e.position
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	_vast = -1.0
	_veeg = e.position if e.pressed else Vector2.INF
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
		if _is_kort(k) and _ruim(Rect2(_vak_nu(k).position * PX, _vak_nu(k).size * PX)).has_point(p) and p.y > _vakken[k].position.y * PX: return ["letter", _w["hokjes"][k]["letters"][0]]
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
	if _open >= 0:
		_wuif = maxf(0.0, _wuif - delta)
		_gat = move_toward(_gat, _gat_doel, delta * _gat_vol / GAT_S)
		if _gat <= 0.0 and _gat_doel <= 0.0: _houdt_vast()
	var beweegt := _open >= 0 or _stapt or _los_ver > 0.0 or _plaatje_aan > 0.0 or _aan != licht or eigen_plaatje.is_valid()
	for q: Stuk in _letters + _hokjes + [_pijl_stuk]:
		beweegt = beweegt or absf(q.aan - q.doel) > 0.01 or q.over > 0.0 or q.streep > 0.0 or q.brom > 0.0 or q.schud > 0.0 or absf(q.te_zien - q.sterkte) > 0.01
		q.aan = lerpf(q.aan, q.doel, snel)
		q.te_zien = lerpf(q.te_zien, 1.0 if q.over > 0.0 else q.sterkte, snel)
		q.over = maxf(0.0, q.over - delta)
		q.streep = maxf(0.0, q.streep - delta)
		q.brom = maxf(0.0, q.brom - delta)
		q.schud = maxf(0.0, q.schud - delta)
	_plaatje_over -= delta
	for q: Stuk in _letters + _hokjes: if q.blauw > 0.0 or q.rek > 0.0:
		q.blauw = maxf(0.0, q.blauw - delta)
		q.rek = maxf(0.0, q.rek - delta)
		beweegt = true
	for i in _letters.size() + 1:                            # de pijl gaat als laatste mee
		var q := _letters[i] if i < _letters.size() else _pijl_stuk
		var weg := 1.0 if not _alleen.is_empty() and not i in _alleen else 0.0
		var op := 1.0 if q.deel == "teken" else 0.0
		beweegt = beweegt or absf(q.vaag - weg) > 0.01 or absf(q.teken - op) > 0.01
		q.vaag = lerpf(q.vaag, weg, 1.0 - exp(-vaart * 5.0))
		q.teken = lerpf(q.teken, op, snel)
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
		if gloed > 0.02 and _mag_gloeien(): _teken_letter(n, i, "gloed" if _letters[i].stand == "goud" and _letters[i].deel == "" else "gloed_kaal", "vul", Color(1, 1, 1, gloed))
	for i: int in staat: if _letters[i].blauw > 0.0 or _letters[i].teken > 0.02: _teken_blauw(n, i)
	for deel: String in ["rand", "vul"]: for i: int in staat:
		if i == _open and _gat > 0.5: _teken_arm(n, i, deel)
		var q := _letters[i]
		var stil: Color = STIL["dof" if q.stand == "dof" else "goud"]
		var kleur := Color.WHITE.lerp(stil, maxf(fel * (1.0 - q.aan), q.teken))
		kleur.a = 1.0 - 0.72 * q.vaag
		_teken_letter(n, i, _stijl(i), deel, kleur)
		if _teken_apart(i): _teken_letter(n, i, "streepje", deel, Color.WHITE.lerp(stil, fel if q.deel == "romp" else 0.0))
	for i: int in staat: if _letters[i].stand != "dof":
		var voet := _zet_neer(n, i)
		for p in _s.lichtjes(i, _maat): Schrift.teken_lichtje(n, p.floor() - voet, _s.straal_lichtje(_maat), _t + i * 1.3)
	if _open >= 0 and _gat > 0.5: _teken_ronde_arm(n)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	_teken_pijl(n)
	if _los_ver > 0.0: _teken_los(n)

func _stijl(i: int) -> String: return "kaal" if _teken_apart(i) else _letters[i].stand
## Springt zijn klinkerteken nog, of licht maar een van de twee op? Dan worden ze los van elkaar getekend.
func _teken_apart(i: int) -> bool: return _letters[i].streep > 0.0 or _letters[i].stand == "goud" and (_letters[i].deel != "" or _letters[i].teken > 0.02) and _s.nul_streepje(i) != Vector2.INF

func _zwaai(dik: float) -> float: return 0.0 if Hoofd.rust or _gat_doel <= 0.0 else dik * (0.3 + 0.5 * minf(1.0, _wuif * 2.0))
## De arm die letter i uitsteekt: het streepje naar de volgende letter, zo dik als het in de letter is, met een ronde hand eraan. Hij wiebelt.
func _teken_arm(n: Node2D, i: int, deel: String) -> void:
	var voet := _zet_neer(n, i)
	var a := _arm(i)
	var h := a.size.y
	var verf: Dictionary = Schrift.STIJL[_letters[i].stand if _letters[i].stand == "dof" else "goud"]
	var lang := roundi(_reikt())
	var zwaai := _zwaai(h)
	for x in range(-2, lang + 1):
		var d := maxf(0.0, float(x) / maxf(1.0, lang))
		var bij_het_eind := maxf(0.0, x - lang + h * 0.5) / (h * 0.5)
		var hoog := h * sqrt(maxf(0.08, 1.0 - bij_het_eind * bij_het_eind))
		var p := Vector2(a.position.x - _schuif(i) - x, roundf(a.get_center().y + sin(_t * 8.0) * zwaai * d * d - hoog * 0.5)) - voet
		if deel == "rand": n.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3.0 if x == lang else 2.0, roundf(hoog) + 2.0)), verf["rand"])
		else:
			n.draw_rect(Rect2(p, Vector2(1, roundf(hoog))), verf["vol"])
			n.draw_rect(Rect2(p, Vector2(1, 1)), verf["licht"])
			n.draw_rect(Rect2(p + Vector2(0, roundf(hoog) - 1.0), Vector2(1, 1)), verf["diep"])

func _teken_ronde_arm(_n: Node2D) -> void: pass
func _mag_gloeien() -> bool: return true
func _groei_teken() -> float: return GROEI_TEKEN

## Het vak is aan de beurt, maar zijn vorm zeggen we niet: er gloeit alleen een plek. Mist er alleen nog een a-streepje, dan gloeit het daar.
func _teken_plek(n: Node2D, i: int) -> void:
	var v := _vlak(i).grow(6.0)
	if _letters[i].stand == "kaal":
		var s := _s.vlak_streepje(i)
		v = Rect2((_nul + s.position * _maat + Vector2(_schuif(i), 0.0)) * PX, s.size * _maat * PX).grow(4.0)
	var a := 0.5 if Hoofd.rust else 0.42 + 0.22 * sin(_t * 3.6)
	n.draw_set_transform(Vector2.ZERO)
	n.draw_texture_rect(TekenLicht.gloed(), v.grow(maxf(v.size.x, v.size.y) * 0.3), false, Color(1.0, 0.9, 0.6, a))

## Een klinkerteken dat net landde: aan deze kleur zie je dat het over de klank gaat.
func _teken_blauw(n: Node2D, i: int) -> void:
	if _s.nul_streepje(i) == Vector2.INF: return
	var s := _s.vlak_streepje(i)
	var v := Rect2((_nul + s.position * _maat + Vector2(_schuif(i), 0.0)) * PX, s.size * _maat * PX)
	n.draw_set_transform(Vector2.ZERO)
	n.draw_texture_rect(TekenLicht.gloed(), v.grow(maxf(v.size.x, v.size.y) * 0.45), false, Color(BLAUW, maxf(smoothstep(0.0, 0.6, _letters[i].blauw), _letters[i].teken)))

func _teken_letter(n: Node2D, i: int, stijl: String, deel: String, kleur: Color) -> void:
	var p := _s.plaat(i, _maat, stijl)
	var voet := _zet_neer(n, i)
	if stijl == "streepje":                                  # het valt van boven op zijn plek, en veert na. Het i-streepje komt van onderen
		var x := 1.0 - _letters[i].streep / STREEP
		voet.y += roundf(26.0 * (1.0 - minf(1.0, x * 2.0)) ** 2 + 5.0 * absf(sin(maxf(0.0, x - 0.5) * TAU)) * (1.0 - x)) * (-1.0 if Schrift.klinker(_w, i) == "istreepje" else 1.0)
		kleur.a = minf(1.0, x * 5.0)
		if _letters[i].teken > 0.02:                         # het groeit om zijn eigen midden: dit is het, en niet de letter eronder
			var m := _s.vlak_streepje(i).get_center() * _maat
			var s := 1.0 + (_groei_teken() - 1.0) * _letters[i].teken
			n.draw_set_transform((_nul + m + Vector2(_schuif(i), 0.0)).round() * PX, 0.0, Vector2(s, s) * PX)
			n.draw_texture(p[deel], (p["plek"] - m).round(), kleur)
			return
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
	elif q.stand == "dof" and _alleen.is_empty() and not Hoofd.rust and int(_t / BEURT) % _letters.size() == i and fmod(_t, BEURT) < 0.5: op += [0.0, 1.0][_tik % 2]
	var opzij := _schuif(i) + (4.0 * sin((SCHUD_S - q.schud) * 28.0) * minf(1.0, q.schud * 3.0) if q.schud > 0.0 else 0.0)
	n.draw_set_transform((_nul + voet + Vector2(opzij, op)).round() * PX, 0.0, Vector2(s, s) * PX)
	return voet

## 1 = een gewone sprong; minder als er boven hem geen plaats is.
func _springt_zo_hoog(_i: int) -> float: return 1.0

func _teken_pijl(n: Node2D) -> void:
	var duw := 0.0 if Hoofd.rust else roundf(maxf(0.0, sin(_t * 5.0)) * 3.0 * _pijl_stuk.aan)      # hij duwt de kant op die je gaat
	for laag: ImageTexture in _pijl_plaat(int(_pijl.size.x)): n.draw_texture(laag, _pijl.position - Vector2(2.0 + duw, 2.0), Color(1, 1, 1, (1.0 - 0.72 * _pijl_stuk.vaag) * (1.0 - _gat / _gat_vol if _open >= 0 else 1.0)))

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
	if not toon_hokjes: return
	var n: Node2D = _lagen["hokjes"]
	n.modulate.a = 1.0 - _los_ver
	if ondertitel == "regel":
		var aan := 1.0                                       # de regel licht pas op als het hele woord klinkt
		for q in _letters: aan = minf(aan, q.aan)
		if _hangt(0): for k in _vakken.size(): _teken_hokje(n, k, _w["latijn"], false, 1.0, aan)
	elif ondertitel == "hokjes": for k in _vakken.size(): if _hangt(k) or _is_kort(k): _teken_hokje(n, k, _tekst_nu(k), _w["hokjes"][k]["dik"], _hokjes[k].te_zien, _hokjes[k].aan)

## Hoe groot een hokje is: licht en klein of vol, en groter als het oplicht.
static func _hokje_maat(sterkte: float, aan: float) -> float: return lerpf(0.76, 1.0, clampf((sterkte - 0.5) * 2.0, 0.0, 1.0)) * (1.0 + 0.16 * aan)

## Waar hokje k dan staat, in kunstpixels op dit bord. Naar zijn buurman toe groeit het niet: anders wordt het bij het hele woord een balk, en zie je de stukjes niet meer die je
## moet lezen.
func hokje_vlak(k: int, sterkte: float, aan: float) -> Rect2:
	var r := _vak_nu(k)
	var ruim := INF
	for buur: int in [k - 1, k + 1]: if buur >= 0 and buur < _vakken.size() and (not _w.has("woorden") or _van_welk(_w["hokjes"][k]["letters"][0]) == _van_welk(_w["hokjes"][buur]["letters"][0])): ruim = minf(ruim, _vakken[mini(k, buur)].position.x - _vakken[maxi(k, buur)].end.x - LOS)
	var b := r.size * _hokje_maat(sterkte, aan)
	b.x = minf(b.x, r.size.x + maxf(0.0, ruim))
	b = (b * 0.5).round() * 2.0
	return Rect2((r.get_center() - b * 0.5).round(), b)

## Zo groot kan de tekst in een hokje blijven staan: licht en klein, vol, en allebei als het oplicht. Alleen op die maten worden de letters echt getekend: voor elke maat die de
## motor nog niet kent maakt hij een nieuw vel, dat kost op een telefoon vier MB, en het beeld hapert ervan.
const MATEN: Array[float] = [0.76, 0.76 * 1.16, 1.0, 1.16]

func _teken_hokje(n: Node2D, k: int, tekst: String, dik: bool, sterkte: float, aan: float) -> void:
	var r := _vak_nu(k)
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
	if eigen_plaatje.is_valid():
		var op: Node2D = _lagen["plaatje"]
		op.draw_set_transform(Vector2(size.x * 0.5, -4.0), 0.0, Vector2(PX, PX))
		eigen_plaatje.call(op, (get_global_transform().origin.y - Hoofd.randen[1]) / maxf(get_global_transform().get_scale().y, 0.01) / PX - 2.0, _t)
		return op.draw_set_transform(Vector2.ZERO)
	if _plaatje_aan <= 0.0 or _plaatje == null: return
	var n: Node2D = _lagen["plaatje"]
	var maat := _plaatje.maat()
	var plaats := (get_global_transform().origin.y - Hoofd.randen[1]) / maxf(get_global_transform().get_scale().y, 0.01) - 4.0      # wat er boven het bord vrij is
	if _plaatje_half:
		var op := clampf(roundf(maat.y * 0.5 * smoothstep(0.0, 1.0, _plaatje_aan) + (0.0 if Hoofd.rust else sin(_t * 1.6) * 1.5)), 0.0, maat.y)
		var keer := 1.5 if maat.y * 0.75 * PX <= plaats else 1.0
		if op < 1.0: return
		n.draw_set_transform(Vector2(size.x * 0.5, 0.0), 0.0, Vector2(keer, keer) * PX)
		return n.draw_texture_rect_region(_plaatje.tex, Rect2(-roundf(maat.x * 0.5), -op, maat.x, op), Rect2(0.0, 0.0, maat.x, op), Color(1, 1, 1, minf(1.0, _plaatje_aan * 2.0)))
	var s := (1.0 if maat.y * PX <= plaats else 0.75 if maat.y * PX * 0.75 <= plaats else 0.5) * lerpf(0.6, 1.0, smoothstep(0.0, 1.0, _plaatje_aan))
	var zweef := 0.0 if Hoofd.rust else roundf(sin(_t * 1.6) * 2.0)
	s *= plaatje_keer
	if maat.y * s * PX > plaats: s = plaats / (maat.y * PX)       # ook een heel grote blijft in beeld
	for k in plaatje_n:
		n.draw_set_transform(Vector2(size.x * 0.5 + (k - (plaatje_n - 1) * 0.5) * maat.x * s * PX * 0.9, -4.0 + zweef * PX * (1.0 if k % 2 == 0 else -1.0)), 0.0, Vector2(s, s) * PX)
		n.draw_texture(_plaatje.tex, Vector2(-roundf(maat.x * 0.5), -maat.y), Color(plaatje_tint, _plaatje_aan))
