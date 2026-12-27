# SPDX-License-Identifier: GPL-3.0-or-later
class_name BakVlak
extends Control
## De winkel van dichtbij (docs/VERHAAL-5.md, "Zo gaat letterbroden bakken"): links de oven, ernaast de toonbank met hoogstens twee klanten, en eronder de tafel met het deeg. Hier staat hoe het eruitziet,
## wat er beweegt, en hoe lang een brood bakt. Wie er komt, wat hij wil en wat er gezegd wordt staat in kern/regie/bakken.gd; het deeg waar het kind in schrijft is een gewoon TekenVlak op lap_vlak().
##   var v := BakVlak.new()      v.vakken = 2      v.size = ..      add_child(v)
##   var k := v.komt("beer", "baa")      v.komt("yara", "choebz", true)      een klant met een letter, of met een woord
##   v.nieuw_deeg()      v.deeg_klaar()      een bolletje rolt van de plank en wordt een lap; ligt die er al?
##   v.wordt_brood(k, BakBeeld.letter("baa", lijnen))      de lap wordt een broodje, en dat gaat zelf de oven in; is die vol, dan wacht het ervoor
## Daarna gaat het vanzelf: BAKTIJD bakken, `ting`, KLAARTIJD om te tikken, en anders `donker`. Een tik op de oven: `oven_getikt`.

signal beeld(dt: float)                ## elk beeld, ook voor de regie
signal ting(brood: Dictionary)         ## het is klaar; ook elke keer dat de bel nog eens gaat
signal oven_getikt(hoe: String)        ## "op_tijd", "vroeg" of "leeg"
signal donker(brood: Dictionary)       ## te laat
signal klant_getikt(klant: Dictionary)
signal bezorgd(brood: Dictionary)      ## de klant heeft zijn brood
signal getikt(wat: String)             ## "bal" of "mijn": aan het eind van de ronde; "tafel"

## Elk getal dat zegt hoe het spelletje voelt.
const BAKTIJD := 15.0                  ## s in de oven (de eigenaar, 27 december 2026)
const KLAARTIJD := 5.0                 ## s om op de oven te tikken ...
const SIS_S := 2.0                     ## ... en de laatste zoveel sist het, en wordt de geur grijs
const NOG_EENS_S := 6.0                ## s: wacht een brood op het kind, dan gaat de bel zo vaak
const DEEG_S := 0.45                   ## s: een bolletje rolt naar de tafel, en wordt een lap
const VLIEG_S := 0.55
const BLIJ_S := 1.5                    ## s: zo lang is een klant blij, en dan gaat hij
const LOOP := 62.0                     ## kunstpixels per tel
const RAAK := 48.0                     ## eenheden: kleiner is geen enkel ding waar je op tikt

const PX := PixelVak.PX
const PLANK := 27                      ## kunstpixels: de toonbank met de plank eronder
const LANDT := 34                      ## zo breed is het stuk toonbank naast de oven waar een brood neerkomt
## De pootjes op de rand van het bordje: in de kleur van wie het vasthoudt.
const POOT := {"beer": Color("a9714a"), "goudsmid": Color("eaa3a0"), "noera": Color("b9b2c8"), "yara": Color("fff3e4"), "rana": Color("f0a868"), "baba": Color("f0a868"), "haan": Color("f5b13c"), "wasbeer": Color("5a5563"), "tuinman": Color("55505c")}
const IJZER := StrooiVlak.IJZER
const SLURF := [Color("5d6484"), Color("8f9abe"), Color("aabbd2")]

var baktijd := BAKTIJD                 ## s: de korte ronde in het verhaal bakt vlugger
var vakken := 1                        ## zoveel broden kunnen er tegelijk bakken
var klanten: Array = []                ## {wie, wat, woord, x, stand, t, kant, brood}: van de oven af. Hoogstens twee
var weg: Array = []                    ## en wie er net met zijn brood wegloopt
var ovens: Array = []                  ## {stand: "leeg" "in" "bakt" "klaar" "uit", t, brood, deur, bel, siste}
var rij: Array = []                    ## broden die wachten tot er een oven leeg is
var bolletjes := 6
var wacht_op_kind := Callable()        ## f(brood) -> bool: dit brood wordt niet donker
var aan_de_beurt := {}                 ## de klant voor wie het kind nu schrijft: zijn bordje geeft licht
var wenk := ""                         ## "bordje" of "bal": hier mag je op tikken
var stil := 0.0                        ## s dat er niets getikt is (op dit vlak; het deeg telt de regie erbij)
var staat_stil := false                ## er ligt een blad overheen: de oven wacht
var eind := {}                         ## {brood}: de ronde is uit; je eigen brood ligt op tafel, met een bol deeg ernaast
var avond := false                     ## buiten is het avond
var bakker := ""                       ## haar houding, als ze achter de toonbank staat; "" = ze is er niet

var _t := 0.0
var _lap := 0.0                        ## 0 = geen deeg, 1 = een hele lap
var _lap_wil := 0.0
var _komt_deeg := false                ## er rolt een bolletje naar de tafel
var _vlucht: Array = []                ## {tex, van, naar, boog, t, duur, s: [van, naar], klaar}
var _los: Array = []                   ## rook, geur, sterren: {p, v, t, duur, r, kleur}
var _slurf := {}                       ## {t, brood}
var _bakker_x := -40.0
var _bakker_wil := -40.0
var _d := Node2D.new()
var _maat := Vector2.ZERO

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_d.scale = Vector2(PX, PX)
	_d.draw.connect(_teken)
	add_child(_d)
	resized.connect(_leg)

func _ready() -> void:
	while ovens.size() < vakken: ovens.append({"stand": "leeg", "t": 0.0, "brood": {}, "deur": 0.0, "bel": 0.0, "siste": false, "wip": 0.0})
	_leg()

# ------------------------------------------------------------------ waar alles staat, in kunstpixels

func maat() -> Vector2: return (size / PX).floor()
func tafel_y() -> float: return roundf(clampf(size.y * 0.41, 172.0, 250.0) / PX)
func blad_y() -> float: return tafel_y() - PLANK
func oven_vlak() -> Rect2:
	var h := minf(tafel_y() - 4.0, 134.0)
	return Rect2(4.0, tafel_y() - h, roundf(clampf(size.x * 0.31, 110.0, 150.0) / PX), h)
## De gaten voor de deuren, gerekend vanaf de hoek van de oven.
func _gaten() -> Array:
	var o := oven_vlak().size
	var b := int(o.x) - 26
	if vakken < 2: return [Rect2i(13, 26, b, 48)]
	var h := int((o.y - 24.0 - 10.0 - 14.0) / 2.0)
	return [Rect2i(13, 22, b, h), Rect2i(13, 22 + h + 13, b, h)]
func deur_vlak(i: int) -> Rect2:
	var g: Rect2i = _gaten()[i]
	return Rect2(oven_vlak().position + Vector2(g.position), Vector2(g.size))
func _plek_breed() -> float: return floorf((maat().x - oven_vlak().end.x - LANDT) / 2.0)
func bordje_maat() -> Vector2i: return Vector2i(int(minf(_plek_breed() - 4.0, 96.0)), int(clampf(blad_y() * 0.55, 50.0, 66.0)))
func _plek_x(i: int) -> float: return oven_vlak().end.x + LANDT + _plek_breed() * (i + 0.5) - 1.0
func _landt() -> Vector2: return Vector2(oven_vlak().end.x + LANDT * 0.5 + 1.0, blad_y() - 11.0)

## Op het vlak, in eenheden: hier ligt het deeg.
func lap_vlak() -> Rect2:
	var y := roundf(tafel_y() * PX + 6.0)
	var b := minf(size.x - 12.0, 520.0)
	return Rect2(roundf((size.x - b) * 0.5), y, roundf(b), roundf(size.y - y - 6.0))
func _lap_midden() -> Vector2: return lap_vlak().get_center() / PX

func _leg() -> void:
	if size.x < 60.0: return
	for i in klanten.size(): if _maat != size: klanten[i]["x"] = _plek_x(i)
	_maat = size
	_d.queue_redraw()

# ------------------------------------------------------------------ klanten

func komt(wie: String, wat: String, woord := false) -> Dictionary:
	var k := {"wie": wie, "wat": wat, "woord": woord, "x": maat().x + 40.0, "stand": "komt", "t": 0.0, "hup": 0.0, "mis": 0, "tel": randf() * 3.0}
	klanten.append(k)
	if Hoofd.rust: k["x"] = _plek_x(klanten.size() - 1)
	return k

func staat(k: Dictionary) -> bool: return k.get("stand", "") == "wacht"

func _loop_klanten(dt: float) -> void:
	for i in klanten.size():
		var k: Dictionary = klanten[i]
		k["t"] += dt
		k["tel"] += dt
		k["hup"] = maxf(0.0, k["hup"] - dt * 2.2)
		var doel := _plek_x(i)
		if absf(k["x"] - doel) > 0.5:
			k["x"] = move_toward(k["x"], doel, LOOP * dt * (1.0 if k["stand"] == "komt" else 0.8)) if not Hoofd.rust else doel
			k["loopt"] = true
		else:
			if k["stand"] == "komt":
				k["stand"] = "wacht"
				k["t"] = 0.0
				k["hup"] = 1.0
				Geluid.speel("bord_neer", -5.0)
			k["loopt"] = false
	for k: Dictionary in weg:
		k["t"] += dt
		if k["t"] > BLIJ_S or Hoofd.rust: k["x"] += LOOP * 1.5 * dt
	weg = weg.filter(func(k: Dictionary) -> bool: return k["x"] < maat().x + 60.0 and not Hoofd.rust)

# ------------------------------------------------------------------ deeg en brood

## Een bolletje rolt van de plank naar de tafel, en wordt een lap. `erbij` = deze komt er extra bij: een brood werd donker, en op de plank mag er dan geen minder liggen.
func nieuw_deeg(erbij := false) -> void:
	_komt_deeg = true
	if not erbij: bolletjes = maxi(0, bolletjes - 1)
	var van := _bolletje_plek(bolletjes)
	Geluid.speel("deeg_rolt", -6.0)
	_vlieg(BakBeeld.bolletje(), van, _lap_midden(), 26.0, DEEG_S, [1.0, 2.6], func() -> void:
		_komt_deeg = false
		_lap_wil = 1.0
		if Hoofd.rust: _lap = 1.0
		Geluid.speel("deeg_plets", -5.0)
		_pof(_lap_midden(), 12, Color("fffaf0"), 60.0))

func deeg_klaar() -> bool: return _lap_wil > 0.5
func ligt_er_deeg() -> bool: return _komt_deeg or _lap_wil > 0.5
func geen_deeg() -> void:
	_komt_deeg = false
	_lap_wil = 0.0
	_lap = 0.0

func wordt_brood(k: Dictionary, wat: Dictionary) -> void:
	geen_deeg()
	var b := {"klant": k, "wat": wat, "lang": k["woord"], "t": 0.0}
	k["brood"] = b
	Geluid.speel("deeg_klapt", -3.0)
	_pof(_lap_midden(), 14, Color("fffaf0"), 70.0)
	rij.append(b)
	b["stand"] = "tafel"
	b["p"] = _lap_midden()
	b["s"] = 2.4 if not b["lang"] else 1.8
	if Hoofd.rust: b["stand"] = "wacht"

func _tex(b: Dictionary, hoe: String) -> ImageTexture: return BakBeeld.brood(b["wat"], hoe, b["lang"])

## Wat er op de tafel ligt gaat naar de oven, of als die vol is ernaast.
func _loop_rij(dt: float) -> void:
	for b: Dictionary in rij: b["t"] += dt
	if rij.is_empty(): return
	var eerste: Dictionary = rij[0]
	if eerste["stand"] == "tafel" and eerste["t"] < 0.55 and not Hoofd.rust: return
	for i in ovens.size():
		var o: Dictionary = ovens[i]
		if o["stand"] != "leeg": continue
		rij.pop_front()
		o["stand"] = "in"
		o["brood"] = eerste
		o["t"] = 0.0
		Geluid.speel("oven_open", -7.0)
		_vlieg(_tex(eerste, "rauw"), eerste["p"], deur_vlak(i).get_center() + Vector2(0, 4), 34.0, VLIEG_S, [eerste["s"], _past_in(i, eerste)], func() -> void:
			o["stand"] = "bakt"
			o["t"] = 0.0
			Geluid.speel("oven_dicht", -6.0))
		return
	for i in rij.size():                                     # vol: het wacht op de toonbank, naast de oven
		var b: Dictionary = rij[i]
		if b["stand"] != "tafel" or b["t"] < 0.55 and not Hoofd.rust: continue
		b["stand"] = "vliegt"
		var naar := _landt() - Vector2(0, 13.0 * i)
		Geluid.speel("zwiep", -10.0)
		_vlieg(_tex(b, "rauw"), b["p"], naar, 26.0, 0.4, [b["s"], 0.8 if not b["lang"] else 0.5], func() -> void:
			b["stand"] = "wacht"
			b["p"] = naar
			b["s"] = 0.8 if not b["lang"] else 0.5)

func _past_in(i: int, b: Dictionary) -> float:
	var ruit := _ruit(i)
	var m := Vector2(BakBeeld.LANG if b.get("lang", false) else BakBeeld.ROND)
	return minf(1.0, minf((ruit.size.x - 2.0) / m.x, (ruit.size.y - 1.0) / m.y))
func _ruit(i: int) -> Rect2:
	var d := deur_vlak(i)
	return d.grow_individual(-5, -6, -5, -6)

func bakt_er_iets() -> bool: return not rij.is_empty() or ovens.any(func(o: Dictionary) -> bool: return o["stand"] != "leeg") or not _slurf.is_empty()
## Welke oven er klaar is: die al het langst wacht. -1 = geen.
func klaar_vak() -> int:
	var uit := -1
	for i in ovens.size(): if ovens[i]["stand"] == "klaar" and (uit < 0 or ovens[i]["t"] > ovens[uit]["t"]): uit = i
	return uit
## Is er nog plaats voor een brood, als het kind nu verder schrijft? Er wacht er hoogstens een.
func plaats() -> bool: return rij.is_empty()

func _loop_ovens(dt: float) -> void:
	for i in ovens.size():
		var o: Dictionary = ovens[i]
		o["wip"] = maxf(0.0, o["wip"] - dt * 1.6)
		var open := 1.0 if o["stand"] in ["in", "uit"] else 0.0
		o["deur"] = move_toward(o["deur"], open, dt * 6.0) if not Hoofd.rust else open
		match o["stand"]:
			"bakt":
				o["t"] += dt
				if randf() < dt * 2.0: _geur(i, Color("fff6e0", 0.75))
				if o["t"] >= baktijd:
					o["stand"] = "klaar"
					o["t"] = 0.0
					o["bel"] = 0.0
					o["siste"] = false
					_ting(i)
			"klaar":
				var blijft: bool = wacht_op_kind.is_valid() and wacht_op_kind.call(o["brood"])
				o["t"] += dt
				o["bel"] += dt
				if blijft:                                   # dit brood wacht op het kind: het wordt niet donker, en de bel gaat af en toe nog eens
					o["t"] = minf(o["t"], KLAARTIJD - SIS_S - 0.05)
					if o["bel"] > NOG_EENS_S:
						o["bel"] = 0.0
						_ting(i)
				elif o["t"] > KLAARTIJD - SIS_S:
					if not o["siste"]:
						o["siste"] = true
						Geluid.speel("brood_sist", -4.0)
					if randf() < dt * 9.0: _geur(i, Color("6f6878", 0.8))
				elif randf() < dt * 5.0: _geur(i, Color("fff0c4", 0.9))
				if o["t"] >= KLAARTIJD: _wordt_donker(i)

func _ting(i: int) -> void:
	ovens[i]["wip"] = 1.0
	Geluid.speel("oven_ting")
	ting.emit(ovens[i]["brood"])

func _tik_oven(i: int) -> void:
	var o: Dictionary = ovens[i]
	match o["stand"]:
		"klaar":
			haal_eruit(i)
			oven_getikt.emit("op_tijd")
		"bakt", "in":
			o["wip"] = 0.6
			Geluid.speel("oven_puf", -4.0)
			for k in 7: _geur(i, Color("fffaf0", 0.9), 1.5)
			oven_getikt.emit("vroeg")
		_:
			o["wip"] = 0.4
			Geluid.speel("koper_bonk", -12.0)
			oven_getikt.emit("leeg")

## Het brood is goed: het springt op de toonbank, en glijdt naar zijn klant.
func haal_eruit(i: int) -> void:
	var o: Dictionary = ovens[i]
	if o["stand"] != "klaar": return
	var b: Dictionary = o["brood"]
	o["stand"] = "uit"
	o["t"] = 0.0
	Geluid.speel("ovendeur_open", -3.0)
	Geluid.speel("brood_plof", -4.0)
	_spetter(deur_vlak(i).get_center(), 10)
	var tex := _tex(b, "bruin")
	_vlieg(tex, deur_vlak(i).get_center(), _landt(), 30.0, 0.4, [_past_in(i, b), 1.0], func() -> void:
		_leeg(i)
		Geluid.speel("brood_glijdt", -6.0)
		var k: Dictionary = b["klant"]
		var naar := Vector2(k["x"], blad_y() - 13.0)
		_vlieg(tex, _landt(), naar, 0.0, 0.25 + absf(naar.x - _landt().x) / 260.0, [1.0, 1.0], _bezorg.bind(b)))

func _bezorg(b: Dictionary) -> void:
	var k: Dictionary = b["klant"]
	k["stand"] = "blij"
	k["t"] = 0.0
	k["hup"] = 1.0
	klanten.erase(k)
	weg.append(k)
	Geluid.speel("klant_blij", -4.0)
	_spetter(Vector2(k["x"], blad_y() - 34.0), 14)
	bezorgd.emit(b)

func _leeg(i: int) -> void:
	ovens[i]["stand"] = "leeg"
	ovens[i]["brood"] = {}
	ovens[i]["t"] = 0.0

## Het duurde te lang. Het brood hupt er zelf uit, en van boven komt de slurf van Nabil.
func _wordt_donker(i: int) -> void:
	var o: Dictionary = ovens[i]
	var b: Dictionary = o["brood"]
	o["stand"] = "uit"
	Geluid.speel("ovendeur_open", -6.0)
	for k in 12: _geur(i, Color("55505f", 0.85), 1.6)
	b["klant"]["brood"] = {}
	b["klant"]["mis"] += 1
	donker.emit(b)
	_vlieg(_tex(b, "donker"), deur_vlak(i).get_center(), _landt(), 26.0, 0.45, [_past_in(i, b), 1.0], func() -> void:
		_leeg(i)
		Geluid.speel("hap_korst", -12.0)
		if not Hoofd.rust: _slurf = {"t": 0.0, "brood": b, "snoof": false, "hap": false})

const SLURF_NEER := 0.75
const SLURF_PAKT := 0.35
const SLURF_OP := 0.7
func _loop_slurf(dt: float) -> void:
	if _slurf.is_empty(): return
	_slurf["t"] += dt
	if not _slurf["snoof"] and _slurf["t"] > 0.25:
		_slurf["snoof"] = true
		Geluid.speel("slurf_fff", -8.0)
	if not _slurf["hap"] and _slurf["t"] > SLURF_NEER + SLURF_PAKT + SLURF_OP:
		_slurf["hap"] = true
		Geluid.speel("hap_korst", -5.0)
	if _slurf["t"] > SLURF_NEER + SLURF_PAKT + SLURF_OP + 0.3: _slurf = {}

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	stil = 0.0
	tik(e.position)

func tik(p: Vector2) -> void:
	var q := p / PX
	if not eind.is_empty():
		for wat: String in ["bal", "mijn"]: if _eind_vlak(wat).grow(6.0).has_point(q):
			getikt.emit(wat)
			return
	if q.x < oven_vlak().end.x + 4.0 and q.y < tafel_y() + 4.0:      # de hele oven telt; bij twee is het de dichtste deur, en liever een die klaar is
		var i := 0
		for k in ovens.size(): if absf(deur_vlak(k).get_center().y - q.y) < absf(deur_vlak(i).get_center().y - q.y): i = k
		if ovens[i]["stand"] != "klaar" and klaar_vak() >= 0 and not deur_vlak(i).has_point(q): i = klaar_vak()
		_tik_oven(i)
		return
	for k: Dictionary in klanten: if klant_vlak(k).has_point(q):
		k["hup"] = 1.0
		klant_getikt.emit(k)
		return
	if q.y >= blad_y(): _pof(q, 6, Color("fffaf0"), 34.0)     # meel
	Geluid.speel("deeg_tik" if q.y >= tafel_y() else "klop", -14.0)
	getikt.emit("tafel")

func klant_vlak(k: Dictionary) -> Rect2:
	var m := Vector2(bordje_maat())
	return Rect2(k["x"] - _plek_breed() * 0.5, 6.0, _plek_breed(), blad_y() + 6.0).grow_individual(0, 0, 0, 0) if m.x > 0.0 else Rect2()

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1) if not Hoofd.rust else 0.25
	if staat_stil: return
	_t += dt
	stil += dt
	_lap = move_toward(_lap, _lap_wil, dt / 0.22) if not Hoofd.rust else _lap_wil
	_loop_klanten(dt)
	_loop_rij(dt)
	_loop_ovens(dt)
	_loop_slurf(dt)
	_bakker_x = move_toward(_bakker_x, _bakker_wil, LOOP * 1.2 * dt) if not Hoofd.rust else _bakker_wil
	for q: Dictionary in _vlucht.duplicate():
		q["t"] += dt
		if q["t"] < q["duur"] and not Hoofd.rust: continue
		_vlucht.erase(q)
		if (q["klaar"] as Callable).is_valid(): q["klaar"].call()
	for q: Dictionary in _los:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"] *= 1.0 - minf(1.0, dt * float(q.get("rem", 1.2)))
	_los = _los.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	_d.queue_redraw()
	beeld.emit(dt)

func _vlieg(tex: Texture2D, van: Vector2, naar: Vector2, boog: float, duur: float, s: Array, klaar := Callable()) -> void:
	_vlucht.append({"tex": tex, "van": van, "naar": naar, "boog": boog, "t": 0.0, "duur": duur, "s": s, "klaar": klaar})

func _geur(i: int, kleur: Color, hard := 1.0) -> void:
	if Hoofd.rust: return
	var d := deur_vlak(i)
	_los.append({"p": Vector2(randf_range(d.position.x + 6, d.end.x - 2), d.position.y + 2.0), "v": Vector2(randf_range(4, 16), randf_range(-30, -16)) * hard, "t": 0.0, "duur": randf_range(0.9, 1.5), "r": randi_range(2, 4), "kleur": kleur, "rem": 0.6, "groeit": true})
func _pof(p: Vector2, n: int, kleur: Color, hard: float) -> void:
	if Hoofd.rust: return
	for i in n: _los.append({"p": p + Vector2.from_angle(i * TAU / n) * 8.0, "v": Vector2.from_angle(i * TAU / n + randf() * 0.4) * hard * randf_range(0.5, 1.1) * Vector2(1.4, 0.8), "t": 0.0, "duur": randf_range(0.3, 0.6), "r": randi_range(1, 3), "kleur": Color(kleur, 0.85), "rem": 4.0})
func _spetter(p: Vector2, n: int) -> void:
	if Hoofd.rust: return
	for i in n: _los.append({"p": p, "v": Vector2.from_angle(i * TAU / n) * randf_range(34, 70), "t": 0.0, "duur": randf_range(0.5, 0.9), "r": 0, "kleur": Color("ffe07a"), "rem": 2.6})

# ------------------------------------------------------------------ de bakker, en het eind van de ronde

func bakker_komt(houding := "rust") -> void:
	bakker = houding
	_bakker_wil = _bakker_plek()
	if _bakker_x < 0.0: _bakker_x = maat().x + 30.0
func bakker_gaat() -> void: _bakker_wil = maat().x + 40.0
func bakker_staat() -> bool: return bakker != "" and absf(_bakker_x - _bakker_plek()) < 1.0
func _bakker_plek() -> float: return (oven_vlak().end.x + maat().x) * 0.5 + 6.0

## Je eigen brood komt op de tafel, met een bol deeg ernaast.
func ronde_uit(wat: Dictionary, lang := false) -> void:
	geen_deeg()
	var tex := BakBeeld.brood(wat, "bruin", lang)
	var naar := _eind_vlak("mijn").get_center()
	Geluid.speel("brood_glijdt", -6.0)
	_vlieg(tex, Vector2(_bakker_plek(), blad_y() - 12.0), naar, 30.0, 0.6, [1.0, 2.4], func() -> void:
		eind = {"brood": wat, "lang": lang, "t": _t}
		_spetter(naar, 18)
		Geluid.speel("plof", -8.0))

func _eind_vlak(wat: String) -> Rect2:
	var m := _lap_midden()
	return Rect2(m + Vector2(-112, -48), Vector2(124, 96)) if wat == "mijn" else Rect2(m + Vector2(40, -34), Vector2(70, 68))

# ------------------------------------------------------------------ tekenen

func _teken() -> void:
	var m := maat() + Vector2.ONE
	var ty := tafel_y()
	var by := blad_y()
	_d.draw_texture(BakBeeld.straat(Vector2i(int(m.x), int(by) + 2), int(by), int(oven_vlak().end.x) + 15, avond), Vector2.ZERO)
	for k: Dictionary in weg: _teken_klant(k)
	for k: Dictionary in klanten: _teken_klant(k)
	_teken_bakker()
	_d.draw_texture(BakBeeld.toonbank(int(m.x), PLANK), Vector2(0, by))
	for i in bolletjes: _d.draw_texture(BakBeeld.bolletje(), _bolletje_plek(i) - Vector2(9, 8))
	for k: Dictionary in weg + klanten: _teken_bordje(k)
	_d.draw_texture(BakBeeld.tafel(Vector2i(int(m.x), int(m.y - ty) + 1)), Vector2(0, ty))
	_teken_oven()
	_teken_lap()
	for b: Dictionary in rij: if b["stand"] in ["tafel", "wacht"]:
		var wip := 0.0 if b["stand"] == "wacht" else sin(minf(1.0, b["t"] / 0.4) * PI) * 0.35
		_plak(_tex(b, "rauw"), b["p"], b["s"] * (1.0 + wip * 0.4), Vector2(1.0 + wip, 1.0 - wip) if b["stand"] == "tafel" else Vector2.ONE)
	if not eind.is_empty(): _teken_eind()
	for q: Dictionary in _vlucht:
		var e := clampf(q["t"] / maxf(0.01, q["duur"]), 0.0, 1.0)
		var p: Vector2 = (q["van"] as Vector2).lerp(q["naar"], e if q["boog"] > 0.0 else 1.0 - pow(1.0 - e, 2.0)) - Vector2(0, sin(e * PI) * q["boog"])
		_plak(q["tex"], p, lerpf(q["s"][0], q["s"][1], e))
	_teken_slurf()
	for q: Dictionary in _los:
		var e: float = q["t"] / q["duur"]
		var p: Vector2 = (q["p"] as Vector2).round()
		if q["r"] == 0:                                      # een sterretje
			var a := 1.0 - e
			_d.draw_rect(Rect2(p - Vector2(1, 0), Vector2(3, 1)), Color(q["kleur"], a))
			_d.draw_rect(Rect2(p - Vector2(0, 1), Vector2(1, 3)), Color(q["kleur"], a))
		else: _d.draw_texture(Schrift.rondje(q["r"] + int(q.get("groeit", false)) * int(e * 4.0), Color(q["kleur"], 1.0)), p - Vector2.ONE * float(q["r"]), Color(1, 1, 1, (q["kleur"] as Color).a * (1.0 - e)))

func _plak(tex: Texture2D, p: Vector2, s: float, rek := Vector2.ONE) -> void:
	_d.draw_set_transform(p, 0.0, rek * s)
	_d.draw_texture(tex, -tex.get_size() * 0.5)
	_d.draw_set_transform(Vector2.ZERO)

func _bolletje_plek(i: int) -> Vector2:
	var van := oven_vlak().end.x + 14.0
	var stap := minf(22.0, (maat().x - van - 6.0) / 6.0)
	return Vector2(maat().x - 14.0 - stap * i, blad_y() + PLANK - 11.0).round()

## Het dier staat achter de toonbank, met zijn kop boven het bordje.
func _teken_klant(k: Dictionary) -> void:
	var loopt: bool = k.get("loopt", false) or k in weg and k["t"] > BLIJ_S
	var ab := "AB"[int(k["tel"] * 6.0) % 2]
	var houding := "loop" + ab if loopt else "blij" + ab if k["stand"] == "blij" else "knipper" if fmod(k["tel"], 3.4) < 0.14 else "kijk" if fmod(k["tel"] + 1.0, 9.0) < 1.3 else "rust"
	var q := Platen.dier(k["wie"], houding, 0 if k in weg else 3)
	if q == null: return
	var m := q.maat()
	var kop := bordje_top() + clampf((m.y - 34.0) * 0.72, 3.0, 34.0)      # zoveel van hem zit er achter het bordje: van een klein dier niets van zijn kop
	var y: float = kop - 5.0 * sin(k["hup"] * PI) - (absf(sin(k["tel"] * 9.0)) * 2.0 if loopt else 0.0)
	_d.draw_texture_rect(q.tex, Rect2(Vector2(k["x"] - m.x * 0.5, y - m.y).round(), m), false)
	if staat(k) and not loopt and fmod(k["tel"], 7.0) < 1.6:  # hij neuriet
		var e := fmod(k["tel"], 7.0) / 1.6
		_nootje(Vector2(k["x"] + m.x * 0.42 + 3.0 * sin(e * 6.0), y - m.y * 0.7 - 14.0 * e), 1.0 - e)

func _nootje(p: Vector2, a: float) -> void:
	p = p.round()
	_d.draw_rect(Rect2(p, Vector2(3, 3)), Color(0.36, 0.22, 0.42, a))
	_d.draw_rect(Rect2(p + Vector2(2, -6), Vector2(1, 7)), Color(0.36, 0.22, 0.42, a))
	_d.draw_rect(Rect2(p + Vector2(3, -6), Vector2(2, 2)), Color(0.36, 0.22, 0.42, a))

func bordje_top() -> float: return blad_y() + 4.0 - bordje_maat().y

func _teken_bordje(k: Dictionary) -> void:
	var m := bordje_maat()
	var hup := 5.0 * sin(float(k["hup"]) * PI)
	if k["stand"] == "blij":                                 # hij houdt nu zijn brood vast
		if not k.get("brood", {}).is_empty(): _plak(_tex(k["brood"], "bruin"), Vector2(k["x"], bordje_top() + 22.0 - hup), 1.0)
		return
	var aan: bool = k == aan_de_beurt and staat(k)
	var hoek := Vector2(k["x"] - m.x * 0.5, bordje_top() - hup).round()
	if aan and wenk == "bordje": hoek.y -= roundf(3.0 * absf(sin(_t * 4.5)))
	if aan: _d.draw_texture_rect(TekenLicht.gloed(), Rect2(hoek - Vector2(16, 16), Vector2(m) + Vector2(32, 32)), false, Color(1.0, 0.86, 0.45, 0.55 + 0.2 * sin(_t * 3.0)))
	_d.draw_texture(BakBeeld.bordje(m, aan), hoek)
	var ruim := Vector2(m) - Vector2(16, 27)
	var tex := plaat_van(k, ruim)
	_d.draw_texture(tex, (hoek + Vector2(4, 4) + (Vector2(m.x - 8, m.y - 21) - tex.get_size()) * 0.5).round())
	_schrijf(zo_zeg_je(k), hoek + Vector2(m.x * 0.5, m.y - 5.5), m.x - 10.0)
	var poot: Color = POOT.get(k["wie"], Color("c9a27a"))
	for x: float in [6.0, m.x - 14.0]:
		_d.draw_rect(Rect2(hoek + Vector2(x, -3), Vector2(8, 7)), poot.darkened(0.55))
		_d.draw_rect(Rect2(hoek + Vector2(x + 1, -2), Vector2(6, 5)), poot)
		for t: float in [2.0, 4.0]: _d.draw_rect(Rect2(hoek + Vector2(x + 1 + t - 0.0, 1), Vector2(1, 2)), poot.darkened(0.3))

static func zo_zeg_je(k: Dictionary) -> String: return str(Woorden.woord(k["wat"])["latijn"]) if k["woord"] else Woorden.zo_zeg_je("naam_" + str(k["wat"]))

## De letter of het woord in goud, zo groot als het past.
static func plaat_van(k: Dictionary, ruim: Vector2) -> ImageTexture:
	if k["woord"]:
		var s := Streken.van_woord(Woorden.woord(k["wat"]))
		if s == null: s = Schrift.woord(k["wat"])
		var om := s.kader().size
		return s.beeld(maxi(12, floori(minf(ruim.x / om.x, ruim.y / om.y))), "goud")
	var t := str(k["wat"]) + "_los"
	var om := Schrijver.kader(Schrijver.romp(t) + ([Schrijver.puntjes(t)] if not Schrijver.puntjes(t).is_empty() else [])).grow(TekenLicht.DIK * 1.15)
	return TekenVlak.plaat(t, 100.0 * minf(minf(ruim.x / om.size.x, ruim.y / om.size.y), 0.42) * PX)

## Gewone letters, midden onder `p`. In eenheden, anders worden ze hoekig.
func _schrijf(tekst: String, p: Vector2, breed: float) -> void:
	var f := Stijl.LEES_VET
	var maat_ := 17
	while maat_ > 11 and f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x > breed * PX: maat_ -= 1
	var b := f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x
	_d.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / PX)
	_d.draw_string(f, Vector2(p.x * PX - b * 0.5, p.y * PX + 1.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat_, Color("1c6f8f"))
	_d.draw_set_transform(Vector2.ZERO)

func _teken_bakker() -> void:
	if bakker == "": return
	var loopt := absf(_bakker_x - _bakker_wil) > 1.0
	var ab := bakker + "AB"[int(_t * 5.0) % 2]
	var q := Platen.dier("bakker", ab if Platen.heeft("dieren", "bakker/%s/0" % ab) else bakker, 0)
	var m := q.maat()
	_d.draw_texture_rect(q.tex, Rect2(Vector2(_bakker_x - m.x * 0.5, blad_y() + 6.0 - m.y - (absf(sin(_t * 8.0)) * 2.0 if loopt else 0.0)).round(), m), false)

func _teken_lap() -> void:
	if _lap <= 0.01: return
	var v := lap_vlak()
	var tex := BakBeeld.lap(Vector2i((v.size / PX).round()))
	var e := _lap + sin(_lap * PI) * 0.12
	_plak(tex, _lap_midden(), 1.0, Vector2(e, e))

func _teken_oven() -> void:
	var o := oven_vlak()
	_d.draw_rect(Rect2(0, o.position.y + 30.0, o.position.x, o.size.y - 30.0), BakBeeld.STEEN["rand"])
	_d.draw_texture(BakBeeld.oven(Vector2i(o.size), _gaten()), o.position)
	for i in ovens.size(): _teken_deur(i)

func _teken_deur(i: int) -> void:
	var o: Dictionary = ovens[i]
	var g := deur_vlak(i)
	var klaar: bool = o["stand"] == "klaar"
	var vuur := 0.35 if o["stand"] == "leeg" else 0.7
	_d.draw_rect(g, Color("3a1518"))
	for k in 11:                                             # de vlammen, achterin
		var h: float = g.size.y * (0.22 + 0.5 * vuur) * (0.55 + 0.45 * absf(sin(_t * (3.1 + k * 0.37) + k * 1.9)))
		var x := g.position.x + g.size.x * k / 11.0
		var b := g.size.x / 11.0
		for q: Array in [[1.0, Color("e2552d")], [0.66, Color("f79a3a")], [0.34, Color("ffe07a")]]: _d.draw_rect(Rect2((Vector2(x + b * 0.5 * (1.0 - q[0]), g.end.y - h * q[0])).round(), Vector2(ceilf(b * q[0]), roundf(h * q[0]))), q[1])
	var ruit := _ruit(i)
	if o["stand"] in ["bakt", "klaar"]:                      # het wordt dik en bruin
		var b: Dictionary = o["brood"]
		var gaar: float = clampf(o["t"] / baktijd, 0.0, 1.0) if o["stand"] == "bakt" else 1.0
		var s := _past_in(i, b) * lerpf(0.86, 1.0, gaar)
		var p := Vector2(ruit.get_center().x, ruit.end.y - (BakBeeld.ROND.y * 0.5 - 2.0) * s)
		_plak(_tex(b, "rauw"), p, s)
		var zwart: float = clampf((o["t"] - KLAARTIJD + SIS_S) / SIS_S, 0.0, 1.0) if klaar else 0.0
		_d.draw_set_transform(p, 0.0, Vector2(s, s))
		var bruin := _tex(b, "bruin")
		_d.draw_texture(bruin, -bruin.get_size() * 0.5, Color(1, 1, 1, smoothstep(0.1, 0.95, gaar)))
		if zwart > 0.0: _d.draw_texture(_tex(b, "donker"), -bruin.get_size() * 0.5, Color(1, 1, 1, zwart * 0.85))
		_d.draw_set_transform(Vector2.ZERO)
		if not klaar: _d.draw_rect(ruit, Color(1.0, 0.45, 0.12, 0.16 + 0.06 * sin(_t * 9.0)))
	var open: float = o["deur"]
	var wip: float = sin(_t * 22.0) * float(o["wip"]) * 1.6
	if open < 0.95:                                          # de ijzeren deur, met een groot ruit
		var b := g.size.x * (1.0 - open * 0.9)
		var d := Rect2(g.position + Vector2(wip, 0), Vector2(b, g.size.y))
		var kleur: Color = Color("ffcf4a") if klaar else IJZER["vol"]
		var rand: Color = Color("8a5a1c") if klaar else IJZER["rand"]
		var glans: Color = Color("fff3b8") if klaar else IJZER["licht"]
		var dik := Vector2(5.0 * (1.0 - open), 6.0)
		for q: Rect2 in [Rect2(d.position, Vector2(b, dik.y)), Rect2(d.position + Vector2(0, d.size.y - dik.y), Vector2(b, dik.y)), Rect2(d.position, Vector2(dik.x, d.size.y)), Rect2(d.position + Vector2(b - dik.x, 0), Vector2(dik.x, d.size.y))]: _d.draw_rect(q, kleur)
		_d.draw_rect(Rect2(d.position, Vector2(b, 1)), glans)
		_d.draw_rect(Rect2(d.position + Vector2(0, d.size.y - 1), Vector2(b, 1)), rand)
		_d.draw_rect(Rect2(d.position + dik - Vector2(1, 1), Vector2(b - dik.x * 2.0 + 2.0, 1)), rand)
		_d.draw_rect(Rect2(d.position + Vector2(dik.x - 1, d.size.y - dik.y), Vector2(b - dik.x * 2.0 + 2.0, 1)), glans)
		if open < 0.2:
			_d.draw_rect(Rect2(d.position + dik + Vector2(3, 3), Vector2(8, 2)), Color(1, 1, 1, 0.45))
			_d.draw_rect(Rect2(d.position + dik + Vector2(3, 6), Vector2(2, 5)), Color(1, 1, 1, 0.35))
			_d.draw_rect(Rect2(d.position + Vector2(b - 4.0, d.size.y * 0.5 - 6.0), Vector2(3, 12)), glans)
	if klaar:                                                # goud licht, dat klopt
		var klop := 0.5 + 0.5 * sin(_t * 7.0)
		var c := g.get_center()
		var r := 58.0 + 10.0 * klop
		_d.draw_texture_rect(TekenLicht.gloed(), Rect2(c - Vector2(r, r * 0.86), Vector2(r, r * 0.86) * 2.0), false, Color(1.0, 0.84, 0.35, 0.5 + 0.3 * klop))
		for k in 8:
			var a := k * TAU / 8.0 + _t * 0.5
			var p := c + Vector2.from_angle(a) * Vector2(g.size.x * 0.62, g.size.y * 0.66) * (1.0 + 0.12 * klop)
			_d.draw_rect(Rect2((p - Vector2(1, 1)).round(), Vector2(3, 3)), Color("fff3b8"))

## De slurf van Nabil komt van boven, over de luifel, krult om het donkere brood, en gaat er weer mee weg.
func _teken_slurf() -> void:
	if _slurf.is_empty(): return
	var t: float = _slurf["t"]
	var op := t - SLURF_NEER - SLURF_PAKT
	var ver := smoothstep(0.0, SLURF_NEER, t) if op < 0.0 else 1.0 - smoothstep(0.0, SLURF_OP, op)
	var rust := _landt() + Vector2(2, -13)
	var van := Vector2(rust.x + 26.0, -14.0)
	var punt := van.lerp(rust, ver)
	var pakt := smoothstep(SLURF_NEER, SLURF_NEER + SLURF_PAKT, t)
	var tex := _tex(_slurf["brood"], "donker")
	_plak(tex, _landt() if op < 0.0 else punt + Vector2(-2, 13), 1.0 if op < 0.0 else lerpf(1.0, 0.85, clampf(op, 0.0, 1.0)))
	if op > SLURF_OP: return
	var lijn := PackedVector2Array()
	var bocht := Vector2(van.x + 20.0 * ver, lerpf(van.y, punt.y, 0.55))
	for i in 25:
		var e := i / 24.0
		lijn.append(van.lerp(bocht, e).lerp(bocht.lerp(punt, e), e))
	for i in 9:                                              # het krulletje aan het eind
		var a := -PI * 0.5 + i * 0.36 * pakt
		lijn.append(punt + Vector2(-cos(a) * 7.0 + 0.0, sin(a) * 7.0 + 7.0) * Vector2(1.0, 0.8 * pakt + 0.2))
	for laag in 3: for i in lijn.size():
		var r: int = roundi(lerpf(10.0, 4.5, i / float(lijn.size() - 1))) + int([1, 0, -3][laag])
		if r > 0: _d.draw_texture(Schrift.rondje(r, SLURF[laag]), (lijn[i] - Vector2(r, r) - (Vector2(2, 1) if laag == 2 else Vector2.ZERO)).round())
	for i in range(3, 24, 3): _d.draw_rect(Rect2((lijn[i] + Vector2(-4, 0)).round(), Vector2(9, 1)), Color(SLURF[0], 0.55))

func _teken_eind() -> void:
	var b := _eind_vlak("mijn")
	var c := b.get_center()
	_d.draw_texture_rect(TekenLicht.gloed(), Rect2(c - Vector2(86, 66), Vector2(172, 132)), false, Color(1.0, 0.86, 0.45, 0.6))
	_plak(BakBeeld.brood(eind["brood"], "bruin", eind["lang"]), c, 2.4 if not eind["lang"] else 1.3)
	for k in 3:                                              # het dampt
		for i in 9:
			var e := fmod(_t * 0.5 + k * 0.33 + i * 0.02, 1.0)
			_d.draw_rect(Rect2((c + Vector2(-26 + k * 26 + 5.0 * sin(e * 9.0 + k + i * 0.35), -40.0 - e * 22.0 - i * 1.6)).round(), Vector2(2, 2)), Color(1, 1, 1, 0.55 * (1.0 - e)))
	var d := _eind_vlak("bal").get_center()
	var wip := absf(sin(_t * 3.4)) if wenk == "bal" else 0.0
	if wenk == "bal": _d.draw_texture_rect(TekenLicht.gloed(), Rect2(d - Vector2(56, 52), Vector2(112, 104)), false, Color(1.0, 0.95, 0.7, 0.45 + 0.3 * wip))
	_plak(BakBeeld.bolletje(), d - Vector2(0, 6.0 * wip), 3.4, Vector2(1.0 - 0.06 * wip, 1.0 + 0.08 * wip))

# ------------------------------------------------------------------ voor de regie en de proefspeler

func _op_scherm(v: Rect2) -> Rect2: return Rect2(global_position + v.position * PX, v.size * PX)
func vlakken() -> Dictionary:
	var uit := {}
	for i in ovens.size(): uit["bak:oven%d" % i] = _op_scherm(deur_vlak(i))
	if klaar_vak() >= 0: uit["ding:bakoven"] = _op_scherm(deur_vlak(klaar_vak()))      # alleen als er een klaar is; de bakkerij erachter heeft zelf ook een ding `oven`
	for i in klanten.size(): if staat(klanten[i]): uit["bak:klant%d" % i] = _op_scherm(Rect2(Vector2(klanten[i]["x"] - bordje_maat().x * 0.5, bordje_top()), bordje_maat()))
	if not aan_de_beurt.is_empty() and staat(aan_de_beurt): uit["ding:bordje"] = _op_scherm(Rect2(Vector2(aan_de_beurt["x"] - bordje_maat().x * 0.5, bordje_top()), bordje_maat()))
	if _lap_wil > 0.5: uit["bak:deeg"] = Rect2(global_position + lap_vlak().position, lap_vlak().size)
	if not eind.is_empty():
		uit["ding:deegbal"] = _op_scherm(_eind_vlak("bal"))
		uit["bak:mijn"] = _op_scherm(_eind_vlak("mijn"))
	return uit
