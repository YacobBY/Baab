# SPDX-License-Identifier: GPL-3.0-or-later
class_name Opschrift
extends Node2D
## De letters op een bord dat in de plek hangt, klein en schuin mee met de muur. Hangt in het toneel: alle maten zijn kunstpixels.
##   var o := Opschrift.maak("baab", {"midden": [62, 118], "breed": 40, "hoog": 14, "helling": -0.5})      ook een losse letter: maak("raa", ...)
##   o.brom()      o.wakker()      o.dof()           het hele woord
##   for i in o.waar("baa"): o.wek(i)                letter voor letter: deze wordt goud, met zijn lichtje      o.is_wakker(i)
##   o.wacht = [1]                                   letter 1 wacht nog op zijn klinkerteken: wordt hij wakker, dan zonder ("kaal"). Met o.wakker() heeft hij het
##   o.midden(i)   o.lichtjes(i)                     waar letter i staat, en waar zijn lichtjes horen, in kunstpixels van de plek
## Een letter die slaapt heeft geen lichtje en geen klinkerteken. Klinkertekens nemen veel plaats in: op een bord om letters op te wekken staan ze er daarom alleen
## bij als de letters er niet kleiner van worden. Een leeswoord heeft ze altijd. Staat er een leeswoord op een bord waar alleen letters op gewekt worden (het boek op de wand van Baba:
## dat leest het kind pas in verhaal 3, op een ander bord), dan heeft dat bord in zijn gegevens "wek": true.
## Op een klein bord kan de bovenste rij van een oe-krul of een dubbel-teken eraf vallen. Met "heel": true in de gegevens groeit het plaatje mee, en blijft de rest waar het was. De borden van verhaal 1 tot en met 3
## hebben het niet: die staan online, en blijven op het beeldpunt gelijk.

var woord := ""
var gegevens := {}
var letters: Array[String] = []        ## wie er staan, van rechts naar links: ["baa", "alif", "baa"]
var standen: Array[String] = []        ## en hoe: "dof", "goud", of "kaal": goud, maar zijn klinkerteken mist nog
var wacht: Array = []                  ## de nummers van wie nog op zijn klinkerteken wacht
var zelf := false                      ## dit bord schrijft het kind straks zelf: het slaapt door als er letters gewekt worden
var _was: Array[String] = []           ## zo stonden ze er net nog bij ...
var _deel := 1.0:                      ## ... en zo ver zijn ze al, 0 tot 1
	set(w):
		_deel = w
		queue_redraw()
var _bromt := 0.0
var _t := 0.0
var _gaat: Tween

## Zo klein valt een letter uit het lettertype uit elkaar. De leeswoorden zijn daarom met de hand getekend, uit deze stukken, in kunstpixels: [x, y, breed, hoog].
const STUK := {
	"tand": [[37, 4, 1, 1], [36, 5, 2, 5], [24, 10, 13, 2], [36, 10, 1, 1]],      # Baa en Noen vooraan zijn hetzelfde tandje
	"alif": [[22, 1, 2, 10], [23, 11, 2, 1]],
	"baa": [[18, 4, 1, 1], [17, 5, 2, 5], [16, 9, 2, 2], [4, 11, 13, 1], [3, 10, 14, 1], [2, 9, 2, 1], [1, 5, 2, 5], [2, 4, 1, 1]],
	"raa": [[17, 7, 1, 1], [17, 8, 2, 4], [16, 11, 3, 1], [16, 12, 2, 1], [15, 13, 3, 1], [13, 14, 4, 1], [9, 15, 6, 1], [8, 16, 5, 1]],
	"streepje": [[34, 1, 3, 1], [32, 2, 3, 1], [30, 3, 3, 1]],
}
## Per letter: [stuk, zoveel naar rechts, zijn lichtje (2 bij 2) of [], zijn a-streepje: [zoveel naar rechts, zoveel omlaag] of []].
const KLEIN := {
	"baab": {"maat": [40, 17], "letters": [["tand", 0, [30, 14], [0, 0]], ["alif", 0, [], []], ["baa", 0, [9, 14], []]]},
	"naab": {"maat": [40, 17], "letters": [["tand", 0, [30, 6], [0, -1]], ["alif", 0, [], []], ["baa", 0, [9, 14], []]]},
	"naar": {"maat": [32, 18], "letters": [["tand", -7, [23, 6], [-7, -1]], ["alif", -7, [], []], ["raa", -7, [], []]]},
	"ranaa": {"maat": [30, 18], "letters": [["raa", 9, [], [-7, 1]], ["tand", -18, [12, 6], [-18, -1]], ["alif", -18, [], []]]},
	"baabaa": {"maat": [38, 17], "letters": [["tand", -1, [29, 14], [-1, 0]], ["alif", -1, [], []], ["tand", -20, [10, 14], [-20, 0]], ["alif", -20, [], []]]},
}
const GENOEG := 24                     ## vanaf deze lettermaat zijn de lijnen van het lettertype zelf dik genoeg
## Klinkertekens zijn op zo'n bordje een vlekje van vijf kunstpixels: ook die zijn met de hand getekend. De krul met zijn lus open, net een kleine Waaw. Tot en met deze lettermaat.
const TEKENTJES := {
	"streepje": [23, ["...##", ".###.", "##..."]],
	"istreepje": [23, ["...##", ".###.", "##..."]],
	"krul": [27, ["..##.", ".#..#", ".#..#", "..###", "....#", "...#.", "###.."]],
	"rondje": [40, [".###.", "#...#", "#...#", "#...#", ".###."]],      # met een open gat: loopt dat dicht, dan lijkt het een lichtje
	"vogeltje": [30, ["....##", "..###.", "###...", "......", "..###.", ".##...", ".##...", "..####", "####.."]],      # met zijn streepje erop
	"dubbel": [40, ["......#", "#..#..#", "#..#..#", "##.#.##", ".##.##."]],      # twee open kuiltjes, en geen Sien
	"alifje": [30, ["##", "##", "##", "##", "##", "##"]],      # rechtop, en dikker dan het a-streepje ernaast
	"dubbel_streepje": [40, ["....##.", "..###..", ".##....", ".......", "......#", "#..#..#", "#..#..#", "##.#.##", ".##.##."]],
}
const OPZIJ: Array[float] = [0.125, -0.125, 0.25, -0.25, 0.375, -0.375, 0.5]      ## kunstpixels: zoveel mag een letter opschuiven om heel te blijven, het minste eerst
const GROOT := 64                      ## op deze lettermaat is elke tand te zien: zoveel horen het er te zijn
const ALS_EERST := ["manaara"]         ## het stadsbord staat online: dat blijft precies zoals het was
const TOT := 0.6                       ## s: zo lang duurt het voor een heel woord goud of dof is ...
const EEN := 0.28                      ## ... en voor een letter

static var _kas := {}

static func maak(woord_: String, gegevens_: Dictionary) -> Opschrift:
	var o := Opschrift.new()
	o.woord = woord_
	o.gegevens = gegevens_
	o.letters.assign(Woorden.woord(woord_).get("letters", [{"wie": woord_}]).map(func(l: Dictionary) -> String: return l["wie"]))
	for _l in o.letters: o.standen.append("dof")
	o._was = o.standen.duplicate()
	o.position = Vector2(gegevens_["midden"][0], gegevens_["midden"][1])
	o.z_index = 3000
	o.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return o

# ------------------------------------------------------------------ slapen en wakker worden

## Welke letters van dit woord zijn deze? `alleen_dof`: en slapen nog.
func waar(letter: String, alleen_dof := false) -> Array: return range(letters.size()).filter(func(i: int) -> bool: return letters[i] == letter and (not alleen_dof or standen[i] == "dof"))
func is_wakker(i := -1) -> bool: return standen[i] != "dof" if i >= 0 else not "dof" in standen

func brom() -> void: if not is_wakker(): _bromt = 1.6
func wakker(meteen := false) -> void:
	wacht = []
	_zet(range(letters.size()), "goud", 0.0 if meteen else TOT)
func dof() -> void: _zet(range(letters.size()), "dof", 0.35)
func wek(i: int, meteen := false) -> void: _zet([i], "kaal" if i in wacht else "goud", 0.0 if meteen else EEN)

func _zet(wie: Array, stand: String, s: float) -> void:
	if _gaat != null: _gaat.kill()                       # wat nog bezig was is er dan meteen
	_was = standen.duplicate()
	for i: int in wie: standen[i] = stand
	_deel = 1.0 if Hoofd.rust or s <= 0.0 or not is_inside_tree() else 0.0
	if _deel == 1.0: return
	_gaat = create_tween()
	_gaat.tween_property(self, "_deel", 1.0, s)

## Rekent alvast uit hoe dit bord eruitziet als deze letters een voor een wakker worden: straks gaat dat dan zonder haperen.
func maak_klaar(erbij: Array) -> void:
	var zo := standen.duplicate()
	for l: String in [""] + erbij:
		for i in letters.size(): if letters[i] == l: zo[i] = "kaal" if i in wacht else "goud"
		_beeld(woord, int(gegevens["breed"]), int(gegevens["hoog"]), float(gegevens["helling"]), zo, gegevens.get("wek", false))

func _process(delta: float) -> void:
	if _bromt <= 0.0: return
	_t += delta
	_bromt = maxf(0.0, _bromt - delta)
	queue_redraw()

# ------------------------------------------------------------------ hoe groot, en waar alles staat

static func _schrift(woord_: String) -> Schrift: return Schrift.letter(woord_) if Woorden.woord(woord_).is_empty() else Schrift.woord(woord_)

## Om de letters met hun lichtjes heen, in delen van de lettermaat; `met` = met klinkertekens.
static func _kader(s: Schrift, met: bool) -> Rect2:
	if met: return s.kader()
	var r := s.vlak(0)
	for i in s.letters.size(): r = r.merge(s.vlak(i))
	return r

## Hoe dit woord op zo'n bord past: {"klein": met de hand getekend} of {"maat": lettermaat, "met": met klinkertekens}.
static func _past(woord_: String, breed: int, hoog: int, wek_ := false) -> Dictionary:
	var k := ["past", woord_, breed, hoog, wek_]
	if not _kas.has(k):
		var s := _schrift(woord_)
		var met := s.past(Vector2(breed, hoog))
		if KLEIN.has(woord_) and met < GENOEG and breed >= int(KLEIN[woord_]["maat"][0]) - 2: _kas[k] = {"klein": true}
		else:
			var r := _kader(s, false).size
			var kaal := floori(minf(breed / r.x, hoog / r.y))
			var lees: bool = Woorden.woord(woord_).get("leesbaar", false) and not wek_
			_kas[k] = {"klein": false, "met": lees or kaal <= met, "maat": met if lees else kaal}
	return _kas[k]

func _hoe() -> Dictionary: return _past(woord, int(gegevens["breed"]), int(gegevens["hoog"]), gegevens.get("wek", false))

## Van een punt vanaf het midden van het rechte woord naar de plek: het bord hangt schuin.
func _op_de_muur(p: Vector2) -> Vector2: return position + Vector2(p.x, p.y + p.x * float(gegevens["helling"]))

## Waar de lichtjes van dit woord horen (of alleen die van letter i), in kunstpixels van de plek: daar zitten ze 's nachts, daar vliegen ze weg, en daar komen ze terug.
func lichtjes(i := -1) -> Array[Vector2]:
	var uit: Array[Vector2] = []
	var h := _hoe()
	for n: int in (range(letters.size()) if i < 0 else [i]):
		if h["klein"]:
			var q: Array = KLEIN[woord]["letters"][n][2]
			if not q.is_empty(): uit.append(_op_de_muur(Vector2(q[0] + 1.0, q[1] + 1.0) - _half()))
		else:
			var s := _schrift(woord)
			for p in s.lichtjes(n, h["maat"]): uit.append(_op_de_muur(p - _kader(s, h["met"]).get_center() * float(h["maat"])))
	return uit

func _half() -> Vector2: return Vector2(KLEIN[woord]["maat"][0], KLEIN[woord]["maat"][1]) * 0.5

## Het midden van letter i, in kunstpixels van de plek.
func midden(i: int) -> Vector2:
	var h := _hoe()
	if h["klein"]:
		var vorm := _romp(KLEIN[woord]["letters"][i])
		var r := vorm[0]
		for q in vorm: r = r.merge(q)
		return _op_de_muur(Vector2(r.position) + Vector2(r.size) * 0.5 - _half())
	var s := _schrift(woord)
	return _op_de_muur((s.vlak(i).get_center() - _kader(s, h["met"]).get_center()) * float(h["maat"]))

# ------------------------------------------------------------------ tekenen

static func _rechthoeken(stuk: String, dx: int, dy := 0) -> Array[Rect2i]:
	var uit: Array[Rect2i] = []
	for q: Array in STUK[stuk]: uit.append(Rect2i(q[0] + dx, q[1] + dy, q[2], q[3]))
	return uit
static func _romp(l: Array) -> Array[Rect2i]: return _rechthoeken(l[0], l[1])

## Het woord in een plaatje, kolom voor kolom verschoven zodat het met de muur meeloopt. Per letter een stand: dof, goud, of weg.
static func _beeld(woord_: String, breed: int, hoog: int, helling: float, standen_: Array, wek_ := false, heel_ := false) -> ImageTexture:
	var k := [woord_, breed, hoog, helling, " ".join(standen_), wek_, heel_]
	if not _kas.has(k):
		var h := _past(woord_, breed, hoog, wek_)
		var recht := _met_de_hand(woord_, standen_) if h["klein"] else _schrift(woord_).teken(h["maat"], standen_) if woord_ in ALS_EERST else _uit_het_lettertype(_schrift(woord_), h["maat"], standen_, h["met"], _klinkers(woord_) if not wek_ else [], heel_)
		var b := recht.get_width()
		var op := ceili(absf(helling) * b)
		var uit := Image.create_empty(b, recht.get_height() + op, false, Image.FORMAT_RGBA8)
		for x in b: uit.blit_rect(recht, Rect2i(x, 0, 1, recht.get_height()), Vector2i(x, roundi(x * helling) + (op if helling < 0.0 else 0)))
		_kas[k] = ImageTexture.create_from_image(uit)
	return _kas[k]

## Per letter zijn klinkerteken. De leeswoorden van verhaal 1 hebben hun eigen tekening: die blijven zoals ze zijn.
static func _klinkers(woord_: String) -> Array:
	if KLEIN.has(woord_) or not Woorden.woord(woord_).get("leesbaar", false): return []
	return range(Woorden.woord(woord_)["letters"].size()).map(func(i: int) -> String: return Schrift.klinker(Woorden.woord(woord_), i))

static func _met_de_hand(woord_: String, standen_: Array) -> Image:
	var k: Dictionary = KLEIN[woord_]
	var om := Rect2i(-1, -1, int(k["maat"][0]) + 2, int(k["maat"][1]) + 2)
	var ls: Array = k["letters"]
	var samen: Array[Rect2i] = []
	for i in ls.size(): samen.append_array(_vorm(ls[i], standen_[i] == "goud"))
	var lagen := []
	for i in ls.size(): if standen_[i] != "weg": lagen.append(Schrift.relief(_vorm(ls[i], standen_[i] == "goud"), om, Schrift.STIJL[standen_[i]], samen))
	var uit := _op_elkaar(lagen, om)
	for i in ls.size(): if standen_[i] in ["goud", "kaal"] and not ls[i][2].is_empty(): _stip(uit, Vector2i(ls[i][2][0], ls[i][2][1]) - om.position)
	return uit

## De romp van een letter, en als hij wakker is zijn a-streepje.
static func _vorm(l: Array, wakker_: bool) -> Array[Rect2i]:
	var uit := _romp(l)
	if wakker_ and not l[3].is_empty(): uit.append_array(_rechthoeken("streepje", l[3][0], l[3][1]))
	return uit

## Het klinkerteken van letter i, als liggende streepjes. Op een klein bord komt een met de hand getekend tekentje op dezelfde plek; onderaan net zo hoog, want daaronder zitten soms
## lichtjes.
static func _tekentje(s: Schrift, i: int, maat: int, klinker: String) -> Array[Rect2i]:
	var gewoon := s.strepen(i, maat, "tekens")
	if klinker == "dubbel" and s.letters[i]["tekens"].size() > 1: klinker = "dubbel_streepje"
	if gewoon.is_empty() or not TEKENTJES.has(klinker) or maat > int(TEKENTJES[klinker][0]): return gewoon
	var om := gewoon[0]
	for q in gewoon: om = om.merge(q)
	var vorm: Array = TEKENTJES[klinker][1]
	var hoek := Vector2i(roundi(om.position.x + (om.size.x - str(vorm[0]).length()) * 0.5), om.end.y - vorm.size())
	var uit: Array[Rect2i] = []
	for y in vorm.size(): for x in str(vorm[y]).length(): if vorm[y][x] == "#": uit.append(Rect2i(hoek + Vector2i(x, y), Vector2i.ONE))
	return uit

## De streepjes van een letter, in een stuk en met al zijn tanden. Zo klein valt een dunne bocht soms net tussen twee kunstpixels: dan ligt de kom van Noen los van zijn arm, of ligt er
## naast Baa een los stipje, en een stip is hier een letter. Of het tandje van een Taa die slaapt valt weg: dan staat er een letter minder. Een achtste kunstpixel opzij is meestal genoeg.
static func _heel(s: Schrift, i: int, maat: int) -> Array[Rect2i]:
	var k := [s, i, maat]
	if not _kas.has(k): _kas[k] = _zoek_heel(s, i, maat)
	return _kas[k]
static func _zoek_heel(s: Schrift, i: int, maat: int) -> Array[Rect2i]:
	var uit := s.strepen(i, maat)
	if maat >= GENOEG or _is_heel(s, i, uit): return uit
	for d in OPZIJ:
		var l := Schrift._vul(s.letters[i]["romp"].map(func(q: Array) -> Array: return [q[0], q[1] + Vector2(d / maat, 0.0)]), maat)
		if _is_heel(s, i, l): return l
	return uit
static func _is_heel(s: Schrift, i: int, l: Array[Rect2i]) -> bool: return _stukken(l) < 2 and _toppen(l, 1) >= _toppen(s.strepen(i, GROOT), GROOT / 20)

## Zoveel toppen heeft deze vorm langs de bovenkant, van minstens `diep` hoog: Sien drie tanden, Taa in het midden een. Een platte streep heeft er geen.
static func _toppen(l: Array[Rect2i], diep: int) -> int:
	var hoog := {}                                       # per kolom: tot waar de vorm komt
	for r in l: for x in range(r.position.x, r.end.x): hoog[x] = maxi(hoog.get(x, -r.position.y), -r.position.y)
	var kolommen := hoog.keys()
	kolommen.sort()
	if hoog.is_empty() or hoog.values().max() - hoog.values().min() < diep: return 0      # zo klein dat er van de letter niets over is
	var n := 0
	var op := true                                       # omhoog, naar een top; anders omlaag, naar een dal
	var tot: int = hoog[kolommen[0]]
	for x: int in kolommen:
		var h: int = hoog[x]
		tot = maxi(tot, h) if op else mini(tot, h)
		if absi(tot - h) < diep: continue
		if op: n += 1
		op = not op
		tot = h
	return n + int(op)

## In hoeveel losse stukken ligt deze vorm? Streepjes die elkaar raken horen bij elkaar, ook als het maar met een hoekje is.
static func _stukken(l: Array[Rect2i]) -> int:
	var groep := range(l.size())
	for a in l.size(): for b in a:
		if groep[a] == groep[b] or absi(l[a].position.y - l[b].position.y) > 1 or l[a].position.x > l[b].end.x or l[b].position.x > l[a].end.x: continue
		var weg: int = groep[b]
		for k in groep.size(): if groep[k] == weg: groep[k] = groep[a]
	var uit := {}
	for g: int in groep: uit[g] = true
	return uit.size()

## `met`: een letter die wakker is heeft ook zijn klinkerteken.
static func _uit_het_lettertype(s: Schrift, maat: int, standen_: Array, met: bool, klinkers: Array = [], heel_ := false) -> Image:
	var k := _kader(s, met)
	var om := Rect2i(Rect2(k.position * maat, k.size * maat).grow(2.0))
	var vormen := []
	var samen: Array[Rect2i] = []
	for i in s.letters.size():
		var vorm := _heel(s, i, maat).duplicate()
		if met and standen_[i] == "goud": vorm.append_array(_tekentje(s, i, maat, str(klinkers[i]) if i < klinkers.size() else ""))
		vormen.append(vorm)
		samen.append_array(vorm)
	if heel_:                                              # boven en onder evenveel erbij: dan blijft het midden waar het was
		var steekt_uit := 0
		for r in samen: steekt_uit = maxi(steekt_uit, maxi(om.position.y + 1 - r.position.y, r.end.y + 1 - om.end.y))
		om = om.grow_individual(0, steekt_uit, 0, steekt_uit)
	var lagen := []
	for i in s.letters.size(): if standen_[i] != "weg": lagen.append(Schrift.relief(vormen[i], om, Schrift.STIJL[standen_[i]], samen))
	var uit := _op_elkaar(lagen, om)
	var groot := stip(maat)
	for i in s.letters.size(): if standen_[i] in ["goud", "kaal"]: for p in s.lichtjes(i, maat): _stip(uit, Vector2i((p - Vector2(groot - 1, groot - 1) * 0.5).floor()) - om.position, groot)
	return uit

## Zoveel kunstpixels is een lichtje breed bij deze lettermaat.
static func stip(maat: int) -> int: return maxi(2, roundi(maat * 0.115))

## Eerst van elke letter de rand, dan van elke letter de vulling: waar ze elkaar vasthouden is dan geen kant te zien.
static func _op_elkaar(lagen: Array, om: Rect2i) -> Image:
	var uit := Schrift._leeg(om.size, Schrift.STIJL["goud"]["rand"])
	for laag in 2: for b: Array in lagen: uit.blit_rect_mask(b[laag], b[laag], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
	return uit

## Een lichtje van zoveel kunstpixels breed, met een randje eromheen.
static func _stip(op: Image, p: Vector2i, n := 2) -> void:
	for r: Rect2i in [Rect2i(p.x - 1, p.y, n + 2, n), Rect2i(p.x, p.y - 1, n, n + 2)]: op.fill_rect(r, Schrift.STIJL["goud"]["rand"])
	op.fill_rect(Rect2i(p, Vector2i(n, n)), Schrift.LICHT)

func _plak(standen_: Array, dekking: float, wip := 0.0) -> void:
	if dekking <= 0.0: return
	var t := _beeld(woord, int(gegevens["breed"]), int(gegevens["hoog"]), float(gegevens["helling"]), standen_, gegevens.get("wek", false), gegevens.get("heel", false))
	draw_texture(t, (-t.get_size() * 0.5).round() + Vector2(0.0, wip), Color(1, 1, 1, dekking))

func _draw() -> void:
	if _bromt > 0.0 and _deel >= 1.0:                      # alleen wie slaapt bromt
		_plak(standen.map(func(s: String) -> String: return "weg" if s == "dof" else s), 1.0 if standen.any(func(s: String) -> bool: return s != "dof") else 0.0)
		_plak(standen.map(func(s: String) -> String: return "weg" if s != "dof" else s), 1.0, roundf(sin(_t * 30.0) * 0.8))
		return
	_plak(_was, 1.0 - _deel)
	_plak(standen, _deel)
