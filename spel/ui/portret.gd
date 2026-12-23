# SPDX-License-Identifier: GPL-3.0-or-later
class_name PratendPortret
extends Control
## Het hoofd van wie er praat: de mond beweegt zolang `praat` waar is, het knippert en ademt, en `hop()` laat het opspringen.  (Naar Leesspel.)
##   p.zet("stip", "blij")

const MONDEN := [1, 2, 1, 0, 2, 1, 0]
const MOND_S := 0.11
const BREED := 88
const HOOG := 97

## Wie is wie: id -> {"naam", "portret" (vel in beeld/portretten), "plaat" (vel in beeld/dieren)}.
static var figuren := {
	"stip": {"naam": "Stip", "portret": "muis", "plaat": "muis"},
}

var wie := ""
var gevoel := "neutraal"
var praat := false:
	set(w):
		if w and not praat: _mond = 0.0
		praat = w
## Er wordt geluisterd: het hoofd komt een stukje omhoog en houdt de ogen open.
var luistert := false
var _plaat := TextureRect.new()
var _rek := 0.0
var _tijd := 0.0
var _mond := 0.0
var _knipper := 2.0
var _op := 0.0
var _pixel := 1.0                ## eenheden per kunstpixel

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_plaat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaat.stretch_mode = TextureRect.STRETCH_SCALE
	_plaat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plaat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_plaat)

func zet(wie_: String, gevoel_ := "neutraal") -> void:
	wie = wie_
	gevoel = gevoel_
	_teken()

func maat(pixel: float) -> void:
	_pixel = pixel
	_teken()

func hop(hoog := 6.0) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(self, "_op", hoog, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "_op", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _process(delta: float) -> void:
	_tijd += delta
	_mond += delta
	_knipper -= delta
	if _knipper < -0.12 or luistert and _knipper < 0.0: _knipper = randf_range(2.8, 4.8)
	_rek = move_toward(_rek, 5.0 if luistert else 0.0, delta * 30.0)
	_teken()

func _teken() -> void:
	var n := str(figuren.get(wie, {}).get("portret", ""))
	_plaat.visible = n != "" and Platen.heeft("portretten", n + "/neutraal/0")
	if not _plaat.visible: return
	var stand: Variant = 0
	if praat: stand = MONDEN[int(_mond / MOND_S) % MONDEN.size()]
	elif _knipper < 0.0: stand = "dicht"
	var g := gevoel if Platen.heeft("portretten", "%s/%s/0" % [n, gevoel]) else "neutraal"
	if not Platen.heeft("portretten", "%s/%s/%s" % [n, g, stand]): stand = 0
	var q := Platen.plaat("portretten", "%s/%s/%s" % [n, g, stand])
	_plaat.texture = q.tex
	_plaat.size = q.maat() * _pixel
	var adem := 1.0 if (stand is int and stand > 0) or (not praat and fmod(_tijd, 2.4) > 1.5) else 0.0
	_plaat.position = Vector2(0, 7.0 - roundf(_op + adem + _rek)) * _pixel
