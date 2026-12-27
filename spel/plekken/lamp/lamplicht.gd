# SPDX-License-Identifier: GPL-3.0-or-later
class_name LampLicht
extends Node2D
## Het licht in de lamp boven in de toren: de baan die over de zee en de stad draait (baan.gdshader), het warme licht in de kamer en op wie er staat, de raampjes in de stad die aangaan, en wat er 's nachts
## vanzelf twinkelt. lamp.gd hangt hem op en zegt wat hij doet. Alles in kunstpixels van de plek.
##   var l := LampLicht.bij(r.wereld, r.kade)
##   l.zet_vlam(true)            er brandt een vlammetje, niet groter dan een stip      l.zet_aan(true, 2.4)      het glas pakt het op: in zoveel tellen is de baan er
##   l.zet_glas(true)            jullie staan aan het glas: de baan komt nu van achter jullie
##   l.richt(120.0)              de baan draait door tot hij hier (kunstpixels van links) naar de overkant wijst, en blijft daar      l.richt(-1.0)   hij draait weer rond
##   l.straat(3, kleur)          een straat gaat aan, eerst even in deze kleur      l.alles()      de hele stad

const DRAAIT := 0.36                   ## zo vlug, in radialen per tel: om de negen tellen komt er een baan langs
const RICHT := 1.1                     ## en zo vlug als hij iemand zoekt
const KAMER := {"bron": Vector2(135, 143), "zijwaarts": 230.0, "breed": 44.0, "vloer": Vector2(135, 262), "warm": Vector2(135, 214)}
const GLAS := {"bron": Vector2(135, 372), "zijwaarts": 260.0, "breed": 42.0, "vloer": Vector2(135, 372), "warm": Vector2(135, 330)}
const STRAAL := {"uit": 0.0, "vlam": 62.0, "aan": 262.0}
const WARM := Vector3(1.0, 0.86, 0.60)
const RAAM := Color("ffce6b")

var hoek := 0.55                       ## 0 = naar rechts, een kwart slag = recht naar de stad
var aan := 0.0
var draait := 1.0                      ## 0 = de lamp staat stil
var _vlam := 0.0
var _wil_aan := 0.0
var _wil_vlam := 0.0
var _vlug := 1.0
var _doel := -1.0
var _waar := KAMER
var _straten: Array = []
var _brandt := {}                      ## straat -> s sinds hij aanging
var _kleuren := {}
var _t := 0.0
var _baan := Sprite2D.new()
var _halo := Node2D.new()
var _was := Vector4(-1, 0, 0, 0)
var _voor := 0                         ## voor hoeveel materialen het licht gezet is
var _wereld: Scherm
var dekt := Callable()                 ## f() -> bool: het spelletje met de grote lamp ligt er helemaal overheen. Dan hoeft hier niets getekend te worden: dat scheelt een trage telefoon een heel beeld per keer
var _gedekt := 0.0

static func bij(w: Scherm, punten: Dictionary) -> LampLicht:
	var l := w.toneel().get_node_or_null("lamplicht") as LampLicht
	if l != null: return l
	l = LampLicht.new()
	l.name = "lamplicht"
	l._wereld = w
	l._straten = punten.get("straten", [])
	w.toneel().add_child(l)
	w.toneel().move_child(l, 2)                              # vlak voor de achtergrond, achter alles wat los staat
	return l

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_baan.texture = Platen.beeld("lamp")
	_baan.centered = false
	_baan.show_behind_parent = true
	var m := ShaderMaterial.new()
	m.shader = preload("res://plekken/lamp/baan.gdshader")
	_baan.material = m
	_halo.z_index = 996                                      # over de lamp heen; lamp.gd zet hem precies
	_halo.draw.connect(_teken_halo)
	for n: Node2D in [_baan, _halo]: add_child(n)

func zet_halo(z: int) -> void: _halo.z_index = z

func zet_vlam(ja: bool, s := 0.4) -> void:
	_wil_vlam = float(ja)
	if Hoofd.rust or s <= 0.0: _vlam = _wil_vlam

func zet_aan(ja: bool, s := 2.4) -> void:
	_wil_aan = float(ja)
	_vlug = 1.0 / maxf(0.01, s)
	if Hoofd.rust or s <= 0.0: aan = _wil_aan
	_zet()

func zet_glas(ja: bool) -> void:
	_waar = GLAS if ja else KAMER
	_zet()

func richt(x: float) -> void:
	_doel = x
	if Hoofd.rust and x >= 0.0: hoek = _hoek_naar(x)

func gericht() -> bool: return _doel < 0.0 or absf(_verschil()) < 0.03
func _hoek_naar(x: float) -> float: return acos(clampf((x - _waar["bron"].x) / _waar["zijwaarts"], -0.98, 0.98))
## De banen liggen tegenover elkaar: er is er altijd een die het dichtstbij is.
func _verschil() -> float: return wrapf(_hoek_naar(_doel) - hoek, -PI / 2.0, PI / 2.0)

func straat(nr: int, k := RAAM) -> void:
	if _straten.is_empty(): return
	nr = posmod(nr, _straten.size())
	if not _brandt.has(nr): _brandt[nr] = _t
	_kleuren[nr] = [k, _t]
	queue_redraw()
func alles(meteen := false) -> void: for i in _straten.size(): if not _brandt.has(i): _brandt[i] = _t + (0.0 if Hoofd.rust or meteen else i * 0.22)
func brandt() -> int: return _brandt.size()

func _ready() -> void: _zet()

func _process(delta: float) -> void:
	delta = minf(delta, 0.1)
	_t += delta
	_gedekt = _gedekt + delta if dekt.is_valid() and dekt.call() else 0.0
	visible = _gedekt < 0.6                                 # het spelletje komt eerst zacht op
	if not visible: return
	if not Hoofd.rust:
		_vlam = move_toward(_vlam, _wil_vlam, delta * 2.5)
		aan = move_toward(aan, _wil_aan, delta * _vlug)
		if _doel >= 0.0: hoek += clampf(_verschil(), -RICHT * delta, RICHT * delta)
		else: hoek = fposmod(hoek + DRAAIT * draait * delta * aan, TAU)
	_zet()
	queue_redraw()
	_halo.queue_redraw()

func _zet() -> void:
	var m := _baan.material as ShaderMaterial
	var a := smoothstep(0.0, 1.0, aan)
	_baan.visible = aan > 0.0 or _vlam > 0.0
	var straal := lerpf(lerpf(STRAAL["uit"], STRAAL["vlam"], _vlam), STRAAL["aan"], a)
	if straal > 1.0 and not Hoofd.rust: straal += roundf(3.0 * sin(_t * 1.9) + 2.0 * sin(_t * 5.3) * (1.0 - a))      # een vlam staat nooit stil
	m.set_shader_parameter("hoek", hoek)
	m.set_shader_parameter("aan", a)
	m.set_shader_parameter("straal", straal)
	for k: String in ["bron", "zijwaarts", "breed", "vloer"]: m.set_shader_parameter(k, _waar[k])
	_licht_op_wie_er_staat(Vector4(_waar["warm"].x, _waar["warm"].y, straal, 0.0))

## De dieren en de dingen krijgen hun licht van het avondlicht van de wereld (schermen/wereld/avond.gdshader). Dat van deze plek staat niet vast in plek.json: hier gaat het aan.
func _licht_op_wie_er_staat(l: Vector4) -> void:
	if not is_instance_valid(_wereld) or l == _was and _voor == _wereld._materialen.size(): return
	_was = l
	_voor = _wereld._materialen.size()
	var waar := PackedVector4Array([l])
	var warmte := PackedVector3Array([WARM])
	waar.resize(16)
	warmte.resize(16)
	for m: ShaderMaterial in _wereld._materialen:
		m.set_shader_parameter("aantal", 1 if l.z > 1.0 else 0)
		m.set_shader_parameter("lichtjes", waar)
		m.set_shader_parameter("warmte", warmte)

# ------------------------------------------------------------------ wat er twinkelt

func _draw() -> void:
	for i in 22:                                             # sterren
		var p := Vector2(fposmod(i * 61.8 + 17.0, 270.0), fposmod(i * 23.7, 92.0)).round()
		var a := 0.5 + 0.5 * sin(_t * (0.7 + (i % 5) * 0.23) + i * 2.0)
		draw_rect(Rect2(p, Vector2.ONE), Color(1.0, 0.98, 0.88, a))
		if i % 6 == 0 and a > 0.8: for q: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: draw_rect(Rect2(p + q, Vector2.ONE), Color(0.85, 0.88, 1.0, (a - 0.8) * 2.4))
	for i in 26:                                             # de zee: streepjes die komen en gaan
		var y := 171.0 + fposmod(i * 23.0, 62.0)
		var u := fposmod(_t * 0.16 + i * 0.381, 1.0)
		var x := fposmod(i * 71.3 + floorf(_t * 0.16 + i * 0.381) * 53.0, 270.0) + 6.0 * u
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(3 + i % 5, 1)), Color(0.62, 0.72, 0.95, 0.5 * sin(u * PI)))
	for nr: int in _brandt:
		var s: float = _t - _brandt[nr]
		if s < 0.0: continue
		var in_ := clampf(s * 3.0, 0.0, 1.0)
		var k := RAAM
		if _kleuren.has(nr): k = (_kleuren[nr][0] as Color).lerp(RAAM, clampf((_t - _kleuren[nr][1]) * 0.8, 0.0, 1.0))
		for i in _straten[nr].size():
			if s < i * 0.03 and not Hoofd.rust: break         # huis voor huis
			var p := Vector2(_straten[nr][i][0], _straten[nr][i][1])
			var flakker := 0.86 + 0.14 * sin(_t * 1.3 + i * 1.7 + nr)
			draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 7)), Color(1.0, 0.72, 0.32, 0.16 * in_ * flakker))
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 5)), Color(1.0, 0.74, 0.36, 0.22 * in_ * flakker))
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 3)), Color(k, in_ * flakker))

## Het schijnsel om het glas van de lamp. Wijst een baan onze kant op, dan is het even wat groter: rustig, het flitst nooit.
func _teken_halo() -> void:
	if _waar == GLAS: return
	var p: Vector2 = KAMER["bron"]
	if _vlam > 0.0 and aan < 0.9: draw_halo(p, 20.0 + sin(_t * 7.0), 0.5 * _vlam * (1.0 - aan))
	if aan <= 0.0: return
	var naar_ons := maxf(0.0, -sin(hoek)) if sin(hoek) < 0.0 else maxf(0.0, sin(hoek))      # er is altijd een van de twee
	draw_halo(p, 74.0 + 16.0 * naar_ons, 0.42 * aan)
	draw_halo(p, 44.0 + 8.0 * naar_ons, 0.5 * aan)
func draw_halo(p: Vector2, straal: float, a: float) -> void: _halo.draw_texture_rect(TekenLicht.gloed(), Rect2((p - Vector2(straal, straal)).round(), Vector2(straal, straal).round() * 2.0), false, Color(1.0, 0.84, 0.50, a))
