# SPDX-License-Identifier: GPL-3.0-or-later
class_name LampWiel
extends Node2D
## De ruitjes in het wiel van de grote lamp: achtentwintig kleuren, een voor elke letter, in dezelfde volgorde en dezelfde kleuren als in het lampje (ui/lampbeeld.gd). Je ziet er steeds de voorste van. Letters staan
## er niet op: daar zijn ze te klein, en in het spelletje zijn ze groot. lamp.gd hangt hem voor het ding `wiel`, en LampLicht draait hem mee met de baan.
const MIDDEN := 134.5
const STRAAL := 66.0
const BOVEN := 186.0                   ## van gereedschap/kunst/plekken/lamp/maten.gd: de rijen van een ruitje helemaal opzij; vooraan zit het BOLT lager
const ONDER := 214.0
const BOLT := 8.0
const N := 28
const HET_WIEL := Rect2(60.0, 174.0, 150.0, 96.0)      ## een vingertop ruimer dan het tikvlak: wie draait gaat erlangs. (Een speler trok een rondje bij de rand onderaan, en er gebeurde niets.)
const VEEG := 22.0                     ## kunstpixels: zover vegen telt als een tik

var draai := 0.0                       ## in ruitjes
var licht: LampLicht
var wereld: Scherm                     ## een veeg die ergens anders begint en over het wiel of langs de leuning gaat telt ook als een tik erop: aan een wiel wil je draaien
var dekt := Callable()                 ## f() -> bool: er ligt iets groots overheen (het spelletje, het tekenvlak), en dan is de vinger daarvoor
var _zwaai := 0.0
var _vinger := Vector2.INF
var _op := ""
var _begon := ""
var _ver := 0.0

func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
func _process(delta: float) -> void:
	_zwaai = move_toward(_zwaai, 0.0, delta * maxf(1.0, _zwaai) * 1.2)
	if licht != null and not Hoofd.rust: draai += (LampLicht.DRAAIT * licht.draait * licht.aan * N / TAU + _zwaai) * delta
	if licht == null or licht.visible: queue_redraw()
## Iemand geeft er een zwieper aan.
func zwaai(hard := 7.0) -> void: _zwaai = hard

func _input(e: InputEvent) -> void:
	if wereld == null or not is_visible_in_tree() or dekt.is_valid() and dekt.call(): return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		_vinger = make_input_local(e).position if e.pressed else Vector2.INF
		_ver = 0.0
		_op = _waarop(_vinger)
		_begon = str(wereld.call("_wat", wereld.make_input_local(e).position)).get_slice(":", 1) if e.pressed else ""      # hierop telt de wereld straks zelf een tik: op het wiel, of op wie ervoor staat
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and _vinger != Vector2.INF:
		var p: Vector2 = make_input_local(e).position
		var nu := _waarop(p)
		if nu != _op: _ver = 0.0
		_op = nu
		if nu == "wiel": draai -= (p.x - _vinger.x) / (TAU * STRAAL / N)      # het gaat met je vinger mee
		var was := _ver
		if nu != "": _ver += _vinger.distance_to(p)
		_vinger = p
		if was >= VEEG or _ver < VEEG: return
		if nu == "wiel": zwaai(4.0)
		if nu != _begon: wereld.getikt.emit(nu)              # begon de vinger erop, dan telt de wereld hem zelf als een tik, bij het loslaten

func _waarop(p: Vector2) -> String:
	if HET_WIEL.has_point(p): return "wiel"
	return "leuning" if p.x > 194.0 and p.x < 270.0 and absf(p.y - (229.0 + (p.x - 200.0) * 0.5)) < 11.0 else ""

func _draw() -> void:
	var a := licht.aan if licht != null else 0.0
	var vlam := licht._vlam if licht != null else 0.0
	for x in range(ceili(MIDDEN - STRAAL) + 1, floori(MIDDEN + STRAAL)):
		var u := (x + 0.5 - MIDDEN) / STRAAL
		var plaats := asin(clampf(u, -1.0, 1.0)) / TAU * N + draai
		var nr := posmod(floori(plaats), N)
		var in_ := fposmod(plaats, 1.0)
		var op := BOLT * sqrt(maxf(0.0, 1.0 - pow((x - MIDDEN) / (STRAAL + 2.0), 2.0)))
		var y0 := floorf(BOVEN + op)
		var y1 := floorf(ONDER + op)
		var breed := N / TAU / STRAAL / maxf(0.12, sqrt(1.0 - u * u))      # zoveel ruitje past er in een beeldpunt
		var spijl := in_ < breed * 1.05
		var k := LampBeeld.kleur(nr, 0.55)
		var dof := k.darkened(0.74 - 0.12 * vlam)
		var kl := dof.lerp(k, a)
		var rand := in_ < breed * 2.1 or in_ > 1.0 - breed
		if spijl: kl = Color("5e3723").lerp(Color("b27a36"), 0.35 + 0.65 * a)
		elif rand: kl = kl.darkened(0.3)
		draw_rect(Rect2(x, y0, 1, y1 - y0), kl)
		if spijl: continue
		draw_rect(Rect2(x, y0, 1, 2), kl.darkened(0.35))
		if rand: continue
		draw_rect(Rect2(x, y0 + 3, 1, 2), kl.lerp(Color.WHITE, 0.16 + 0.34 * a))
		var glimp := y0 + 6.0 + fposmod(in_ * 14.0, 14.0)
		draw_rect(Rect2(x, glimp, 1, 3), kl.lerp(Color.WHITE, 0.10 + 0.3 * a))
		draw_rect(Rect2(x, y1 - 3, 1, 3), kl.darkened(0.18))
