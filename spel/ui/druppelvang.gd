# SPDX-License-Identifier: GPL-3.0-or-later
class_name DruppelVang
extends Control
## Druppels vangen van dichtbij (docs/VERHAAL-7.md, "Zo gaat druppels vangen"): uit het donker zakt een druppel met een letter erin. Eronder rijdt het kind een plank heen en weer, met een glas en een
## trommel. Op het glas wordt alles dun, op de trommel wordt alles dik. Elke plek is goed, er is nooit haast, en na acht druppels speelt de toren ze als wijsje.
##   var v := DruppelVang.new()      v.waar = "kamer"      v.size = ..      add_child(v)
##   v.leg(["taa", "saad", ...])     deze druppels, een voor een      v.valt_zelf()      Stip duwt de plank, en hij valt
## Er staat nooit meer dan een letter in beeld: zo ontstaat er nooit een woord. Het wijsje onderaan zijn stippen: hoog en licht van het glas, laag en rond van de trommel.

signal zegt(letter: String)            ## deze klank moet nu klinken
signal landde(letter: String, dik: bool, nr: int)
signal af()                            ## het wijsje is uit

const PX := PixelVak.PX
## Dun naast dik, en hoeveel halve tonen hun toon van de a5 van Taa af ligt (gereedschap/geluid/torenspel.py).
const BROER := {"sien": "saad", "taa": "taa_dik", "dhaal": "dhaa_dik", "daal": "daad"}
const TOON := {"sien": 7, "taa": 0, "dhaal": -3, "daal": -14}
const TIK := 8.0                       ## kunstpixels: minder ver, dan was het een tik
const GLAS := -54.0                    ## zo staan ze op de plank, vanaf haar midden
const TROMMEL := 47.0
const BREED := 162
const TEL_S := 0.40
const MAAT := [1.0, 0.5, 0.5, 2.0]
const WEG_S := 1.75                    ## s van het neerkomen tot de volgende druppel
const VRIJ_S := 4.0                    ## s: een hand die blijft liggen houdt de druppel niet tegen

var waar := "trap"
var mag := true
var stilte := 0.0                      ## s: zo lang deed het kind niets
var deed := 0                          ## zo vaak reed of tikte het kind
var nr := 0                            ## de hoeveelste druppel van deze ronde
var gevallen: Array = []               ## {letter, dik}
var speelt := false                    ## de toren speelt het wijsje

var _rij: Array = []
var _druppel := {}                     ## {letter, x, t, stand: "komt" "hangt" "valt" "ligt", ...}; leeg = er is er geen
var _plank := 135.0
var _wil := 135.0
var _rolt := 0.0
var _rol_geluid := 0.0
var _vinger := -1
var _van := Vector2.ZERO
var _greep := 0.0
var _ver := 0.0
var _laat_los := false                 ## het kind liet de plank los: hij mag vallen
var _tikt := 0
var _stil_vinger := 0.0
var _t := 0.0
var _bons := {"glas": 0.0, "trommel": 0.0}
var _spat: Array = []
var _speel_nr := -1
var _speel_s := 0.0
var _noot_wip := {}
var _wieg := 0.0
var _schrik := 0.0
var _d := Node2D.new()
var _lijf := Node2D.new()              ## de letter in de druppel, of groot erboven: alleen opnieuw getekend als het een andere is
var _wie := ["", false]
var _stip: Stipje

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_d.scale = Vector2(PX, PX)
	_d.draw.connect(_teken)
	add_child(_d)
	_lijf.draw.connect(_teken_lijf)
	_stip = Stipje.maak(Stipje.nu(), 0)
	_stip.hupt = false
	add_child(_stip)
	add_child(_lijf)
	resized.connect(func() -> void:
		_plank = clampf(_plank, 30.0, maat().x - 30.0)
		_d.queue_redraw())

func maat() -> Vector2: return size / PX
func vloer() -> float: return maat().y - 22.0
func op_de_plank() -> float: return vloer() - 25.0
func bezig() -> bool: return speelt or _vinger >= 0 or not _druppel.is_empty() and _druppel["stand"] != "hangt"
func hangt() -> bool: return not _druppel.is_empty() and _druppel["stand"] == "hangt"

## Op het scherm, voor de proefspeler.
func vlak_plank() -> Rect2: return Rect2(global_position + Vector2(_plank - 24.0, op_de_plank() - 10.0) * PX, Vector2(48, 42) * PX)
func vlak_glas() -> Rect2: return Rect2(global_position + Vector2(_plank + GLAS - 23.0, op_de_plank() - 52.0) * PX, Vector2(46, 52) * PX)
func vlak_trommel() -> Rect2: return Rect2(global_position + Vector2(_plank + TROMMEL - 34.0, op_de_plank() - 54.0) * PX, Vector2(68, 54) * PX)
func vlak_druppel() -> Rect2: return Rect2(global_position + (_druppel_plek() - Vector2(31, 45)) * PX, Vector2(62, 76) * PX) if not _druppel.is_empty() else Rect2()

## Een nieuwe ronde.
func leg(letters: Array) -> void:
	_rij = letters.duplicate()
	gevallen.clear()
	nr = 0
	speelt = false
	_speel_nr = -1
	_volgende()

static func dun(letter: String) -> String: return str(BROER.find_key(letter)) if letter in BROER.values() else letter
static func wordt(letter: String, dik: bool) -> String: return BROER[dun(letter)] if dik else dun(letter)

func _volgende() -> void:
	_druppel = {}
	if nr >= _rij.size(): return _begin_wijsje()
	var x := roundf(maat().x * 0.5 + [-26.0, 24.0, 6.0, -18.0, 30.0, -4.0, 16.0, -30.0][nr % 8])
	_druppel = {"letter": _rij[nr], "x": x, "t": 0.0, "stand": "komt", "zei": false}
	_tikt = 0
	_laat_los = false
	Geluid.speel("druppel_hangt", -6.0)
	if Hoofd.rust: _druppel["stand"] = "hangt"

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var i: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and (_vinger < 0 or _ver < TIK): _druk(e.position / PX, i)
		elif not e.pressed and i == _vinger: _los(e.position / PX)
	elif _vinger >= 0 and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion): _sleep(e.position / PX)

func _druk(p: Vector2, i: int) -> void:
	stilte = 0.0
	_vinger = i
	_van = p
	_ver = 0.0
	_stil_vinger = 0.0
	_greep = _wil - p.x

func _sleep(p: Vector2) -> void:
	_ver = maxf(_ver, p.distance_to(_van))
	if _ver < TIK: return
	stilte = 0.0
	_stil_vinger = 0.0
	if mag: _rijd_naar(p.x + _greep)

func _rijd_naar(x: float) -> void: _wil = clampf(x, maat().x * 0.5 - 100.0, maat().x * 0.5 + 100.0)

func _los(p: Vector2) -> void:
	_vinger = -1
	stilte = 0.0
	deed += 1
	if _ver < TIK: return _tik(p)
	if mag: _laat_los = true

func _tik(p: Vector2) -> void:
	var q := p * PX
	if _stip.vlak().has_point(q) and not Rect2(vlak_glas().position - global_position, vlak_glas().size).has_point(q):
		_stip.giechel()
		return Geluid.speel("giechel", -8.0)
	if not _druppel.is_empty() and Rect2(vlak_druppel().position - global_position, vlak_druppel().size).has_point(q) and _druppel["stand"] == "hangt":
		_tikt += 1
		_druppel["ril"] = 1.0
		if _tikt > 1 and mag: _laat_los = true
		else: zegt.emit(_druppel["letter"])
		return Geluid.speel("water_tik", -8.0)
	if p.distance_to(_slak_plek()) < 27.0:
		_schrik = 1.2
		return Geluid.speel("plop", -10.0)
	for naam: String in ["glas", "trommel"]:                 # tik, of tok: en hij rolt onder de druppel
		var v := vlak_glas() if naam == "glas" else vlak_trommel()
		if Rect2(v.position - global_position, v.size).grow(5.0).has_point(q):
			_bons[naam] = 1.0
			Geluid.speel("druppel_" + naam, -7.0)
			if hangt() and mag:
				_rijd_naar(_druppel["x"] - (GLAS if naam == "glas" else TROMMEL))
				_laat_los = true
			return
	if p.y > vloer() - 70.0 and mag:                          # naast de plank: hij rijdt erheen
		_rijd_naar(p.x)
		if hangt(): _laat_los = true
		return
	Geluid.speel("water_tik", -9.0)                          # de muur is nat
	_spetter(p, 6, 0.6)

## Doet het kind niets, dan duwt Stip de plank een eindje, en valt hij toch.
func valt_zelf() -> void:
	if not hangt() or _laat_los: return
	_stip.doe("juich", 0.8)
	_stip.hup()
	_rijd_naar(_druppel["x"] - (TROMMEL if nr % 2 else GLAS))
	_laat_los = true

# ------------------------------------------------------------------ vallen

## Wat het dichtst onder hem staat: de druppel valt nooit ernaast.
func _onder(x: float) -> bool: return absf(_plank + TROMMEL - x) < absf(_plank + GLAS - x)

func _valt() -> void:
	_laat_los = false
	_druppel["stand"] = "valt"
	_druppel["t"] = 0.0
	_druppel["dik"] = _onder(_druppel["x"])
	Geluid.speel("druppel_valt", -8.0)
	if Hoofd.rust: _landt()

func _landt() -> void:
	var dik: bool = _druppel["dik"]
	var was: String = _druppel["letter"]
	var nu := wordt(was, dik)
	_druppel["stand"] = "ligt"
	_druppel["t"] = 0.0
	_druppel["was"] = was
	_druppel["nu"] = nu
	_bons["trommel" if dik else "glas"] = 1.0
	_klink(nu, dik)
	_spetter(Vector2(_vak_x(dik), op_de_plank() - 50.0), 16, 1.0)
	gevallen.append({"letter": nu, "dik": dik})
	landde.emit(nu, dik, nr)
	if Hoofd.rust:
		zegt.emit(nu)
		nr += 1
		_volgende()

func _vak_x(dik: bool) -> float: return _plank + (TROMMEL if dik else GLAS)
func _klink(letter: String, dik: bool, db := 0.0) -> void: Geluid.toon("druppel_trommel" if dik else "druppel_glas", TOON.get(dun(letter), 0), db)

func _begin_wijsje() -> void:
	speelt = true
	_speel_nr = -1
	_speel_s = 0.7
	if Hoofd.rust: _wijsje_uit()

func _wijsje_uit() -> void:
	speelt = false
	_speel_nr = -1
	af.emit()

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) if not Hoofd.rust else 0.25
	_t += dt
	stilte = 0.0 if _vinger >= 0 else stilte + dt
	_stil_vinger += dt
	if _vinger >= 0 and _stil_vinger > VRIJ_S:
		_vinger = -1
		if _ver >= TIK: _laat_los = true
	var was := _plank
	_plank = lerpf(_plank, _wil, 1.0 - exp(-dt * (22.0 if _vinger >= 0 else 9.0))) if not Hoofd.rust else _wil
	_rolt += (_plank - was) / 8.0
	_rol_geluid += absf(_plank - was)
	if _rol_geluid > 46.0:
		_rol_geluid = 0.0
		Geluid.speel("plank_rijdt", -9.0)
	for k: String in _bons: _bons[k] = maxf(0.0, _bons[k] - dt * 2.6)
	for k: int in _noot_wip.keys(): _noot_wip[k] = maxf(0.0, _noot_wip[k] - dt * 2.5)
	_schrik = maxf(0.0, _schrik - dt)
	if not _druppel.is_empty(): _beweeg(dt)
	if speelt: _speel(dt)
	for q: Dictionary in _spat:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"].y += 260.0 * dt
	_spat = _spat.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	_stip.position = Vector2(_plank - 9.0, op_de_plank() + 1.0 - 3.0 * sin(minf(1.0, maxf(_bons["trommel"], _bons["glas"])) * PI)) * PX
	if absf(_wil - _plank) > 6.0 and _stip.houding == "rust": _stip.kijkt = 0 if _wil > _plank else 3
	_d.queue_redraw()
	_leg_letter()

func _beweeg(dt: float) -> void:
	var d := _druppel
	d["t"] += dt
	d["ril"] = maxf(0.0, d.get("ril", 0.0) - dt * 2.0)
	match d["stand"]:
		"komt": if d["t"] > 0.55:
			d["stand"] = "hangt"
			d["t"] = 0.0
		"hangt":
			if not d["zei"]:
				d["zei"] = true
				d["ril"] = 1.0
				zegt.emit(d["letter"])
			if _laat_los and (absf(_plank - _wil) < 3.0 or Hoofd.rust) and (d["t"] > 0.35 or Hoofd.rust): _valt()
		"valt": if d["t"] > 0.36: _landt()
		"ligt":
			var ander: bool = d["was"] != d["nu"]
			if ander and d["t"] > 0.28 and not d.has("om"):
				d["om"] = true
				Geluid.speel("letter_zwelt" if d["dik"] else "letter_krimpt", -7.0)
			if d["t"] > (0.62 if ander else 0.34) and not d.has("riep"):
				d["riep"] = true
				zegt.emit(d["nu"])
			if d["t"] > WEG_S - 0.35: _noot_wip[nr] = _noot_wip.get(nr, 1.0)
			if d["t"] > WEG_S:
				nr += 1
				_volgende()

## Het wijsje: om de beurt een letter van licht op de muur, met zijn toon.
func _speel(dt: float) -> void:
	_speel_s -= dt
	_wieg += dt
	if _speel_s > 0.0: return
	_speel_nr += 1
	if _speel_nr >= gevallen.size(): return _wijsje_uit()
	var q: Dictionary = gevallen[_speel_nr]
	_speel_s = TEL_S * MAAT[_speel_nr % 4] + (0.5 if _speel_nr == gevallen.size() - 1 else 0.0)
	_klink(q["letter"], q["dik"], 1.0)
	_bons["trommel" if q["dik"] else "glas"] = 1.0
	_noot_wip[_speel_nr] = 1.0
	if _speel_nr % 4 == 3: _stip.hup()

func _spetter(p: Vector2, n: int, hard: float) -> void:
	if Hoofd.rust: return
	for i in n: _spat.append({"p": p, "v": Vector2(randf_range(-70, 70), randf_range(-120, -40)) * hard, "t": 0.0, "duur": randf_range(0.35, 0.6)})

# ------------------------------------------------------------------ tekenen

const HANG := 92.0                     ## zo laag hangt zijn buik
func _druppel_plek() -> Vector2:
	var d := _druppel
	if d.is_empty(): return Vector2(-100, -100)
	var x: float = d["x"]
	match d["stand"]:
		"komt": return Vector2(x, lerpf(-50.0, HANG, 1.0 - pow(1.0 - clampf(d["t"] / 0.55, 0.0, 1.0), 2.4)))
		"valt":
			var s := clampf(d["t"] / 0.36, 0.0, 1.0)
			return Vector2(lerpf(x, _vak_x(d["dik"]), s * s), lerpf(HANG, op_de_plank() - 58.0, s * s))
		"ligt": return Vector2(_vak_x(d["dik"]), op_de_plank() - 58.0)
	return Vector2(x + sin(_t * 26.0) * 1.6 * d.get("ril", 0.0), HANG + sin(_t * 2.6) * 2.0)

func _licht_plek() -> Vector2: return Vector2(maat().x * 0.5, minf(maat().y * 0.36, 118.0))
func _slak_plek() -> Vector2: return Vector2(maat().x - 32.0, maat().y * 0.5 - 6.0)      ## de punt van de richel

## Waar de letter nu is, en hoe groot: in de druppel, erboven, of van licht op de muur.
func _leg_letter() -> void:
	var wie := ""
	var groot := false
	var p := Vector2.ZERO
	var s := Vector2.ONE
	var a := 1.0
	if speelt and _speel_nr >= 0 and _speel_nr < gevallen.size():
		wie = gevallen[_speel_nr]["letter"]
		groot = true
		p = _licht_plek()
		s *= 1.0 + 0.14 * sin(minf(1.0, float(_noot_wip.get(_speel_nr, 0.0))) * PI)
	elif not _druppel.is_empty():
		var d := _druppel
		p = _druppel_plek()
		wie = d["letter"]
		if d["stand"] == "ligt":                              # hij springt eruit, wordt dun of dik, en vliegt naar zijn stip
			groot = true
			var t: float = d["t"]
			wie = d["nu"] if d["was"] == d["nu"] or t > 0.45 else d["was"]
			p = Vector2(clampf(p.x, 58.0, maat().x - 58.0), lerpf(p.y, _licht_plek().y + 20.0, 1.0 - pow(1.0 - clampf(t / 0.3, 0.0, 1.0), 2.0)))
			s *= lerpf(0.4, 0.86, clampf(t / 0.3, 0.0, 1.0))
			if d["was"] != d["nu"] and t > 0.28 and t < 0.66:
				var m := sin((t - 0.28) / 0.38 * PI)
				s *= Vector2(1.0 + 0.55 * m, 1.0 - 0.25 * m) if d["dik"] else Vector2(1.0 - 0.6 * m, 1.0 + 0.25 * m)
			if t > WEG_S - 0.35:
				var v := clampf((t - WEG_S + 0.35) / 0.35, 0.0, 1.0)
				p = p.lerp(_noot_plek(nr), v * v)
				s *= 1.0 - 0.85 * v
	if [wie, groot] != _wie:
		_wie = [wie, groot]
		_lijf.queue_redraw()
	_lijf.visible = wie != ""
	_lijf.position = p.round() * PX
	_lijf.scale = s * PX
	_lijf.modulate.a = a

func _teken_lijf() -> void:
	var l: String = _wie[0]
	var teken := l + "_los"
	if l == "" or not Schrijver.bron().has(teken): return
	var dik_ := l in BROER.values()
	var ruim := 40.0 if not _wie[1] else 112.0
	var k := LetterWissel.kader(l, "los")
	var s := minf(ruim / k.size.x, ruim / k.size.y)
	var hier := -k.get_center() * s
	var straal := LetterFiguur.DIK * s * (1.35 if dik_ else 0.72)      # een dikke letter staat dik, een dunne dun
	var dik := maxi(2, roundi(straal))
	var verf := {"rand": Color("1c3a78"), "diep": Color("d5ecff"), "vol": Color("ffffff"), "licht": Color("ffffff")}
	if _wie[1]: verf = {"rand": Color("6e3812"), "diep": Color("f0a53c"), "vol": Color("ffd873"), "licht": Color("fff3bd")} if dik_ else {"rand": Color("23539a"), "diep": Color("a8dcff"), "vol": Color("eefaff"), "licht": Color("ffffff")}
	LetterWissel.streep(_lijf, Schrijver.romp(teken).map(func(q: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(s, s), 0.0, hier) * q), dik, verf)
	for g in Schrijver.puntjes(teken):
		var m := (g * s + hier).round()
		var r := maxi(2, dik)
		_lijf.draw_texture(Schrift.rondje(r + 1, verf["rand"]), m - Vector2.ONE * (r + 1))
		_lijf.draw_texture(TekenLicht.bolletje(r), m - Vector2.ONE * (r + 1))

## De stippen van het wijsje, op de rand onderaan: van het glas klein, hoog en blauw, van de trommel groot, laag en goud.
func _noot_plek(i: int) -> Vector2: return Vector2(maat().x * 0.5 + (i - 3.5) * minf(28.0, maat().x / 9.6), maat().y - 10.0)

func _teken() -> void:
	var m := maat().round()
	var k: Dictionary = DruppelBeeld.WAND[waar]
	_d.draw_texture(DruppelBeeld.wand(waar, Vector2i(m)), Vector2.ZERO)
	var sl := _slak_plek().round()                          # de richel met Sabir
	_d.draw_rect(Rect2(sl.x, sl.y, 70, 9), k["voeg"])
	_d.draw_rect(Rect2(sl.x + 2.0, sl.y, 70, 6), k["richel"])
	_d.draw_rect(Rect2(sl.x + 2.0, sl.y, 70, 2), k["richel_licht"])
	_teken_slak(sl)
	if speelt and _speel_nr >= 0:
		var dik: bool = gevallen[mini(_speel_nr, gevallen.size() - 1)]["dik"]
		var r := 88.0
		_d.draw_texture_rect(LampBeeld.rondje(56), Rect2(_licht_plek() - Vector2(r, r), Vector2(r, r) * 2.0), false, Color("ffc46a") if dik else Color("9fdcff"))
	_d.draw_rect(Rect2(0, vloer(), m.x, m.y - vloer()), k["voeg"])      # de rand waar de plank over rijdt
	_d.draw_rect(Rect2(0, vloer() + 1.0, m.x, 3), k["richel_licht"])
	_d.draw_rect(Rect2(0, vloer() + 4.0, m.x, m.y - vloer() - 4.0), k["richel"])
	for i in maxi(gevallen.size(), 0):
		if i == nr and not _druppel.is_empty() and _druppel["stand"] == "ligt" and _druppel["t"] < WEG_S - 0.05: continue
		var dik: bool = gevallen[i]["dik"]
		var wip := sin(float(_noot_wip.get(i, 0.0)) * PI)
		var p := (_noot_plek(i) + Vector2(0, (2.0 if dik else -3.0) - 9.0 * wip)).round()
		var r := 6 if dik else 4
		if speelt and i == _speel_nr: _d.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(16, 16), Vector2(32, 32)), false, Color(1.0, 0.95, 0.75, 0.9))
		_d.draw_texture(Schrift.rondje(r, Color("6e3812") if dik else Color("1c3a78")), p - Vector2(r, r))
		_d.draw_texture(Schrift.rondje(r - 1, Color("ffc94d") if dik else Color("a8dcff")), p - Vector2(r - 1, r - 1))
	_teken_plank()
	if not _druppel.is_empty() and _druppel["stand"] != "ligt":
		var p := _druppel_plek().round()
		if _druppel["stand"] != "valt": _d.draw_rect(Rect2(p.x - 0.0, 0, 1, maxf(0.0, p.y - 44.0)), Color(0.72, 0.88, 1.0, 0.75))
		_d.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(46, 46), Vector2(92, 92)), false, Color(0.55, 0.78, 1.0, 0.34))
		var rek := 1.0 + (0.12 if _druppel["stand"] == "valt" else 0.02 * sin(_t * 5.2))
		_d.draw_set_transform(p, 0.0, Vector2(1.0 / rek, rek))
		_d.draw_texture(DruppelBeeld.druppel(), Vector2(-31, -45))
		_d.draw_set_transform(Vector2.ZERO)
	for q: Dictionary in _spat: _d.draw_rect(Rect2((q["p"] as Vector2).round(), Vector2(2, 3 if q["t"] < 0.2 else 2)), Color(0.75, 0.92, 1.0, 1.0 - pow(q["t"] / q["duur"], 2.0)))

## Zijn huisje staat op de richel, zijn lijf hangt eroverheen. Bij het wijsje wiegt hij mee met zijn voelsprieten; een tik, en hij trekt ze in.
func _teken_slak(p: Vector2) -> void:
	var wieg := roundi(sin(_wieg * PI / TEL_S)) if speelt else 0
	var hoe := "in1" if _schrik > 0.0 else ("wiegA" if wieg <= 0 else "wiegB") if speelt else "rustA" if fposmod(_t, 2.4) < 1.2 else "rustB"
	if not Platen.heeft("dieren", "slak/%s/0" % hoe): return _d.draw_texture(DruppelBeeld.slak(wieg), p + Vector2(2.0, -30.0 + (4.0 if _schrik > 0.0 else 0.0)))
	var q := Platen.dier("slak", hoe, 0)
	_d.draw_texture_rect(q.tex, Rect2(p + q.schuif, q.maat()), false)

func _teken_plank() -> void:
	var y := op_de_plank()
	var x := roundf(_plank)
	for y2 in 3: _d.draw_rect(Rect2(x - BREED * 0.5 + 4.0 + y2 * 3.0, vloer() + 1.0 + y2, BREED - 8.0 - y2 * 6.0, 1), Color(0.05, 0.03, 0.12, 0.35))
	for w: float in [-60.0, 60.0]: _d.draw_texture(DruppelBeeld.wiel(posmod(roundi(_rolt * 2.6), 8)), Vector2(x + w - 8.0, y + 9.0))
	if waar == "kamer":                                      # hier is het een dienblad, van koper
		_d.draw_rect(Rect2(x - BREED * 0.5, y, BREED, 9), LampBeeld.BRONS["rand"])
		_d.draw_rect(Rect2(x - BREED * 0.5 + 2.0, y + 2.0, BREED - 4.0, 5), LampBeeld.BRONS["vol"])
		_d.draw_rect(Rect2(x - BREED * 0.5 + 2.0, y + 2.0, BREED - 4.0, 1), LampBeeld.BRONS["glans"])
	else: _d.draw_texture(DruppelBeeld.plank(BREED), Vector2(x - BREED * 0.5, y))
	var wg: float = sin(_bons["glas"] * PI * 3.0) * _bons["glas"]
	var g := Vector2(x + GLAS, y + 1.0)
	_d.draw_set_transform(g, wg * 0.05)
	_d.draw_texture(DruppelBeeld.glas(false), Vector2(-23, -52))
	_d.draw_texture(DruppelBeeld.glas(true), Vector2(-23, -52))
	var wt: float = sin(_bons["trommel"] * PI)
	_d.draw_set_transform(Vector2(x + TROMMEL, y + 1.0), 0.0, Vector2(1.0 + 0.07 * wt, 1.0 - 0.09 * wt))
	_d.draw_texture(DruppelBeeld.stok(), Vector2(-37, -92.0 - 10.0 * wt))      # aan de kant waar hij in de letter ook staat
	_d.draw_texture(DruppelBeeld.trommel(), Vector2(-34, -54))
	_d.draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------------ voor de regie

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()

func vlakken() -> Dictionary: return {"ding:plank": vlak_plank(), "druppel:glas": vlak_glas(), "druppel:trommel": vlak_trommel()} if mag and hangt() else {}
