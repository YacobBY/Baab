# SPDX-License-Identifier: GPL-3.0-or-later
class_name GatVlak
extends Control
## Het trapgat van de toren, van onderen gezien (docs/VERHAAL-7.md, "Zo praat het trapgat terug"): de trap draait rond een donker gat omhoog. Wat het kind erin roept vliegt naar boven, en een tel later
## valt het terug: lager, en vier letters als hun dikke broer.
##   var v := GatVlak.new()      v.size = ..      add_child(v)
##   v.roep("sien", "saad", f)   Sien vliegt omhoog, en Saad komt terug; f wordt geroepen als hij er is      v.bezig()
## Een tik op het gat zelf geeft ook iets terug: `getikt`.

signal getikt()

const PX := PixelVak.PX
const OP_S := 0.95                     ## s: naar boven
const STIL_S := 0.62                   ## s: dan hoor je even niets
const NEER_S := 0.55
const BLIJFT_S := 1.7

var stilte := 0.0
var _wie := ""
var _wordt := ""
var _daar := Callable()
var _s := -1.0
var _t := 0.0
var _ring: Array = []                  ## s van elke kring
var _vonk: Array = []
var _stap := 0
var _d := Node2D.new()
var _lijf := Node2D.new()
var _toont := ""
var _stip: Stipje

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_d.scale = Vector2(PX, PX)
	_d.draw.connect(_teken)
	add_child(_d)
	_lijf.draw.connect(_teken_lijf)
	add_child(_lijf)
	_stip = Stipje.maak(Stipje.nu(), 0)
	add_child(_stip)
	resized.connect(func() -> void: _stip.position = Vector2(52.0, size.y - 8.0))

func maat() -> Vector2: return size / PX
func gat() -> Vector2: return Vector2(maat().x * 0.5, maat().y * 0.42)
func bezig() -> bool: return _s >= 0.0
func vlak_gat() -> Rect2: return Rect2(global_position + (gat() - Vector2(50, 50)) * PX, Vector2(100, 100) * PX)

func roep(letter: String, wordt: String, daar: Callable) -> void:
	_wie = letter
	_wordt = wordt
	_daar = daar
	_s = 0.0
	_stap = 0
	stilte = 0.0
	_stip.hup()
	Geluid.speel("gat_roep", -5.0)
	if Hoofd.rust:
		_s = -1.0
		_toont = wordt
		daar.call()

## Er komt alleen een galm terug.
func galm() -> void:
	_ring.append_array([0.0, -0.25, -0.5])
	Geluid.speel("gat_galm", -2.0)
	_stip.doe("luistert", 1.2)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or not e.pressed: return
	accept_event()
	stilte = 0.0
	if _stip.vlak().has_point(e.position):
		_stip.giechel()
		return Geluid.speel("giechel", -8.0)
	_ring.append(0.0)
	if not bezig(): getikt.emit()
	else: Geluid.speel("water_tik", -10.0)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) if not Hoofd.rust else 0.25
	_t += dt
	stilte += dt
	if _s >= 0.0:
		_s += dt
		stilte = 0.0
		if _stap == 0 and _s > OP_S + STIL_S:
			_stap = 1
			_ring.append_array([0.0, -0.18, -0.36])
			_daar.call()
		if _stap == 1 and _s > OP_S + STIL_S + NEER_S + BLIJFT_S:
			_s = -1.0
			for i in 18: _vonk.append({"p": gat() + Vector2(randf_range(-36, 36), randf_range(-26, 40)), "v": Vector2(randf_range(-20, 20), randf_range(-46, -14)), "t": 0.0})
	for i in _ring.size(): _ring[i] += dt
	_ring = _ring.filter(func(s: float) -> bool: return s < 1.3)
	for q: Dictionary in _vonk:
		q["t"] += dt
		q["p"] += q["v"] * dt
	_vonk = _vonk.filter(func(q: Dictionary) -> bool: return q["t"] < 0.8)
	_leg_letter()
	_d.queue_redraw()

## Rond en rond naar boven, steeds kleiner; en dan recht naar beneden, groot, met een deining.
func _leg_letter() -> void:
	var wie := ""
	if _s >= 0.0 and _s < OP_S:
		wie = _wie
		var d := _s / OP_S
		var v := pow(d, 0.75)
		var a := PI * 0.5 + v * TAU * 1.15
		var ver := (maat().y * 0.42) * pow(1.0 - v, 1.3)
		_lijf.position = (gat() + Vector2.from_angle(a) * Vector2(ver * 0.72, ver)).round() * PX
		_lijf.scale = Vector2.ONE * PX * lerpf(0.72, 0.05, v)
		_lijf.modulate.a = 1.0 - pow(d, 5.0)
	elif _s >= OP_S + STIL_S:
		wie = _wordt
		var t := _s - OP_S - STIL_S
		var v := clampf(t / NEER_S, 0.0, 1.0)
		var veer := 1.0 + 0.18 * exp(-maxf(0.0, t - NEER_S * 0.7) * 4.0) * sin(t * 15.0)
		_lijf.position = (gat() + Vector2(0, 8.0 * v)).round() * PX
		_lijf.scale = Vector2(veer, 2.0 - veer) * PX * lerpf(0.06, 1.0, 1.0 - pow(1.0 - v, 2.2))
		_lijf.modulate.a = minf(1.0, v * 3.0) * clampf((NEER_S + BLIJFT_S - t) * 4.0, 0.0, 1.0)
	_lijf.visible = wie != ""
	if wie != "" and wie != _toont:
		_toont = wie
		_lijf.queue_redraw()

func _teken_lijf() -> void:
	var teken := _toont + "_los"
	if not Schrijver.bron().has(teken): return
	var is_dik := _toont in DruppelVang.BROER.values()
	var ruim := minf(maat().x * 0.62, 170.0)
	var k := LetterWissel.kader(_toont, "los")
	var s := minf(ruim / k.size.x, ruim * 0.9 / k.size.y)
	var hier := -k.get_center() * s
	var dik := maxi(3, roundi(LetterFiguur.DIK * s * (1.3 if is_dik else 0.8)))
	_lijf.draw_texture_rect(TekenLicht.gloed(), Rect2(-Vector2(ruim, ruim) * 0.75, Vector2(ruim, ruim) * 1.5), false, Color(1.0, 0.85, 0.5, 0.35))
	LetterWissel.streep(_lijf, Schrijver.romp(teken).map(func(q: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(s, s), 0.0, hier) * q), dik, TekenLicht.GOUD)
	for g in Schrijver.puntjes(teken):
		var m := (g * s + hier).round()
		_lijf.draw_texture(Schrift.rondje(dik + 1, TekenLicht.GOUD["rand"]), m - Vector2.ONE * (dik + 1))
		_lijf.draw_texture(TekenLicht.bolletje(dik), m - Vector2.ONE * (dik + 1))

func _teken() -> void:
	_d.draw_texture(trap(Vector2i(maat().round())), Vector2.ZERO)
	_d.draw_texture_rect(TekenLicht.gloed(), Rect2(gat() - Vector2(26, 26), Vector2(52, 52)), false, Color(0.62, 0.70, 1.0, 0.45 + 0.08 * sin(_t * 1.3)))
	for s: float in _ring: if s > 0.0:                       # kringen, van de nok naar beneden
		var d := s / 1.3
		_d.draw_set_transform(gat(), 0.0, Vector2(1.0, 1.12))
		_d.draw_arc(Vector2.ZERO, 8.0 + d * maat().x * 0.62, 0.0, TAU, 48, Color(1.0, 0.95, 0.78, 0.6 * (1.0 - d)), 3.0)
	_d.draw_set_transform(Vector2.ZERO)
	for q: Dictionary in _vonk: _d.draw_rect(Rect2((q["p"] as Vector2).round(), Vector2(2, 2)), Color(1.0, 0.88, 0.5, 1.0 - q["t"] / 0.8))

# ------------------------------------------------------------------ de trap, een keer uitgerekend

const STEEN := [Color("6f7098"), Color("5d5e88"), Color("4b4c76"), Color("3a3b62"), Color("2b2c4e"), Color("1e1f3d"), Color("14152e")]
const DELEN := 8
static var _half: Dictionary = {}      ## maat -> [beeld, tot welk deel]
static var _klaar := {}
static func trap(m: Vector2i) -> ImageTexture:
	if not _klaar.has(m):
		for i in DELEN: reken(m, i)
		_klaar[m] = ImageTexture.create_from_image(_half[m][0])
		_half.erase(m)
	return _klaar[m]

## Een achtste deel: het hele plaatje in een keer kost een trage telefoon te veel. Voor klaar() in kern/regie/trapgat.gd.
static func reken(m: Vector2i, deel: int) -> void:
	if _klaar.has(m): return
	if not _half.has(m): _half[m] = [Image.create_empty(m.x, m.y, false, Image.FORMAT_RGBA8), {}]
	if _half[m][1].has(deel): return
	_half[m][1][deel] = true
	var b: Image = _half[m][0]
	var g := Vector2(m.x * 0.5, m.y * 0.42)
	for y in range(m.y * deel / DELEN, m.y * (deel + 1) / DELEN): for x in m.x:
		var p := Vector2(x + 0.5 - g.x, (y + 0.5 - g.y) / 1.12)
		var r := p.length()
		if r < 15.0:                                         # helemaal boven: een streepje nacht
			b.set_pixel(x, y, Color("8f9be0") if r < 9.0 else Color("5561a8") if r < 12.5 else STEEN[6])
			continue
		var h := p.angle() / TAU
		var w := log(r / 15.0) / log(1.62) + h               # een spiraal: elke omgang is een verdieping hoger
		var laag := floorf(w)
		var in_ := w - laag
		var diep := clampi(6 - int(laag), 0, 6)
		var trede := posmod(floori((h + laag) * 14.0), 2)
		var kl: Color = STEEN[diep]
		if in_ > 0.62: kl = STEEN[mini(6, diep + 2)] if in_ < 0.70 else STEEN[mini(6, diep + 1)]      # de muur onder de trap
		elif in_ > 0.56: kl = Color("c89a5c").darkened(0.10 * diep)      # de leuning
		elif trede == 1: kl = kl.lightened(0.09)
		if in_ < 0.05: kl = STEEN[mini(6, diep + 2)]
		var naad := absf(fposmod((h + laag) * 14.0, 1.0))
		if in_ < 0.56 and naad < 0.05 + 0.6 / maxf(r * 0.3, 1.0): kl = STEEN[mini(6, diep + 2)]
		b.set_pixel(x, y, kl)

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()
func vlakken() -> Dictionary: return {"ding:trapgat": vlak_gat()} if not bezig() else {}
