# SPDX-License-Identifier: GPL-3.0-or-later
class_name KnikkerVlak
extends TekenVlak
## De knikkerbaan van dichtbij (docs/VERHAAL-4.md, "Zo gaat de knikkerbaan"): een plank van zacht hout. Het is een tekenvlak, maar wat het kind schrijft wordt een goot, en waar het een
## lichtje zet komt een gaatje. Dan rolt er een knikker door, van waar het kind begon naar waar het ophield.
##   var v := KnikkerVlak.new()      add_child(v)      v.size = ..
##   v.vraag("zaaj", "los", "gleuf")      await v.klaar      zoals elk tekenvlak; de goot ligt er dan
##   await v.rol()                        een knikker per gaatje, en die wipt erin; heeft de letter er geen, dan rolt hij van de plank, in de pan. Zo vaak als je wilt
##   v.leg_klaar("raa")                   een goot die er al ligt: niemand hoeft hem te schrijven
##   v.vraag_vrij(["baa", "raa", ...])    het kind speelt: elke letter is goed. Ligt er een goot, dan schuift die opzij, en is er plaats voor een tweede letter ernaast
## Met de pijlen of uit het hoofd is de goot de streek van het kind zelf, hoe scheef ook, en rolt de knikker zoals het schreef, ook als dat omhoog is. In de gleuf ligt de goot er al.
## Zit een letter vast aan de volgende, dan worden ze allebei smal, geven ze elkaar een hand, en rolt de knikker in een keer door. Zit hij los, dan houdt zijn baan op, en begint er een nieuwe.
## Hoe de knikker, het gaatje en de pan eruitzien staat in ui/knikkerbeeld.gd.

signal komt_op(letter: String)         ## de knikker rolt nu over deze letter: dan klinkt zijn klank
signal getikt()                        ## een tik op de plank, en geen streek: de knikker mag nog eens

## Zacht hout met een goot erin: de schaduw valt van linksboven, en onderin vangt hij licht. Dezelfde bruinen als de gleuf in het hout (ui/tekengrond.gd).
const GOOT := {"rand": Color("c4955f"), "licht": Color("341f1a"), "vol": Color("4d3024"), "kant": Color("5f3c2a"), "diep": Color("7a5036")}
const HOUT := preload("res://ui/knikkergoot.gdshader")
const SPAAN := Color("ecc48c")         ## de krullen hout die van zijn vinger springen
const BOVEN := 12.0                    ## eenheden: hier liggen de knikkers te wachten ...
const ONDER := 20.0                    ## ... en hier staat de pan
const RAND := 11.0                     ## eenheden: zo breed is de lijst
const STRAAL := 0.78                   ## van een knikker, in halve goten
const VAART := 230.0                   ## eenheden per tel
const ROLT_S := [1.0, 2.6]             ## s: zo kort en zo lang duurt een baan
const VAL_S := 0.3                     ## s: van waar hij ligt te wachten naar het begin van de goot
const WIP_S := 0.42                    ## s: van het eind van de goot in het gaatje
const PAN_S := 0.5                     ## s: en van de plank af, in de pan
const ACHTER_S := 0.34                 ## s: zo ver rollen ze achter elkaar aan
const LEEG_S := 0.45                   ## s: zo vlug loopt het licht uit de gleuf
const OPZIJ_NA := 2.0                  ## s na het rollen: dan schuift de letter opzij, en is er plaats voor een tweede
const NEEM_VRIJ := 3.2                 ## s: zo lang wacht Raa op het lichtje van Zaaj, als het kind zomaar speelt
const HAND := 9.0                      ## letterhonderdsten arm tussen twee letters die elkaar vasthouden ...
const LOS := 24.0                      ## ... en lucht tussen twee die dat niet doen
## Deze twee staan nog op geen enkel bord achteraan in een woord, en dus niet in letters.json: hun romp is die van hun oude letter, en dit zijn hun lichtjes, uit hetzelfde lettertype
## (zet_puntjes in gereedschap/streken/streken.py).
const EIND := {"zaaj": [Vector2(63, -74)], "thaa": [Vector2(118, -82), Vector2(85, -82), Vector2(98, -118)]}

var delen: Array = []                  ## wat er op de plank ligt, van rechts naar links: {letter, lijnen, gaten}, in letterhonderdsten van het geheel
var banen: Array = []                  ## waar een knikker in een keer langs rolt: {lijnen, gaten, op: [[bij welke lijn, bij welk punt, letter]]}

var _zet_plank := Transform2D()        ## van letterhonderdsten naar het vlak
var _dik_plank := 20.0                 ## halve breedte van de goot, in eenheden
var _plank := Node2D.new()
var _goot := TekenLicht.Inkt.new()
var _gaatjes := Node2D.new()
var _bak := Node2D.new()               ## de knikkers, en de pan ervoor
var _ballen: Array = []                ## {p, h (hoe hoog hij springt), fase, weg}
var _pan_x := 0.0
var _rol_nr := 0
var _loopt_leeg := false
var _tweede := false                   ## naast de letter die er ligt mag er nog een
var _opzij := false                    ## en die is daarvoor opzij geschoven
var _scheef := Transform2D()          ## hij past niet op de plank zoals het kind hem schreef: van hier schuift hij erop
var _maat_was := Vector2.ZERO

func _init() -> void:
	super()
	var m := ShaderMaterial.new()
	m.shader = HOUT
	_goot.material = m
	_goot.keer = PX
	for n: Node in [_goot, _gaatjes]: _plank.add_child(n)
	add_child(_plank)
	move_child(_plank, _groep.get_index())                   # onder het licht: loopt dat leeg, dan ligt de goot er
	add_child(_bak)
	move_child(_bak, _groep.get_index() + 1)
	_gaatjes.draw.connect(_teken_gaatjes)
	_bak.draw.connect(_teken_bak)
	_sterren.modulate = SPAAN
	resized.connect(_leg_plank_weer)

## De regel waar de letters op staan ligt onder wat er op de plank staat.
func _draw() -> void:
	var regel_ := _nul.y if _fase in ["", "schrijft"] else _zet_plank.origin.y
	TekenGrond.teken(self, stijl, size, regel_ if teken != "" or not delen.is_empty() else INF)

# ------------------------------------------------------------------ schrijven in hout

## In de gleuf giet de vinger licht, zoals altijd; zonder gleuf snijdt hij een goot.
func _begin(teken_: String, hulp_: String) -> void:
	kwast = {} if hulp_ == "gleuf" else GOOT
	_loopt_leeg = false
	super(teken_, hulp_)

func _help() -> void:
	super()
	if hulp != "gleuf" or kwast.is_empty(): return
	kwast = {}
	_leg()

func _giet(a: Vector2, b: Vector2) -> void:
	super(a, b)
	if not kwast.is_empty(): _sterren.spoor(a, b)

## Er is plaats voor de wachtende knikkers en de pan; en ligt er al een letter, dan ernaast.
func _leg_letter() -> void:
	if _maat_was != size and delen.is_empty(): _leg_plank()
	binnen = Rect2(0.0, BOVEN, size.x, size.y - BOVEN - ONDER)
	if _opzij:
		binnen.size.x -= _strook()
		regel = 0.57                                     # allebei op dezelfde lijn, en even groot
	super()
	regel = 0.0

## Het gaatje komt pas waar het kind het zet: in de gleuf is het er dus nog niet.
func _maak_veld(maat: Vector2i) -> void:
	var was := gaatje
	gaatje = false
	super(maat)
	gaatje = was
	if not kwast.is_empty(): _inkt.material.shader = HOUT

## Er vliegt geen lichtje: er springt een gaatje in het hout.
func _roep(p: Vector2) -> void:
	_zwever = null
	var l := _nieuw_lichtje(p)
	l.modulate.a = 0.0
	_lichtjes.append(l)
	klink("knikker_gaatje", -4.0)
	l.vlieg(p, 0.12, _geland)

func _teken_druppel() -> void: if _pen: TekenLicht.plak(_druppel, TekenLicht.bolletje(5), _plek)

func _gelukt() -> void:
	_fase = "goud"
	var romp := _romp_lijnen()
	var lijnen := _lijnen.filter(func(l: PackedVector2Array) -> bool: return l in romp)      # in de volgorde waarin het kind ze schreef: zo rolt de knikker ook
	var uit := _wat_er_staat(lijnen)
	raak.emit()
	var hij := {"letter": uit["letter"], "lijnen": [], "gaten": PackedVector2Array()}
	if hulp == "gleuf":
		hij["lijnen"] = Schrijver.romp(teken) as Array
		hij["gaten"] = Schrijver.puntjes(teken)
	else: for l: PackedVector2Array in uit["lijnen"]:
		if l.size() > 1: hij["lijnen"].append(Schrijver.glad(Schrijver.verdeel(l, maxi(3, roundi(Schrijver.lengte(l) / Schrijver.FIJN)))))
		else: hij["gaten"].append(l[0])
	var was := _op_vlak()
	_komt_erbij(hij)
	_inkt.leeg()
	for l in _lichtjes: l.queue_free()
	_lichtjes.clear()
	klink("glinster", -8.0)
	if hulp == "gleuf" and not Hoofd.rust and not await _licht_eruit(): return
	if _scheef != Transform2D() and not Hoofd.rust:
		_glijdt(_scheef * _zet_plank.affine_inverse(), 0.3)
		if not await _wacht(0.32): return
	if delen.size() == 2 and not Hoofd.rust and not await _schuift_aan(was): return
	_loopt_leeg = true
	_fase = "af"
	queue_redraw()
	klaar.emit(uit)

## Het licht loopt weg, van de pijl af: wat overblijft is een lege goot.
func _licht_eruit() -> bool:
	var nr := _nr
	var klok := 0.0
	while klok < LEEG_S:
		klok += await _beeld
		if nr != _nr: return false
		for i in mini(_punt.size(), int(klok / LEEG_S * _punt.size())): _peil[i] = 0.0
		for i in _punt.size(): _raak[i] = int(_peil[i] > 0.0)
		_vloeit = true
	return true

func _schijn(delta: float) -> void:
	super(delta)
	if _loopt_leeg or not delen.is_empty() and hulp != "gleuf": _letter.hide()
	_goot.self_modulate = _licht.self_modulate
	if _tweede and not _opzij and _fase == "schrijft" and not _pen and _stil > OPZIJ_NA: _schuif_opzij()
	_gaatjes.queue_redraw()
	_bak.queue_redraw()

# ------------------------------------------------------------------ wat er op de plank ligt

func maak_leeg() -> void:
	_rol_nr += 1
	delen = []
	banen = []
	_ballen.clear()
	_opzij = false
	_leg_plank()

func leg_klaar(letter: String) -> void:
	teken = letter + "_los"
	hulp = "gleuf"
	_leg_letter()
	_komt_erbij({"letter": letter, "lijnen": Schrijver.romp(teken) as Array, "gaten": Schrijver.puntjes(teken)})
	_loopt_leeg = true
	_fase = "af"

func _komt_erbij(hij: Dictionary) -> void:
	_scheef = Transform2D()
	if not (_opzij and delen.size() == 1 and past_naast(delen[0]["letter"], hij["letter"])):
		_opzij = false
		delen = [hij]
		banen = [{"lijnen": hij["lijnen"], "gaten": hij["gaten"], "op": [[0, 0, hij["letter"]]]}]
		_zet_plank = _op_vlak()
		_dik_plank = _dik
		var ruim := Rect2(Vector2.ZERO, size).grow_individual(-RAND, -RAND, -RAND, -RAND - ONDER * 0.5)
		if not ruim.encloses(letter_op_de_plank()):              # hij hangt over de rand: dan schuift hij straks het hout op
			_scheef = _zet_plank
			_pas()
	else:
		_opzij = false
		_naast_elkaar(delen[0]["zelf"] if delen[0].has("zelf") else delen[0], hij)
		_pas()
	_ballen.clear()
	_leg_plank()

## Mag `tweede` achter `eerste` komen? Alleen als er samen niets staat dat een kind niet hoort te lezen (Woorden.mag_naast), en als we weten hoe hij er achteraan uitziet.
static func past_naast(eerste: String, tweede: String) -> bool:
	return Woorden.mag_naast(eerste, tweede) and (not geeft_hand(eerste) or EIND.has(tweede) or Schrijver.bron().has(tweede + "_eind"))

## Houdt deze letter de volgende vast?
static func geeft_hand(letter: String) -> bool: return Schrijver.bron().has(letter + "_begin")

## Twee letters op een lijn, de eerste rechts. Vast: allebei in hun smalle vorm, en de goot loopt door. Los: zoals het kind ze schreef.
func _naast_elkaar(a: Dictionary, b: Dictionary) -> void:
	var een := _deel(a, "begin" if geeft_hand(a["letter"]) else "")
	var twee := _deel(b, "eind" if geeft_hand(a["letter"]) else "")
	if geeft_hand(a["letter"]) and [a["letter"], b["letter"]] == ["laam", "alif"]:      # die vallen elkaar in de armen, en dan houdt de streek van Laam op waar Alif begint
		een = _deel(a, "knuffel")
		twee = _deel(b, "knuffel")
		banen = [{"lijnen": [een["lijnen"][0], twee["lijnen"][0]], "gaten": PackedVector2Array(), "op": [[0, 0, "laam"], [1, 0, "alif"]]}]
	elif geeft_hand(a["letter"]):
		_schuif_deel(twee, een["lijnen"][0][-1].x - HAND - twee["lijnen"][0][0].x)
		var arm: PackedVector2Array = Schrijver.verdeel(PackedVector2Array([een["lijnen"][0][-1], twee["lijnen"][0][0]]), 5).slice(1, 4)
		var door: PackedVector2Array = een["lijnen"][0] + arm + twee["lijnen"][0]
		banen = [{"lijnen": [door] + een["lijnen"].slice(1) + twee["lijnen"].slice(1), "gaten": twee["gaten"] + een["gaten"], "op": [[0, 0, a["letter"]], [0, een["lijnen"][0].size(), b["letter"]]]}]
		een["lijnen"][0] = een["lijnen"][0] + arm
	else:
		_schuif_deel(twee, _kader_van([een]).position.x - LOS - _kader_van([twee]).end.x)
		banen = [een, twee].map(func(d: Dictionary) -> Dictionary: return {"lijnen": d["lijnen"], "gaten": d["gaten"], "op": [[0, 0, d["letter"]]]})
	delen = [een, twee]

static func _schuif_deel(d: Dictionary, x: float) -> void:
	d["lijnen"] = d["lijnen"].map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(x, 0.0)) * l)
	d["gaten"] = Transform2D(0.0, Vector2(x, 0.0)) * (d["gaten"] as PackedVector2Array)

## Deze letter in deze vorm, uit letters.json; "" = zoals het kind hem schreef, alleen even groot en even hoog als hij hoort: dan staan er twee naast elkaar op dezelfde lijn.
static func _deel(d: Dictionary, vorm_: String) -> Dictionary:
	var wie: String = d["letter"]
	if vorm_ == "":
		var hoort := Schrijver.kader(Schrijver.romp(wie + "_los"))
		var k := Schrijver.kader(d["lijnen"])
		var s := hoort.size.length() / maxf(k.size.length(), 1.0)
		var erop := Transform2D(0.0, Vector2(s, s), 0.0, hoort.get_center() - k.get_center() * s)
		return {"letter": wie, "lijnen": d["lijnen"].map(func(l: PackedVector2Array) -> PackedVector2Array: return erop * l), "gaten": erop * (d["gaten"] as PackedVector2Array)}
	var t := "%s_%s" % [wie, vorm_]
	if not Schrijver.bron().has(t): return {"letter": wie, "lijnen": Schrijver.romp("%s_%s" % [Schrijver.OUD[wie], vorm_]) as Array, "gaten": PackedVector2Array(EIND[wie])}
	return {"letter": wie, "lijnen": Schrijver.romp(t) as Array, "gaten": Schrijver.puntjes(t)}

static func _kader_van(d: Array) -> Rect2:
	var alles := []
	for q: Dictionary in d: alles.append_array(q["lijnen"] + ([q["gaten"]] if not q["gaten"].is_empty() else []))
	return Schrijver.kader(alles)

## Zo groot als het past, in het midden.
func _pas() -> void:
	if delen.is_empty(): return
	var hier := Rect2(0.0, BOVEN, size.x, size.y - BOVEN - ONDER)
	var k := _kader_van(delen).grow(TekenLicht.DIK * TekenLicht.GAT)
	var ruim := (hier.size - Vector2.ONE * 2.0 * MARGE) / k.size
	var s := clampf(minf(ruim.x, ruim.y), 0.1, 2.2)
	_zet_plank = Transform2D(0.0, Vector2(s, s), 0.0, hier.get_center() - k.get_center() * s)
	_dik_plank = clampf(s * TekenLicht.DIK, 8.0, 28.0)

func _leg_plank() -> void:
	if size.x < 20.0: return
	_maat_was = size
	_zet(_goot, _goot.begin(Vector2i((size / PX).ceil()).maxi(1), maxi(3, roundi(_dik_plank / PX))).merged(GOOT))
	_goot.position *= PX
	var lijnen := []
	for d: Dictionary in delen: for l: PackedVector2Array in d["lijnen"]: lijnen.append(_zet_plank * l)
	if not lijnen.is_empty(): _goot.teken(lijnen)
	_goot.bij()
	if _ballen.is_empty(): _pan_x = size.x * 0.5
	_gaatjes.queue_redraw()

## Het vlak kreeg een andere maat, omdat het toestel draait. Een knikker die al ergens lag ligt daar dan weer.
func _leg_plank_weer() -> void:
	if size == _maat_was or size.x < 20.0: return
	if not delen.is_empty() and not _opzij: _pas()
	elif _opzij: _leg_opzij()
	_ballen.clear()
	_leg_plank()

func letter_op_de_plank() -> Rect2: return (_zet_plank * _kader_van(delen)).grow(_dik_plank)
func letter_vak() -> Rect2: return get_global_transform() * letter_op_de_plank() if not delen.is_empty() else super()

# ------------------------------------------------------------------ zomaar spelen

## Elke letter uit `ken` is goed. Ligt er een letter, dan mag er een naast; liggen er twee, dan begint het kind weer opnieuw zodra het schrijft.
func vraag_vrij(ken: Array) -> void:
	rustig = true
	_tweede = delen.size() == 1 and ken.any(func(l: String) -> bool: return past_naast(delen[0]["letter"], l))
	_opzij = false
	vraag(ken[0], "los", "hoofd")
	ook = ken.slice(1).map(func(l: String) -> String: return l + "_los")
	if _tweede and Hoofd.rust: _schuif_opzij()

## Speelt het kind zomaar, dan is elke letter goed, en hoeft het niet te wachten of het soms een halve van een andere was. Alleen Raa, Taa en Sien wachten even: daar kunnen nog lichtjes op.
func _zeg() -> void:
	super()
	if rustig and not _straks.is_empty() and not _kan_nog_nieuw(str(_straks["letter"])): _neem(_straks)

func _kan_nog_nieuw(oud: String) -> bool: return Schrijver.OUD.keys().any(func(l: String) -> bool: return Schrijver.OUD[l] == oud and (l + "_los" in ook or l + "_los" == teken))

func _process(delta: float) -> void:
	super(delta)
	if rustig and _fase == "schrijft" and not _pen and not _straks.is_empty() and _stil > NEEM_VRIJ: _neem(_straks)

## Zoveel plaats krijgt de letter die er al ligt.
func _strook() -> float: return clampf(_kader_van(delen).size.x * _zet_plank.get_scale().x, 40.0, size.x * 0.34) + MARGE + _dik_plank * 0.5 if not delen.is_empty() else 0.0

func _schuif_opzij() -> void:
	if _opzij or delen.size() != 1: return
	_ballen.clear()
	var was := _zet_plank
	var midden := _kader_van(delen).get_center()
	var zelf: Dictionary = delen[0]
	if geeft_hand(zelf["letter"]):                       # hij maakt zich smal, en steekt zijn hand uit
		delen = [_deel(zelf, "begin").merged({"zelf": zelf})]
		var l: PackedVector2Array = delen[0]["lijnen"][0]
		l.append(l[-1] - Vector2(HAND, 0.0))
		delen[0]["lijnen"][0] = l
	else: delen = [_deel(zelf, "").merged({"zelf": zelf})]
	_opzij = true
	_leg_opzij()
	klink("zwiep", -8.0)
	_leg_plank()
	if Hoofd.rust: return
	var van := was * Transform2D(0.0, midden - _kader_van(delen).get_center()) * _zet_plank.affine_inverse()
	_glijdt(van, 0.35)

## Rechts op de plank, even groot als wat er naast komt, en op dezelfde lijn.
func _leg_opzij() -> void:
	var k := _kader_van(delen)
	var s := minf((size.x - 2.0 * MARGE - 30.0) / (k.size.x + 174.0), 1.35)
	_zet_plank = Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO)
	_dik_plank = clampf(s * TekenLicht.DIK, 8.0, 28.0)
	var lijnen := _lijnen.duplicate()
	_leg_letter()
	if not lijnen.is_empty(): _inkt.teken(lijnen)
	s = minf(s, (_nul.y - 2.0 * MARGE) / maxf(-k.position.y, 1.0))      # Laam steekt hoog boven de regel uit
	_zet_plank = Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO)
	_dik_plank = clampf(s * TekenLicht.DIK, 8.0, 28.0)
	_zet_plank.origin = Vector2(size.x - MARGE - _dik_plank - k.end.x * s, _nul.y)

## Wat er ligt komt van daar naar hier.
func _glijdt(van: Transform2D, s: float) -> void:
	_plank.transform = van
	_beweeg().tween_method(func(d: float) -> void: _plank.transform = van.interpolate_with(Transform2D(), d), 0.0, 1.0, s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

## Wat het kind net schreef schuift naar zijn buurman toe. false = er kwam intussen een nieuwe vraag.
func _schuift_aan(was: Transform2D) -> bool:
	var b := Schrijver.kader(delen[1]["lijnen"])
	var daar := was * Schrijver.kader(Schrijver.romp(teken))
	var s := daar.size.length() / (b.size.length() * _zet_plank.get_scale().x)
	_glijdt(Transform2D(0.0, Vector2(s, s), 0.0, daar.get_center() - _zet_plank * b.get_center() * s), 0.35)
	if geeft_hand(delen[0]["letter"]): klink("hand_klik", -4.0)
	return await _wacht(0.4)

func _gui_input(e: InputEvent) -> void:
	if e.device != InputEvent.DEVICE_ID_EMULATION and _fase == "af" and (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) and e.pressed:
		getikt.emit()
		accept_event()
	else: super(e)

func _sleep(p: Vector2) -> void:
	super(p)
	if delen.is_empty() or _opzij or _fase != "schrijft" or not _pen or _lijnen.is_empty() or Schrijver.lengte(_lijnen[-1]) < SCHUIF: return
	if _tweede: return _schuif_opzij()                       # het begint al
	_sterren.waai(_korrels(delen[0]["lijnen"].map(func(l: PackedVector2Array) -> PackedVector2Array: return _zet_plank * l), 60))
	klink("blaadjes", -8.0)
	maak_leeg()

## Een tik voor er iets staat is geen streek: dan rolt de knikker nog eens.
func _op() -> void:
	if not delen.is_empty() and rustig and _lijnen.size() == 1 and Schrijver.lengte(_lijnen[0]) < SCHUIF:
		_pen = false
		_stil = 0.0
		_lijnen.clear()
		_inkt.leeg()
		getikt.emit()
	else: super()

# ------------------------------------------------------------------ de knikker

func _straal() -> float: return maxf(4.0 * PX, _dik_plank * STRAAL)

## Rolt door wat er ligt, van de eerste letter naar de laatste. Verder als alles stilligt; false = er kwam intussen iets anders.
func rol() -> bool:
	_rol_nr += 1
	var nr := _rol_nr
	_ballen.clear()
	if _opzij:                                               # eerst terug naar het midden, zoals het kind hem schreef
		var zelf: Dictionary = delen[0]["zelf"]
		_opzij = false
		delen = [zelf]
		_pas()
		_leg_plank()
	for b: Dictionary in banen:
		if Hoofd.rust: _ligt_al(b)
		elif not await _rolt_door(b, nr): return false
	return nr == _rol_nr

## Zonder bewegen: hij is er al.
func _ligt_al(b: Dictionary) -> void:
	for q: Array in b["op"]: komt_op.emit(q[2])
	var gaten: PackedVector2Array = _zet_plank * (b["gaten"] as PackedVector2Array)
	for g in gaten: _ballen.append({"p": g, "h": 0.0, "fase": 0.0, "in": "gat"})
	if gaten.is_empty(): _ballen.append({"p": _in_de_pan(), "h": 0.0, "fase": 0.0, "in": "pan"})
	Geluid.speel("knikker_ting" if not gaten.is_empty() else "knikker_tok")

func _in_de_pan() -> Vector2: return Vector2(_pan_x, size.y - KnikkerBeeld.PAN_HOOG * PX * 0.72)

## De weg van een knikker: [punten, hoe hoog hij daar springt, bij welk punt elke letter begint].
func weg_van(b: Dictionary) -> Array:
	var p := PackedVector2Array()
	var h := PackedFloat32Array()
	var begin := []
	for i in b["lijnen"].size():
		var l: PackedVector2Array = _zet_plank * (b["lijnen"][i] as PackedVector2Array)
		if not p.is_empty() and p[-1].distance_to(l[0]) > _dik_plank * 1.4:      # een nieuwe streek: daar hupt hij naartoe
			var van := p[-1]
			for k in range(1, 12):
				p.append(van.lerp(l[0], k / 12.0))
				h.append(sin(k / 12.0 * PI))
		for q: Array in b["op"]: if q[0] == i: begin.append([p.size() + q[1], q[2]])
		p.append_array(l)
		h.resize(p.size())                                    # wat erbij komt is nul: hij ligt in de goot
	return [p, h, begin]

func _rolt_door(b: Dictionary, nr: int) -> bool:
	var weg := weg_van(b)
	var p: PackedVector2Array = weg[0]
	var langs := PackedFloat32Array([0.0])
	for i in range(1, p.size()): langs.append(langs[-1] + p[i].distance_to(p[i - 1]))
	var gaten: PackedVector2Array = _zet_plank * (b["gaten"] as PackedVector2Array)
	var duur := clampf(langs[-1] / VAART, ROLT_S[0], ROLT_S[1])
	if gaten.is_empty():                                     # de pan schuift eronder
		var x := clampf(p[-1].x + clampf(p[-1].x - p[-2].x, -1.0, 1.0) * 14.0, 40.0, size.x - 40.0)
		_beweeg().tween_property(self, "_pan_x", x, 0.5).set_trans(Tween.TRANS_QUAD)
	var ballen := []
	for i in maxi(1, gaten.size()):
		ballen.append({"p": _wachtplek(i), "h": 0.0, "fase": 0.0, "in": "", "van": _wachtplek(i), "t": -ACHTER_S * i, "gat": gaten[i] if i < gaten.size() else Vector2.INF, "i": i, "ver": 0.0})
	_ballen.append_array(ballen)
	var letters: Array = weg[2].duplicate()
	var rolde := false
	while ballen.any(func(q: Dictionary) -> bool: return q["in"] == ""):
		var delta: float = minf(await _beeld, 0.05)
		if nr != _rol_nr: return false
		for q: Dictionary in ballen: if q["in"] == "": _beweeg_bal(q, delta, p, weg[1], langs, duur)
		if ballen[0]["t"] >= VAL_S and not rolde:
			rolde = true
			klink("knikker_rolt", -6.0)
		while not letters.is_empty() and ballen[0]["t"] >= VAL_S and ballen[0]["ver"] >= langs[mini(letters[0][0], langs.size() - 1)]: komt_op.emit(letters.pop_front()[1])
	for q: Array in letters: komt_op.emit(q[1])
	return true

## Vallen, rollen, en dan in het gaatje wippen, of van de plank af.
func _beweeg_bal(q: Dictionary, delta: float, p: PackedVector2Array, h: PackedFloat32Array, langs: PackedFloat32Array, duur: float) -> void:
	q["t"] += delta
	var t: float = q["t"]
	var was: Vector2 = q["p"]
	if t < 0.0: return
	if t < VAL_S:
		q["p"] = (q["van"] as Vector2).lerp(p[0], t / VAL_S)
		q["h"] = sin(t / VAL_S * PI)
	elif t < VAL_S + duur:
		var d := (t - VAL_S) / duur
		q["ver"] = langs[-1] * lerpf(d, d * d, 0.45)         # hij gaat steeds iets harder
		var i := clampi(langs.bsearch(q["ver"]), 1, p.size() - 1)
		var tussen := clampf(inverse_lerp(langs[i - 1], langs[i], q["ver"]), 0.0, 1.0) if langs[i] > langs[i - 1] else 1.0
		q["p"] = p[i - 1].lerp(p[i], tussen)
		q["h"] = lerpf(h[i - 1], h[i], tussen)
	else:
		var gat: Vector2 = q["gat"]
		var d := minf(1.0, (t - VAL_S - duur) / (WIP_S if gat != Vector2.INF else PAN_S))
		if gat != Vector2.INF:
			q["p"] = p[-1].lerp(gat, smoothstep(0.0, 1.0, d))
			q["h"] = sin(d * PI) * 1.5
		else:
			var pan := _in_de_pan()
			q["p"] = Vector2(lerpf(p[-1].x, pan.x, d), lerpf(p[-1].y, pan.y, d * d))
			q["h"] = 0.0
		if d >= 1.0:
			q["in"] = "gat" if gat != Vector2.INF else "pan"
			if gat != Vector2.INF:
				Geluid.toon("knikker_ting", [0, 4, 7][q["i"] % 3])
				for k in 8: _sterren.spat(gat + Vector2.from_angle(k / 8.0 * TAU) * 8.0, gat)
			else: Geluid.speel("knikker_tok")
	q["fase"] += was.distance_to(q["p"]) / (TAU * _straal())

## Hier liggen er drie te wachten, op de rand.
func _wachtplek(i: int) -> Vector2: return Vector2(size.x - 26.0 - i * 26.0, 14.0)

func _teken_gaatjes() -> void:
	for l in _lichtjes: if l.modulate.a == 0.0 or not l.ligt(): TekenLicht.plak(_gaatjes, KnikkerBeeld.gaatje(roundi(_dik * TekenLicht.GAT / PX)), l.position)
	for d: Dictionary in delen: for g in _zet_plank * (d["gaten"] as PackedVector2Array): TekenLicht.plak(_gaatjes, KnikkerBeeld.gaatje(roundi(_dik_plank * TekenLicht.GAT / PX)), g)

func _teken_bak() -> void:
	var r := roundi(_straal() / PX)
	for i in range(_ballen.size(), 3): TekenLicht.plak(_bak, KnikkerBeeld.knikker(8, i * 3), _wachtplek(i))
	for q: Dictionary in _ballen: if q["in"] != "pan":
		TekenLicht.plak(_bak, KnikkerBeeld.schaduw(r), q["p"] + Vector2(2.0, 3.0 + 9.0 * q["h"]))
		TekenLicht.plak(_bak, KnikkerBeeld.knikker(r, int(q["fase"] * KnikkerBeeld.FASEN)), q["p"] - Vector2(0.0, 26.0 * q["h"]), 1.0 + 0.18 * q["h"])
	for q: Dictionary in _ballen: if q["in"] == "pan": TekenLicht.plak(_bak, KnikkerBeeld.knikker(r, int(q["fase"] * KnikkerBeeld.FASEN)), q["p"])
	TekenLicht.plak(_bak, KnikkerBeeld.pan(), Vector2(_pan_x, size.y - KnikkerBeeld.PAN_HOOG * PX * 0.5))
