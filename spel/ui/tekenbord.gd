# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenBord
extends Bord
## Het bord van dichtbij, onder de hand van het kind: het tekenvlak (ui/tekenvlak.gd) ligt eroverheen. Dezelfde letters als op het gewone bord, maar zo groot dat een
## vinger erin past. Past het woord er zo niet helemaal op, dan schuift het bord mee, van letter naar letter.
##   var b := TekenBord.new()     b.stijl = "hout"     b.size = ..     b.zet("naar", ["dof", "dof", "dof"])      stijl: ui/tekengrond.gd
##   b.schrijft = [0]             deze letters worden geschreven: die moeten passen. b.ook = ["noen_begin"]: en die letter ook, met zijn lichtje
##   b.kijk_naar(1)               schuift tot letter 1 goed ligt; kijk_naar(1, true) = tot je de plek van zijn a-streepje ziet. `schuift` = het is nog bezig
##   b.past(1)                    van letterhonderdsten (kern/letters.json) naar eenheden op dit bord: zo ligt een streek precies over letter 1
##   b.past(1, true)              hetzelfde voor zijn a-streepje
##   b.tussen(licht, true)        dit beeld komt tussen het hout en de letters te liggen; onwaar = erbovenop

const RUIM := 13.0                     ## kunstpixels: zo ver blijft een letter van de rand
const GROOTST := 330                   ## lettermaat: groter hoeft niet, dan zie je zijn buren niet meer ...
const KLEINST := 250                   ## ... en hiervan af wordt het bord wat minder dichtbij gehaald, zodat ook het a-streepje boven de letter nog in beeld is
const SCHUIF_S := 0.45                 ## s: zo lang duurt het schuiven
const RIJ := 7                         ## kunstpixels van nerf tot nerf ...
const TEGEL := 420                     ## ... en zo breed is het hout voor het zich herhaalt
const PLANK := 92                      ## zo hoog is een plank
const RAND_THEE := 3.0                 ## kunstpixels: zo ver blijft een glas thee van de bovenrand

var stijl := "hout"
var lijn := true                       ## de regel waar je op schrijft
var schuift := false
var toon_pijl := false                 ## rechts van het woord wijst de groene pijl: hier begin je
var schrijft: Array = []
var ook: Array = []
var heel := false                      ## het hele woord moet erop passen
var _naar := 0                         ## bij deze letter kijken we ...
var _erboven := false                  ## ... en bij zijn a-streepje
var _van := Vector2.ZERO
var _doel := Vector2.ZERO
var _klok := 0.0

func _init() -> void:
	super()
	name = "tekenbord"
	tikbaar = false
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ waar het ligt

## Dit moet in beeld: letter i met zijn lichtjes, of de plek van zijn a-streepje met zijn lichtjes en zijn kop. In delen van de lettermaat.
func _deel(i: int, erboven := false) -> Rect2:
	var r := _s.vlak(i)
	if i in schrijft: for t: String in ook: r = r.merge(Schrijver.kader([Transform2D(0.0, _s.nul(i) * Schrift.HONDERD) * Schrijver.puntjes(t)]).grow(TekenLicht.DIK * 1.4) * Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO))
	if not erboven or _s.letters[i]["tekens"].is_empty(): return r
	return _s.vlak_streepje(i).merge(Rect2(r.position, Vector2(r.size.x, minf(r.size.y, 0.36))))

func _leg() -> void:
	if _s == null or size.x < 60.0: return
	var b := (size / PX).floor() - Vector2.ONE * 2.0 * RUIM
	var alles := _s.kader().size
	var maat := float(GROOTST) if not heel else 0.0
	for i: int in schrijft:
		maat = minf(maat, minf(b.x / _deel(i).size.x, b.y / _deel(i).size.y))
		if heeft_streepje(i): maat = minf(maat, maxf(KLEINST, b.y / _s.vlak(i).merge(_s.vlak_streepje(i)).size.y))
	_maat = floori(maxf(maat, minf(b.x / alles.x, b.y / alles.y)))
	_pijl = Rect2(0, 0, 36, 27)
	_doel = _kijkplek(Vector2.INF)
	_nul = _doel
	schuift = false
	for n: Node2D in _lagen.values(): n.queue_redraw()

## Waar de schrijfregel rechts begint als er goed gekeken wordt: zo min mogelijk omhoog of omlaag vanaf `nu`, en nooit voorbij het woord.
func _kijkplek(nu: Vector2) -> Vector2:
	var b := (size / PX).floor()
	var r := _deel(_naar, _erboven)
	var alles := _s.kader()
	if toon_pijl and _naar == 0: alles.size.x += 52.0 / _maat      # rechts van het woord moet ook de groene pijl nog passen ...
	if drinkt_thee(_letters.size() - 1): alles = alles.grow_individual(26.0 / _maat, 0.0, 0.0, 0.0)      # ... en links een glas thee
	var uit := Vector2.ZERO
	for as_: int in [0, 1]:
		if alles.size[as_] * _maat <= b[as_] - 2.0 * RUIM: uit[as_] = b[as_] * 0.5 - alles.get_center()[as_] * _maat      # alles past: dan ligt het in het midden
		elif as_ == 0: uit.x = clampf(b.x * 0.5 - r.get_center().x * _maat, b.x - RUIM - alles.end.x * _maat, RUIM - alles.position.x * _maat)
		else:
			var hoogst := RUIM - r.position.y * _maat                        # lager dan dit, en het past boven nog ...
			var laagst := b.y - RUIM - r.end.y * _maat                       # ... en hoger dan dit ook van onderen
			uit.y = hoogst if laagst < hoogst else (hoogst + laagst) * 0.5 if nu.y == INF else clampf(nu.y, hoogst, laagst)
	return uit.round()

func kijk_naar(i: int, erboven := false, meteen := false) -> void:
	_naar = i
	_erboven = erboven
	_van = _nul
	_doel = _kijkplek(_nul)
	_klok = 0.0
	schuift = _van != _doel and not meteen and not Hoofd.rust
	if not schuift: _nul = _doel
	for n: Node2D in _lagen.values(): n.queue_redraw()

## Het kind begint al: dan ligt het bord er meteen.
func lig_stil() -> void: if schuift: kijk_naar(_naar, _erboven, true)

func schaal() -> float: return _maat * PX / Schrift.HONDERD

func past(i: int, streepje := false) -> Transform2D:
	var p := _s.nul_streepje(i) if streepje else _s.nul(i)
	return Transform2D(0.0, Vector2.ONE * schaal(), 0.0, position + (_doel + p * _maat) * PX)

## Waar de letter na deze begint: daar steekt hij zijn arm heen. Vector2.INF = hij houdt niemand vast. In letterhonderdsten vanaf letter i.
func hand(i: int) -> Vector2:
	var ls: Array = _w["letters"]
	if i + 1 >= ls.size() or not ls[i]["vorm"] in ["begin", "midden"]: return Vector2.INF
	var t := "%s_%s" % [ls[i + 1]["wie"], ls[i + 1]["vorm"]]
	return Schrijver.romp(t)[0][0] + (_s.nul(i + 1) - _s.nul(i)) * Schrift.HONDERD if Schrijver.bron().has(t) else Vector2.INF

func letter(i: int) -> Dictionary: return _w["letters"][i]
func aantal() -> int: return _letters.size()
func heeft_streepje(i: int) -> bool: return _s.nul_streepje(i) != Vector2.INF
## Houdt deze letter nooit iemand links vast? Dan heeft hij daar een glas thee.
func drinkt_thee(i: int) -> bool: return not Schrijver.bron().has(str(_w["letters"][i]["wie"]) + "_begin")
## Waar letter i ligt als het bord stilligt, in eenheden op dit bord.
func vlak_van(i: int) -> Rect2:
	var r := _s.vlak(i)
	return Rect2((_doel + r.position * _maat) * PX, r.size * _maat * PX)

## Dit beeld ligt onder de letters en op het hout (een gleuf), of erbovenop (wat het kind schrijft).
func tussen(wat: Node, onder: bool) -> void:
	if wat.get_parent() != self: wat.reparent(self, false)
	move_child(wat, 1 if onder else -1)

# ------------------------------------------------------------------ schuiven en tekenen

func _process(delta: float) -> void:
	if schuift:
		_klok = minf(1.0, _klok + delta / SCHUIF_S)
		_nul = _van.lerp(_doel, smoothstep(0.0, 1.0, _klok)).round()
		schuift = _klok < 1.0
		for n: Node2D in _lagen.values(): n.queue_redraw()
	super(delta)

## Het hout schuift mee met de letters: de nerven liggen vast aan het woord.
func _teken_hout() -> void:
	if _s == null or size.x < 60.0: return
	var n: Node2D = _lagen["hout"]
	var kleur: Dictionary = TekenGrond.KLEUR[stijl]
	var b := (size / PX).ceil()
	var lot := RandomNumberGenerator.new()
	if stijl == "lei": TekenGrond.vegen(n, Rect2(Vector2.ZERO, size))
	else: for rij in range(floori(-_nul.y / RIJ) - 1, ceili((b.y - _nul.y) / RIJ) + 1):
		lot.seed = hash(rij) + 11
		var y := rij * RIJ + lot.randi_range(0, 2)
		if posmod(rij * RIJ + 40, PLANK) < RIJ: _streep(n, 0.0, b.x, y, kleur["naad"])
		for k in 3:
			var lang := lot.randi_range(10, 64)
			var x := floorf(_nul.x) + lot.randi_range(0, TEGEL - 1)
			x = fposmod(x, TEGEL) - lang
			if x < b.x and lot.randf() < 0.8: _streep(n, x, lang, y, kleur["nerf"])
	if lijn: for k in range(-1, ceili(b.x / 9.0) + 1): _streep(n, k * 9.0 + fposmod(_nul.x, 9.0), 5.0, 0.0, kleur["regel"])

func _streep(n: Node2D, x: float, lang: float, y: float, met: Color) -> void: n.draw_rect(Rect2(x * PX, (_nul.y + y) * PX, lang * PX, PX), met)

## Welke buren er al liggen hoort erbij: van zo dichtbij loopt de glans van de ene letter door in de andere (Streken).
func _stijl(i: int) -> String:
	var uit := super(i) + "+"
	for k: int in [1, 2]:
		var buur: int = i + [-1, 1][k - 1]
		if buur >= 0 and buur < _letters.size() and _letters[buur].stand in ["goud", "kaal", "dof"]: uit += str(k)
	return uit

## Zijn alle letters goud, dan geeft het gewone bord licht. Hier niet: dat kost van zo dichtbij veel, en het gewone bord hangt erboven.
func _is_goud(_ls: Array) -> bool: return false

func _teken_hokjes() -> void: pass
func _teken_plaatje() -> void: pass

func _teken_pijl(n: Node2D) -> void:
	if not toon_pijl: return
	_pijl.position = Vector2(_nul.x + 12.0, _nul.y - 46.0)
	super(n)

## Schuift het bord op naar de volgende letter, dan valt de kop van Alif er boven uit. Zijn glas houdt hij dan wat lager: zo blijft dat heel in beeld.
func _glas_plek(i: int) -> Vector2: return (_thee_plek(i) + Vector2(-15.0, 2.0)).max(Vector2(-INF, RAND_THEE))

## Van zo dichtbij is een glas thee twee keer zo groot. Tussen de dubbele stippen worden de schuine kanten weer glad gemaakt.
static var _groot_glas: Array = []
func _teken_thee(n: Node2D, i: int) -> void:
	if _groot_glas.is_empty():
		var k := func(y: int, x: int) -> String: return GLAS[clampi(y, 0, GLAS.size() - 1)][clampi(x, 0, GLAS[0].length() - 1)]
		for y in GLAS.size():
			var rij := ["", ""]
			for x in GLAS[y].length():
				var p: String = k.call(y, x)
				var a: String = k.call(y - 1, x)
				var b: String = k.call(y, x + 1)
				var c: String = k.call(y, x - 1)
				var d: String = k.call(y + 1, x)
				rij[0] += (a if c == a and c != d and a != b else p) + (b if a == b and a != c and b != d else p)
				rij[1] += (c if d == c and d != b and c != a else p) + (d if b == d and b != a and d != c else p)
			_groot_glas.append_array(rij)
	_teken_glas(n, _groot_glas, _glas_plek(i), _thee[i])
