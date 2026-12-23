# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het slot van een hoofdstukje: wat je door de poort ziet, en wie daar staat. Dan wordt het rustig en zwaaien de letters die thuis zijn.
##   Hoofd.nu.ga("kijkje", {"zin": "wie_staat_daar"})

var _f := 1.0
var _y := 0.0
var _donker := 0.0
var _letters: Array[LetterFiguur] = []
var _paneel := Paneel.new()

func begin(g: Dictionary) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_paneel)
	_paneel.getikt.connect(func(wat: String) -> void: if wat == "deur": Hoofd.nu.ga("titel"))
	resized.connect(_leg)
	_leg()
	_speel(str(g.get("zin", "")))

func _leg() -> void:
	_f = size.x / 270.0
	var h := maxf(Paneel.hoog(size.x) + Hoofd.randen[3], size.y - 360.0 * _f)
	_paneel.position = Vector2(0.0, size.y - h)
	_paneel.size = Vector2(size.x, h)
	_y = minf(0.0, (size.y - h - 360.0 * _f) * 0.5)
	for i in _letters.size(): _letters[i].position = _plek(i)
	for k: String in ["nogeens", "verder"]:
		var b: Control = get_node_or_null(k)
		if b != null: b.position = Vector2(size.x * 0.5 + (-76.0 if k == "nogeens" else 12.0), _paneel.position.y - 84.0)
	queue_redraw()

## De letters staan links en rechts vooraan, zodat je blijft zien wie daar staat. De eerste letter staat rechts.
func _plek(i: int) -> Vector2:
	var aan := 0.86 - 0.72 * i / maxf(1.0, _letters.size() - 1.0)
	return Vector2(size.x * aan, _paneel.position.y * 0.8)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("232a52"))
	draw_texture_rect(Platen.plaat("kijkje", "plein").tex, Rect2(0.0, _y, size.x, 360.0 * _f), false)
	if _donker > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.12, 0.28, 0.62 * _donker))

func _wacht(s: float) -> bool:
	if not Hoofd.rust: await get_tree().create_timer(s).timeout
	return is_inside_tree()

func _speel(zin: String) -> void:
	if not await _wacht(0.9): return
	if zin != "":
		var z: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"][zin]
		_paneel.zeg(str(z["wie"]), str(z.get("gevoel", "neutraal")), str(z["tekst"]))
		_paneel.hoofd.praat = true
		Geluid.stem("nl/" + zin)
		while await Geluid.stem_klaar != "nl/" + zin: pass
		if not is_inside_tree(): return
		_paneel.hoofd.praat = false
	if not await _wacht(1.6): return
	Geluid.speel("einde")
	if Hoofd.rust: _donker = 1.0
	else: create_tween().tween_method(func(d: float) -> void:
		_donker = d
		queue_redraw(), 0.0, 1.0, 0.8)
	for l: String in Staat.gegevens["thuis"]:
		var f := LetterFiguur.maak(l, 60.0)
		_letters.append(f)
		add_child(f)
	_leg()
	for i in _letters.size():
		_letters[i].doe("zwaai")
		Geluid.speel("letter_" + _letters[i].letter)
		if not await _wacht(0.45): return
	for q: Array in [["nogeens", "nogeens"], ["verder", "terug"]]:
		var b := Paneel.Knopje.maak(q[0], q[1])
		b.custom_minimum_size = Vector2(64, 64)
		b.size = Vector2(64, 64)
		b.pressed.connect(_kies.bind(q[0]))
		add_child(b)
	_leg()

func _kies(wat: String) -> void:
	Geluid.speel("tik")
	if wat == "nogeens": Hoofd.nu.speel(1)
	else: Hoofd.nu.ga("titel")

func stand() -> Dictionary: return {"kijkje": {"klaar": get_node_or_null("verder") != null}}
