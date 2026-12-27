# SPDX-License-Identifier: GPL-3.0-or-later
class_name Streken
extends Schrift
## Een woord zoals je het schrijft: pennenstreken van een dikte, in plaats van de letters uit het lettertype. Overal te gebruiken waar een Schrift past (Bord.zet_los), en elke
## letter ligt op precies dezelfde plek. Voor het bord onder de hand (ui/tekenbord.gd) en voor het bord dat het kind zelf schildert (ui/eigenbord.gd).
##   var s := Streken.van_woord(Woorden.woord("naar"))         de streken uit kern/letters.json; null = een van de letters heeft er geen
##   var s := Streken.leeg(Woorden.woord("naab"), verf)        nog niets, in deze kleur (STIJL). Dan s.zet(0, lijnen, puntjes) en s.zet_streepje(0, lijnen)
## Achter een stijl mag "+1", "+2" of "+12" staan: de vorige of de volgende letter ligt er al, en dan loopt de glans door in zijn arm.
## Lijnen en puntjes staan in letterhonderdsten van het hele woord: (0, 0) = rechts, op de schrijfregel, y omlaag. s.van_letter(1) brengt de streken van een letter daarheen.

const DIK := 10.5                      ## halve dikte van een streek, in letterhonderdsten: net als in het tekenvlak
const DIK_KRUL := 7.0                  ## die van de oe-krul, het rondje, het vogeltje en het dubbel-teken: met de gewone dikte loopt hun lus dicht
const FIJN_TEKEN := ["krul", "rondje", "vogeltje", "dubbel", "alifje"]      ## (en het kleine Alifje, omdat het maar klein is)
const GAT := 1.12                      ## een lichtje is iets dikker

var woord_ := ""                       ## welk woord dit is (woorden.json)
var gewoon: Schrift                    ## hetzelfde woord uit het lettertype: daar komt vandaan waar elke letter ligt
var verf := {}                         ## de kleur van de letters, zoals in STIJL; leeg = goud, met dezelfde glans als in het tekenvlak
var vormen: Array = []                 ## per letter: los begin midden eind
var lijnen: Array = []                 ## per letter: [streek, ...]
var tekens: Array = []                 ## per letter: de streken van zijn klinkerteken ...
var klinkers: Array = []               ## ... en welk dat is: "streepje", "krul", "istreepje" of ""
var _oud: Array = []                   ## plaatjes van net: een bord dat ze nog in beeld heeft tekent pas straks opnieuw

func _init(w: Dictionary) -> void:
	woord_ = w["latijn"]
	gewoon = Schrift.van(w)
	for i in gewoon.letters.size():
		var l := gewoon.letters[i]
		letters.append({"romp": l["romp"], "tekens": l["tekens"], "lichtjes": PackedVector2Array(), "vlak": l["vlak"], "links": l["links"], "rechts": l["rechts"]})
		vormen.append(w["letters"][i]["vorm"])
		lijnen.append([])
		tekens.append([])
		klinkers.append(Schrift.klinker(w, i))

static func van_woord(w: Dictionary) -> Schrift:
	var sleutel := "~" + str(w["teken"])
	if not _bekend.has(sleutel):
		var ls: Array = w["letters"]
		if not ls.all(func(l: Dictionary) -> bool: return Schrijver.bron().has("%s_%s" % [l["wie"], l["vorm"]])): return null
		var s := Streken.new(w)
		for i in ls.size():
			var t := "%s_%s" % [ls[i]["wie"], ls[i]["vorm"]]
			var l := Schrijver.romp(t).map(func(q: PackedVector2Array) -> PackedVector2Array: return s.van_letter(i) * q)
			if i + 1 < ls.size() and ls[i]["vorm"] in ["begin", "midden"]:      # hij steekt zijn arm uit tot aan zijn buur
				l[0].append(s.van_letter(i + 1) * Schrijver.romp("%s_%s" % [ls[i + 1]["wie"], ls[i + 1]["vorm"]])[0][0])
			s.zet(i, l, s.van_letter(i) * Schrijver.puntjes(t))
			if s.klinkers[i] != "": s.zet_streepje(i, _teken_van(s, i))
		_bekend[sleutel] = s
	return _bekend[sleutel]

## De streken van het klinkerteken van letter i, in het hele woord. Zit er een vogeltje op Alif, of een dubbel-teken op een letter, dan staat dat achteraan, en ervoor zijn streepje (of zijn
## krul), als dat erop zit.
static func _teken_van(s: Streken, i: int) -> Array:
	var zelf: String = s.klinkers[i] if s.klinkers[i] in EROP else ""
	var onder := Transform2D(0.0, s.gewoon.nul_vogel(i) * HONDERD) if s.gewoon.nul_vogel(i) != Vector2.INF else Transform2D()
	if zelf == "dubbel" and s.gewoon.letters[i]["tekens"].size() < 2: return [onder * Schrijver.romp("dubbel_boven")[0]]
	var wat: String = s.klinkers[i] if zelf == "" else "streepje" if zelf == "vogeltje" or s.gewoon.letters[i]["tekens"][0][0] == 172 else "krul"
	var uit := Schrijver.romp(Schrijver.KLINKERS[wat]).map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, s.gewoon.nul_streepje(i) * HONDERD) * l)      # de an-streepjes zijn er twee
	if s.gewoon.nul_vogel(i) != Vector2.INF: uit.append(onder * Schrijver.romp("vogeltje_boven" if zelf != "dubbel" else "dubbel_boven")[0])
	return uit

static func leeg(w: Dictionary, verf_: Dictionary) -> Streken:
	var s := Streken.new(w)
	s.verf = verf_
	return s

## Van de streken van letter i (kern/letters.json), of van het klinkerteken dat het kind daar schrijft, naar het hele woord.
func van_letter(i: int, streepje := false) -> Transform2D: return Transform2D(0.0, (gewoon.nul(i) if not streepje else gewoon.nul_vogel(i) if klinkers[i] in EROP else gewoon.nul_streepje(i)) * HONDERD)
func nul(i: int) -> Vector2: return gewoon.nul(i)            # ook van Laam en Alif die knuffelen: anders begint de pijl van Laam naast het vlak
func nul_vogel(i: int) -> Vector2: return gewoon.nul_vogel(i)

func zet(i: int, l: Array, puntjes := PackedVector2Array()) -> void:
	lijnen[i] = l
	letters[i]["lichtjes"] = Transform2D(0.0, Vector2.ONE / HONDERD, 0.0, Vector2.ZERO) * puntjes
	letters[i]["vlak"] = _maat_van(l + ([puntjes] if not puntjes.is_empty() else []))
	_vergeet()

func zet_streepje(i: int, l: Array) -> void:
	tekens[i] = l
	_vergeet()

## Waar twee letters elkaar raken verandert er ook iets bij de buur: alle plaatjes moeten opnieuw.
func _vergeet() -> void:
	_strepen = {}
	_oud = (_oud + [_platen]).slice(-6)
	_platen = {}

## Staat deze letter er al?
func staat(i: int) -> bool: return not lijnen[i].is_empty()

## Letter i en zijn buren pakken elkaars hand: zit er een gat tussen de arm van de ene en het begin van de andere, dan komt er een streekje bij. Het kind schreef ze los van elkaar.
func geef_hand(i: int) -> void:
	for a in [i - 1, i]:
		if a < 0 or a + 1 >= lijnen.size() or not _houdt_vast(a) or not staat(a) or not staat(a + 1): continue
		var arm := Vector2(INF, 0.0)                         # het eind van een streek dat het verst naar links steekt
		for l: PackedVector2Array in lijnen[a]: for p: Vector2 in [l[0], l[-1]]: if p.x < arm.x: arm = p
		var buur := Vector2.INF
		for l: PackedVector2Array in lijnen[a + 1]: for p in l: if p.distance_to(arm) + absf(p.y - arm.y) < buur.distance_to(arm) + absf(buur.y - arm.y): buur = p
		if buur.distance_to(arm) > DIK * 1.2: lijnen[a].append(PackedVector2Array([arm, buur]))
	_vergeet()

static func _maat_van(l: Array, dik := DIK) -> Rect2:
	var k := Schrijver.kader(l).grow(dik)
	return Rect2(k.position / HONDERD, k.size / HONDERD)

func kader() -> Rect2:
	var r: Rect2 = letters[0]["vlak"]
	for i in letters.size():
		r = r.merge(letters[i]["vlak"])
		if not letters[i]["tekens"].is_empty(): r = r.merge(vlak_streepje(i))
	return r

func vlak_streepje(i: int) -> Rect2: return _maat_van(tekens[i], _dik_teken(i)) if not tekens[i].is_empty() else gewoon.vlak_streepje(i)
func _dik_teken(i: int) -> float: return DIK_KRUL if klinkers[i] in FIJN_TEKEN or gewoon.nul_vogel(i) != Vector2.INF else DIK      # onder Alif staat het vogeltje vlak boven zijn i-streepje (ilaa)

static func straal(maat: int, dik := DIK) -> int: return maxi(1, roundi(dik * maat / HONDERD))
func straal_lichtje(maat: int) -> int: return maxi(1, roundi(DIK * GAT * maat / HONDERD))

# ------------------------------------------------------------------ van streek naar kunstpixels

## Alle kunstpixels waar de kwast langs kwam, als liggende streepjes.
func strepen(i: int, maat: int, wat := "romp") -> Array[Rect2i]:
	var k := [i, maat, wat]
	if not _strepen.has(k): _strepen[k] = _langs(lijnen[i], maat, straal(maat)) if wat == "romp" else _langs(tekens[i], maat, straal(maat, _dik_teken(i)))
	return _strepen[k]

## De omtrek van elke streek, met ronde einden, en die gevuld: dat gaat veel vlugger dan stip voor stip.
static func _langs(l: Array, maat: int, r: int) -> Array[Rect2i]:
	var vlakken: Array[PackedVector2Array] = []
	for s: PackedVector2Array in l:
		var p := Transform2D(0.0, Vector2.ONE * maat / HONDERD, 0.0, Vector2(0.5, 0.5)) * s      # het midden van een kunstpixel
		if p.size() == 1: p.append(p[0] + Vector2(0.01, 0.0))
		vlakken.append_array(Geometry2D.offset_polyline(p, r + 0.35, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND))
	return vul_vlakken(vlakken)

func _strepen_van(i: int, maat: int, stijl: String) -> Array[Rect2i]: return super(i, maat, stijl.get_slice("+", 0))

func _beelden(i: int, maat: int, stijl_: String, om: Rect2i) -> Array[Image]:
	var stijl := stijl_.get_slice("+", 0)
	if verf.is_empty() and stijl in ["goud", "kaal", "streepje", "dof"] and straal(maat) > 4: return _glans(i, maat, stijl, om, stijl_.get_slice("+", 1) if "+" in stijl_ else "")
	if verf.is_empty() or not stijl in ["goud", "kaal", "streepje"]: return super(i, maat, stijl, om)
	var samen: Array[Rect2i] = []
	for k in letters.size(): samen.append_array(strepen(k, maat, "romp") + strepen(k, maat, "tekens"))
	return relief(_strepen_van(i, maat, stijl), om, verf, samen)

## Rond en glanzend, zoals de gouden letter van het tekenvlak (ui/tekenlicht.gd).
const DOF := {"rand": Color("54486a"), "diep": Color("756b8d"), "vol": Color("8d84a3"), "licht": Color("a199b6")}
func _glans(i: int, maat: int, stijl: String, om: Rect2i, buren: String) -> Array[Image]:
	var kleur: Dictionary = DOF if stijl == "dof" else TekenLicht.GOUD
	var teken_: Array = tekens[i] if stijl in ["goud", "streepje"] else []
	var delen := []                                          # [streken, met de arm van zijn buren erbij, straal]: het klinkerteken apart als dat dunner is
	if stijl != "streepje":
		var erbij: Array = teken_ if _dik_teken(i) == DIK else []
		var alle: Array = lijnen[i] + erbij
		var hand_in_hand := alle.duplicate()                 # de glans loopt door in de arm van zijn buur: zo zie je geen naad
		if "1" in buren and i > 0 and _houdt_vast(i - 1): hand_in_hand.append_array(lijnen[i - 1])
		if "2" in buren and i + 1 < lijnen.size() and _houdt_vast(i): hand_in_hand.append_array(lijnen[i + 1])
		delen.append([alle, hand_in_hand, straal(maat)])
	if not teken_.is_empty() and (stijl == "streepje" or _dik_teken(i) != DIK): delen.append([teken_, teken_, straal(maat, _dik_teken(i))])
	var rand := _leeg(om.size, kleur["rand"])
	var vul := _leeg(om.size, kleur["vol"])
	for d: Array in delen:
		var r: int = d[2]
		var glans := _leeg(om.size, kleur["vol"])
		for q: Array in [[r - 1, "diep", Vector2i.ZERO], [r - 2, "vol", Vector2i(0, -1)], [r / 2 - 1, "licht", Vector2i(-r / 6, -r / 4)]]:
			for s: Rect2i in _langs(d[1], maat, maxi(1, q[0])): glans.fill_rect(Rect2i(s.position + q[2] - om.position, s.size), kleur[q[1]])
		vul.blit_rect_mask(glans, _stempel(_langs(d[0], maat, maxi(1, r - 1)), om, kleur["vol"]), _heel(vul), Vector2i.ZERO)
		for s: Rect2i in _langs(d[0], maat, r): rand.fill_rect(Rect2i(s.position - om.position, s.size), kleur["rand"])
	return [rand, vul]

## Houdt letter i de volgende vast?
func _houdt_vast(i: int) -> bool: return vormen[i] in ["begin", "midden"]
