# SPDX-License-Identifier: GPL-3.0-or-later
class_name Damp
extends TekenVlak
## Een raam dat wit is van de damp (docs/VERHAAL-2.md, "Zo gaat vegen"). Het is een tekenvlak met een gleuf, alleen giet de vinger geen licht: hij veegt het glas schoon. Overal
## even, en op het spoor van de letter voorgoed. Dat spoor maakt een druppel, die van de groene pijl af langs de letter loopt.
##   var v := Damp.new()      v.beeld = "ruit/theeblad"      add_child(v)      v.size = ..
##   v.vraag("taa", "los", "gleuf")      await v.klaar      zoals elk tekenvlak; waar zijn lichtjes horen komt een glas thee tevoorschijn
##   await v.word_wakker()               de letter springt van het glas en krijgt ogen: `figuur`
##   await v.poot()                      achter het glas pakt een poot een glas weg, en schuift het andere naar voren
##   v.begin_vrij()                      geen letter: het kind tekent zomaar wat, en na een poosje is het raam weer wit
## Wat er achter het glas staat, wat er open is en de damp zelf zijn een beeld van een punt per kunstpixel; pas dat komt groot op het scherm. Er wordt nooit iets teruggelezen.

signal tikje(p: Vector2)               ## een tik in de damp, en geen veeg: daar mag een hoofdstukje iets mee

const BREED := 244.0                   ## zoveel kunstpixels breed is het glas: op een tablet worden ze groter, dan staat alles net zo
const VINGER := 1.15                   ## zo breed veegt een vinger, in halve gleuven
const DROOGT_S := 4.2                  ## s: zo lang duurt het tot het glas weer dicht is waar een vinger kwam ...
const DROOGT_VRIJ_S := 14.0            ## ... en als het kind zomaar tekent
const TIK_S := 0.1                     ## s: zo vaak droogt het een beetje verder
const DRUPPEL := 210.0                 ## eenheden per tel loopt de druppel
const WEER_NA := 6.0                   ## s zonder dat het spoor verder komt: er loopt nog een druppel
const PIEP := 130.0                    ## eenheden vegen per piepje van de vinger
const FIGUUR := 96.0                   ## zo groot is de letter met ogen
const WATER := {"rand": Color("5b8796"), "vol": Color("a9d3e0"), "licht": Color("e6f6fa"), "glans": Color("ffffff")}

var beeld := "ruit/theeblad"           ## uit beeld/spul, 270 bij 270, met het midden in het midden
var vrij := false
var figuur: LetterFiguur               ## de letter, als hij ogen heeft

var _px := PX                          ## zoveel eenheden is een kunstpixel van het raam
var _pas := Rect2()                    ## het glas, binnen de lijst
var _binnen := SubViewport.new()       ## het raam zelf ...
var _masker := SubViewport.new()       ## ... en waar het open is (damp.gdshader)
var _droog := Node2D.new()
var _vegen := Node2D.new()
var _achter := Node2D.new()
var _waas := ColorRect.new()
var _voor := Node2D.new()
var _glas := Node2D.new()
var _nieuw: Array = []                 ## wat er in het masker nog bij moet: [waar, straal, kleur], in kunstpixels
var _klaar := PackedByteArray()        ## bij deze punten van de letter staat het glas al open
var _leeg := true                      ## het masker moet eerst schoon. Daarna blijft erin staan wat er stond, en komt er alleen iets bij
var _over := 0.0                       ## s: zo lang droogt er nog iets
var _droogt := 0.0
var _loopt := INF                      ## bij dit punt van de letter is de druppel nu; INF = er loopt er geen
var _spoor := 0                        ## tot dit punt staat zijn spoor er
var _wacht_s := 0.0                    ## zo lang komt het spoor al niet verder
var _piep := 0.0
var _glazen: Array = []                ## [waar in het raam, hoe groot, is het er] per glas thee, van rechts naar links
var _poot := Vector2.INF               ## waar de poot nu is, in kunstpixels vanaf het midden van het raam ...
var _poot_kant := 1.0                  ## ... en van welke kant hij komt: -1 = van de andere, gespiegeld

static var _bollen := {}

func _init() -> void:
	super()
	stijl = "ruit"
	eigen_hulp = true
	for v: SubViewport in [_binnen, _masker]:
		v.transparent_bg = true
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for q: Array in [[_droog, CanvasItemMaterial.BLEND_MODE_SUB], [_vegen, CanvasItemMaterial.BLEND_MODE_ADD]]:
		var m := CanvasItemMaterial.new()
		m.blend_mode = q[1]
		(q[0] as Node2D).material = m
		_masker.add_child(q[0])
	var damp := ShaderMaterial.new()
	damp.shader = preload("res://ui/damp.gdshader")
	_waas.material = damp
	_zet(_waas, {"masker": _masker.get_texture(), "helder": 0.0, "dun": 0.0})
	for n: Node in [_masker, _achter, _waas, _voor]: _binnen.add_child(n)      # het masker in het raam: dan is dat altijd eerder klaar
	add_child(_binnen)
	add_child(_glas)
	move_child(_glas, 0)
	for q: Array in [[_droog, _teken_droog], [_vegen, _teken_vegen], [_achter, _teken_achter], [_voor, _teken_voor], [_glas, _teken_glas]]: (q[0] as Node2D).draw.connect(q[1])
	for n: Node2D in [_glas, _achter]: n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_leg_raam)
	_licht.hide()                                       # geen licht in de gleuf: de letter wordt pas goud als hij er is
	raak.connect(_word_letter)

# ------------------------------------------------------------------ waar alles is

func _leg_raam() -> void:
	var rand := TekenGrond.DIK * PX
	_pas = Rect2(Vector2(rand, rand), size - Vector2(rand, rand) * 2.0)
	if _pas.size.x < 40.0 or _pas.size.y < 40.0: return
	_px = _pas.size.x / roundf(_pas.size.x / maxf(PX, _pas.size.x / BREED))
	var maat := Vector2i(roundi(_pas.size.x / _px), ceili(_pas.size.y / _px))
	if _binnen.size == maat and not _klaar.is_empty(): return
	for v: SubViewport in [_binnen, _masker]: v.size = maat
	_waas.size = maat
	_zet(_waas, {"maat": Vector2(maat)})
	_glas.queue_redraw()
	_weer_wit()

func _in_raam(p: Vector2) -> Vector2: return (p - _pas.position) / _px
func _midden_raam() -> Vector2: return (Vector2(_binnen.size) * 0.5).floor()

## Het masker is leeg, en wat open hoort te zijn komt er zo weer in.
func _weer_wit() -> void:
	_leeg = true
	_klaar.fill(0)
	_nieuw.clear()
	_over = 0.0
	for k in mini(_spoor, _punt.size()): _druppelt_bij(k)

## Een nieuwe vraag, of het raam kreeg een andere maat.
func _leg() -> void:
	super()
	_klaar.resize(_punt.size())
	if _pas.size.x < 40.0: _leg_raam()
	_weer_wit()

func _begin(teken_: String, hulp_: String) -> void:
	_spoor = 0
	_wacht_s = 0.0
	_glazen.clear()
	super(teken_, hulp_)
	_licht.hide()
	_loopt = -DRUPPEL * 0.5 / _stapje()                      # eerst ziet het kind even alleen een wit raam
	for g in _gaten: _glazen.append([Vector2.ZERO, 1.0, false])

## Zoveel eenheden is het van punt tot punt.
func _stapje() -> float: return maxf(1.0, Schrijver.FIJN * _schaal)

# ------------------------------------------------------------------ vegen

func _giet(a: Vector2, b: Vector2) -> void:
	var r := _dik * VINGER / _px
	var n := maxi(1, ceili(a.distance_to(b) / _px / (r * 0.45)))
	for i in n: _veeg_bij(_in_raam(a.lerp(b, float(i + 1) / n)), r, Color(1, 0, 0, 0.85))
	_over = DROOGT_S if not vrij else DROOGT_VRIJ_S
	_piep += a.distance_to(b)
	if _piep < PIEP: return
	_piep = 0.0
	klink("veeg", -10.0)

func _veeg_bij(p: Vector2, r: float, kleur: Color) -> void: if not Hoofd.rust: _nieuw.append([p, r, kleur])

## Hier liep de druppel: een dun spoor.
func _druppelt_bij(i: int) -> void: _veeg_bij(_in_raam(_punt[i]), 2.6, Color(0, 0, 1, 1))

## Mag het kind vegen waar het wil, dan is het nooit kliederen.
func _geklad() -> bool: return false

## Een rondje op de plek van een lichtje, of eroverheen: dan komt daar een glas thee tevoorschijn, en een lichtje. Vegen op een andere plek telt nergens voor.
func _kijk_puntjes() -> void:
	for i in _gaten.size():
		if _bezet(_gaten[i], 1.0) or not _veegt_over(_lijnen[-1], _gaten[i]): continue
		_glazen[i] = [_in_raam(_gaten[i]) - _midden_raam(), 1.0, true]
		_veeg_bij(_in_raam(_gaten[i]), _dik * 1.9 / _px, Color(0, 1, 0, 1))
		_achter.queue_redraw()
		klink("glazen", -6.0)
		_roep(_gaten[i])

func _veegt_over(l: PackedVector2Array, gat: Vector2) -> bool:
	for i in l.size(): if Geometry2D.get_closest_point_to_segment(gat, l[maxi(i - 1, 0)], l[i]).distance_to(gat) < _dik * 1.5: return true
	return l.size() > 6 and l[0].distance_to(l[-1]) < _dik * 3.0 and Geometry2D.is_point_in_polygon(gat, l)      # een rondje eromheen

## Waar de letter zijn licht heeft blijft het glas open.
func _houd_open() -> void:
	for i in _punt.size():
		if _raak[i] == 0 or _klaar[i] == 1: continue
		_klaar[i] = 1
		_wacht_s = 0.0
		_veeg_bij(_in_raam(_punt[i]), _dik * 1.05 / _px, Color(0, 1, 0, 1))
	if _leeg: for i in _glazen.size(): if _glazen[i][2]: _veeg_bij(_in_raam(_gaten[i]), _dik * 1.9 / _px, Color(0, 1, 0, 1))

# ------------------------------------------------------------------ de druppel

## Er loopt een druppel van waar het licht ophoudt naar het eind.
func _laat_lopen() -> void:
	if _loopt != INF or _romp or _fase != "schrijft": return
	_loopt = float(maxi(0, beurt().x))
	_wacht_s = 0.0

func _loop(delta: float) -> void:
	if _fase != "schrijft": return
	_wacht_s += delta
	if _romp:
		if _wacht_s > WEER_NA: _wacht_s = 0.0
		return
	if _loopt == INF:
		if _wacht_s > WEER_NA and not _pen: _laat_lopen()
		return
	var vlug := 3.0 if _pen or _liep else 1.0                # begint het kind al, dan is het spoor er meteen
	_loopt += delta * DRUPPEL * vlug / _stapje() if not Hoofd.rust else INF
	while _spoor < _punt.size() and _spoor <= _loopt:
		_druppelt_bij(_spoor)
		_spoor += 1
	if _loopt >= _punt.size():
		_loopt = INF
		_wacht_s = 0.0

## Er is op Stip getikt, of het kind begon ergens anders.
func doe_voor() -> void:
	if vrij: return
	if _romp: super()
	else: _laat_lopen()

func _vliegje() -> Vector2: return Vector2.INF              # hier loopt een druppel, en vliegt er niets
func _bijna_af() -> bool: return false                      # en die druppel wijst zelf waar het spoor nog dicht is: er gloeit niets, en Stip zegt haar eigen zin nog eens

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if vrij:
		_t += delta
		_stil = 0.0 if _pen else _stil + delta
		_beeld.emit(delta)
	else:
		super(delta)
		if teken != "":
			_loop(delta)
			_houd_open()
	if Hoofd.rust or not is_visible_in_tree(): return
	_droogt += delta
	var droogt := _droogt >= TIK_S and _over > -TIK_S
	if droogt or not _nieuw.is_empty() or _leeg:
		for n: Node2D in [_droog, _vegen]: n.queue_redraw()
		_masker.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS if _leeg else SubViewport.CLEAR_MODE_NEVER
		_masker.render_target_update_mode = SubViewport.UPDATE_ONCE
		_leeg = false
	if _droogt >= TIK_S and not droogt: _droogt = 0.0
	if not _pen: _over -= delta
	_voor.queue_redraw()
	_binnen.render_target_update_mode = SubViewport.UPDATE_ONCE

func stilte() -> float: return super() if not vrij else 0.0 if _pen else _stil

func _teken_droog() -> void:
	if _droogt < TIK_S: return
	_droog.draw_rect(Rect2(Vector2.ZERO, _masker.size), Color(roundf(255.0 * _droogt / (DROOGT_S if not vrij else DROOGT_VRIJ_S)) / 255.0, 0, 0, 1))
	_droogt = 0.0

func _teken_vegen() -> void:
	for q: Array in _nieuw: _vegen.draw_texture_rect(_bol(), Rect2(q[0] - Vector2(q[1], q[1]), Vector2(q[1], q[1]) * 2.0), false, q[2])
	_nieuw.clear()

## Een zachte vingerafdruk: in het midden helemaal open.
static func _bol() -> ImageTexture:
	if not _bollen.has("bol"):
		var b := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
		for y in 48: for x in 48: b.set_pixel(x, y, Color(1, 1, 1, 1.0 - smoothstep(0.72, 1.0, Vector2(x - 23.5, y - 23.5).length() / 24.0)))
		_bollen["bol"] = ImageTexture.create_from_image(b)
	return _bollen["bol"]

# ------------------------------------------------------------------ wat er achter het glas staat

func _teken_glas() -> void: if _pas.has_area(): _glas.draw_texture_rect_region(_binnen.get_texture(), _pas, Rect2(Vector2.ZERO, _pas.size / _px))

func _teken_achter() -> void:
	var m := _midden_raam()
	if Platen.heeft("spul", beeld):
		var q := Platen.plaat("spul", beeld)
		_achter.draw_texture(q.tex, m + q.schuif)
	if Platen.heeft("spul", "ruit/glas"):
		var q := Platen.plaat("spul", "ruit/glas")
		for g: Array in _glazen: if g[2]: _achter.draw_texture_rect(q.tex, Rect2((m + g[0] + q.schuif * g[1]).round(), (q.maat() * g[1]).round()), false)
	if _poot != Vector2.INF and Platen.heeft("spul", "ruit/poot"):
		var q := Platen.plaat("spul", "ruit/poot")
		_achter.draw_set_transform((m + _poot).round(), 0.0, Vector2(_poot_kant, 1.0))
		_achter.draw_texture(q.tex, q.schuif)
		_achter.draw_set_transform(Vector2.ZERO)

## De druppel die langs de letter loopt; en is de romp er, dan glimt er een waar elk lichtje hoort.
func _teken_voor() -> void:
	if _loopt != INF and _loopt >= 0.0 and _loopt < _punt.size():
		var i := int(_loopt)
		_teken_druppeltje(_in_raam(_punt[i].lerp(_punt[mini(i + 1, _punt.size() - 1)], fmod(_loopt, 1.0))), 4, 0.0)
	if not _romp or _fase != "schrijft": return
	for i in _gaten.size(): if not _glazen[i][2]: _teken_druppeltje(_in_raam(_gaten[i]), 6, _t * 3.2 + i * 1.7)

## Een druppel met straal r. `glimt` = de tijd, dan flonkert hij.
func _teken_druppeltje(p: Vector2, r: int, glimt: float) -> void:
	var m := p.round()
	for q: Array in [[r + 1, "rand"], [r, "vol"], [maxi(1, r - 2), "licht"]]:
		var t := Schrift.rondje(q[0], WATER[q[1]])
		_voor.draw_texture(t, m - Vector2(q[0], q[0]) + (Vector2(-1, -1) if q[1] == "licht" else Vector2.ZERO))
	for y in range(1, r): _voor.draw_rect(Rect2(m.x - (r - y) * 0.5, m.y - r - y, r - y, 1), WATER["rand"] if y == r - 1 else WATER["vol"])      # de punt van boven
	_voor.draw_rect(Rect2(m + Vector2(-r / 2 - 1, -r / 2 - 1), Vector2(2, 2)), WATER["glans"])
	if glimt <= 0.0: return
	var ver := maxf(0.0, sin(glimt)) * 4.0
	for k in range(1, int(ver) + 1): for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: _voor.draw_rect(Rect2(m + d * (r + 1 + k), Vector2.ONE), Color(WATER["glans"], 1.0 - k / 5.0))

# ------------------------------------------------------------------ geen licht onder de vinger

func _teken_druppel() -> void: pass

func _vlek(p: Vector2, r: float, a: float) -> void: if _fase != "schrijft" or p != _plek and not p in _horen: super(p, r, a)

## Het spoor is open: de damp eromheen wordt dunner, en je ziet waar je naar kijkt.
func _romp_klaar(horen: PackedVector2Array) -> void:
	_wacht_s = 0.0
	_loopt = INF
	_trek("dun", 0.3, 0.8)
	super(horen)

## De twee lichtjes zijn er: hij wordt de gouden letter, en het raam is helder tot aan de randen.
func _word_letter() -> void:
	_licht.show()
	_trek("helder", 1.0, 1.2)
	_trek("dun", 0.0, 1.2)

func _trek(knop: String, naar: float, s: float) -> void:
	if Hoofd.rust: _zet(_waas, {knop: naar})
	else: create_tween().tween_property(_waas.material, "shader_parameter/" + knop, naar, s)

# ------------------------------------------------------------------ de letter krijgt ogen

## De gouden letter springt van het glas, en staat eronder met ogen.
func word_wakker() -> LetterFiguur:
	var f := LetterFiguur.maak(Schrijver.letter(teken), FIGUUR)
	f.position = Vector2(size.x * 0.5, _pas.end.y - f.ruimte().end.y - 4.0).round()
	f.hide()
	add_child(f)
	await spring(Rect2(global_position + f.position + f.vlak().position, f.vlak().size))
	if not is_instance_valid(f): return null
	f.show()
	f.doe("stuiter")
	figuur = f
	return f

func letter_vak() -> Rect2: return Rect2(global_position + figuur.position + figuur.vlak().position, figuur.vlak().size) if is_instance_valid(figuur) else super()

func verberg_letter() -> void:
	super()
	if is_instance_valid(figuur): figuur.hide()

## Een tik op de letter met ogen is voor hem.
signal figuur_getikt()
func _gui_input(e: InputEvent) -> void:
	if is_instance_valid(figuur) and figuur.visible and Scherm.is_tik(e) and Rect2(figuur.position + figuur.ruimte().position, figuur.ruimte().size).has_point(e.position): figuur_getikt.emit()
	super(e)

# ------------------------------------------------------------------ de poot

## Een poot komt van opzij en pakt het verste glas weg. Dan komt van de andere kant zijn andere poot, en die schuift het glas dat er nog staat naar voren.
func poot() -> void:
	var staan := range(_glazen.size()).filter(func(i: int) -> bool: return _glazen[i][2])
	if staan.is_empty(): return
	var weg: int = staan[-1]
	var blijft: int = staan[0]
	var ver := _midden_raam().x + 30.0
	if staan.size() > 1:
		var buiten := Vector2(-ver, _glazen[weg][0].y + 10.0)
		_poot_kant = 1.0
		if not await _schuif_poot(buiten, _glazen[weg][0], 0.55): return
		klink("glazen", -4.0)
		if not await _wacht_even(0.25): return
		if not await _schuif_poot(_glazen[weg][0], buiten, 0.6, weg): return
		_glazen[weg][2] = false
		if not await _wacht_even(0.35): return
	var van: Vector2 = _glazen[blijft][0]
	var naar := van + Vector2(-14.0, 26.0)
	_poot_kant = -1.0
	if not await _schuif_poot(Vector2(ver, van.y + 10.0), van, 0.55): return
	if not await _wacht_even(0.12): return
	if not await _schuif_poot(van, naar, 0.5, blijft, 1.3): return
	klink("glazen", -6.0)
	if not await _wacht_even(0.2): return
	await _schuif_poot(naar, Vector2(ver, naar.y + 10.0), 0.5)
	_poot = Vector2.INF
	_achter.queue_redraw()

## De poot gaat van hier naar daar; `mee` = dit glas gaat mee, en wordt zo groot. false = het raam is weg.
func _schuif_poot(van: Vector2, naar: Vector2, s: float, mee := -1, groot := 1.0) -> bool:
	var was: float = _glazen[mee][1] if mee >= 0 else 1.0
	var klok := 0.0 if not Hoofd.rust else 1.0
	while true:
		var d := smoothstep(0.0, 1.0, klok)
		_poot = van.lerp(naar, d)
		if mee >= 0:
			_glazen[mee][0] = _poot
			_glazen[mee][1] = lerpf(was, groot, d)
		_achter.queue_redraw()
		if klok >= 1.0: return true
		if not is_inside_tree(): return false
		klok = minf(1.0, klok + await _beeld / s)
	return true

func _wacht_even(s: float) -> bool:
	while s > 0.0 and not Hoofd.rust: s -= await _beeld
	return is_inside_tree()

# ------------------------------------------------------------------ zomaar tekenen

## Er staat geen letter: het kind tekent wat het wil. Het blijft even staan, en dan beslaat het glas weer.
func begin_vrij() -> void:
	vrij = true
	beeld = "ruit/kas"
	_achter.queue_redraw()

func _neer(p: Vector2, vinger: int) -> void:
	if not vrij: return super(p, vinger)
	if _pen: return
	_pen = true
	_vinger = vinger
	_lijnen.assign([PackedVector2Array([p])])
	_giet(p, p)

func _sleep(p: Vector2) -> void:
	if not vrij: return super(p)
	p = p.clamp(Vector2.ZERO, size)
	var a := _lijnen[0][-1]
	if a.distance_to(p) < 2.0: return
	_lijnen[0].append(p)
	_giet(a, p)

func _op() -> void:
	if not vrij:
		var l := _lijnen[-1]
		super()
		if Schrijver.kader([l]).size.length() < 1.5 * _dik: tikje.emit(l[0])
		return
	_pen = false
	_stil = 0.0
