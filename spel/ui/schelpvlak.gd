# SPDX-License-Identifier: GPL-3.0-or-later
class_name SchelpVlak
extends Control
## De schelpen van dichtbij (docs/VERHAAL-6.md, "Zo gaan de schelpen"): nat zand, een golfje dat komt en gaat, en in elke schelp een klank. Een tik, en hij fluistert; sleep er een tegen een andere,
## en ze horen bij elkaar of ze krijgen samen de slappe lach. Alles mag.
##   var v := SchelpVlak.new()      v.size = ..      add_child(v)
##   v.leg([["haa", "haa"], ["haa_dik", "haa_dik"]])      v.leg([["krab"], ...])      wat er in elke schelp zit, door elkaar gehusseld. Een golf spoelt ze aan
##   v.pot = "glas"                 het theeglas van Baba; anders een glazen pot
##   v.golf_helpt()                 een golf legt er twee tegen elkaar die hetzelfde klinken (al = er was niets te leggen: false)
##   v.strooi_uit()                 Stip strooit de volle pot uit in zee
## Welke klank hij hoort ziet een kind ook: LUCHT zegt hoe de lucht eruit waait. Zo gaat het ook met het geluid uit.

signal zegt(letter: String)            ## deze klank moet nu klinken
signal legde(a: String, b: String)     ## het kind legde deze twee tegen elkaar
signal parel(letter: String, nr: int)  ## er viel een parel in de pot, de hoeveelste
signal rustig()                        ## er beweegt niets meer

const PX := PixelVak.PX
const TIK := 10.0                      ## kunstpixels: minder ver, dan was het een tik
const RAAK := 47.0                     ## zo dicht bij elkaar, dan leggen ze tegen elkaar aan
const BLIJFT_S := 0.22                 ## s: sleept het kind er alleen langs, dan niet
const NAAST := 48.0                    ## en zo ver liggen ze dan uit elkaar
const VOL := 6                         ## parels in de pot
const GOLF_S := 3.4                    ## s: zo vaak komt er een golfje
const GRAPJES := {"krab": "krab_klik", "boertje": "boertje", "leeuw": "snurk_schelp"}
const HOP := [0, 2, 4, 7, 9, 12]       ## elke parel klinkt een beetje hoger dan de vorige
## Hoe de lucht eruit komt. wijd = een grote zachte wolk · smal = een warme straal, en de schelp beslaat · voor = een tikje op het randje · diep = een tikje heel achterin · kras = ruwe lucht ·
## rol = hij trilt · borrel = belletjes · knijp = hij knijpt zich even dicht · hik = hij hupt, en houdt ineens op
const LUCHT := {"haa": "wijd", "haa_dik": "smal", "kaaf": "voor", "qaaf": "diep", "chaa": "kras", "raa": "rol", "ghajn": "borrel", "ajn": "knijp", "hamza": "hik"}
const PLEK := {4: [Vector2(0.23, 0.35), Vector2(0.69, 0.30), Vector2(0.38, 0.61), Vector2(0.80, 0.56)],
	6: [Vector2(0.17, 0.29), Vector2(0.5, 0.25), Vector2(0.83, 0.30), Vector2(0.18, 0.53), Vector2(0.5, 0.50), Vector2(0.82, 0.55)]}
const ZAND := {"licht": Color("f3dcb4"), "vol": Color("e8cb9c"), "nat": Color("c9a67c"), "stip": Color("d6b486"), "rand": Color("8a6248")}
const ZEE := {"diep": Color("4b9db4"), "vol": Color("6fbcc8"), "licht": Color("a9dfe0"), "schuim": Color("f6fffb")}

var pot := "pot"
var in_de_pot: Array = []              ## de letters van de parels die erin liggen
var schelpen: Array = []               ## {wat, soort, p, open, wil, hup, beslaat, lacht, af, schuif}
var keer := 0                          ## zo vaak legde het kind er twee tegen elkaar
var geluisterd := 0                    ## en zo vaak luisterde het
var stilte := 0.0                      ## s: zo lang deed het kind niets
var mag := true

var _d := Node2D.new()
var _stip: Stipje
var _pak := -1
var _vinger := -1
var _van := Vector2.ZERO
var _greep := Vector2.ZERO
var _sleept := false
var _ligt_bij := 0.0                   ## s: zo lang houdt het kind hem al tegen een andere aan
var _straks: Array = []                ## [over hoeveel s, wat]
var _stoot := 0                        ## een nieuwe aanraking: het gefluister van net houdt op
var _wolkjes: Array = []               ## {p, v, t, duur, r, kleur, soort}
var _parels: Array = []                ## onderweg: {letter, van, naar, t}
var _golf_t := 0.0
var _vloed := 0.0                      ## 0 = een gewoon golfje, 1 = alles onder water
var _vloed_wil := 0.0
var _t := 0.0
var _bezig := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = false
	_d.scale = Vector2(PX, PX)
	_d.draw.connect(_teken)
	add_child(_d)
	_stip = Stipje.maak(Stipje.nu(), 0)
	add_child(_stip)
	resized.connect(_leg_stip)

func maat() -> Vector2: return size / PX
func _leg_stip() -> void: _stip.position = Vector2(minf(_stip.position.x if _stip.position.x > 0.0 else 46.0, size.x - 110.0), size.y - 12.0)
func pot_plek() -> Vector2: return Vector2(maat().x - 34.0, maat().y - 12.0)      ## midden onder
func bezig() -> bool: return _pak >= 0 or _bezig > 0 or not _straks.is_empty() or not _parels.is_empty() or _vloed > 0.05
func onder_water() -> bool: return _vloed > 0.5

# ------------------------------------------------------------------ wat er ligt

## `inhoud` = per schelp wat erin zit. Lagen er al, dan neemt een grote golf die eerst mee.
func leg(inhoud: Array, husselen := true) -> void:
	var alles := inhoud.duplicate()
	if husselen and not Hoofd.rust: alles.shuffle()
	_stoot += 1
	_straks.clear()
	_pak = -1
	_bezig += 1
	var neer := func() -> void:
		schelpen.clear()
		var plekken: Array = PLEK[4 if alles.size() <= 4 else 6]
		for i in alles.size(): schelpen.append({"wat": alles[i], "soort": ["wit", "roze"][i % 2], "p": plekken[i] * maat(), "open": 0.0, "wil": 0.0, "hup": 0.0, "beslaat": 0.0, "lacht": 0.0, "af": false, "schuif": 0.0, "schud": 0.0, "naar": null})
	if Hoofd.rust:
		neer.call()
		_bezig -= 1
		return
	Geluid.speel("golf_komt", -5.0)
	_vloed_wil = 1.0
	_straks.append([1.0, neer])
	_straks.append([1.15, func() -> void: _vloed_wil = 0.0])
	_straks.append([1.9, func() -> void: _bezig -= 1])

func vak(i: int) -> Rect2: return Rect2(schelpen[i]["p"] - Vector2(29, 26), Vector2(58, 50))
## Hetzelfde op het scherm, voor de proefspeler.
func vlak_van(i: int) -> Rect2: return Rect2(global_position + vak(i).position * PX, vak(i).size * PX)

func _onder(p: Vector2) -> int:
	var uit := -1
	for i in schelpen.size(): if vak(i).grow(3.0).has_point(p) and (uit < 0 or p.distance_to(schelpen[i]["p"]) < p.distance_to(schelpen[uit]["p"])): uit = i
	return uit

## Twee die bij elkaar horen en nog dicht zijn; [] = die zijn er niet.
func een_paar() -> Array:
	for i in schelpen.size(): for k in range(i + 1, schelpen.size()): if schelpen[i]["wat"] == schelpen[k]["wat"] and not schelpen[i]["af"] and not GRAPJES.has(schelpen[i]["wat"]): return [i, k]
	return []

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var nr: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and (_vinger < 0 or _pak < 0):          # een hand die op het zand rust pakt niets: dan gaat de volgende vinger voor
			_vinger = nr
			_druk(e.position / PX)
		elif not e.pressed and nr == _vinger:
			_vinger = -1
			_los(e.position / PX)
	elif _vinger >= 0 and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion): _sleep(e.position / PX)

func _druk(p: Vector2) -> void:
	stilte = 0.0
	_van = p
	_sleept = false
	_pak = _onder(p) if mag and _vloed < 0.3 else -1
	if not mag and _onder(p) >= 0:                           # het verhaal gaat zo verder: hij wiebelt nog wel even
		schelpen[_onder(p)]["schud"] = 0.5
		return Geluid.speel("schelp_dicht", -10.0)
	if _pak < 0:                                             # het water, het zand, Stip of de pot: er gebeurt altijd iets
		if Rect2(pot_plek() - Vector2(24, 50), Vector2(48, 54)).has_point(p): _schud_pot()
		elif _stip.vlak().has_point(p * PX):
			_stip.giechel()
			Geluid.speel("giechel", -8.0)
		else:
			Geluid.speel("water_tik", -8.0)
			for k in 5: _wolkjes.append({"p": p, "v": Vector2.from_angle(-PI * (0.15 + 0.175 * k)) * 34.0, "t": 0.0, "duur": 0.5, "r": 2, "soort": "druppel"})
		return
	_greep = schelpen[_pak]["p"] - p
	_stoot += 1
	_straks = _straks.filter(func(q: Array) -> bool: return q.size() < 3)      # het gefluister van net houdt op
	for s: Dictionary in schelpen: if s["lacht"] > 0.0: s["lacht"] = 0.0
	schelpen[_pak]["wil"] = maxf(schelpen[_pak]["wil"], 0.12)

func _sleep(p: Vector2) -> void:
	stilte = 0.0
	if _pak < 0 or schelpen[_pak]["af"]: return
	if not _sleept and p.distance_to(_van) < TIK: return
	if not _sleept:
		_sleept = true
		Geluid.speel("schelp_schuift", -6.0)
	var s: Dictionary = schelpen[_pak]
	s["p"] = _binnen(p + _greep)
	for i in schelpen.size(): if i != _pak and not schelpen[i]["af"]:
		var ver: float = schelpen[i]["p"].distance_to(s["p"])
		schelpen[i]["wil"] = 0.25 if ver < 74.0 else 0.0     # wie in de buurt ligt doet vast een stukje open

## Tegen wie ligt de schelp in zijn hand nu aan? -1 = tegen niemand.
func _bij_wie() -> int:
	var uit := -1
	if _pak < 0 or not _sleept: return -1
	for i in schelpen.size(): if i != _pak and not schelpen[i]["af"] and schelpen[i]["p"].distance_to(schelpen[_pak]["p"]) < RAAK:
		if uit < 0 or schelpen[i]["p"].distance_to(schelpen[_pak]["p"]) < schelpen[uit]["p"].distance_to(schelpen[_pak]["p"]): uit = i
	return uit

func _los(p: Vector2) -> void:
	if _bij_wie() >= 0: return _tegen(_pak, _bij_wie())
	var i := _pak
	_pak = -1
	if i < 0 or i >= schelpen.size(): return
	for s: Dictionary in schelpen: if not s["af"]: s["wil"] = 0.0
	if _sleept or p.distance_to(_van) < TIK * 2.0: luister(i)

func _binnen(p: Vector2) -> Vector2: return p.clamp(Vector2(29, 34), Vector2(maat().x - 29.0, maat().y - 62.0))

func _schud_pot() -> void:
	Geluid.speel("parel_ting" if not in_de_pot.is_empty() else "bel_terug", -6.0)
	_pot_wip = 1.0
	if not in_de_pot.is_empty(): zegt.emit(in_de_pot.back())
var _pot_wip := 0.0

# ------------------------------------------------------------------ luisteren

## Hij gaat op een kier, en je hoort en ziet wat erin zit. Stip hupt erheen en houdt haar oor erbij.
func luister(i: int) -> void:
	geluisterd += 1
	_stip.hup_naar(clampf(schelpen[i]["p"].x * PX - 34.0, 40.0, size.x - 118.0))
	_fluister(i)
	_na(0.95, func() -> void: _toe(i))

func _fluister(i: int) -> void:
	if i >= schelpen.size(): return
	var s: Dictionary = schelpen[i]
	if not s["af"]:
		s["open"] = maxf(s["open"], 0.1)
		s["wil"] = 0.55
		Geluid.speel("schelp_kier", -8.0)
	_stip.doe("luistert", 0.9)
	if GRAPJES.has(s["wat"]):
		Geluid.speel(GRAPJES[s["wat"]], -1.0)
		s["hup"] = 1.0
		_blaas(i, s["wat"])
		if s["wat"] == "boertje": _na(0.5, func() -> void: _stip.doe("blij", 0.8))
		return
	zegt.emit(s["wat"])
	_blaas(i, LUCHT.get(s["wat"], "wijd"))

func _toe(i: int) -> void:
	if i >= schelpen.size() or schelpen[i]["af"]: return
	schelpen[i]["wil"] = 0.0
	Geluid.speel("schelp_dicht", -12.0)

## Straks, tenzij het kind intussen een schelp pakt.
func _na(s: float, wat: Callable) -> void:
	if Hoofd.rust: return wat.call()
	_straks.append([s, wat, _stoot])

func _blaas(i: int, hoe: String) -> void:
	if Hoofd.rust: return
	var s: Dictionary = schelpen[i]
	var p: Vector2 = s["p"] + Vector2(0, 2)
	var erbij := func(n: int, wacht: float, maak: Callable) -> void: for k in n: _wolkjes.append({"t": -wacht * k, "duur": 0.9, "r": 5, "soort": "wolk", "p": p, "v": Vector2.ZERO, "kleur": Color(1, 1, 1, 0.85), "groei": 5.0}.merged(maak.call(k), true))
	match hoe:
		"wijd":                                                  # een grote, zachte wolk naar alle kanten: haar oren wapperen
			erbij.call(13, 0.03, func(k: int) -> Dictionary: return {"p": p + Vector2(randf_range(-16, 16), 0), "v": Vector2.from_angle(-PI * (0.08 + 0.84 * k / 12.0)) * randf_range(38, 62), "r": randi_range(5, 8), "groei": 9.0, "kleur": Color(0.80, 0.93, 1.0, 0.85)})
			_stip.doe("schrik", 0.9)
		"smal":                                                  # een smalle warme straal, en de schelp beslaat
			erbij.call(14, 0.045, func(k: int) -> Dictionary: return {"p": p + Vector2(randf_range(-2, 2), -26), "v": Vector2(sin(k * 0.9) * 4.0, -62.0), "r": 3, "groei": 3.0, "kleur": Color(1.0, 0.86, 0.68, 0.9)})
			s["beslaat"] = 1.0
		"voor":                                                  # een klein tikje, vooraan op het randje
			erbij.call(5, 0.0, func(k: int) -> Dictionary: return {"p": p + Vector2(0, 12), "v": Vector2.from_angle(PI * (0.1 + 0.2 * k)) * 46.0, "r": 2, "duur": 0.35, "groei": 1.0})
			s["schud"] = 0.5
		"diep":                                                  # een tikje heel achterin: het komt van binnen, en je ziet de dop schokken
			erbij.call(1, 0.0, func(_k: int) -> Dictionary: return {"p": p + Vector2(0, -20), "r": 5, "duur": 0.5, "soort": "kring", "groei": 26.0, "kleur": Color(0.45, 0.62, 0.95, 0.95)})
			erbij.call(3, 0.05, func(k: int) -> Dictionary: return {"p": p + Vector2(-8 + 8 * k, -22), "v": Vector2(0, -24), "r": 3, "duur": 0.5, "groei": 1.0, "kleur": Color(0.75, 0.84, 1.0, 0.85)})
			s["hup"] = 0.7
		"kras":                                                  # ruwe lucht, met hoekjes erin
			erbij.call(16, 0.035, func(k: int) -> Dictionary: return {"p": p + Vector2(randf_range(-7, 7), 0), "v": Vector2(randf_range(-20, 20), -50), "soort": "kras", "r": 3 + k % 3, "kleur": Color(0.86, 0.80, 0.72, 0.95)})
			s["schud"] = 1.0
		"rol":                                                   # hij trilt op en neer
			erbij.call(8, 0.07, func(k: int) -> Dictionary: return {"p": p + Vector2(-14 + (k % 2) * 28, 2), "v": Vector2(-22 + (k % 2) * 44, -16 - k * 3), "r": 3, "groei": 2.0, "duur": 0.6})
			s["schud"] = 1.4
		"borrel":
			erbij.call(9, 0.09, func(k: int) -> Dictionary: return {"p": p + Vector2(randf_range(-10, 10), 0), "v": Vector2(randf_range(-7, 7), -34), "soort": "bel", "r": 3 + k % 4, "duur": 1.0, "groei": 1.0})
		"knijp":                                                 # hij knijpt zich dicht, en laat dan pas los
			s["knijp"] = 1.0
			erbij.call(3, 0.0, func(k: int) -> Dictionary: return {"t": -0.3, "p": p, "v": Vector2(-26 + 26 * k, -30), "r": 3, "duur": 0.45, "groei": 2.0, "kleur": Color(0.88, 1.0, 0.88, 0.85)})
		"hik":
			s["hup"] = 1.0
			erbij.call(1, 0.0, func(_k: int) -> Dictionary: return {"p": p + Vector2(0, -26), "soort": "streep", "r": 12, "duur": 0.4, "groei": 0.0})
		"boertje": erbij.call(3, 0.06, func(k: int) -> Dictionary: return {"v": Vector2(-10 + 10 * k, -36), "r": 6, "groei": 6.0, "kleur": Color(0.84, 0.93, 0.72, 0.85)})
		"leeuw": erbij.call(3, 0.3, func(k: int) -> Dictionary: return {"p": p + Vector2(8 + k * 5, -10), "v": Vector2(9, -20), "soort": "zzz", "r": 4 + k * 2, "duur": 1.2, "groei": 0.0})
		"krab": s["krab"] = 1.0

# ------------------------------------------------------------------ tegen elkaar

func _tegen(a: int, b: int) -> void:
	_pak = -1
	_sleept = false
	keer += 1
	for s: Dictionary in schelpen: if not s["af"]: s["wil"] = 0.0
	_leg_naast(a, b)
	legde.emit(schelpen[a]["wat"], schelpen[b]["wat"])
	_samen(a, b)

func _leg_naast(a: int, b: int) -> void:
	var q: Vector2 = schelpen[b]["p"]
	var kant := 1.0 if schelpen[a]["p"].x >= q.x else -1.0
	if q.x + kant * NAAST > maat().x - 29.0: kant = -1.0
	if q.x + kant * NAAST < 29.0: kant = 1.0
	schelpen[a]["naar"] = _binnen(q + Vector2(kant * NAAST, 0))
	for i in schelpen.size(): if i != a and i != b:          # ligt daar al iemand, dan schuift die een eindje op
		var d: Vector2 = schelpen[i]["p"] - schelpen[a]["naar"]
		if d.length() < 44.0: schelpen[i]["naar"] = _binnen(schelpen[i]["p"] + Vector2(signf(d.x if absf(d.x) > 2.0 else kant) * 18.0, 34.0 if d.y >= 0.0 else -34.0))
	if Hoofd.rust: for s: Dictionary in schelpen: if s["naar"] != null:
		s["p"] = s["naar"]
		s["naar"] = null

func _samen(a: int, b: int) -> void:
	_stip.hup_naar(clampf((schelpen[a]["p"].x + schelpen[b]["p"].x) * 0.5 * PX - 34.0, 40.0, size.x - 118.0))
	if schelpen[a]["wat"] == schelpen[b]["wat"] and not GRAPJES.has(schelpen[a]["wat"]): return _klik(a, b)
	# twee verschillende: om de beurt, en dan nog eens, vlugger, tot ze niet meer kunnen van het lachen
	_fluister(a)
	_na(0.62, _fluister.bind(b))
	_na(1.2, _fluister.bind(a))
	_na(1.62, _fluister.bind(b))
	_na(2.05, func() -> void:
		for i: int in [a, b]:
			schelpen[i]["lacht"] = 1.3
			schelpen[i]["wil"] = 0.4
		Geluid.speel("schelp_lacht")
		_stip.doe("blij", 1.3))
	_na(3.4, func() -> void: for i: int in [a, b]: _toe(i))

func _klik(a: int, b: int) -> void:
	var letter: String = schelpen[a]["wat"]
	for i: int in [a, b]:
		schelpen[i]["af"] = true
		schelpen[i]["wil"] = 1.0
		schelpen[i]["hup"] = 1.0
	_bezig += 1
	Geluid.speel("schelp_klik")
	_stip.doe("juich", 1.2)
	var van: Vector2 = (schelpen[a]["p"] + (schelpen[b]["naar"] if schelpen[b]["naar"] != null else schelpen[b]["p"])) * 0.5
	if schelpen[a]["naar"] != null: van = (schelpen[a]["naar"] + schelpen[b]["p"]) * 0.5
	if Hoofd.rust:
		zegt.emit(letter)
		return _in_de_pot(letter)
	var al := {"letter": letter, "van": van + Vector2(0, 6), "t": -0.45, "zei": false}
	_parels.append(al)

func _in_de_pot(letter: String) -> void:
	in_de_pot.append(letter)
	_bezig -= 1
	_pot_wip = 1.0
	Geluid.toon("parel_ting", HOP[(in_de_pot.size() - 1) % HOP.size()])
	parel.emit(letter, in_de_pot.size())

## Er is nog geen parel, of het kind doet niets: een golfje rolt over de schelpen, en legt er twee tegen elkaar.
func golf_helpt() -> bool:
	var q := een_paar()
	if q.is_empty(): return false
	_stoot += 1
	_pak = -1
	if Hoofd.rust:
		_leg_naast(q[0], q[1])
		_samen(q[0], q[1])
		return true
	_bezig += 1
	Geluid.speel("golf_komt", -3.0)
	_vloed_wil = 0.62
	_straks.append([0.75, func() -> void:
		_leg_naast(q[0], q[1])
		Geluid.speel("schelp_schuift", -4.0)])
	_straks.append([1.0, func() -> void: _vloed_wil = 0.0])
	_straks.append([1.5, func() -> void:
		_bezig -= 1
		_samen(q[0], q[1])])
	return true

func strooi_uit() -> void:
	Geluid.speel("parels_in_zee")
	if not Hoofd.rust:
		_stip.doe("juich", 1.4)
		for i in in_de_pot.size(): _wolkjes.append({"p": pot_plek() - Vector2(0, 40), "v": Vector2(-60.0 - i * 26.0, -170.0 - (i % 3) * 22.0), "t": -0.07 * i, "duur": 1.35, "r": 6, "soort": "parel", "val": 190.0})
	in_de_pot.clear()

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) if not Hoofd.rust else 0.25
	_t += dt
	stilte = 0.0 if _pak >= 0 else stilte + dt
	var bij := _bij_wie()
	_ligt_bij = _ligt_bij + dt if bij >= 0 else 0.0
	if _ligt_bij > BLIJFT_S:
		_ligt_bij = 0.0
		_tegen(_pak, bij)
	for q: Array in _straks: q[0] -= dt
	var nu := _straks.filter(func(q: Array) -> bool: return q[0] <= 0.0)
	_straks = _straks.filter(func(q: Array) -> bool: return q[0] > 0.0)
	for q: Array in nu: if q.size() < 3 or q[2] == _stoot: q[1].call()
	_vloed = move_toward(_vloed, _vloed_wil, dt * 1.35)
	_pot_wip = maxf(0.0, _pot_wip - dt * 2.4)
	_golf_t += dt
	if _golf_t > GOLF_S:
		_golf_t = 0.0
		_golfje()
	for s: Dictionary in schelpen:
		s["open"] = lerpf(s["open"], s["wil"], 1.0 - exp(-dt * 14.0))
		for k: String in ["hup", "beslaat", "lacht", "schud", "knijp", "krab"]: if s.get(k, 0.0) > 0.0: s[k] = maxf(0.0, s[k] - dt * {"hup": 2.6, "beslaat": 0.45, "lacht": 1.0, "schud": 1.5, "knijp": 1.6, "krab": 1.0}[k])
		s["schuif"] = maxf(0.0, absf(s["schuif"]) - dt * 0.9) * signf(s["schuif"]) if absf(s["schuif"]) > 0.001 else 0.0
		if s["naar"] != null:
			s["p"] = (s["p"] as Vector2).lerp(s["naar"], 1.0 - exp(-dt * 13.0))
			if s["p"].distance_to(s["naar"]) < 0.6:
				s["p"] = s["naar"]
				s["naar"] = null
	for w: Dictionary in _wolkjes:
		w["t"] += dt
		if w["t"] > 0.0:
			w["p"] += w["v"] * dt
			w["v"] = w["v"] * exp(-dt * 1.7) + Vector2(0, w.get("val", 120.0 if w["soort"] == "druppel" else 0.0)) * dt
	_wolkjes = _wolkjes.filter(func(w: Dictionary) -> bool: return w["t"] < w["duur"])
	for q: Dictionary in _parels.duplicate():
		q["t"] += dt
		if q["t"] > 0.35 and not q["zei"]:
			q["zei"] = true
			Geluid.speel("parel_rolt", -8.0)
			zegt.emit(q["letter"])
		if q["t"] > 1.95:
			_parels.erase(q)
			_in_de_pot(q["letter"])
	_d.queue_redraw()

## Het water komt even, en schuift er eentje een stukje naar zijn buurman toe, en weer terug: zo zie je dat het kan.
func _golfje() -> void:
	if _pak >= 0 or bezig() or stilte < 1.5: return
	var los := range(schelpen.size()).filter(func(i: int) -> bool: return not schelpen[i]["af"])
	if los.size() < 2: return
	var i: int = los[randi() % los.size()]
	var buur := -1
	for k: int in los: if k != i and (buur < 0 or schelpen[k]["p"].distance_to(schelpen[i]["p"]) < schelpen[buur]["p"].distance_to(schelpen[i]["p"])): buur = k
	schelpen[i]["schuif"] = signf(schelpen[buur]["p"].x - schelpen[i]["p"].x + 0.01)
	Geluid.speel("schelp_schuift", -14.0)

# ------------------------------------------------------------------ tekenen

func _waterlijn(x: float) -> float:
	var m := maat()
	var golf := sin(clampf(_golf_t / GOLF_S, 0.0, 1.0) * PI)
	return lerpf(16.0 + golf * 12.0, m.y - 4.0, smoothstep(0.0, 1.0, _vloed)) + sin(x * 0.045 + _t * 0.9) * 2.4 + sin(x * 0.11 - _t * 1.3) * 1.3

func _teken() -> void:
	var m := maat().round()
	var om := _d.get_canvas_item()
	RenderingServer.canvas_item_add_set_transform(om, Transform2D(0.0, Vector2.ONE / PX, 0.0, Vector2.ZERO))
	PixelVak._vorm(om, Rect2(Vector2(0, 5), size), Color(0.16, 0.12, 0.24, 0.3), 5)
	PixelVak._vorm(om, Rect2(Vector2.ZERO, size), ZAND["rand"], 5)
	PixelVak._vorm(om, Rect2(Vector2.ZERO, size).grow(-2.0 * PX), ZAND["vol"], 5)
	RenderingServer.canvas_item_add_set_transform(om, Transform2D())
	for i in 90:                                             # korrels, en een paar ribbels in het natte zand
		var p := Vector2(5.0 + fposmod(i * 61.8034, m.x - 12.0), 6.0 + fposmod(i * 37.71, m.y - 12.0)).round()
		_d.draw_rect(Rect2(p, Vector2(1 + i % 3, 1)), ZAND["stip"] if i % 3 else ZAND["licht"])
	for x in range(2, int(m.x) - 2):                         # het water: diep, dan licht, dan schuim, en eronder nat zand
		var y := roundf(_waterlijn(x))
		var boven := 2.0 + (3.0 if x < 5 or x > m.x - 6 else 0.0)
		var tot := minf(y + 7.0, m.y - 3.0)
		_d.draw_rect(Rect2(x, y, 1, maxf(0.0, tot - y)), ZAND["nat"] * Color(1, 1, 1, 0.55))
		if _vloed < 0.3: _d.draw_rect(Rect2(x, boven, 1, maxf(0.0, y - boven)), ZEE["vol"])
		if _vloed < 0.3 and y - boven > 9.0: _d.draw_rect(Rect2(x, boven, 1, y - boven - 9.0 + float((x / 3) % 2) * 2.0), ZEE["diep"])
	if _vloed < 0.3: _schuim(m)
	for i in schelpen.size(): _teken_schaduw(schelpen[i])
	var rij := range(schelpen.size())
	rij.sort_custom(func(a: int, b: int) -> bool: return b == _pak or a != _pak and schelpen[a]["p"].y < schelpen[b]["p"].y)
	for i: int in rij: _teken_schelp(schelpen[i], i == _pak and _sleept)
	if _vloed >= 0.3: _teken_vloed(m)
	_teken_pot()
	for w: Dictionary in _wolkjes: if w["t"] > 0.0: _teken_wolkje(w)
	for q: Dictionary in _parels: _teken_parel(q)

func _schuim(m: Vector2) -> void:
	for x in range(2, int(m.x) - 2):
		var y := roundf(_waterlijn(x))
		_d.draw_rect(Rect2(x, y - 2.0, 1, 2), ZEE["schuim"])
		if (x / 4 + int(_t * 2.0)) % 5 < 3: _d.draw_rect(Rect2(x, y - 6.0 - sin(x * 0.2) * 1.5, 1, 1), ZEE["licht"])

## De grote golf ligt over de schelpen heen: je ziet ze er nog doorheen, tot hij vol is.
func _teken_vloed(m: Vector2) -> void:
	var dicht := clampf(0.62 + (_vloed - 0.5) * 1.1, 0.55, 1.0)
	for x in range(2, int(m.x) - 2):
		var y := roundf(_waterlijn(x))
		_d.draw_rect(Rect2(x, 2, 1, maxf(0.0, y - 2.0)), ZEE["vol"] * Color(1, 1, 1, dicht))
	for i in 26:
		var y := 8.0 + fposmod(i * 23.7, maxf(10.0, _waterlijn(100.0) - 14.0))
		_d.draw_rect(Rect2(6.0 + fposmod(i * 67.0 + _t * 14.0, m.x - 40.0), roundf(y), 12 + i % 9, 1), ZEE["licht"])
	_schuim(m)

func _teken_schaduw(s: Dictionary) -> void:
	for y in range(-4, 5):
		var b := roundf(29.0 * sqrt(1.0 - pow(y / 4.6, 2.0)))
		_d.draw_rect(Rect2(roundf(s["p"].x) - b, roundf(s["p"].y) + 15 + y, b * 2.0, 1), ZAND["nat"] * Color(1, 1, 1, 0.75))

func _teken_schelp(s: Dictionary, op: bool) -> void:
	var open: float = s["open"]
	var p: Vector2 = s["p"]
	p.y -= sin(s["hup"] * PI) * 7.0 + (5.0 if op else 0.0)
	p.x += signf(s["schuif"]) * sin(absf(s["schuif"]) * PI) * 9.0
	if s["schud"] > 0.0: p.x += sin(_t * 60.0) * 1.4 * minf(1.0, s["schud"])
	var klap := 0.0
	if s["lacht"] > 0.0:
		klap = absf(sin(_t * 17.0 + p.x))
		p.y -= klap * 2.5
		p.x += sin(_t * 23.0 + p.x) * 1.2
	p = p.round()
	var smal: float = 1.0 - 0.16 * sin(clampf(s.get("knijp", 0.0), 0.0, 1.0) * PI)
	_d.draw_set_transform(p, 0.0, Vector2(smal, 1.0 / smal if smal < 1.0 else 1.0))
	if s["af"] and open > 0.6:                               # helemaal open, en binnenin glimt het
		_d.draw_texture(SchelpBeeld.binnen(s["soort"]), Vector2(-27, -30.0 - roundf((open - 0.6) * 6.0)))
		_d.draw_texture(SchelpBeeld.bak(s["soort"]), Vector2(-27, 0))
		_d.draw_set_transform(Vector2.ZERO)
		return
	var gat := roundf((open * 13.0 if s["lacht"] <= 0.0 else 3.0 + klap * 6.0))
	if gat > 0.0:
		_d.draw_rect(Rect2(-23, -gat - 1.0, 46, gat + 5.0), Color("4a2f45"))
		if s["lacht"] <= 0.0 and not GRAPJES.has(s["wat"]): _d.draw_rect(Rect2(-19, -gat + 1.0, 38, gat + 1.0), Color(0.45, 0.68, 1.0, 0.55 + 0.2 * sin(_t * 9.0)))      # blauw: er klinkt iets
		for x: int in [-9, 9]:                               # twee oogjes in het donker
			if s["lacht"] > 0.0:
				for k in range(-3, 4): _d.draw_rect(Rect2(x + k, -gat * 0.5 + absf(k) * 0.7 - 1.0, 1, 1.6), Color("fffdf6"))
			elif gat > 4.0 and GRAPJES.has(s["wat"]) and s["wat"] != "leeuw": _d.draw_rect(Rect2(x - 1, -gat * 0.5, 3, 3), Color("fffdf6"))
	_d.draw_texture(SchelpBeeld.bak(s["soort"]), Vector2(-27, 0))
	if s.get("krab", 0.0) > 0.0:
		var u := roundf(sin(s["krab"] * PI) * 9.0)
		for kant: float in [-1.0, 1.0]: _d.draw_texture(SchelpBeeld.schaar(kant < 0.0), Vector2(kant * (15.0 + u) - 7.0, -gat - 6.0 + roundf(sin(_t * 26.0) * 1.5)))
	var dop := SchelpBeeld.dop(s["soort"])
	_d.draw_texture(dop, Vector2(-27, -SchelpBeeld.DOP_HOOG - gat + 2.0))
	if s["beslaat"] > 0.0: _d.draw_texture(dop, Vector2(-27, -SchelpBeeld.DOP_HOOG - gat + 2.0), Color(1.9, 1.95, 2.0, 0.75 * minf(1.0, s["beslaat"] * 1.6)))
	_d.draw_set_transform(Vector2.ZERO)

func _teken_pot() -> void:
	var t := SchelpBeeld.pot(pot, false)
	var b := t.get_width() - 2.0
	var h := t.get_height() - 2.0
	var hoek := pot_plek() - Vector2(b * 0.5, h + sin(_pot_wip * PI) * 3.0)
	hoek = hoek.round()
	for y in range(-2, 3): _d.draw_rect(Rect2(hoek.x + absf(y) * 2.0, hoek.y + h - 1.0 + y, b - absf(y) * 4.0, 1), ZAND["nat"])
	_d.draw_texture(t, hoek)
	var r := 6 if pot == "pot" else 5
	for i in in_de_pot.size():                               # van onder naar boven, twee of drie naast elkaar
		var x: float = [-8.0, 5.0, -2.0, 9.0, -9.0, 2.0][i % 6] * (1.0 if pot == "pot" else 0.6)
		_d.draw_texture(SchelpBeeld.parel(r), (hoek + Vector2(b * 0.5 + x - r, h - 5.0 - r * 2.0 - (i / 2) * (r * 1.7))).round())
	_d.draw_texture(SchelpBeeld.pot(pot, true), hoek)

## Hij komt uit de schelp omhoog, wordt groot en zegt zijn klank, en hupt dan in de pot.
func _teken_parel(q: Dictionary) -> void:
	if q["t"] < 0.0: return
	var t: float = q["t"]
	var r := roundi(lerpf(7.0, 21.0, smoothstep(0.0, 0.4, t))) if t < 1.35 else roundi(lerpf(21.0, 6.0, smoothstep(1.35, 1.9, t)))
	var p: Vector2 = q["van"] - Vector2(0, 26.0 * smoothstep(0.0, 0.4, t))
	if t > 1.35:
		var d := clampf((t - 1.35) / 0.6, 0.0, 1.0)
		p = p.lerp(pot_plek() - Vector2(0, 34), d) - Vector2(0, sin(d * PI) * 46.0)
	elif t > 0.4: p.y += sin((t - 0.4) * 9.0) * 1.5
	_d.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2.ONE * r * 2.0, Vector2.ONE * r * 4.0), false, Color(0.6, 0.8, 1.0, 0.7))
	_d.draw_texture(SchelpBeeld.parel(r), (p - Vector2(r, r)).round())
	if r >= 9: _teken_letter(q["letter"], p.round(), r)

const WIT := {"rand": Color("1d3f78"), "diep": Color("d9e8fa"), "vol": Color("ffffff"), "licht": Color("ffffff")}
func _teken_letter(letter: String, m: Vector2, r: float) -> void:
	var teken := letter + "_los"
	if letter == "hamza" and not Schrijver.bron().has(teken): return
	if not Schrijver.bron().has(teken): return
	var k := LetterWissel.kader(letter, "los")
	var s := minf(r * 1.42 / k.size.x, r * 1.42 / k.size.y)
	_d.draw_set_transform((m - k.get_center() * s).round())
	LetterWissel.streep(_d, Schrijver.romp(teken).map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO) * l), 3 if r > 15 else 2, WIT)
	for p in Schrijver.puntjes(teken): _d.draw_texture(Schrift.rondje(2, Color("ffe27a")), (p * s).round() - Vector2(2, 2))
	_d.draw_set_transform(Vector2.ZERO)

func _teken_wolkje(w: Dictionary) -> void:
	var d: float = w["t"] / w["duur"]
	var kleur: Color = w.get("kleur", Color.WHITE)
	kleur.a *= clampf((1.0 - d) * 2.0, 0.0, 1.0)
	var r := maxi(1, roundi(w["r"] + w.get("groei", 0.0) * d))
	var p: Vector2 = w["p"].round()
	match w["soort"]:
		"wolk": _d.draw_texture(Schrift.rondje(r, Color.WHITE), p - Vector2(r, r), kleur)
		"bel": _d.draw_texture_rect(SleepBeeld.bel(), Rect2(p - Vector2(r, r), Vector2.ONE * (r * 2 + 1)), false, Color(1, 1, 1, kleur.a))
		"druppel": _d.draw_texture(SleepBeeld.druppel(1), p - Vector2.ONE, Color(1, 1, 1, kleur.a))
		"parel": _d.draw_texture(SchelpBeeld.parel(w["r"]), p - Vector2.ONE * w["r"], Color(1, 1, 1, kleur.a))
		"kring": _d.draw_arc(p, r, 0.0, TAU, 28, kleur, 2.0)
		"streep":
			for k: int in [-1, 1]: _d.draw_rect(Rect2(p.x + k * 12 - 1, p.y - 7, 3, 9), kleur)
			_d.draw_rect(Rect2(p.x - 1, p.y - 12, 3, 9), kleur)
		"kras":
			var l := PackedVector2Array([p, p + Vector2(r, -r), p + Vector2(-1, -2 * r), p + Vector2(r - 1, -3 * r)])
			_d.draw_polyline(l, Color(0.5, 0.36, 0.3, kleur.a), 3.0)
			_d.draw_polyline(l, kleur, 1.0)
		"zzz":
			for q: Array in [[0, 0, r, 2], [0, r, r, 2]]: _d.draw_rect(Rect2(p + Vector2(q[0], q[1]), Vector2(q[2], q[3])), Color(0.35, 0.33, 0.55, kleur.a))
			for k in r: _d.draw_rect(Rect2(p + Vector2(r - 1 - k, k), Vector2(2, 1)), Color(0.35, 0.33, 0.55, kleur.a))

# ------------------------------------------------------------------ voor de regie

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()

## Twee schelpen om te pakken: de proefspeler tikt erop, en sleept van de een naar de ander.
func vlakken() -> Dictionary:
	var los := range(schelpen.size()).filter(func(i: int) -> bool: return not schelpen[i]["af"])
	if los.size() < 2: return {}
	return {"ding:schelp": vlak_van(los[0]), "schelp:naar": vlak_van(los[1])}
