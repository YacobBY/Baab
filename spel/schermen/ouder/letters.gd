# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Zo ver is je kind: alle 28 letters op een rij, zoals in het alfabet, van rechts naar links. Goud = gaat goed; oranje = mag nog wat vaker; gewoon = al geleerd; grijs = komt nog. Een tik op een letter
## die het kind al leerde, en je hoort hoe hij heet. Hoe goed het gaat weet het spel van de spelletjes (Spelletje.kan): die laten wat oranje is vanzelf vaker terugkomen.

signal gekozen(wie: String)

const ALFABET := ["alif", "baa", "taa", "thaa", "djiem", "haa_dik", "chaa", "daal", "dhaal", "raa", "zaaj", "sien", "sjien", "saad", "daad", "taa_dik", "dhaa_dik", "ajn", "ghajn", "faa", "qaaf", "kaaf", "laam", "miem", "noen", "haa", "waaw", "jaa"]
const KOL := 7
const GOED := 0.7                      ## vanaf hier is het goud ...
const LASTIG := 0.42                   ## ... en onder deze is het oranje, als hij al langskwam in een spelletje

var _kent: Array = []
var _nu := ""

static func hoe(l: String, kent: Array) -> String:
	if not l in kent: return "later"
	var k := Spelletje.kan(l)
	return "goed" if Spelletje.geoefend(l) and k >= GOED else "lastig" if Spelletje.geoefend(l) and k < LASTIG else "geleerd"

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_kent = Spelletje.ken()
	resized.connect(func() -> void: custom_minimum_size.y = _stap() * ceilf(ALFABET.size() / float(KOL)))

func _stap() -> float: return floorf(minf(size.x / KOL, 62.0))
func vak(i: int) -> Rect2:
	var s := _stap()
	return Rect2(Vector2((size.x + s * KOL) * 0.5 - s * (i % KOL + 1), (i / KOL) * s) + Vector2(2, 2), Vector2(s - 4.0, s - 4.0)).abs()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed): return      # bij het loslaten: wie rolt kiest niets
	for i in ALFABET.size(): if vak(i).has_point(e.position) and ALFABET[i] in _kent:
		_nu = ALFABET[i]
		Geluid.stem("ar/" + Woorden.naam_van("naam_" + _nu))
		gekozen.emit(_nu)
		queue_redraw()

func _draw() -> void:
	for i in ALFABET.size():
		var l: String = ALFABET[i]
		var v := vak(i)
		var h := hoe(l, _kent)
		var rand := {"goed": Color("c98a1f"), "lastig": Color("e0762f"), "geleerd": Stijl.RAND, "later": Color("d9cfd6")}[h] as Color
		var dik := 4.0 if l == _nu else 3.0 if h == "lastig" else 2.0
		draw_rect(v, rand)
		draw_rect(v.grow(-dik), {"goed": Color("ffe28a"), "lastig": Color("ffe6d2"), "geleerd": Stijl.PAPIER, "later": Stijl.ROOM}[h])
		var t := str(Woorden.letter(l)["ar"])
		var maat := int(v.size.y * 0.62)
		var b := Hoofd.ARABISCH.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat)
		draw_string(Hoofd.ARABISCH, Vector2(v.get_center().x - b.x * 0.5, v.get_center().y + maat * 0.2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT if h != "later" else Color("c4b8c2"))
		if h == "goed":                                       # een sterretje in de hoek
			var ster := PackedVector2Array()
			for k in 10: ster.append(v.position + Vector2(11, 11) + Vector2.from_angle(-PI * 0.5 + k * PI / 5.0) * (7.0 if k % 2 == 0 else 3.2))
			draw_colored_polygon(ster, Color("c98a1f"))
