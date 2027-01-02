# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het slot van hoofdstukje 1: wat je door de poort ziet, en wie daar staat. Dan wordt het rustig en zwaaien de letters die thuis zijn. Is hoofdstukje 2 er, dan gaat `verder`
## daar meteen heen. (De andere hoofdstukjes eindigen op de plek zelf: kern/regie/slot.gd.)
##   Hoofd.nu.ga("kijkje", {"zin": "wie_staat_daar", "straks": "die_komt_later"})      straks: zolang het volgende hoofdstukje er niet is

var _f := 1.0
var _y := 0.0                          ## waar het beeld begint: op een tablet valt er een stukje af, en op een lange telefoon komt er steen boven
var _donker := 0.0
var _letters: Array[LetterFiguur] = []
var _paneel := Paneel.new()
var _praat := false
var _laatst := ""                      ## wat Stip het laatst zei
var straks := ""

func begin(g: Dictionary) -> void:
	straks = str(g.get("straks", ""))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_paneel)
	_paneel.getikt.connect(_op_paneel)
	_paneel.toon_oor(false)                                  # hier wordt niet geluisterd
	resized.connect(_leg)
	_leg()
	_speel(str(g.get("zin", "")))

func _leg() -> void:
	_f = size.x / 270.0
	var meer := _paneel.leg_onder(size, -Platen.plaat("kijkje", "boven").schuif.y) * _f
	_y = meer if meer > 0.0 else minf(0.0, (_paneel.position.y - 360.0 * _f) * 0.5)
	for i in _letters.size(): _letters[i].position = _plek(i)
	for k: String in ["nogeens", "verder"]:
		var b: Control = get_node_or_null(k)
		if b != null: b.position = Vector2(size.x * 0.5 + (-76.0 if k == "nogeens" else 12.0), _paneel.position.y - 84.0)
	queue_redraw()

## De letters staan links en rechts vooraan, zodat je blijft zien wie daar staat. De eerste letter staat rechts. Helemaal in beeld, ook als hij zwaait.
func _plek(i: int) -> Vector2:
	var aan := 0.86 - 0.72 * i / maxf(1.0, _letters.size() - 1.0)
	var r := _letters[i].ruimte(true)
	return Vector2(clampf(size.x * aan, 6.0 - r.position.x, size.x - 6.0 - r.end.x), _paneel.position.y * 0.7)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("232a52"))
	for naam: String in ["boven", "plein"]:
		var q := Platen.plaat("kijkje", naam)
		draw_texture_rect(q.tex, Rect2(Vector2(0.0, _y) + q.schuif * _f, q.maat() * _f), false)
	if _donker > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.12, 0.28, 0.62 * _donker))

## Elk beeld. Wie hierop wacht houdt vanzelf op als dit weg is; op een timer van de boom wachten geeft dan een fout.
signal _beeld()
func _process(_delta: float) -> void: _beeld.emit()
func _wacht(s: float) -> bool:
	var t := 0.0
	while t < s and not Hoofd.rust:
		await _beeld
		t += get_process_delta_time()
	return is_inside_tree()

func _speel(zin: String) -> void:
	if not await _wacht(0.9): return
	Geluid.sfeer("plein")                                    # de kade is weg; nu hoor je de fontein achter de poort
	while _praat: if not await _wacht(0.1): return
	if zin != "" and not await _zeg(zin): return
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
	if straks != "":                                        # het volgende hoofdstukje is er nog niet
		if not await _wacht(0.8): return
		while _praat: if not await _wacht(0.1): return
		if not await _zeg(straks): return
	_paneel.toon_weg(false)                                  # de grote knoppen nemen het over
	for q: Array in [["nogeens", "nogeens"], ["verder", "verder" if Hoofd.is_er(2) else "terug"]]:
		var b := Paneel.Knopje.maak(q[0], q[1])
		b.custom_minimum_size = Vector2(64, 64)
		b.size = Vector2(64, 64)
		b.pressed.connect(_kies.bind(q[0]))
		add_child(b)
	_leg()
	Hoofd.nu.laad_vooruit(2, 0.15)

## Stip zegt een zin. false = dit scherm is intussen weg.
func _zeg(zin: String) -> bool:
	_laatst = zin
	var z := Zinnen.van(zin)
	_paneel.zeg(str(z["wie"]), str(z.get("gevoel", "neutraal")), Zinnen.tekst(zin))
	_paneel.hoofd.praat = true
	_praat = true
	Geluid.stem("nl/" + zin)
	while await Geluid.stem_klaar != "nl/" + zin: pass
	_praat = false
	if not is_inside_tree(): return false
	_paneel.hoofd.praat = false
	return true

## Een letter die je aantikt stuitert, en zegt wie hij is.
func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	for f in _letters: if Rect2(f.position + f.ruimte().position, f.ruimte().size).has_point(e.position):
		_zeg_wie(f.letter, f.doe.bind("stuiter"))
		return
	if not _praat and _laatst != "": _zeg(_laatst)           # wie op de olifant tikt wil weten wie daar staat: Stip zegt het nog eens

func _op_paneel(wat: String) -> void:
	var l := wat.get_slice(":", 1)
	match wat.get_slice(":", 0):
		"deur": Hoofd.nu.ga("titel")
		"speldje": _zeg_wie(l, _paneel.hup.bind("speld/" + l))
		"ballon": if not _praat and _laatst != "": _zeg(_laatst)

## Zijn naam en zijn klank, als er niemand praat.
func _zeg_wie(letter: String, beweeg: Callable) -> void:
	beweeg.call()
	Geluid.speel("tik")
	if _praat: return
	_praat = true
	var f: Array = _letters.filter(func(q: LetterFiguur) -> bool: return q.letter == letter)
	for q in f: q.praat = true
	for q: String in ["naam_", "klank_"]:
		var w := Woorden.letter(letter)
		_paneel.zeg_klank(str(w["naam"] if q == "naam_" else w["hokje"]))
		Geluid.stem("ar/" + q + letter)
		while await Geluid.stem_klaar != "ar/" + q + letter: pass
		if is_queued_for_deletion() or not is_inside_tree(): return
	for q in f: q.praat = false
	_praat = false
	_paneel.zeg_weer()

func _exit_tree() -> void:
	Geluid.zwijg()
	Geluid.stop_geluidjes()
	if Hoofd.nu == null or Hoofd.nu.naam != "wereld": Geluid.sfeer("")      # een plek heeft haar eigen geluid dan al aangezet

func _kies(wat: String) -> void:
	Geluid.speel("tik")
	if wat == "nogeens": Hoofd.nu.speel(1)
	elif Hoofd.is_er(2): Hoofd.nu.speel(2)
	else: Hoofd.nu.ga("titel")

func stand() -> Dictionary: return {"kijkje": {"klaar": get_node_or_null("verder") != null}}
