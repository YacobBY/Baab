# SPDX-License-Identifier: GPL-3.0-or-later
class_name LuidSpel
extends Node2D
## Het luiden zelf (docs/VERHAAL-5.md, "Zo gaat luiden"): een of meer bellen in een plek, elk met zijn touw. Kort trekken is een korte klank, blijven trekken een lange, en de berg luidt het na.
## Hangt in het toneel: alle maten zijn kunstpixels. Wat er gezegd wordt en wat het verhaal ermee doet staat in kern/regie/luiden.gd.
##   var s := LuidSpel.van(r.kade["luiden"])      r.wereld.toneel().add_child(s)
##   s.druk(0)   s.los()                          het kind pakt het touw van bel 0 vast, en laat los
##   s.luid(0, true, "stip")                      een ander trekt: lang
##   s.zet_letter(0, "chaa")                      een andere letter op de bel
## Er is niets goed of fout. Doet het kind de berg precies na, dan vliegen alle duiven door de bel; doet het iets anders, dan doet de berg dat na.

signal klinkt(bel: int, lang: bool, wie: String)      ## "kind", "stip" of "berg"
signal pakt()                          ## het kind pakte een touw vast
signal feest()                         ## precies zoals de berg het deed
signal klaar_met_echo()

const LANG_NA := 0.5                   ## s vasthouden: dan springt Alif op de bel
const STIL_NA := 2.0                   ## s niets: dan luidt de berg mee
const FEEST_NA := 1.1                  ## s: deed het kind de berg na, dan hoeft het minder lang te wachten
const BEGINT_NA := 4.0                 ## s na de echo: dan begint de berg zelf iets
const UIT_NA := 10.0                   ## s: en dan hangt het touw weer stil
const ONTHOUDT := 4                    ## zoveel klanken doet de berg na
const TUSSEN := [0.45, 1.5]            ## s: zo dicht op elkaar en zo ver uit elkaar speelt hij ze terug
const KORT_S := 0.55                   ## s: zo lang duurt een korte, en een lange ...
const LANG_S := 1.15                   ## ... als de berg hem luidt
const DEUNTJES := [[0, 0, 1], [1, 0], [0, 1, 0], [1, 0, 0], [0, 0, 0, 1]]      ## wat de berg zelf begint: 0 = kort, 1 = lang
const TREK := 15.0                     ## zoveel zakt het touw

var bellen: Array = []                 ## {top, hoog, touw: [x, boven, onder], letter, goud, hoek, vaart, trek, alif (0 tot 1), hup}
var mag_echo := func() -> bool: return true      ## zolang er iemand praat luidt de berg niet
var luiken := 0                        ## zoveel raampjes zijn er aan
var doet_iets := false                 ## het kind is aan het luiden, of de berg

var _g := {}
var _hand := -1                        ## dit touw houdt het kind vast
var _houdt := 0.0                      ## s
var _sprong := false                   ## en Alif is er al
var _net: Array = []                   ## wat het kind net luidde: {bel, lang, t}
var _berg: Array = []                  ## wat de berg nog luidt, met de tijd ertussen
var _deed: Array = []                  ## het deuntje dat hij het laatst zelf begon
var _begon := 0                        ## zo vaak begon hij zelf al sinds het kind voor het laatst iets deed
var _klok := 0.0
var _stil := INF                       ## s sinds de laatste klank van het kind
var _echo_klaar := false
var _echo_t := 0.0
var _duiven: Array = []                ## {p, v, t, soort, wacht}
var _wolken: Array = []                ## {p, t, lang, zacht, groei}
var _ringen: Array = []                ## {p, t}
var _straks: Array = []                ## wat er zo komt: [over hoeveel s, wat]. Zelf geteld: gaat de plek weg, dan komt er ook niets meer
var _gloed := 0.0                      ## het touw gloeit: hier mag je trekken
var gloeit := false

static func van(g: Dictionary) -> LuidSpel:
	var s := LuidSpel.new()
	s._g = g
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for b: Dictionary in g["bellen"]:
		s.bellen.append({"top": Vector2(b["top"][0], b["top"][1]), "hoog": int(b["hoog"]), "touw": b["touw"], "letter": str(b.get("letter", "djiem")), "goud": bool(b.get("goud", int(b["hoog"]) < 40)),
			"hoek": 0.0, "vaart": 0.0, "trek": 0.0, "wil": 0.0, "hup": 0.0, "vast": false, "alif": false})
	return s

# ------------------------------------------------------------------ trekken

func druk(bel: int) -> void:
	if _hand >= 0: los()
	_hand = bel
	_houdt = 0.0
	_sprong = false
	if not _berg.is_empty(): _berg.clear()                   # het kind is aan de beurt
	doet_iets = true
	bellen[bel]["wil"] = 0.6
	bellen[bel]["vaart"] -= 1.1                              # hij neigt al even mee: het kind ziet meteen dat zijn hand iets doet
	Geluid.speel("touw_trek", -6.0)
	pakt.emit()

func los() -> void:
	if _hand < 0: return
	var b := _hand
	_hand = -1
	bellen[b]["wil"] = 0.0
	if _sprong:
		bellen[b]["vast"] = false
		_alif(b, false)
		_stil = 0.0
	else: _kind(b, false)

func _kind(bel: int, lang: bool) -> void:
	if _net.is_empty(): _klok = 0.0
	_net.append({"bel": bel, "lang": lang, "t": _klok})
	_stil = 0.0
	_begon = 0
	_echo_klaar = false
	luid(bel, lang, "kind")

## De bel van dit nummer klinkt, kort of lang. `wie` = "kind", "stip" of "berg".
func luid(bel: int, lang: bool, wie := "stip") -> void:
	var b: Dictionary = bellen[bel]
	doet_iets = true
	klinkt.emit(bel, lang, wie)                              # eerst de stem: of er een klinkt bepaalt hoe hard de bel mag
	var hoog := _halve_tonen(b)
	if wie == "berg":
		var p := _punt("berg", Vector2(40, 60))
		_ringen.append({"p": p, "t": 0.0, "lang": lang})
		_erbij("echo_lang" if lang else "echo_kort", hoog, -2.0, Geluid.KLINKER_S)
	else:
		b["vaart"] = 5.2 if lang else 3.8
		b["vast"] = lang and wie == "kind"
		_wolken.append({"p": _mond(b), "t": 0.0, "lang": lang, "bel": bel})
		_erbij("bel_lang" if lang else "bel_kort", hoog, -3.0, Geluid.KLINKER_S)
		_luik(lang)
		if lang: _alif(bel, true)
		if wie == "stip":
			b["trek"] = 1.0
			if lang: _straks.append([LANG_S, _alif.bind(bel, false)])
		_stil = 0.0 if wie == "kind" else _stil
	_duif(lang)
	queue_redraw()

## Klinkt er een stem, dan komt al het andere later en zachter: de bel pas op de klinker, en de duif en het luik erna. Tegelijk was de dj van "dja" niet te horen, en om die letter gaat het.
## Zegt niemand iets (Stip praat, of er is geen opname), dan luidt de bel meteen, en vol.
const DAARNA := 0.42
const ONDER := -9.0
func _erbij(naam: String, hoog: int, db: float, na: float) -> void:
	if not Geluid.praat() or Hoofd.rust:
		Geluid.toon(naam, hoog, db)
		return
	_straks.append([na, Geluid.toon.bind(naam, hoog, db + ONDER)])

func _halve_tonen(b: Dictionary) -> int: return roundi(clampf((62.0 - b["hoog"]) / 4.0, 0.0, 12.0))

func _alif(bel: int, erop: bool) -> void:
	if bellen[bel]["alif"] == erop: return
	bellen[bel]["alif"] = erop
	bellen[bel]["hup"] = 1.0
	Geluid.speel("touw_klik" if erop else "hand_klik", -4.0 if erop else -14.0)

func zet_letter(bel: int, letter: String) -> void:
	bellen[bel]["letter"] = letter
	bellen[bel]["hup"] = 1.0
	queue_redraw()

# ------------------------------------------------------------------ de berg

## Hij luidt deze klanken, met hun tijden, na elkaar: [{bel, lang, t}, ...]
func berg_luidt(klanken: Array) -> void:
	_berg = klanken.duplicate(true)
	_echo_t = 0.0
	doet_iets = true

static func deuntje(kort_lang: Array, bel := 0) -> Array:
	var t := 0.0
	var uit := []
	for l: int in kort_lang:
		uit.append({"bel": bel, "lang": l == 1, "t": t})
		t += LANG_S + 0.15 if l == 1 else KORT_S + 0.1
	return uit

## Wat het kind net deed, de laatste vier, met de tijden ertussen: nooit zo vlug dat je het niet hoort, en nooit zo traag dat je het vergeten bent.
static func onthoud(net: Array) -> Array:
	var l := net.slice(-ONTHOUDT)
	var uit := []
	var t := 0.0
	for i in l.size():
		if i > 0: t += clampf(l[i]["t"] - l[i - 1]["t"], LANG_S if l[i - 1]["lang"] else TUSSEN[0], maxf(TUSSEN[1], LANG_S))
		uit.append({"bel": l[i]["bel"], "lang": l[i]["lang"], "t": t})
	return uit

func _zelfde() -> bool: return not _deed.is_empty() and _net.map(func(q: Dictionary) -> int: return int(q["lang"])) == _deed

func _luister(dt: float) -> void:
	_klok += dt
	if _hand >= 0:
		_houdt += dt
		if not _sprong and _houdt >= LANG_NA:
			_sprong = true
			bellen[_hand]["wil"] = 1.0
			_kind(_hand, true)
		return
	if not _berg.is_empty():
		_echo_t += dt
		while not _berg.is_empty() and _echo_t >= _berg[0]["t"]:
			var q: Dictionary = _berg.pop_front()
			luid(q["bel"], q["lang"], "berg")
		if _berg.is_empty():
			_stil = 0.0
			_echo_klaar = true
			klaar_met_echo.emit()
		return
	if _stil == INF: return
	if mag_echo.call(): _stil += dt
	if not _net.is_empty():
		if _zelfde() and _stil >= FEEST_NA:
			_net.clear()
			_deed = []
			_feest()
		elif _stil >= STIL_NA:
			berg_luidt(onthoud(_net))
			_net.clear()
			_deed = []
	elif _echo_klaar and _begon == 0 and _stil >= BEGINT_NA: begin_zelf()
	elif _stil >= UIT_NA:
		_stil = INF
		doet_iets = false

## De berg begint zelf een deuntje; het kind mag het nadoen, of iets heel anders.
func begin_zelf() -> void:
	_begon += 1
	_deed = DEUNTJES[randi() % DEUNTJES.size()] if not Hoofd.rust else DEUNTJES[0]
	berg_luidt(deuntje(_deed))

func _feest() -> void:
	_echo_klaar = true
	_begon = 1
	_stil = 0.0
	Geluid.speel("duiven_op")
	for b: Dictionary in bellen: b["vaart"] = 6.5
	Geluid.toon("bel_lang", _halve_tonen(bellen[0]), -5.0)
	var m := _mond(bellen[0]) - Vector2(0, bellen[0]["hoog"] * 0.35)
	for i in 9 if not Hoofd.rust else 0:
		_duiven.append({"soort": "door", "van": Vector2(-14.0, m.y + 34.0 + i % 3 * 9.0), "via": m, "naar": Vector2(284.0, m.y - 50.0 + i % 4 * 12.0), "t": -i * 0.13, "duur": 2.1, "fase": i})
	feest.emit()

# ------------------------------------------------------------------ duiven, luiken en wolkjes

func _punt(naam: String, anders: Vector2) -> Vector2: return Vector2(_g[naam][0], _g[naam][1]) if _g.has(naam) else anders
func _mond(b: Dictionary) -> Vector2: return b["top"] + Vector2(0, b["hoog"]).rotated(b["hoek"])

## Bij elke korte klank hupt er een duif op, bij elke lange zweeft er een voorbij.
func _duif(lang: bool) -> void:
	if Hoofd.rust or not _g.has("duiven"): return
	var v: Array = _g["duiven"]
	if _duiven.size() > 10: return
	var kant := 1.0 if randf() < 0.5 else -1.0
	if lang:
		var y := randf_range(v[1] + 6.0, v[1] + v[3] * 0.6)
		var x := [float(v[0]) - 12.0, float(v[0] + v[2]) + 12.0]
		_duiven.append({"soort": "zweeft", "van": Vector2(x[0 if kant > 0.0 else 1], y), "naar": Vector2(x[1 if kant > 0.0 else 0], y - 8.0), "t": 0.0, "duur": 2.6, "fase": 0})
	else:
		var p := Vector2(randf_range(v[0] + 14.0, v[0] + v[2] - 14.0), v[1] + v[3])
		_duiven.append({"soort": "hupt", "van": p, "naar": p + Vector2(kant * 26.0, 0.0), "t": 0.0, "duur": 0.95, "fase": 0})
	_erbij("duif", 0, -12.0, DAARNA)

## Een luik per korte klank, een hele straat per lange.
func _luik(lang: bool) -> void:
	if not _g.has("luiken"): return
	if lang and _g.has("straten"):
		for s: Array in _g["straten"]: if s.any(func(i: int) -> bool: return not i in _aan):
			for i: int in s: if not i in _aan: _aan.append(i)
			break
	else: for i in _g["luiken"].size(): if not i in _aan:
		_aan.append(i)
		break
	luiken = _aan.size()
	_erbij("luik_open", 0, -14.0, DAARNA + 0.12)

var _aan: Array = []
func alles_aan() -> void:
	_aan = range(_g.get("luiken", []).size())
	luiken = _aan.size()
	queue_redraw()

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	var dt := 0.25 if Hoofd.rust else minf(delta, 0.1)
	_luister(dt)
	for q: Array in _straks: q[0] -= dt
	for q: Array in _straks.filter(func(k: Array) -> bool: return k[0] <= 0.0): q[1].call()
	_straks = _straks.filter(func(k: Array) -> bool: return k[0] > 0.0)
	_gloed += dt
	for b: Dictionary in bellen:
		b["trek"] = lerpf(b["trek"], b["wil"], 1.0 - exp(-dt * 16.0)) if not Hoofd.rust else b["wil"]
		b["hup"] = maxf(0.0, b["hup"] - dt * 2.6)
		var doel := -0.30 if b["vast"] else 0.0                 # houdt het kind vast, dan blijft hij schuin hangen, met zijn mond open
		b["vaart"] += (-(b["hoek"] - doel) * 52.0 - b["vaart"] * (5.0 if b["vast"] else 1.9)) * dt
		b["hoek"] = clampf(b["hoek"] + b["vaart"] * dt, -0.5, 0.5) if not Hoofd.rust else 0.0
	for w: Dictionary in _wolken: w["t"] += dt
	for q: Dictionary in _ringen: q["t"] += dt
	for q: Dictionary in _duiven: q["t"] += dt
	_wolken = _wolken.filter(func(w: Dictionary) -> bool: return w["t"] < (2.0 if w["lang"] else 1.0))
	_ringen = _ringen.filter(func(q: Dictionary) -> bool: return q["t"] < 1.6)
	_duiven = _duiven.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	queue_redraw()

# ------------------------------------------------------------------ waar je het vastpakt

## Hier pak je het touw van deze bel vast, in kunstpixels: het touw en zijn handvat, `ruim` naar elke kant.
func touw_vlak(i: int, ruim := 20.0) -> Rect2:
	var t: Array = bellen[i]["touw"]
	return Rect2(t[0] - ruim, t[1], ruim * 2.0, t[2] - t[1] + 18.0 + (10.0 if bellen[i]["hoog"] < 40 else 0.0))
func bel_vlak(i: int) -> Rect2:
	var b: Dictionary = bellen[i]
	return Rect2(b["top"] - Vector2(b["hoog"] * 0.55, 0.0), Vector2(b["hoog"] * 1.1, b["hoog"] + 4.0))
## Welke bel is dit? Het dichtstbijzijnde touw gaat voor. -1 = geen
func welke(p: Vector2) -> int:
	var uit := -1
	for i in bellen.size(): if touw_vlak(i).has_point(p) and (uit < 0 or absf(p.x - bellen[i]["touw"][0]) < absf(p.x - bellen[uit]["touw"][0])): uit = i
	if uit < 0: for i in bellen.size(): if bel_vlak(i).has_point(p): uit = i
	return uit

# ------------------------------------------------------------------ tekenen

## Zoveel plaats is er op de bel voor zijn letter, met zijn streepje.
static func op_de_bel(hoog: int) -> Vector2: return Vector2(hoog * 0.66, hoog * 0.68)

static var _letters := {}
static func _letter(letter: String, lang: bool, ruimte: Vector2) -> ImageTexture:
	var naam := "%s %s %s" % [letter, lang, ruimte]
	if not _letters.has(naam):
		var s := Schrift.van(Schrift.klank(letter, lang))
		_letters[naam] = s.beeld(s.past(ruimte), ["goud", "goud"].slice(0, s.letters.size()))
	return _letters[naam]

func _draw() -> void:
	for i: int in _aan: _teken_luik(Vector2(_g["luiken"][i][0], _g["luiken"][i][1]))
	for q: Dictionary in _duiven: if q["soort"] != "door": _teken_duif(q)
	for q: Dictionary in _ringen: _teken_ring(q)
	for b: Dictionary in bellen: _teken_bel(b)
	for w: Dictionary in _wolken: _teken_wolk(w)
	for q: Dictionary in _duiven: if q["soort"] == "door": _teken_duif(q)
	draw_set_transform(Vector2.ZERO)

func _teken_bel(b: Dictionary) -> void:
	var top: Vector2 = b["top"]
	var hoog: int = b["hoog"]
	var t: Array = b["touw"]
	var zak := roundf(b["trek"] * TREK)
	# het touw: van de bel over de balk, en dan recht omlaag
	var licht: float = 0.5 + 0.5 * sin(_gloed * 4.0) if gloeit else 0.0
	draw_line(top + Vector2(0, 1), Vector2(t[0], t[1]), LuidBeeld.TOUW["rand"], 3.0)
	var eind: float = t[2] + zak
	for y in range(int(t[1]), int(eind)):
		var wieg := roundf(sin(_gloed * 1.3 + y * 0.02) * (y - t[1]) / 90.0) if not Hoofd.rust and zak < 1.0 else 0.0
		var draai := (y - int(zak)) % 6                      # hij is gedraaid: daaraan zie je dat hij zakt
		draw_rect(Rect2(t[0] - 3 + wieg, y, 6, 1), LuidBeeld.TOUW["rand"])
		draw_rect(Rect2(t[0] - 2 + wieg, y, 4, 1), LuidBeeld.TOUW["vol"])
		draw_rect(Rect2(t[0] - 2 + wieg + draai * 0.6, y, 2, 1), LuidBeeld.TOUW["licht"])
	var onder := roundf(sin(_gloed * 1.3 + eind * 0.02) * (eind - t[1]) / 90.0) if not Hoofd.rust and zak < 1.0 else 0.0
	var voet := Vector2(t[0] + onder, eind)
	if gloeit: draw_texture_rect(TekenLicht.gloed(), Rect2(voet - Vector2(20, 14), Vector2(40, 40)), false, Color(1.0, 0.86, 0.45, 0.25 + 0.4 * licht))
	if hoog < 40:                                            # te klein om zelf een letter te dragen: die staat op het plankje aan het touw
		draw_texture(LuidBeeld.plankje(), voet - Vector2(14, 2))
		_teken_letter(b, voet + Vector2(0, 11.5), Vector2(21, 19))
	else: draw_texture(LuidBeeld.greep(), voet - Vector2(6, 2))
	# de bel, met zijn klepel erachter
	draw_set_transform(top.round(), b["hoek"] * 1.35)
	var k := LuidBeeld.klepel(hoog)
	draw_texture(k, (Vector2(0, hoog + maxf(1.0, hoog * 0.05)) - k.get_size() * 0.5).round())
	draw_set_transform(top.round(), b["hoek"])
	draw_texture(LuidBeeld.bel(hoog, b["goud"]), LuidBeeld.hoek(hoog))
	if hoog >= 40: _teken_letter(b, Vector2(0, hoog * 0.54), LuidSpel.op_de_bel(hoog), Transform2D(b["hoek"], top.round()))
	draw_set_transform(Vector2.ZERO)

func _teken_letter(b: Dictionary, m: Vector2, ruimte: Vector2, erop := Transform2D()) -> void:
	var tex := _letter(b["letter"], b["alif"], ruimte)
	var h: float = sin(b["hup"] * PI) * 3.0
	draw_set_transform_matrix(erop)
	draw_texture(tex, (m - tex.get_size() * 0.5 - Vector2(0, h)).round())
	draw_set_transform(Vector2.ZERO)

## Kort: een klein rond wolkje. Lang: een breed wolkje, dat blijft groeien.
func _teken_wolk(w: Dictionary) -> void:
	var duur := 2.0 if w["lang"] else 1.0
	var d: float = w["t"] / duur
	var kleur := Color(1, 1, 1, clampf((1.0 - d) * 2.2, 0.0, 0.92))
	var klein: float = clampf(bellen[w["bel"]]["hoog"] / 62.0, 0.45, 1.0)
	var kant := -1.0 if bellen[w["bel"]]["touw"][0] > bellen[w["bel"]]["top"].x else 1.0
	var n := 3 if not w["lang"] else clampi(3 + int(w["t"] / 0.12), 3, 11)
	var plukken := []
	for i in n:
		var ver: float = (10.0 + d * 16.0 + i * (4.0 if not w["lang"] else 8.5)) * klein
		var r := maxi(2, roundi((6.0 - absf(i - n * 0.5) * (1.0 if not w["lang"] else 0.55) + sin(i * 2.1) * 1.4) * klein))
		plukken.append([(w["p"] + Vector2(kant * ver, 3.0 - d * 9.0 + sin(i * 1.7) * 2.5)).round(), r])
	for schaduw: bool in [true, false]: for q: Array in plukken:
		var tex := LuidBeeld.pluk(q[1], schaduw)
		draw_texture(tex, q[0] - (tex.get_size() * 0.5).floor() + Vector2(0, 1.0 if schaduw else 0.0), kleur)

func _teken_ring(q: Dictionary) -> void:
	for i in 3 if q["lang"] else 2:
		var t: float = q["t"] - i * 0.18
		if t > 0.0 and t < 1.0: draw_arc(q["p"], 5.0 + t * 26.0, 0.0, TAU, 28, Color(1.0, 0.97, 0.84, (1.0 - t) * 0.75), 2.0)

func _teken_luik(p: Vector2) -> void:
	draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(7, 7), Vector2(14, 14)), false, Color(1.0, 0.8, 0.36, 0.5))
	draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color("ffd65c"))
	draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color("fff3bf"))

func _teken_duif(q: Dictionary) -> void:
	if q["t"] < 0.0: return
	var d: float = q["t"] / q["duur"]
	var p: Vector2 = q["van"].lerp(q["naar"], d)
	var stand := int(q["t"] * 9.0 + q["fase"]) % 3
	if q["soort"] == "hupt": p.y -= sin(d * PI) * 24.0
	elif q["soort"] == "zweeft": stand = 1 if fmod(q["t"], 1.1) < 0.75 else int(q["t"] * 9.0) % 3
	else: p = q["van"].lerp(q["via"], d * 2.0) if d < 0.5 else q["via"].lerp(q["naar"], d * 2.0 - 1.0)
	var tex := LuidBeeld.duif(stand, q["naar"].x >= q["van"].x)
	draw_texture(tex, (p - tex.get_size() * 0.5).round(), Color(1, 1, 1, clampf((1.0 - d) * 6.0, 0.0, 1.0)))
