# SPDX-License-Identifier: GPL-3.0-or-later
class_name Straat
extends Scherm
## De straat met de zes deuren (docs/REEKS.md): Hoofd.nu.ga("straat"), van het beginscherm. Achter elke deur zit een spel, en op elke deur staat wat je daar leert lezen: het is steeds dezelfde
## deur, met meer eromheen. Een tik op een deur: de Arabische stem zegt wat erop staat, en het kind staat voor die deur (het beginscherm van dat spel). Een deur die er nog niet is, is donker:
## "Die komt later." Wat een kind achter een andere deur deed blijft bewaard.

signal _beeld()                        ## elk beeld. Wie hierop wacht houdt vanzelf op als dit weg is
## Wat er op elke deur staat, zoals je het schrijft en zoals je het zegt; de opname heet woord_<id>. `kleur`: het hout.
const DEUR := [
	{"ar": "بَاب", "latijn": "baab", "id": "baab", "kleur": "2f7f8a"},
	{"ar": "اَلْبَابُ", "latijn": "al-baaboe", "id": "al_baaboe", "kleur": "b5483c"},
	{"ar": "خَلْفَ الْبَابِ", "latijn": "chalfa l-baabi", "id": "chalfa_l_baabi", "kleur": "7c5bb0"},
	{"ar": "اِفْتَحِ الْبَابَ", "latijn": "iftahi l-baaba", "id": "iftahi_l_baaba", "kleur": "c98a1f"},
	{"ar": "أَبْوَاب", "latijn": "abwaab", "id": "abwaab", "kleur": "4c8a3f"},
	{"ar": "مَنْ فَتَحَ الْبَابَ؟", "latijn": "man fataha l-baab?", "id": "man_fataha_l_baab", "kleur": "3d4f8f"}]
const BOVEN := 64.0                    ## eenheden: de knop terug
const ONDER := 92.0                    ## en Stip met haar ballon

var _stip := Stipje.maak(Stipje.PLAAT, 0)
var _ballon := Ballon.maak("", 0.3, false)
var _terug := Paneel.Knopje.maak("terug", "terug")
var _knop: Array[Button] = []
var _t := 0.0
var _beurt := 0
var _gaat := -1                        ## het kind tikte op deze deur: hij gaat open
var _open := 0.0

## Is dit spel er al? Dan ligt zijn eerste hoofdstukje in deze uitgave.
static func is_er(welke: int) -> bool: return welke >= 1 and welke <= DEUR.size() and Hoofd.is_er(int(Staat.DEUREN[welke - 1][0]))
## Zijn er meer deuren dan de eerste? Anders hoeft het beginscherm de straat niet te laten zien.
static func meer_dan_een() -> bool: return range(2, DEUR.size() + 1).any(is_er)

func begin(_g: Dictionary) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Geluid.sfeer("")
	for i in DEUR.size():
		var k := Button.new()
		k.name = "deur%d" % (i + 1)
		k.flat = true
		k.focus_mode = Control.FOCUS_NONE
		for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(w, StyleBoxEmpty.new())
		k.pressed.connect(_op_deur.bind(i + 1))
		add_child(k)
		_knop.append(k)
	add_child(_stip)
	add_child(_ballon)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.hide()
	_terug.pressed.connect(func() -> void:
		Geluid.speel("tik")
		terug())
	add_child(_terug)
	resized.connect(_leg)
	_leg()
	_zeg("kies_een_deur")

func terug() -> bool:
	if _gaat >= 0: return true
	Geluid.zwijg()
	Hoofd.nu.ga("titel")
	return true

func stand() -> Dictionary: return {"deur": Staat.deur, "open": range(1, DEUR.size() + 1).filter(is_er)}

# ------------------------------------------------------------------ waar alles staat

## Drie rijen van twee op een telefoon, twee rijen van drie als het scherm breed is.
func _kol() -> int: return 3 if size.x > size.y * 0.9 else 2
func vak(i: int) -> Rect2:
	var v := veilig()
	var kol := _kol()
	var rijen := ceili(DEUR.size() / float(kol))
	var ruim := Rect2(v.position.x + 10.0, v.position.y + BOVEN, v.size.x - 20.0, v.size.y - BOVEN - ONDER)
	var cel := Vector2(ruim.size.x / kol, ruim.size.y / rijen)
	var b := minf(cel.x - 14.0, (cel.y - 16.0) * 0.62)
	var h := minf(cel.y - 16.0, b * 1.62)
	var k := kol - 1 - i % kol                               # van rechts naar links, zoals je leest
	@warning_ignore("integer_division")
	var m := ruim.position + Vector2((k + 0.5) * cel.x, (i / kol + 0.5) * cel.y)
	return Rect2(m - Vector2(b, h) * 0.5, Vector2(b, h)).abs()

func _leg() -> void:
	var v := veilig()
	_terug.position = v.position + Vector2(8, 8)
	_stip.position = Vector2(v.position.x + 44.0, v.end.y - 12.0).round()
	for i in _knop.size():
		_knop[i].position = vak(i).position
		_knop[i].size = vak(i).size
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if _gaat >= 0: _open = minf(1.0, _open + delta * 2.2)
	_beeld.emit()
	queue_redraw()

# ------------------------------------------------------------------ wat je ziet

func _draw() -> void:
	var muur := Color("efd9b4")
	draw_rect(Rect2(Vector2.ZERO, size), muur)
	var lot := RandomNumberGenerator.new()
	lot.seed = 11
	for n in 70: draw_rect(Rect2(Vector2(lot.randf() * size.x, lot.randf() * size.y).round(), Vector2(lot.randi_range(14, 40), 10)), muur.darkened(lot.randf_range(0.02, 0.07)))
	var grond := veilig().end.y - ONDER + 34.0
	draw_rect(Rect2(0, grond, size.x, size.y - grond), Color("c9a987"))
	draw_rect(Rect2(0, grond, size.x, 4), Color("e6cfae"))
	for i in DEUR.size(): _teken_deur(i)

func _teken_deur(i: int) -> void:
	var v := vak(i)
	var er := is_er(i + 1)
	var hout := Color(str(DEUR[i]["kleur"]))
	if not er: hout = hout.lerp(Color("6b6272"), 0.72)
	var nu := Staat.deur == i + 1
	var boog := v.size.x * 0.5
	if nu and _gaat < 0: draw_texture_rect(TekenLicht.gloed(), v.grow(16.0 + 3.0 * sin(_t * 3.0)), false, Color(1.0, 0.9, 0.45, 0.9))
	for laag: Array in [[5.0, Color("5a3a22")], [0.0, hout]]:      # de lijst, en de deur zelf: een boog van trapjes, in kunstpixels
		var r: float = laag[0]
		var stap := 4.0
		var y := 0.0
		while y < boog:
			var half := sqrt(maxf(0.0, boog * boog - (boog - y) * (boog - y))) + r
			draw_rect(Rect2(roundf(v.get_center().x - half), roundf(v.position.y + y - r), roundf(half * 2.0), stap + 1.0), laag[1])
			y += stap
		draw_rect(Rect2(v.position.x - r, v.position.y + boog - r, v.size.x + 2.0 * r, v.size.y - boog + r), laag[1])
	draw_rect(Rect2(v.position.x + 4.0, v.position.y + boog, 3.0, v.size.y - boog - 4.0), hout.lightened(0.16))
	draw_rect(Rect2(v.end.x - 7.0, v.position.y + boog, 3.0, v.size.y - boog - 4.0), hout.darkened(0.16))
	if _gaat == i: draw_rect(Rect2(v.position.x, v.position.y + boog * 0.5, v.size.x * _open, v.size.y - boog * 0.5), Color("ffe9a8"))      # hij gaat open: er is licht achter
	draw_rect(Rect2(v.position.x + 9.0, v.get_center().y + v.size.y * 0.12, 7, 7), Color("ffd35a") if er else Color("a99c8e"))      # de knop
	var f := Hoofd.ARABISCH
	var tekst := str(DEUR[i]["ar"])
	var regels: Array = [tekst] if not " " in tekst else _in_tweeen(tekst)
	var maat := int(v.size.x * (0.5 if regels.size() == 1 else 0.3))
	while maat > 12 and regels.any(func(r: String) -> bool: return f.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > v.size.x - 18.0): maat -= 2
	var hoog := f.get_height(maat) * 0.82
	var y0 := v.position.y + boog * 0.55 + (v.size.y - boog * 0.55 - hoog * regels.size()) * 0.42
	for k in regels.size():
		var b := f.get_string_size(regels[k], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
		draw_string(f, Vector2(roundf(v.get_center().x - b * 0.5), roundf(y0 + hoog * k + f.get_ascent(maat) * 0.8)), regels[k], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("ffe9a8") if er else Color("cbbfb0"))

## Twee regels die ongeveer even lang zijn: het eerste woord boven, de rest eronder (van drie woorden de eerste twee boven).
static func _in_tweeen(tekst: String) -> Array:
	var w := tekst.split(" ")
	var n := 1 if w.size() < 3 else 2
	return [" ".join(w.slice(0, n)), " ".join(w.slice(n))]

# ------------------------------------------------------------------ een tik

func _op_deur(welke: int) -> void:
	if _gaat >= 0: return
	if not is_er(welke):
		Geluid.speel("klop")
		_zeg("die_komt_later")
		return
	_gaat = welke - 1
	_beurt += 1
	_ballon.hide()
	Geluid.speel("deur_schuur")
	Geluid.stem("ar/woord_" + str(DEUR[welke - 1]["id"]))
	Staat.kies_deur(welke)
	Staat.bewaar()
	var t := 0.0
	while t < 1.1:
		await _beeld
		t += get_process_delta_time()
	Hoofd.nu.ga("titel")

func _zeg(id: String) -> void:
	_beurt += 1
	var b := _beurt
	_ballon.show()
	_ballon.pas(Zinnen.tekst(id), minf(size.x - 120.0, 250.0))
	_ballon.position = Vector2(_stip.position.x + 36.0, minf(_stip.position.y - 34.0 - _ballon.size.y * 0.5, veilig().end.y - 8.0 - _ballon.size.y)).round()
	_stip.doe("praat", INF)
	var klaar_ := [false]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar_[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem("nl/" + id)
	var t := 0.0
	while not klaar_[0] and t < 8.0:
		await _beeld
		if b != _beurt: break
		t += get_process_delta_time()
	Geluid.stem_klaar.disconnect(af)
	if b == _beurt:
		_stip.doe("rust", 0.0)
		await _even(1.6)
		if b == _beurt: _ballon.hide()

func _even(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += get_process_delta_time()
