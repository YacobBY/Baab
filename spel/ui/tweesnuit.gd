# SPDX-License-Identifier: GPL-3.0-or-later
class_name TweeSnuit
extends Control
## Stips snuit twee keer naast elkaar (docs/VERHAAL-7.md, "Zo gaat een dikke letter"): de ene is plat van binnen, in de andere past een ei van licht. Een tik op de ene, en je hoort de letter dun; een tik
## op de andere, en je hoort hem dik. Hoort bij kern/regie/tweesnuiten.gd.
##   var v := TweeSnuit.new()      v.soort = "_th" (Dhaal en Zaa: het puntje van haar tong komt ertussen)      v.doe(1)      0 = dun, 1 = dik
## De plaatjes komen uit beeld/spul: snuit/dun_rust, dun_0 (haar mond staat goed), dun_1 en dun_2 (er komt lucht uit), en zo ook dik_, dun_tik_, dik_tik_, dun_th_ en dik_th_. Zijn die er niet, dan
## tekent dit vlak haar mond zelf.

signal getikt(nr: int)

const PX := PixelVak.PX
const DOET_S := 1.15
const KL := {"vacht": Color("8c6a86"), "vacht_d": Color("6f5170"), "rand": Color("3f2b45"), "snoet": Color("f8ead8"), "snoet_d": Color("e4cdb8"), "neus": Color("e0637c"), "mond": Color("5b2038"), "mond_d": Color("3b1229"),
	"tong": Color("f08a98"), "tong_l": Color("ffb3ba"), "tand": Color("fffdf4"), "ei": Color("fff0a8"), "ei_l": Color("fffdf0"), "ei_d": Color("ffc95c")}

## Welk paar plaatjes: "" (Sien en Saad), "_tik" (Taa en Daal: haar tong tikt achter haar tanden) of "_th" (Dhaal: het puntje komt ertussen).
var soort := ""
var tong: bool:
	get: return soort == "_th"
var _s := [-1.0, -1.0]                 ## s: zo lang doet deze het al; -1 = hij rust
var _hup := [0.0, 0.0]
var _t := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Naast elkaar; op een laag scherm net zo. Links de dunne, zoals het glas.
func vak(nr: int) -> Rect2:
	var b := (size.x - 10.0) * 0.5
	var h := minf(size.y, b * 1.25)
	return Rect2(nr * (b + 10.0), (size.y - h) * 0.5, b, h)
func vlak_van(nr: int) -> Rect2: return Rect2(global_position + vak(nr).position, vak(nr).size)

func doe(nr: int) -> void:
	_s[nr] = 0.0
	_s[1 - nr] = -1.0
	_hup[nr] = 1.0
	if Hoofd.rust: _s[nr] = -1.0

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or not e.pressed: return
	accept_event()
	getikt.emit(0 if e.position.x < size.x * 0.5 else 1)

func _process(delta: float) -> void:
	_t += delta
	for i in 2:
		_hup[i] = maxf(0.0, _hup[i] - delta * 3.0)
		if _s[i] >= 0.0:
			_s[i] += delta
			if _s[i] > DOET_S: _s[i] = -1.0
	queue_redraw()

func _draw() -> void: for i in 2: _teken(i)

func _teken(nr: int) -> void:
	var v := vak(nr)
	v.position.y -= 8.0 * sin(_hup[nr] * PI)
	v.position = v.position.round()
	PixelVak.maak(Color("dff1fb") if nr == 0 else Color("ffeccb"), Stijl.RAND)._draw(get_canvas_item(), v)
	var open := clampf(_s[nr] * 6.0, 0.0, 1.0) * clampf((DOET_S - _s[nr]) * 6.0, 0.0, 1.0) if _s[nr] >= 0.0 else 0.0
	var naam := "snuit/%s%s_%s" % [["dun", "dik"][nr], soort, "rust" if open <= 0.0 else "0" if _s[nr] < 0.16 or _s[nr] > DOET_S - 0.2 else str(1 + int(_t / 0.13) % 2)]
	if Platen.heeft("spul", naam):
		var tex: Texture2D = Platen.plaat("spul", naam).tex
		var keer := maxf(1.0, floorf(minf((v.size.x - 10.0) / tex.get_width(), (v.size.y - 10.0) / tex.get_height()) / PX)) * PX
		draw_texture_rect(tex, Rect2((v.get_center() - tex.get_size() * keer * 0.5).round(), tex.get_size() * keer), false)
		return
	_eigen(nr, v, open)

## Haar snoet van voren, met haar mond open: rij voor rij, in kunstpixels.
func _eigen(nr: int, v: Rect2, open: float) -> void:
	var k := minf(v.size.x / PX / 116.0, v.size.y / PX / 146.0)      # op een smalle telefoon een beetje kleiner
	draw_set_transform(v.get_center().round(), 0.0, Vector2(PX, PX) * k)
	var ovaal := func(m: Vector2, r: Vector2, kleur: Color) -> void:
		for y in range(-int(r.y), int(r.y) + 1):
			var b := roundf(r.x * sqrt(maxf(0.0, 1.0 - pow(y / (r.y + 0.5), 2.0))))
			if b > 0.0: draw_rect(Rect2(roundf(m.x) - b, roundf(m.y) + y, b * 2.0, 1), kleur)
	for kant: float in [-1.0, 1.0]:                          # oren
		ovaal.call(Vector2(kant * 34, -46), Vector2(18, 22), KL["rand"])
		ovaal.call(Vector2(kant * 34, -46), Vector2(16, 20), KL["vacht"])
		ovaal.call(Vector2(kant * 34, -44), Vector2(10, 14), Color("f2b99a"))
	ovaal.call(Vector2(0, 4), Vector2(51, 47), KL["rand"])
	ovaal.call(Vector2(0, 4), Vector2(49, 45), KL["vacht"])
	ovaal.call(Vector2(0, 24), Vector2(42, 28), KL["snoet_d"])
	ovaal.call(Vector2(0, 22), Vector2(41, 27), KL["snoet"])
	var knijp := fposmod(_t + nr, 3.7) < 0.13
	for kant: float in [-1.0, 1.0]:
		if knijp: draw_rect(Rect2(kant * 24 - 6, -13, 12, 2), KL["rand"])
		else:
			ovaal.call(Vector2(kant * 24, -13), Vector2(7, 8), KL["rand"])
			draw_rect(Rect2(kant * 24 - 3, -18, 4, 4), Color.WHITE)
		ovaal.call(Vector2(kant * 36, 8), Vector2(6, 4), Color("f0a3a0"))
	ovaal.call(Vector2(0, 0), Vector2(6, 4), KL["neus"])
	var m := Vector2(0, 26)
	if nr == 0:                                              # plat: een brede, lage mond; de lucht gaat er dun tussendoor
		var h := 3.0 + 4.0 * open
		ovaal.call(m, Vector2(27, h + 2.0), KL["rand"])
		ovaal.call(m, Vector2(25, h), KL["mond"])
		draw_rect(Rect2(-15, m.y - h + 1.0, 30, 2), KL["tand"])
		ovaal.call(m + Vector2(0, h - 1.0), Vector2(17, 2), KL["tong"])
	else:                                                    # hol: groot en rond van binnen, en er past een ei van licht in
		var h := 17.0 + 4.0 * open
		ovaal.call(m + Vector2(0, 1), Vector2(21, h + 2.0), KL["rand"])
		ovaal.call(m + Vector2(0, 1), Vector2(19, h), KL["mond"])
		ovaal.call(m + Vector2(0, 0), Vector2(14, h - 5.0), KL["mond_d"])
		ovaal.call(m + Vector2(0, h - 2.0), Vector2(13, 4), KL["tong"])
		var g := 1.0 + 0.06 * sin(_t * 4.0) + 0.12 * open
		draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(30, 34) * g, Vector2(60, 68) * g), false, Color(1.0, 0.85, 0.45, 0.55 + 0.35 * open))
		ovaal.call(m + Vector2(0, -1), Vector2(9, 12) * g, KL["ei_d"])
		ovaal.call(m + Vector2(-1, -2), Vector2(7, 10) * g, KL["ei"])
		ovaal.call(m + Vector2(-2, -5), Vector2(3, 4), KL["ei_l"])
	if tong:                                                 # het puntje van haar tong, tussen haar tanden
		var y := m.y + (3.0 if nr == 0 else 14.0)
		ovaal.call(Vector2(0, y + 2.0 * open), Vector2(9, 6), KL["rand"])
		ovaal.call(Vector2(0, y + 2.0 * open), Vector2(8, 5), KL["tong"])
		ovaal.call(Vector2(-1, y - 1.0), Vector2(4, 2), KL["tong_l"])
	if open > 0.0:                                           # wat eruit komt: dunne streepjes, of dikke ronde wolkjes
		for i in 5:
			var d := fposmod(_t * 2.2 + i * 0.2, 1.0)
			var kant := (i - 2) * 9.0
			if nr == 0: draw_rect(Rect2(kant * (1.0 + d) - 1.0, m.y + 10.0 + d * 24.0, 2, 7), Color(0.33, 0.66, 0.92, (1.0 - d) * open))
			else: ovaal.call(Vector2(kant * (1.0 + d * 0.8), m.y + 24.0 + d * 18.0), Vector2(4, 4) * (1.0 + d), Color(1.0, 0.72, 0.3, (1.0 - d) * open))
	draw_set_transform(Vector2.ZERO)

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()
func vlakken() -> Dictionary: return {"ding:snuit_dik": vlak_van(1), "ding:snuit_dun": vlak_van(0)}
