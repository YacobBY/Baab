# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zeemist
extends Node2D
## De wolken op zee (docs/VERHAAL-6.md, hoofdstukje 4). Drie lagen: `ver` ligt voor de zee en de toren, `voor` ook voor de rots met het bord, en `dichtbij` ook over de boot, op de oren van Stip na.
## zee.gd maakt hem en stuurt hem; alles in kunstpixels van de plek.
##   m.zet({"ver": 1.0, "voor": 0.4, "dichtbij": 0.0}, 1.2)      zo dicht, en zo lang duurt het. Een laag die je niet noemt blijft zoals hij is
##   m.gat(punt, 26.0)                   een gat, dat vanzelf weer dichtgroeit
##   m.houd_open("boot", punt, 40.0, 0.6, 0.4, ["voor"])      een gat dat blijft: zo breed, zo plat, zo open, en in deze lagen. m.weer_dicht("boot")
##   m.veeg = true                       een vinger maakt gaten. m.geveegd = zoveel kunstpixels ging hij al
## Er zit niets in dat een tik tegenhoudt: een vinger die een gat maakt tikt ook gewoon op wat eronder zit.

signal gat_gemaakt(punt: Vector2)

const BREED := 270.0
const TOP := -120.0
const HOOG := 480.0
const LAGEN := {"ver": 850, "voor": 930, "dichtbij": 2990}      ## z_index. De rots ligt op 904, de boot begint op 952, en letters op een bord liggen op 3000
const MEEST := 24
const BLIJFT_S := 1.6                  ## s: zo lang blijft een gat open ...
const GROEIT_S := 1.8                  ## ... en zo lang duurt het tot het dicht is
const VINGER := 25.0
const SCHUIFT := 5.0                   ## kunstpixels per tel
const NACHT: Array[Color] = [Color("8f9cc0"), Color("55649a")]

var veeg := false
var geveegd := 0.0
var kant := 1.0                        ## die kant veegt de vinger op: 1.0 of -1.0
var snelheid := SCHUIFT                ## vaart de boot, dan schuift het grijs mee
var _laag := {}                        ## naam -> ColorRect
var _nu := {}
var _gaten: Array = []                 ## [punt, straal, s]
var _open := {}                        ## naam -> [punt, breed, plat, hoe open, in welke lagen]
var _weg := 0.0
var _vinger := Vector2.INF
var _gaat: Tween

static var _ruis: ImageTexture

## Altijd dezelfde wolken: 64 bij 64 toevallige grijzen.
static func ruis() -> ImageTexture:
	if _ruis == null:
		var lot := RandomNumberGenerator.new()
		lot.seed = 29
		var b := PackedByteArray()
		b.resize(64 * 64)
		for i in b.size(): b[i] = lot.randi() & 255
		_ruis = ImageTexture.create_from_image(Image.create_from_data(64, 64, false, Image.FORMAT_R8, b))
	return _ruis

func _init() -> void:
	name = "zeemist"
	for naam: String in LAGEN:
		var c := ColorRect.new()
		var m := ShaderMaterial.new()
		m.shader = preload("res://plekken/zee/mist.gdshader")
		m.set_shader_parameter("ruis", ruis())
		m.set_shader_parameter("maat", Vector2(BREED, HOOG))
		m.set_shader_parameter("hoek", Vector2(0.0, TOP))
		c.material = m
		c.position = Vector2(0.0, TOP)
		c.size = Vector2(BREED, HOOG)
		c.z_index = LAGEN[naam]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		_laag[naam] = c
		_nu[naam] = 0.0
		c.hide()

func nacht() -> void:
	for c: ColorRect in _laag.values():
		(c.material as ShaderMaterial).set_shader_parameter("licht", NACHT[0])
		(c.material as ShaderMaterial).set_shader_parameter("grijs", NACHT[1])

func hoe_dicht(naam: String) -> float: return _nu[naam]

func zet(naar: Dictionary, s := 0.0) -> void:
	if _gaat != null: _gaat.kill()
	if s <= 0.0 or Hoofd.rust or not is_inside_tree():
		for naam: String in naar: _dicht(naar[naam], naam)
		return
	_gaat = create_tween().set_parallel()
	for naam: String in naar: _gaat.tween_method(_dicht.bind(naam), _nu[naam], float(naar[naam]), s)

func _dicht(d: float, naam: String) -> void:
	_nu[naam] = d
	_laag[naam].visible = d > 0.01
	(_laag[naam].material as ShaderMaterial).set_shader_parameter("dicht", d)

func gat(punt: Vector2, straal := VINGER) -> void:
	for q: Array in _gaten: if q[0].distance_to(punt) < straal * 0.35:      # bijna op dezelfde plaats: dat gat blijft langer open
		q[2] = 0.0
		return
	_gaten.append([punt, straal, 0.0])
	if _gaten.size() > MEEST - _open.size(): _gaten.pop_front()
	gat_gemaakt.emit(punt)

func houd_open(naam: String, punt: Vector2, breed: float, plat := 1.0, hoe := 1.0, lagen: Array = ["voor"]) -> void: _open[naam] = [punt, breed, plat, hoe, lagen]
func weer_dicht(naam: String) -> void: _open.erase(naam)
func is_open(p: Vector2) -> bool: return _gaten.any(func(q: Array) -> bool: return q[0].distance_to(p) < q[1] * _hoe_open(q[2])) or _open.values().any(func(q: Array) -> bool: return ((p - q[0]) / Vector2(1.0, q[2])).length() < q[1] and q[3] > 0.5)

static func _hoe_open(s: float) -> float: return smoothstep(0.0, 0.18, s) * (1.0 - smoothstep(BLIJFT_S, BLIJFT_S + GROEIT_S, s)) if not Hoofd.rust else float(s < BLIJFT_S)

func _process(delta: float) -> void:
	for q: Array in _gaten: q[2] += delta
	_gaten = _gaten.filter(func(q: Array) -> bool: return q[2] < BLIJFT_S + GROEIT_S)
	if not Hoofd.rust: _weg = fposmod(_weg + delta * snelheid, 2816.0 * 15.0)      # 64 cellen van 44 en van 15 breed
	for naam: String in _laag:
		if not _laag[naam].visible: continue
		var g := PackedVector4Array()                          # elke laag zijn eigen rij: wat je meegeeft blijft dezelfde rij, en dan kregen alle lagen de gaten van de laatste
		var plat := PackedVector2Array()
		for o: Array in _open.values():
			if not naam in o[4]: continue
			g.append(Vector4(o[0].x, o[0].y, o[1], o[3]))
			plat.append(Vector2(o[2], 0.0))
		for q: Array in _gaten:
			if g.size() >= MEEST: break
			var d := _hoe_open(q[2])
			g.append(Vector4(q[0].x, q[0].y, maxf(1.0, q[1] * (0.4 + 0.6 * d)), minf(1.0, d * 1.6)))
			plat.append(Vector2(0.86, 0.0))
		var n := g.size()
		g.resize(MEEST)
		plat.resize(MEEST)
		var m := _laag[naam].material as ShaderMaterial
		m.set_shader_parameter("aantal", n)
		m.set_shader_parameter("gaten", g)
		m.set_shader_parameter("plat", plat)
		m.set_shader_parameter("schuift", _weg * {"ver": 0.6, "voor": 1.0, "dichtbij": 1.6}[naam])

func _input(e: InputEvent) -> void:
	if not veeg or not is_visible_in_tree(): return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		_vinger = make_input_local(e).position if e.pressed else Vector2.INF
		if e.pressed: gat(_vinger)
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and _vinger != Vector2.INF:
		var p: Vector2 = make_input_local(e).position
		var af := _vinger.distance_to(p)
		if af < VINGER * 0.4: return
		geveegd += af
		if absf(p.x - _vinger.x) > 2.0: kant = signf(p.x - _vinger.x)
		for i in ceili(af / (VINGER * 0.7)): gat(_vinger.lerp(p, float(i + 1) / ceili(af / (VINGER * 0.7))))
		_vinger = p
