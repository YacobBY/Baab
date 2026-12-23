# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterFiguur
extends Node2D
## Een letter die leeft: hij heeft ogen, stuitert, rekt en kijkt rond.  (Plaatsvervanger; van: schrift.)
##   var l := LetterFiguur.maak("baa", 60.0)     hoe hoog een letter zonder stok is, in eenheden; het midden van de letter ligt op (0, 0)
##   l.doe("stuiter")   l.kijk_naar(p)   l.praat = true   l.lichtjes = false   await l.vlieg(naar, 0.6)
var letter := ""
var hoog := 60.0
var praat := false
var lichtjes := true
var goud := true
static func maak(letter_: String, hoog_ := 60.0) -> LetterFiguur:
	var l := LetterFiguur.new()
	l.letter = letter_
	l.hoog = hoog_
	return l
func doe(_wat: String) -> void: pass
func kijk_naar(_p: Vector2) -> void: pass
func vlak() -> Rect2: return Rect2(-hoog, -hoog * 0.5, hoog * 2.0, hoog)
func vlieg(naar: Vector2, s: float) -> void:
	if Hoofd.rust: position = naar
	else: await create_tween().tween_property(self, "position", naar, s).finished
func _draw() -> void:
	draw_string(Hoofd.ARABISCH, Vector2(-hoog, hoog * 0.4), str(Woorden.letter(letter).get("ar", "?")), HORIZONTAL_ALIGNMENT_CENTER, hoog * 2.0, int(hoog * 1.6), Color("e08a1e"))
