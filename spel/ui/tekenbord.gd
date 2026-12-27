# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenBord
extends Bord
## Het bord van dichtbij, onder de hand van het kind: het tekenvlak (ui/tekenvlak.gd) ligt eroverheen. Dezelfde letters als op het gewone bord, maar zo groot dat een
## vinger erin past. Past het woord er zo niet helemaal op, dan schuift het bord mee, van letter naar letter.
##   var b := TekenBord.new()     b.stijl = "hout"     b.size = ..     b.zet("naar", ["dof", "dof", "dof"])      stijl: ui/tekengrond.gd
##   b.schrijft = [0]             deze letters worden geschreven: die moeten passen. b.ook = ["noen_begin"]: en die letter ook, met zijn lichtje
##   b.kijk_naar(1)               schuift tot letter 1 goed ligt; kijk_naar(1, true) = tot je de plek van zijn klinkerteken ziet. `schuift` = het is nog bezig
##                                De oe-krul is boven een letter kleiner dan een vingertop: daar komt het bord dichterbij, tot de krul zo groot is als een letter. Het rondje en
##                                het vogeltje ook
##                                Vallen bij een streepje de lichtjes van de letter er aan de andere kant af (Baa, Jaa), dan gaat het bord een stukje naar achteren, tot ze erop staan. Net
##                                zo als er een vogeltje boven half af viel
##   b.past(1)                    van letterhonderdsten (kern/letters.json) naar eenheden op dit bord: zo ligt een streek precies over letter 1
##   b.past(1, true)              hetzelfde voor zijn klinkerteken
##   b.tussen(licht, true)        dit beeld komt tussen het hout en de letters te liggen; onwaar = erbovenop
##   b.erbij = ["krul"]           en zoveel plaats is er ook voor deze klinkertekens bij letter 0: op de toeter kiest het kind zelf

const RUIM := 13.0                     ## kunstpixels: zo ver blijft een letter van de rand
const GROOTST := 330                   ## lettermaat: groter hoeft niet, dan zie je zijn buren niet meer ...
const KLEINST := 250                   ## ... en hiervan af wordt het bord wat minder dichtbij gehaald, zodat ook het a-streepje boven de letter nog in beeld is
const SCHUIF_S := 0.45                 ## s: zo lang duurt het schuiven
const RIJ := 7                         ## kunstpixels van nerf tot nerf ...
const TEGEL := 420                     ## ... en zo breed is het hout voor het zich herhaalt
const PLANK := 92                      ## zo hoog is een plank
const KRUL_HOOG := 0.6                 ## zo'n deel van het bord wordt de oe-krul hoog als het kind hem schrijft ...
const KRUL_GROOT := 4.0                ## ... maar nooit groter dan dit, in eenheden per letterhonderdste
const KRUL_MINST := 0.46               ## het rondje zit soms ver boven een lage letter (Jaa in het midden): dan wordt het toch zo'n deel van het bord hoog, en valt de letter eronder buiten beeld
const KRUL_KOP := 0.07                 ## en zoveel van de letter eronder blijft in beeld, in delen van de lettermaat: zo zie je waar hij hoort
const VERDERAF := 0.7                  ## zoveel kleiner wordt een letter hoogstens als het bord naar achteren gaat om ook zijn lichtjes te laten zien ...
const VERDERAF_VOGEL := 0.62           ## ... en om een vogeltje: dat zit hoger, en er hoeven geen lichtjes naast
const BOVEN_HET_TEKEN := 12.0          ## ... en zoveel hout blijft er dan boven het streepje (en onder het i-streepje), in eenheden ...
const NAAST_EEN_LICHTJE := 6.0         ## ... en naast zijn lichtjes
const SNIPPER := 0.16                  ## steekt er onderin minder dan dit deel van het beeld van een letter uit, dan kijkt het bord zoveel hoger dat hij weg is: een snipper in de hoek zegt niets

var stijl := "hout"
var lijn := true                       ## de regel waar je op schrijft
var schuift := false
var toon_pijl := false                 ## rechts van het woord wijst de groene pijl: hier begin je
var schrijft: Array = []
var ook: Array = []
var heel := false                      ## het hele woord moet erop passen
var erbij: Array = []
var ook_woorden: Array = []            ## en zoveel plaats is er ook voor deze woorden: hetzelfde, met een ander klinkerteken (kern/regie/jij.gd). Wisselen ze, dan verschuift er niets
var _naar := 0                         ## bij deze letter kijken we ...
var _erboven := false                  ## ... en bij zijn klinkerteken
var _mag_dichterbij := true
var _van := Vector2.ZERO
var _doel := Vector2.ZERO
var _klok := 0.0
var _dichtbij := Vector3(0.0, 0.0, 1.0)      ## hoeveel het bord dichterbij is (z), en waar het dan ligt (x en y, in eenheden); (0, 0, 1) = gewoon
var _dicht_van := Vector3(0.0, 0.0, 1.0)
var _dicht_doel := Vector3(0.0, 0.0, 1.0)
var _midden := Vector2.ZERO            ## het punt van het woord waar het omheen groter wordt, in delen van de lettermaat

func _init() -> void:
	super()
	name = "tekenbord"
	tikbaar = false
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ waar het ligt

## Dit moet in beeld: letter i met zijn lichtjes, of de plek van zijn klinkerteken met het stuk van de letter dat daar het dichtst bij zit. In delen van de lettermaat.
func _deel(i: int, erboven := false) -> Rect2:
	var r := _s.vlak(i)
	if i in schrijft: for t: String in ook:
		var k := Schrijver.kader([Transform2D(0.0, _s.nul(i) * Schrift.HONDERD) * Schrijver.puntjes(t)]).grow(TekenLicht.DIK * 1.4)
		r = r.merge(Rect2(k.position / Schrift.HONDERD, k.size / Schrift.HONDERD))
	if not erboven or _s.letters[i]["tekens"].is_empty(): return r
	var stuk := minf(r.size.y, 0.36)
	return _vlak_teken(i).merge(Rect2(r.position + Vector2(0.0, r.size.y - stuk if klinker(i) == "istreepje" else 0.0), Vector2(r.size.x, stuk)))

## Waar het klinkerteken staat dat het kind bij letter i schrijft. Bij het vogeltje telt het streepje erop niet mee: dat springt er straks vanzelf bij.
func _vlak_teken(i: int) -> Rect2:
	if not klinker(i) in Schrift.EROP: return _s.vlak_streepje(i)
	var k := Schrijver.kader(Schrijver.romp(Schrijver.KLINKERS[klinker(i)])).grow(Streken.DIK_KRUL)
	return Rect2(k.position / Schrift.HONDERD + _s.nul_vogel(i), k.size / Schrift.HONDERD)
func _nul_teken(i: int) -> Vector2: return _s.nul_vogel(i) if klinker(i) in Schrift.EROP else _s.nul_streepje(i)

## Alles wat er kan staan, in delen van de lettermaat.
func _alles() -> Rect2:
	var r := _s.kader()
	for w: String in ook_woorden: r = r.merge(Schrift.woord(w).kader())
	for t: String in erbij:
		var w := Schrift.klank(str(letter(0)["wie"]), aantal() > 1, t)
		var s := Streken.van_woord(w) if _s is Streken else null      # met dezelfde letters als die er staan: dan verspringt er niets als het teken wisselt
		if s == null: s = Schrift.van(w)
		r = r.merge(Rect2(s.vlak_streepje(0).position + _s.nul(0) - s.nul(0), s.vlak_streepje(0).size))
	return r

func _leg() -> void:
	if _s == null or size.x < 60.0: return
	var b := (size / PX).floor() - Vector2.ONE * 2.0 * RUIM
	var alles := _alles().size
	var maat := float(GROOTST) if not heel else 0.0
	for i: int in schrijft:
		maat = minf(maat, minf(b.x / _deel(i).size.x, b.y / _deel(i).size.y))
		if heeft_streepje(i): maat = minf(maat, maxf(KLEINST, b.y / _s.vlak(i).merge(_s.vlak_streepje(i)).size.y))
	_maat = floori(maxf(maat, minf(b.x / alles.x, b.y / alles.y)))
	_pijl = Rect2(0, 0, 36, 27)
	_doel = _kijkplek(Vector2.INF)
	_dicht_doel = _hoe_dichtbij()
	_ligt()

## Waar de schrijfregel rechts begint als er goed gekeken wordt: zo min mogelijk omhoog of omlaag vanaf `nu`, en nooit voorbij het woord.
func _kijkplek(nu: Vector2) -> Vector2:
	var b := (size / PX).floor()
	var r := _deel(_naar, _erboven)
	var alles := _alles()
	if toon_pijl and _naar == 0: alles.size.x += 52.0 / _maat      # rechts van het woord moet ook de groene pijl nog passen
	var uit := Vector2.ZERO
	for as_: int in [0, 1]:
		if alles.size[as_] * _maat <= b[as_] - 2.0 * RUIM: uit[as_] = b[as_] * 0.5 - alles.get_center()[as_] * _maat      # alles past: dan ligt het in het midden
		elif as_ == 0: uit.x = clampf(b.x * 0.5 - r.get_center().x * _maat, b.x - RUIM - alles.end.x * _maat, RUIM - alles.position.x * _maat)
		else:
			var hoogst := RUIM - r.position.y * _maat                        # lager dan dit, en het past boven nog ...
			var laagst := b.y - RUIM - r.end.y * _maat                       # ... en hoger dan dit ook van onderen
			uit.y = hoogst if laagst < hoogst else (hoogst + laagst) * 0.5 if nu.y == INF else clampf(nu.y, hoogst, laagst)
	return uit.round()

## `dichterbij`: mag het bord dichterbij komen als daar een oe-krul hoort? Alleen nodig als het kind hem schrijft.
func kijk_naar(i: int, erboven := false, meteen := false, dichterbij := true) -> void:
	_naar = i
	_erboven = erboven
	_mag_dichterbij = dichterbij
	_van = _nul
	_doel = _kijkplek(_nul)
	_dicht_van = _dichtbij
	_dicht_doel = _hoe_dichtbij()
	_klok = 0.0
	schuift = (_van != _doel or _dicht_van != _dicht_doel) and not meteen and not Hoofd.rust
	if not schuift: _ligt()

func _ligt() -> void:
	schuift = false
	_nul = _doel
	_dichtbij = _dicht_doel
	_klaar_om_te_tekenen()

## Kijken we naar de plek van een oe-krul, een rondje of een vogeltje, dan komt het bord dichterbij: tot hij met een randje van zijn letter mooi in beeld is.
func _hoe_dichtbij() -> Vector3:
	if not erbij.is_empty(): return Vector3(0.0, 0.0, 1.0)
	if not _erboven: return _met_het_vogeltje()
	if not klinker(_naar) in Streken.FIJN_TEKEN: return _met_zijn_lichtjes()
	if not _mag_dichterbij: return _met_het_vogeltje()
	var krul := _vlak_teken(_naar)
	var kop := _s.vlak(_naar).position.y
	var samen := krul.merge(Rect2(krul.position.x, kop, krul.size.x, KRUL_KOP)) if kop > krul.position.y else krul
	var px := _maat * PX                                     # zoveel eenheden is een hele lettermaat nu
	var keer := maxf(1.0, minf(minf(KRUL_HOOG * size.y / (krul.size.y * px), KRUL_GROOT / (px / Schrift.HONDERD)), minf(0.9 * size.y / (samen.size.y * px), 0.8 * size.x / (samen.size.x * px))))
	var minst := minf(KRUL_MINST * size.y / (krul.size.y * px), KRUL_GROOT / (px / Schrift.HONDERD)) if klinker(_naar) != "krul" else 0.0
	if keer < minst:
		keer = minst
		samen = krul
	var ziet := size / (px * keer)
	_midden = samen.get_center() - Vector2(0.0, _snipper(samen.get_center(), ziet))
	if klinker(_naar) == "rondje": _midden.x += _snipper_opzij(_midden, ziet, krul)
	var hier := size * 0.5 - (_doel + _midden * _maat) * PX * keer
	return Vector3(hier.x, hier.y, keer)

## Bij het a-streepje kijkt het bord omhoog, en op een laag vlak vielen de lichtjes van Baa of Jaa er dan onder af; net als Stip zegt dat je naar hun lichtjes moet kijken. Staat er een niet
## helemaal op, dan gaat het bord zoveel naar achteren dat de hele letter erop past, met zijn streepje. Bij de volgende letter komt het weer terug.
func _met_zijn_lichtjes() -> Vector3:
	var straal: float = _s.straal_lichtje(_maat) * PX + NAAST_EEN_LICHTJE - 1.0
	var erop := func(p: Vector2) -> bool: return absf((_doel.y + p.y * _maat) * PX - size.y * 0.5) < size.y * 0.5 - straal
	if Array(_s.letters[_naar]["lichtjes"]).all(erop): return Vector3(0.0, 0.0, 1.0)
	return _naar_achteren(_s.vlak(_naar).merge(_s.vlak_streepje(_naar)), BOVEN_HET_TEKEN if klinker(_naar) != "istreepje" else NAAST_EEN_LICHTJE)

## Zit er al een vogeltje op Alif (of een dubbel-teken op een letter), dan komt dat hoger dan elk ander teken, met zijn streepje erop. Is de letter ernaast aan de beurt (Raa in arnab), of springt het er net op, dan viel het er
## boven half af. Dan gaat het bord zoveel naar achteren dat het er helemaal op staat, samen met de letter waar het om gaat.
func _met_het_vogeltje() -> Vector3:
	var samen := _s.vlak(_naar)
	var zit_er := false
	for k in aantal():
		if not klinker(k) in Schrift.EROP or _letters[k].stand != "goud" or k == _naar and not _erboven: continue
		var hij := _s.vlak(k).merge(_s.vlak_streepje(k))
		if absf((_doel.x + hij.get_center().x * _maat) * PX - size.x * 0.5) > size.x * 0.5: continue      # opzij uit beeld
		samen = samen.merge(hij)
		zit_er = true
	var top := (_doel.y + samen.position.y * _maat) * PX
	if not zit_er or top >= NAAST_EEN_LICHTJE and top + samen.size.y * _maat * PX <= size.y: return Vector3(0.0, 0.0, 1.0)
	return _naar_achteren(samen, BOVEN_HET_TEKEN, VERDERAF_VOGEL)

## Zoveel naar achteren dat dit erop past (in delen van de lettermaat), met zoveel hout erboven.
func _naar_achteren(samen: Rect2, boven: float, hoogstens := VERDERAF) -> Vector3:
	var px := _maat * PX
	var keer := clampf((size.y - BOVEN_HET_TEKEN - NAAST_EEN_LICHTJE) / (samen.size.y * px), hoogstens, 1.0)
	var over := size.y - BOVEN_HET_TEKEN - NAAST_EEN_LICHTJE - samen.size.y * px * keer
	var top := boven + over * 0.5
	var hier := Vector2(size.x * 0.5 * (1.0 - keer), top - (_doel.y * PX + samen.position.y * px) * keer)      # opzij blijft alles om het midden heen staan
	_midden = ((size * 0.5 - hier) / (PX * keer) - _doel) / _maat
	return Vector3(hier.x, hier.y, keer)

## Kijkt het bord naar dit punt, en is er zoveel te zien: steekt er dan onderin nog net een puntje van een letter uit (de linkerarm van Baa)? Dan zoveel hoger, en anders 0.
func _snipper(midden: Vector2, hoeveel: Vector2) -> float:
	var hier := Rect2(midden - hoeveel * 0.5, hoeveel)
	var dik := TekenLicht.DIK / Schrift.HONDERD
	var uit := 0.0
	for i in aantal():
		var t := "%s_%s" % [letter(i)["wie"], letter(i)["vorm"]]
		if Schrijver.bron().has(t): for l: PackedVector2Array in Schrijver.romp(t): for p in l:
			var q := _s.nul(i) + p / Schrift.HONDERD
			if q.x > hier.position.x - dik and q.x < hier.end.x + dik: uit = maxf(uit, hier.end.y - q.y + dik)
	return uit if uit < SNIPPER * hoeveel.y else 0.0

## Hetzelfde aan de zijkant: komt daar nog net een randje van een letter of zijn teken in beeld (de kop van Laam naast zijn rondje), dan kijkt het bord zoveel opzij dat het weg is. Het teken
## dat het kind schrijft blijft er helemaal op. Komt er dan aan de andere kant een randje bij, dan blijft het zoals het is.
func _snipper_opzij(midden: Vector2, hoeveel: Vector2, teken: Rect2) -> float:
	var hier := Rect2(midden - hoeveel * 0.5, hoeveel)
	var er := _randjes(hier)
	var uit := er.x - er.y
	if uit == 0.0 or minf(er.x, er.y) > 0.0 or absf(uit) > SNIPPER * hoeveel.x: return 0.0
	var daar := Rect2(hier.position + Vector2(uit, 0.0), hoeveel)
	return uit if _randjes(daar) == Vector2.ZERO and daar.grow(-3.0 / _maat).encloses(teken) else 0.0

## Hoe ver steekt er in dit stuk van het bord links (x) en rechts (y) iets uit dat niet tot het midden komt? Met de gloed eromheen.
func _randjes(hier: Rect2) -> Vector2:
	var uit := Vector2.ZERO
	var maat := float(_maat)
	for i in aantal(): for wat: String in ["romp", "tekens"]:
		if wat == "tekens" and i == _naar: continue
		var van := INF
		var tot := -INF
		for s in _s.strepen(i, _maat, wat):
			if not hier.intersects(Rect2(Vector2(s.position) / maat, Vector2(s.size) / maat)): continue
			van = minf(van, s.position.x / maat)
			tot = maxf(tot, s.end.x / maat)
		if van == INF: continue
		if van > hier.get_center().x: uit.y = maxf(uit.y, hier.end.x - van + 1.5 / maat)
		elif tot < hier.get_center().x: uit.x = maxf(uit.x, tot - hier.position.x + 1.5 / maat)
	return uit

## De lagen gaan mee als het bord dichterbij komt.
func _klaar_om_te_tekenen() -> void:
	for n: Node2D in _lagen.values():
		n.position = Vector2(_dichtbij.x, _dichtbij.y)
		n.scale = Vector2.ONE * _dichtbij.z
		n.queue_redraw()

## Het kind begint al: dan ligt het bord er meteen.
func lig_stil() -> void: if schuift: kijk_naar(_naar, _erboven, true, _mag_dichterbij)

## De krul staat er: het bord gaat weer terug, en dan ligt hij op zijn plek boven de letter.
func ga_terug() -> void: if _dicht_doel.z > 1.0: kijk_naar(_naar, true, false, false)

func _px() -> float: return PX * _dicht_doel.z * 0.8           # hier zijn de letters dikker, met een rond eind: het gat is wat breder
func _naar_rechts() -> float: return 0.3

## Hier zijn de letters streken met ronde einden, en zijn arm dus ook: hij groeit uit de letter, met dezelfde glans.
func _teken_arm(n: Node2D, i: int, deel: String) -> void: if not _s is Streken: super(n, i, deel)
func _teken_ronde_arm(n: Node2D) -> void:
	if not _s is Streken: return
	var voet := _zet_neer(n, _open)
	var a := _arm(_open)
	var dik := Streken.straal(_maat)
	var van := Vector2(a.position.x - _schuif(_open) + dik * 1.6, a.get_center().y) - voet
	var lijn_ := PackedVector2Array()
	for k in 9: lijn_.append(van + Vector2(-(_reikt() + dik * 0.6) * k / 8.0, sin(_t * 8.0) * _zwaai(dik * 1.4) * (k / 8.0) ** 2))
	LetterWissel.streep(n, [lijn_], dik, TekenLicht.GOUD)
func schaal() -> float: return _maat * PX / Schrift.HONDERD * _dicht_doel.z

## Van kunstpixels vanaf het begin van het woord naar eenheden op dit bord, als het stilligt.
func _op_het_bord(p: Vector2) -> Vector2: return (_doel + p) * PX * _dicht_doel.z + Vector2(_dicht_doel.x, _dicht_doel.y)

func past(i: int, streepje := false) -> Transform2D:
	var p := _nul_teken(i) if streepje else _s.nul(i)
	return Transform2D(0.0, Vector2.ONE * schaal(), 0.0, position + _op_het_bord(p * _maat))

## Waar de letter na deze begint: daar steekt hij zijn arm heen. Vector2.INF = hij houdt niemand vast. In letterhonderdsten vanaf letter i.
func hand(i: int) -> Vector2:
	var ls: Array = _w["letters"]
	if i + 1 >= ls.size() or not ls[i]["vorm"] in ["begin", "midden"]: return Vector2.INF
	var t := "%s_%s" % [ls[i + 1]["wie"], ls[i + 1]["vorm"]]
	return Schrijver.romp(t)[0][0] + (_s.nul(i + 1) - _s.nul(i)) * Schrift.HONDERD if Schrijver.bron().has(t) else Vector2.INF

## Past letter i met zijn klinkerteken in een keer in beeld?
func samen_in_beeld(i: int) -> bool: return heeft_streepje(i) and _s.vlak(i).merge(_s.vlak_streepje(i)).size.y * _maat <= size.y / PX - RUIM

func letter(i: int) -> Dictionary: return _w["letters"][i]
func aantal() -> int: return _letters.size()
func heeft_streepje(i: int) -> bool: return _s.nul_streepje(i) != Vector2.INF
## Welk teken schrijft het kind bij letter i: "streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel" of "".
func klinker(i: int) -> String: return Schrift.klinker(_w, i)
## Waar letter i ligt als het bord stilligt, in eenheden op dit bord.
func vlak_van(i: int) -> Rect2:
	var r := _s.vlak(i)
	return Rect2(_op_het_bord(r.position * _maat), r.size * _maat * PX * _dicht_doel.z)

## Dit beeld ligt onder de letters en op het hout (een gleuf), of erbovenop (wat het kind schrijft).
func tussen(wat: Node, onder: bool) -> void:
	if wat.get_parent() != self: wat.reparent(self, false)
	move_child(wat, 1 if onder else -1)

# ------------------------------------------------------------------ schuiven en tekenen

func _process(delta: float) -> void:
	if schuift:
		_klok = minf(1.0, _klok + delta / SCHUIF_S)
		var ver := smoothstep(0.0, 1.0, _klok)
		_nul = _van.lerp(_doel, ver).round()
		if _dicht_van != _dicht_doel:                        # het midden gaat in een rechte lijn, en het bord wordt daar omheen groter of kleiner
			var keer := lerpf(_dicht_van.z, _dicht_doel.z, ver)
			var m := func(waar: Vector2, d: Vector3) -> Vector2: return (waar + _midden * _maat) * PX * d.z + Vector2(d.x, d.y)
			var hier: Vector2 = (m.call(_van, _dicht_van) as Vector2).lerp(m.call(_doel, _dicht_doel), ver) - (_nul + _midden * _maat) * PX * keer
			_dichtbij = Vector3(hier.x, hier.y, keer)
		schuift = _klok < 1.0
		_klaar_om_te_tekenen()
	super(delta)

## Het hout schuift mee met de letters: de nerven liggen vast aan het woord.
func _teken_hout() -> void:
	if _s == null or size.x < 60.0: return
	var n: Node2D = _lagen["hout"]
	var kleur: Dictionary = TekenGrond.KLEUR[stijl]
	var a := (-Vector2(_dichtbij.x, _dichtbij.y) / _dichtbij.z / PX).floor()      # van dichtbij zie je maar een stuk, en soms net over de rand
	var b := a + (size / PX / _dichtbij.z).ceil() + Vector2.ONE * float(_dichtbij.z != 1.0)
	var lot := RandomNumberGenerator.new()
	if stijl == "lei": TekenGrond.vegen(n, Rect2(Vector2.ZERO, size))
	else: for rij in range(floori((a.y - _nul.y) / RIJ) - 1, ceili((b.y - _nul.y) / RIJ) + 1):
		lot.seed = hash(rij) + 11
		var y := rij * RIJ + lot.randi_range(0, 2)
		if posmod(rij * RIJ + 40, PLANK) < RIJ: _streep(n, a.x, b.x - a.x, y, kleur["naad"])
		for k in 3:
			var lang := lot.randi_range(10, 64)
			var x := floorf(_nul.x) + lot.randi_range(0, TEGEL - 1)
			x = fposmod(x, TEGEL) - lang
			if x < b.x and lot.randf() < 0.8: _streep(n, x, lang, y, kleur["nerf"])
	if lijn: for k in range(floori(a.x / 9.0) - 1, ceili(b.x / 9.0) + 1): _streep(n, k * 9.0 + fposmod(_nul.x, 9.0), 5.0, 0.0, kleur["regel"])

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

## En om dezelfde reden gloeit er geen letter: hij wordt groter, en wat er niet klinkt wordt stiller.
func _mag_gloeien() -> bool: return false
func _groei_teken() -> float: return 1.12                    # het is al groot, en er is boven niet veel plaats

## Met een krul boven zijn kop zou een letter tegen de bovenrand springen: dan springt hij maar zo hoog als er plaats is.
func _springt_zo_hoog(i: int) -> float:
	if not klinker(i) in Streken.FIJN_TEKEN or _letters[i].stand != "goud": return 1.0
	var kop := -minf(_s.vlak(i).position.y, _s.vlak_streepje(i).position.y) * _maat
	return clampf((_nul.y - kop - 2.0) / (0.22 * kop + 9.0), 0.0, 1.0)

func _teken_hokjes() -> void: pass
func _teken_plaatje() -> void: pass

func _teken_pijl(n: Node2D) -> void:
	if not toon_pijl: return
	_pijl.position = Vector2(_nul.x + 12.0, _nul.y - 46.0)
	super(n)
